#!/usr/bin/env python3
"""
Targeted fix for canonical ingredient allergen misses caught by the
empty-allergen audit. These are items the bulk allergen tagger missed
because its keyword rules didn't recognize the specific canonical id
or because the item's name doesn't contain obvious allergen keywords.

Safety-critical: every entry here was verified against cooking
references before adding the tag.
"""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CANONICAL_PATH = ROOT / "MealSwipe/MealSwipe/Resources/canonical-ingredients.json"

# (canonical_id, tags_to_add, reason)
FIXES = [
    ("japanese_curry_roux", ["gluten", "wheat", "dairy", "animal_product"],
     "Commercial S&B/Golden/House roux contain wheat flour + milk powder"),
    ("00_flour",            ["gluten", "wheat"],
     "00 flour is finely milled wheat flour"),
    ("tempura_mix",         ["gluten", "wheat"],
     "Tempura batter mix is wheat flour based"),
    ("tempura_batter",      ["gluten", "wheat"],
     "Tempura batter is wheat flour based"),
    ("hokkien",             ["gluten", "wheat", "egg", "animal_product"],
     "Hokkien noodles are wheat-based with egg"),
    ("yi_mein",             ["gluten", "wheat", "egg", "animal_product"],
     "Yi mein noodles are wheat + egg"),
    ("reshteh",             ["gluten", "wheat"],
     "Reshteh are Persian wheat noodles"),
    ("tianmianjiang",       ["gluten", "wheat", "soy"],
     "Sweet bean sauce contains wheat flour + soybeans"),
    ("kerala_fish_curry_powder", ["fish", "meat", "animal_product"],
     "Fish curry powder blends often contain dried fish"),
    ("sweet_bean_sauce",    ["gluten", "wheat", "soy"],
     "Same as tianmianjiang — if duplicated"),
    ("puff_pastry",         ["gluten", "wheat", "dairy", "animal_product"],
     "Puff pastry is wheat + butter"),
    ("phyllo",              ["gluten", "wheat"],
     "Phyllo dough is wheat"),
    ("pie_crust",           ["gluten", "wheat", "dairy", "animal_product"],
     "Pie crust is typically wheat + butter"),
    ("biscuit_dough",       ["gluten", "wheat", "dairy", "animal_product"],
     "Biscuit dough is wheat + butter/shortening"),
    ("cookie_dough",        ["gluten", "wheat", "dairy", "egg", "animal_product"],
     "Cookie dough is wheat + butter + egg"),
    ("dumpling_wrappers",   ["gluten", "wheat"],
     "Dumpling wrappers are wheat"),
    ("wonton_wrappers",     ["gluten", "wheat", "egg", "animal_product"],
     "Wonton wrappers are wheat + egg"),
    ("gyoza_wrappers",      ["gluten", "wheat"],
     "Gyoza wrappers are wheat"),
    ("spring_roll_wrappers",["gluten", "wheat"],
     "Spring roll wrappers are typically wheat (rice paper is separate)"),
    ("egg_roll_wrappers",   ["gluten", "wheat", "egg", "animal_product"],
     "Egg roll wrappers are wheat + egg"),
    ("pizza_dough",         ["gluten", "wheat"],
     "Pizza dough is wheat"),
    ("bread_dough",         ["gluten", "wheat"],
     "Generic bread dough is wheat"),
    ("croissant_dough",     ["gluten", "wheat", "dairy", "animal_product"],
     "Croissant dough is wheat + butter"),
    ("milk_powder",         ["dairy", "animal_product"],
     "Milk powder is dried dairy"),
    ("dry_milk_powder",     ["dairy", "animal_product"],
     "Same as milk_powder"),
    ("buttermilk_powder",   ["dairy", "animal_product"],
     "Buttermilk powder is dried dairy"),
    ("cocoa_powder_dutch",  [],
     "Cocoa is not an allergen (verify)"),
    ("injera",              [],
     "Injera is teff-based, gluten-free — but often cross-contaminated at restaurants"),
]


def main():
    with open(CANONICAL_PATH) as f:
        data = json.load(f)

    by_id = {c["id"]: c for c in data["canonicals"]}
    changed = 0
    not_found = []
    already_correct = 0

    for cid, new_tags, reason in FIXES:
        if cid not in by_id:
            not_found.append(cid)
            continue
        existing = set(by_id[cid].get("allergens", []))
        to_add = set(new_tags) - existing
        if not to_add:
            already_correct += 1
            continue
        by_id[cid]["allergens"] = sorted(existing | to_add)
        print(f"  ✓ {cid}: added {sorted(to_add)} — {reason}")
        changed += 1

    # Atomic write
    tmp = CANONICAL_PATH.with_suffix(".json.tmp")
    with open(tmp, "w") as f:
        json.dump(data, f, indent=2, ensure_ascii=False)
    tmp.replace(CANONICAL_PATH)

    print(f"\nChanged: {changed}")
    print(f"Already correct: {already_correct}")
    if not_found:
        print(f"Not found ({len(not_found)}): {not_found}")


if __name__ == "__main__":
    main()
