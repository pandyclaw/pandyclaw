#!/usr/bin/env python3
"""
Fix nutrition macros for original 1,000 recipes (index 0-999) in recipes.json.
Keeps stated calories, recalculates protein/carbs/fat to fit calorie budget
based on dish type when macros are off by >15%.

Does NOT touch recipes at index 1000+.
"""

import json
import os
import random
import re
import sys
import tempfile

RECIPES_PATH = "/Users/pandy/PandyClaw/apps/mealswipe/MealSwipe/MealSwipe/Resources/recipes.json"
TOLERANCE = 0.15  # 15% macro check

random.seed(42)  # reproducible but varied


def classify_dish(recipe: dict) -> str:
    """Classify a recipe into a macro-distribution category."""
    name = recipe.get("name", "").lower()
    tags = [t.lower() for t in recipe.get("tags", [])]
    cuisine = recipe.get("cuisine", "").lower()
    meal_type = recipe.get("mealType", "").lower()
    all_text = f"{name} {' '.join(tags)} {cuisine}"

    # Dessert detection — check meal_type first, then keywords but exclude savory "cake" dishes
    is_dessert_keyword = any(
        kw in all_text
        for kw in ["cookie", "brownie", "pie", "tart", "pudding", "ice cream",
                    "mousse", "cheesecake", "crumble", "flan", "custard", "sorbet",
                    "mochi", "churro", "donut", "pastry", "sweet", "chocolate",
                    "tiramisu", "baklava", "macaron", "truffle"]
    )
    # "cake" only counts as dessert if not preceded by savory words
    has_cake = "cake" in all_text and not any(
        kw in all_text for kw in ["crab cake", "fish cake", "shrimp cake",
                                   "rice cake", "pancake", "johnnycake"]
    )
    if meal_type == "dessert" or is_dessert_keyword or has_cake:
        return "dessert"

    if meal_type == "drink" or any(
        kw in all_text
        for kw in ["smoothie", "shake", "latte", "juice", "tea", "coffee", "cocktail",
                    "lemonade", "agua", "horchata", "lassi", "drink", "beverage"]
    ):
        return "drink"

    # Protein-heavy
    if any(
        kw in all_text
        for kw in ["grilled chicken", "steak", "ribeye", "filet", "lamb chop",
                    "roast beef", "pork chop", "grilled fish", "seared", "kebab",
                    "tandoori", "rotisserie", "brisket", "smoked", "jerky",
                    "protein", "wings", "drumstick"]
    ):
        return "protein_heavy"

    # Pasta/rice/grain dishes
    if any(
        kw in all_text
        for kw in ["pasta", "spaghetti", "penne", "linguine", "fettuccine",
                    "risotto", "fried rice", "biryani", "pilaf", "noodle",
                    "ramen", "udon", "lo mein", "pad thai", "mac and cheese",
                    "lasagna", "ravioli", "gnocchi", "couscous", "paella",
                    "congee", "porridge", "oatmeal", "pancake", "waffle",
                    "bread", "pizza", "flatbread", "naan", "tortilla",
                    "burrito", "taco", "quesadilla", "wrap"]
    ):
        return "pasta_grain"

    # Salads
    if any(kw in all_text for kw in ["salad", "slaw", "ceviche"]):
        return "salad"

    # Soups/stews
    if any(
        kw in all_text
        for kw in ["soup", "stew", "chowder", "bisque", "broth", "pho",
                    "gumbo", "chili", "curry", "dal", "daal", "laksa"]
    ):
        return "soup"

    # Default: balanced
    return "balanced"


# Macro distribution ranges: (protein_pct, carbs_pct, fat_pct) as (min, max) of calories
MACRO_PROFILES = {
    "protein_heavy": {"protein": (0.30, 0.40), "carbs": (0.20, 0.30), "fat": (0.30, 0.40)},
    "pasta_grain":   {"protein": (0.15, 0.20), "carbs": (0.50, 0.60), "fat": (0.20, 0.30)},
    "salad":         {"protein": (0.20, 0.30), "carbs": (0.30, 0.40), "fat": (0.30, 0.40)},
    "soup":          {"protein": (0.20, 0.25), "carbs": (0.40, 0.50), "fat": (0.25, 0.35)},
    "dessert":       {"protein": (0.05, 0.10), "carbs": (0.50, 0.65), "fat": (0.25, 0.40)},
    "drink":         {"protein": (0.05, 0.15), "carbs": (0.55, 0.75), "fat": (0.10, 0.30)},
    "balanced":      {"protein": (0.20, 0.30), "carbs": (0.35, 0.45), "fat": (0.25, 0.35)},
}


