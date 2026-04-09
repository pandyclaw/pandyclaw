#!/usr/bin/env python3
"""
Merge all the data produced by the background curation agents into the
single canonical ingredient dictionary. Idempotent — safe to re-run.

Sources:
  1. /tmp/canonical-additions.json        — 97 new canonicals to append
  2. /tmp/canonical-alias-additions.json  — {id: [new_aliases]} extensions
  3. apps/mealswipe/data/ingredient-substitutions.json — substitute data

Target:
  apps/mealswipe/MealSwipe/MealSwipe/Resources/canonical-ingredients.json

After this runs, call audit_allergens.py + add_allergens.py to tag the
newly-added canonicals' allergens fields.
"""

import json
import os
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CANONICAL_PATH = ROOT / "MealSwipe/MealSwipe/Resources/canonical-ingredients.json"
ADDITIONS_PATH = Path("/tmp/canonical-additions.json")
ALIAS_ADDITIONS_PATH = Path("/tmp/canonical-alias-additions.json")
SUBSTITUTIONS_PATH = ROOT / "data/ingredient-substitutions.json"


def load_json(path):
    if not path.exists():
        print(f"⚠️  Missing: {path}")
        return None
    with open(path) as f:
        return json.load(f)


def write_atomic(path, data):
    tmp = path.with_suffix(path.suffix + ".tmp")
    with open(tmp, "w") as f:
        json.dump(data, f, indent=2, ensure_ascii=False)
    os.replace(tmp, path)


def main():
    canonical = load_json(CANONICAL_PATH)
    additions = load_json(ADDITIONS_PATH)
    alias_additions = load_json(ALIAS_ADDITIONS_PATH)
    substitutions = load_json(SUBSTITUTIONS_PATH)

    if canonical is None:
        raise SystemExit("FATAL: canonical-ingredients.json missing")

    by_id = {c["id"]: c for c in canonical["canonicals"]}
    starting_count = len(by_id)
    print(f"Starting canonicals: {starting_count}")

    # ------------------------------------------------------------------
    # Pass 1 — append new canonicals from /tmp/canonical-additions.json
    # ------------------------------------------------------------------
    new_added = 0
    if additions:
        # Additions file may be wrapped in a dict or be a bare list.
        entries = additions if isinstance(additions, list) else additions.get("canonicals", additions.get("additions", []))
        for entry in entries:
            cid = entry["id"]
            if cid in by_id:
                print(f"  skip duplicate: {cid}")
                continue
            # Ensure required fields exist; default allergens to empty
            # array so later audit scripts can fill them in.
            entry.setdefault("allergens", [])
            entry.setdefault("aliases", [])
            entry.setdefault("substitutes", [])
            by_id[cid] = entry
            new_added += 1
        print(f"Appended {new_added} new canonicals")

    # ------------------------------------------------------------------
    # Pass 2 — extend aliases on existing canonicals
    # ------------------------------------------------------------------
    alias_count = 0
    if alias_additions:
        for cid, new_aliases in alias_additions.items():
            if cid not in by_id:
                print(f"  skip alias extension for missing id: {cid}")
                continue
            existing = {a.lower().strip() for a in by_id[cid].get("aliases", [])}
            for alias in new_aliases:
                key = alias.lower().strip()
                if key and key not in existing:
                    by_id[cid].setdefault("aliases", []).append(alias)
                    existing.add(key)
                    alias_count += 1
        print(f"Added {alias_count} new aliases")

    # ------------------------------------------------------------------
    # Pass 3 — merge substitutes from ingredient-substitutions.json
    # The substitutions file may use different id conventions than the
    # canonical file (e.g. "heavy_cream" vs "cream_heavy"). We do a
    # best-effort alias-based match: if the sub file's key matches any
    # canonical id OR any canonical alias, we fold the substitutes in.
    # ------------------------------------------------------------------
    alias_to_canonical = {}
    for cid, entry in by_id.items():
        alias_to_canonical[cid.lower()] = cid
        for alias in entry.get("aliases", []):
            alias_to_canonical[alias.lower().strip()] = cid
        # Also the displayed name if present
        name = entry.get("name") or entry.get("displayName")
        if name:
            alias_to_canonical[name.lower().strip()] = cid

    subs_merged = 0
    subs_orphaned = []
    if substitutions:
        sub_data = substitutions.get("substitutions", substitutions)
        for sub_id, sub_list in sub_data.items():
            # Find the target canonical
            target = alias_to_canonical.get(sub_id.lower())
            if not target:
                # Try replacing underscores with spaces
                target = alias_to_canonical.get(sub_id.lower().replace("_", " "))
            if not target:
                subs_orphaned.append(sub_id)
                continue

            entry = by_id[target]
            existing_subs = set(entry.get("substitutes", []))

            # Each sub_list item is {ingredient, quality, ratio, note, context}
            for sub_item in sub_list:
                if isinstance(sub_item, str):
                    # Plain string substitute
                    if sub_item and sub_item not in existing_subs:
                        entry.setdefault("substitutes", []).append(sub_item)
                        existing_subs.add(sub_item)
                        subs_merged += 1
                elif isinstance(sub_item, dict):
                    ingredient_id = sub_item.get("ingredient") or sub_item.get("id")
                    if not ingredient_id:
                        continue
                    # Try to map to a canonical id
                    mapped = alias_to_canonical.get(ingredient_id.lower()) or alias_to_canonical.get(ingredient_id.lower().replace("_", " ")) or ingredient_id
                    if mapped and mapped not in existing_subs:
                        entry.setdefault("substitutes", []).append(mapped)
                        existing_subs.add(mapped)
                        subs_merged += 1

        print(f"Merged {subs_merged} substitutes")
        if subs_orphaned:
            print(f"  {len(subs_orphaned)} orphaned sub keys (no matching canonical):")
            for k in subs_orphaned[:10]:
                print(f"    {k}")
            if len(subs_orphaned) > 10:
                print(f"    ...and {len(subs_orphaned) - 10} more")

    # ------------------------------------------------------------------
    # Write back — preserve the order: original canonicals first, then
    # new additions appended. Stable ordering helps git diffs.
    # ------------------------------------------------------------------
    original_order = [c["id"] for c in canonical["canonicals"]]
    ordered = []
    seen = set()
    for cid in original_order:
        if cid in by_id and cid not in seen:
            ordered.append(by_id[cid])
            seen.add(cid)
    # Then any new ones in insertion order
    for cid, entry in by_id.items():
        if cid not in seen:
            ordered.append(entry)
            seen.add(cid)

    canonical["canonicals"] = ordered
    write_atomic(CANONICAL_PATH, canonical)

    print()
    print(f"DONE — {starting_count} → {len(ordered)} canonicals")
    print(f"File: {CANONICAL_PATH}")


if __name__ == "__main__":
    main()
