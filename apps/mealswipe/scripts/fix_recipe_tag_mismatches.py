#!/usr/bin/env python3
"""
Fix the 118 recipe tag mismatches where manually-set tags contradict
the computed allergens baked from the canonical dictionary.

Strategy: REMOVE wrong tags only. Do NOT add new tags. Adding tags
requires a wider audit (recipes that could be tagged but weren't);
this script only deals with lies — recipes that claim to be safe
but aren't.

Rules:
  - If recipe has "gluten-free" tag but computedAllergens contains
    "gluten" → remove "gluten-free" from tags and dietaryTags
  - Same for "dairy-free" + "dairy"
  - Same for "vegan" + "animal_product"
  - Same for "vegetarian" + "meat"

Idempotent.
"""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RECIPES_PATH = ROOT / "MealSwipe/MealSwipe/Resources/recipes.json"

MISMATCH_RULES = [
    ("gluten-free", "gluten"),
    ("dairy-free", "dairy"),
    ("vegan", "animal_product"),
    ("vegetarian", "meat"),
]


def main():
    with open(RECIPES_PATH) as f:
        recipes = json.load(f)

    fixes = []
    for recipe in recipes:
        computed = set(recipe.get("computedAllergens", []))
        coverage = recipe.get("allergenCoverage", {})

        # Fail-safe: if allergen resolution wasn't complete, don't touch
        # the tags — we can't assert the recipe is unsafe for any
        # allergen it might secretly contain.
        if coverage.get("unresolved"):
            continue

        tags = recipe.get("tags", [])
        dietary = recipe.get("dietaryTags", [])
        tag_set = {t.lower() for t in tags}
        dietary_set = {t.lower() for t in dietary}

        for wrong_tag, allergen in MISMATCH_RULES:
            if wrong_tag in tag_set and allergen in computed:
                tags = [t for t in tags if t.lower() != wrong_tag]
                fixes.append((recipe["id"], recipe["name"], wrong_tag, "tags"))
            if wrong_tag in dietary_set and allergen in computed:
                dietary = [t for t in dietary if t.lower() != wrong_tag]
                fixes.append((recipe["id"], recipe["name"], wrong_tag, "dietaryTags"))

        recipe["tags"] = tags
        recipe["dietaryTags"] = dietary

    # Atomic write
    tmp = RECIPES_PATH.with_suffix(".json.tmp")
    with open(tmp, "w") as f:
        json.dump(recipes, f, indent=2, ensure_ascii=False)
    tmp.replace(RECIPES_PATH)

    print(f"Total tag removals: {len(fixes)}")
    from collections import Counter
    by_tag = Counter(f[2] for f in fixes)
    print("By wrong tag:")
    for tag, n in by_tag.most_common():
        print(f"  {tag}: {n}")

    if fixes:
        print("\nSample fixes (first 15):")
        for rid, name, tag, field in fixes[:15]:
            print(f"  [{field}] {name}: removed '{tag}'")


if __name__ == "__main__":
    main()