def generate_macros(calories: int, dish_type: str) -> tuple[int, int, int]:
    """Generate realistic protein/carbs/fat for given calories and dish type."""
    profile = MACRO_PROFILES[dish_type]

    # Pick random percentages within the profile range
    prot_pct = random.uniform(*profile["protein"])
    carb_pct = random.uniform(*profile["carbs"])
    fat_pct = random.uniform(*profile["fat"])

    # Normalize so they sum to 1.0
    total = prot_pct + carb_pct + fat_pct
    prot_pct /= total
    carb_pct /= total
    fat_pct /= total

    # Convert to grams (protein=4cal/g, carbs=4cal/g, fat=9cal/g)
    protein_g = round(calories * prot_pct / 4)
    carbs_g = round(calories * carb_pct / 4)
    fat_g = round(calories * fat_pct / 9)

    # Add small random variation ±3-8
    protein_g += random.randint(-8, 8)
    carbs_g += random.randint(-8, 8)
    fat_g += random.randint(-5, 5)

    # Clamp to positive
    protein_g = max(1, protein_g)
    carbs_g = max(1, carbs_g)
    fat_g = max(1, fat_g)

    # Verify we're within tolerance; adjust carbs (largest lever) if needed
    est = protein_g * 4 + carbs_g * 4 + fat_g * 9
    if calories > 0 and abs(est - calories) / calories > 0.12:
        # Recalculate carbs to close the gap
        remaining = calories - (protein_g * 4 + fat_g * 9)
        carbs_g = max(1, round(remaining / 4))

    return protein_g, carbs_g, fat_g


def check_macros(cal: int, p: int, c: int, f: int) -> bool:
    """Return True if macros are within 15% of stated calories."""
    if cal <= 0:
        return True
    est = p * 4 + c * 4 + f * 9
    return abs(est - cal) / cal <= TOLERANCE


def main():
    with open(RECIPES_PATH) as f:
        recipes = json.load(f)

    total = len(recipes)
    print(f"Loaded {total} recipes")

    modified = 0
    samples_before_after = []

    for i in range(min(1000, total)):
        r = recipes[i]
        cal = r.get("calories", 0)
        n = r.get("nutrition", {})
        p, c, fa = n.get("protein", 0), n.get("carbs", 0), n.get("fat", 0)

        # Ensure nutrition.calories matches top-level
        if n.get("calories") != cal:
            n["calories"] = cal
            modified += 1

        if not check_macros(cal, p, c, fa):
            dish_type = classify_dish(r)
            new_p, new_c, new_f = generate_macros(cal, dish_type)

            before = {"protein": p, "carbs": c, "fat": fa, "est": p*4 + c*4 + fa*9}
            after = {"protein": new_p, "carbs": new_c, "fat": new_f, "est": new_p*4 + new_c*4 + new_f*9}

            if len(samples_before_after) < 10:
                samples_before_after.append({
                    "index": i,
                    "name": r["name"],
                    "calories": cal,
                    "dish_type": dish_type,
                    "before": before,
                    "after": after,
                })

            n["protein"] = new_p
            n["carbs"] = new_c
            n["fat"] = new_f
            r["nutrition"] = n
            recipes[i] = r
            modified += 1

    # Post-fix validation
    still_failing = 0
    for i in range(min(1000, total)):
        r = recipes[i]
        n = r.get("nutrition", {})
        cal = r.get("calories", 0)
        if not check_macros(cal, n.get("protein", 0), n.get("carbs", 0), n.get("fat", 0)):
            still_failing += 1

    # Atomic write
    dir_name = os.path.dirname(RECIPES_PATH)
    fd, tmp_path = tempfile.mkstemp(dir=dir_name, suffix=".json")
    try:
        with os.fdopen(fd, "w") as tmp_f:
            json.dump(recipes, tmp_f, indent=2, ensure_ascii=False)
            tmp_f.write("\n")
        os.replace(tmp_path, RECIPES_PATH)
    except Exception:
        os.unlink(tmp_path)
        raise

    # Report
    print(f"\nRecipes modified: {modified}")
    print(f"Still failing 15% macro check after fixes: {still_failing}")
    print(f"\n{'='*80}")
    print("SAMPLE BEFORE/AFTER (10 recipes):")
    print(f"{'='*80}")
    for s in samples_before_after:
        b, a = s["before"], s["after"]
        print(f"\n[{s['index']}] {s['name']} (cal={s['calories']}, type={s['dish_type']})")
        print(f"  BEFORE: p={b['protein']}g, c={b['carbs']}g, f={b['fat']}g  → est={b['est']} cal")
        print(f"  AFTER:  p={a['protein']}g, c={a['carbs']}g, f={a['fat']}g  → est={a['est']} cal")
        pct = abs(a["est"] - s["calories"]) / s["calories"] * 100 if s["calories"] else 0
        print(f"  Deviation: {pct:.1f}%")


if __name__ == "__main__":
    main()
