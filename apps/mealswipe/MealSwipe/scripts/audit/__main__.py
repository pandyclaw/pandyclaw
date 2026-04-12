#!/usr/bin/env python3
"""Recipe audit system entry point.

Usage:
    python3 -m audit              # Audit only (read-only)
    python3 -m audit --fix        # Audit + auto-fix recipes.json
    python3 -m audit --phase 1    # Run only phase 1
"""
import argparse
import json
import sys
from pathlib import Path

from .config import RECIPES_PATH, CANONICAL_PATH
from .canonical_store import CanonicalStore
from .resolver import IngredientResolver
from .phases import p0_canonical_qa, p1_allergens, p2_integrity, p3_nutrition
from .fixers import allergen_fixer, coverage_baker


def main():
    parser = argparse.ArgumentParser(description="MealSwipe recipe audit system")
    parser.add_argument("--fix", action="store_true", help="Apply fixes to recipes.json")
    parser.add_argument("--phase", type=int, help="Run only this phase (0-3)")
    args = parser.parse_args()

    # Load data
    print(f"Loading canonical dictionary: {CANONICAL_PATH}")
    store = CanonicalStore()
    print(f"  {len(store.canonicals)} canonical ingredients loaded")

    print(f"Loading recipes: {RECIPES_PATH}")
    with open(RECIPES_PATH) as f:
        recipes = json.load(f)
    print(f"  {len(recipes)} recipes loaded")

    print(f"\nBuilding resolver index...")
    resolver = IngredientResolver(store)
    print(f"  {len(resolver.alias_index)} aliases indexed")

    results = {}

    # ── Phase 0: Canonical QA ──
    if args.phase is None or args.phase == 0:
        print("\n" + "=" * 60)
        print("PHASE 0: Canonical Dictionary QA")
        print("=" * 60)
        p0 = p0_canonical_qa.run(store)
        results["p0"] = p0
        critical = [i for i in p0 if i["severity"] == "CRITICAL"]
        warnings = [i for i in p0 if i["severity"] == "WARNING"]
        info = [i for i in p0 if i["severity"] == "INFO"]
        print(f"  CRITICAL: {len(critical)}")
        for i in critical:
            print(f"    {i['id']}: {i['issue']}")
        print(f"  WARNING: {len(warnings)}")
        for i in warnings[:10]:
            print(f"    {i['id']}: {i['issue']}")
        if len(warnings) > 10:
            print(f"    ... and {len(warnings) - 10} more")
        print(f"  INFO: {len(info)}")

    # ── Phase 1: Allergen Audit ──
    if args.phase is None or args.phase == 1:
        print("\n" + "=" * 60)
        print("PHASE 1: Resolution-Based Allergen Audit")
        print("=" * 60)
        p1 = p1_allergens.run(recipes, resolver, store)
        results["p1"] = p1

        changed = [r for r in p1 if r["changed"]]
        total_resolved = sum(r["resolved"] for r in p1)
        total_unresolved = sum(r["unresolved"] for r in p1)
        total_ingredients = sum(r["total_ingredients"] for r in p1)

        print(f"  Resolution rate: {total_resolved}/{total_ingredients} "
              f"({100 * total_resolved // total_ingredients}%)")
        print(f"  Unresolved: {total_unresolved} ingredient instances")
        print(f"  Recipes with allergen changes: {len(changed)}")

        if changed:
            print(f"\n  Top allergen changes:")
            for r in changed[:15]:
                parts = []
                if r["added"]:
                    parts.append(f"+{r['added']}")
                if r["removed"]:
                    parts.append(f"-{r['removed']}")
                print(f"    {r['recipe']}: {' '.join(parts)}")
            if len(changed) > 15:
                print(f"    ... and {len(changed) - 15} more")

        # Collect all unresolved ingredients
        all_unresolved = {}
        for r in p1:
            for u in r["unresolved_items"]:
                all_unresolved[u] = all_unresolved.get(u, 0) + 1
        if all_unresolved:
            print(f"\n  Top unresolved ingredients:")
            for ing, count in sorted(all_unresolved.items(), key=lambda x: -x[1])[:20]:
                print(f"    {count}x: {ing}")

    # ── Phase 2: Integrity ──
    if args.phase is None or args.phase == 2:
        print("\n" + "=" * 60)
        print("PHASE 2: Ingredient Integrity Audit")
        print("=" * 60)
        p2 = p2_integrity.run(recipes)
        results["p2"] = p2

        print(f"  Name/ingredient mismatches: {len(p2['name_ingredient_mismatch'])}")
        for m in p2["name_ingredient_mismatch"][:10]:
            print(f"    {m['recipe']}: name implies '{m['expected_keyword']}' but not found in ingredients")
        if len(p2["name_ingredient_mismatch"]) > 10:
            print(f"    ... and {len(p2['name_ingredient_mismatch']) - 10} more")

        print(f"  Duplicate names: {len(p2['duplicate_names'])}")
        for d in p2["duplicate_names"]:
            print(f"    {d['name']} x{d['count']}")

        print(f"  Identical ingredient groups: {len(p2['identical_ingredients'])}")
        big_groups = [g for g in p2["identical_ingredients"] if g["count"] >= 3]
        for g in big_groups[:5]:
            print(f"    {g['count']} recipes: {g['recipes'][:4]}")

        print(f"  Few ingredients (<3): {len(p2['few_ingredients'])}")

    # ── Phase 3: Nutrition ──
    if args.phase is None or args.phase == 3:
        print("\n" + "=" * 60)
        print("PHASE 3: Nutrition Validation")
        print("=" * 60)
        p3 = p3_nutrition.run(recipes)
        results["p3"] = p3

        by_type = {}
        for i in p3:
            by_type.setdefault(i["issue"], []).append(i)
        for issue_type, items in by_type.items():
            print(f"  {issue_type}: {len(items)}")
            for item in items[:5]:
                print(f"    {item['recipe']}: {item}")
            if len(items) > 5:
                print(f"    ... and {len(items) - 5} more")

    # ── Apply Fixes ──
    if args.fix and "p1" in results:
        print("\n" + "=" * 60)
        print("APPLYING FIXES")
        print("=" * 60)

        # Fix allergens + dietary tags
        fix_stats = allergen_fixer.fix(recipes, results["p1"])
        print(f"  Allergens updated: {fix_stats['allergens_changed']}")
        print(f"  Dietary tags updated: {fix_stats['dietary_changed']}")

        # Bake canonical IDs + coverage
        bake_stats = coverage_baker.bake(recipes, resolver)
        print(f"  Coverage baked: {bake_stats['baked']}")

        # Validate: zero contradictions
        contradictions = 0
        for r in recipes:
            a = set(r.get("computedAllergens", []))
            t = set(r.get("dietaryTags", []))
            if "vegan" in t and "animal_product" in a:
                contradictions += 1
            if "vegetarian" in t and a & {"meat", "fish", "shellfish"}:
                contradictions += 1
            if "gluten-free" in t and "gluten" in a:
                contradictions += 1
            if "dairy-free" in t and "dairy" in a:
                contradictions += 1
            if "nut-free" in t and a & {"tree_nut", "peanut"}:
                contradictions += 1
            if "egg-free" in t and "egg" in a:
                contradictions += 1
            if "halal" in t and a & {"pork", "alcohol"}:
                contradictions += 1
        print(f"  Post-fix contradictions: {contradictions}")

        # Write
        with open(RECIPES_PATH, "w") as f:
            json.dump(recipes, f, indent=2, ensure_ascii=False)
        print(f"  Written {len(recipes)} recipes to {RECIPES_PATH}")
    elif args.fix:
        print("\nNo Phase 1 results — cannot fix without allergen audit. Run without --phase.")

    print("\n" + "=" * 60)
    print("AUDIT COMPLETE")
    print("=" * 60)


if __name__ == "__main__":
    main()
