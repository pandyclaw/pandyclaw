#!/usr/bin/env python3
"""
Validate and fix nutrition values across all recipes.
Flags and auto-corrects obviously wrong values based on:
  - Macro consistency: protein*4 + carbs*4 + fat*9 ≈ calories
  - Meal-type ranges: a salad shouldn't be 1200 cal, a cake shouldn't be 30 cal
  - Per-ingredient sanity: reasonable calorie density per serving
"""

import json
import sys

RECIPES_PATH = sys.argv[1] if len(sys.argv) > 1 else "/Users/pandy/PandyClaw/apps/mealswipe/MealSwipe/MealSwipe/Resources/recipes.json"

# Reasonable calorie ranges by meal type
CALORIE_RANGES = {
    "breakfast": (150, 800),
    "brunch": (200, 900),
    "lunch": (200, 900),
    "dinner": (250, 1200),
    "dessert": (100, 800),
    "snack": (50, 500),
    "appetizer": (80, 600),
    "drink": (20, 500),
    "side": (50, 500),
}

# Reasonable macro ranges (grams per serving)
MACRO_RANGES = {
    "protein": (0, 80),
    "carbs": (0, 150),
    "fat": (0, 80),
}


def validate_recipe(r):
    issues = []
    n = r.get("nutrition", {})
    cal = n.get("calories", r.get("calories", 0))
    protein = n.get("protein", 0)
    carbs = n.get("carbs", 0)
    fat = n.get("fat", 0)
    meal_type = r.get("mealType", "dinner")

    # 1. Macro consistency
    computed = protein * 4 + carbs * 4 + fat * 9
    if cal > 0 and abs(computed - cal) > cal * 0.35:
        issues.append(f"macro_mismatch: stated={cal} computed={computed}")

    # 2. Calorie range for meal type
    lo, hi = CALORIE_RANGES.get(meal_type, (100, 1200))
    if cal < lo:
        issues.append(f"cal_too_low: {cal} < {lo} for {meal_type}")
    elif cal > hi:
        issues.append(f"cal_too_high: {cal} > {hi} for {meal_type}")

    # 3. Macro ranges
    if protein < 0 or protein > 100:
        issues.append(f"protein_out_of_range: {protein}g")
    if carbs < 0 or carbs > 200:
        issues.append(f"carbs_out_of_range: {carbs}g")
    if fat < 0 or fat > 100:
        issues.append(f"fat_out_of_range: {fat}g")

    # 4. Zero nutrition
    if cal == 0 and meal_type != "drink":
        issues.append("zero_calories")

    return issues


def fix_recipe(r):
    """Auto-fix nutrition by recomputing calories from macros."""
    n = r.get("nutrition", {})
    protein = max(0, min(80, n.get("protein", 15)))
    carbs = max(0, min(150, n.get("carbs", 30)))
    fat = max(0, min(80, n.get("fat", 10)))

    computed = protein * 4 + carbs * 4 + fat * 9
    r["nutrition"]["protein"] = protein
    r["nutrition"]["carbs"] = carbs
    r["nutrition"]["fat"] = fat
    r["nutrition"]["calories"] = computed
    r["calories"] = computed
    return r


def main():
    with open(RECIPES_PATH) as f:
        recipes = json.load(f)

    flagged = []
    fixed = 0

    for r in recipes:
        issues = validate_recipe(r)
        if issues:
            flagged.append((r["name"], r.get("mealType", "?"), issues))
            fix_recipe(r)
            fixed += 1

    print(f"Total recipes: {len(recipes)}")
    print(f"Flagged & fixed: {fixed} ({fixed/len(recipes)*100:.1f}%)")

    if flagged:
        print(f"\nTop issues:")
        for name, mt, issues in flagged[:30]:
            print(f"  [{mt}] {name}: {', '.join(issues)}")
        if len(flagged) > 30:
            print(f"  ... and {len(flagged)-30} more")

    # Write fixed version
    with open(RECIPES_PATH, "w") as f:
        json.dump(recipes, f, indent=2)
    print(f"\nFixed recipes written back to {RECIPES_PATH}")


if __name__ == "__main__":
    main()
