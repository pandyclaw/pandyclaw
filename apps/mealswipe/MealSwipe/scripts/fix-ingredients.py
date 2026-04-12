#!/usr/bin/env python3
"""Fix recipes where ingredients don't match the dish name."""
import json
from pathlib import Path

RECIPES_PATH = Path(__file__).parent.parent / "MealSwipe" / "Resources" / "recipes.json"

# Correct ingredients for mismatched recipes
FIXES = {
    "Spaghetti and Mini Meatballs": {
        "ingredients": [
            {"amount": "400", "unit": "g", "name": "spaghetti"},
            {"amount": "500", "unit": "g", "name": "ground beef and pork mix"},
            {"amount": "1", "unit": "cup", "name": "breadcrumbs"},
            {"amount": "1", "unit": "", "name": "egg, beaten"},
            {"amount": "2", "unit": "cups", "name": "marinara sauce"},
            {"amount": "50", "unit": "g", "name": "parmesan, grated"},
            {"amount": "2", "unit": "cloves", "name": "garlic, minced"},
            {"amount": "2", "unit": "tbsp", "name": "olive oil"},
        ],
        "nutrition": {"calories": 620, "protein": 32, "carbs": 72, "fat": 22},
        "calories": 620,
    },
    "Smoked Salmon Scramble": {
        "ingredients": [
            {"amount": "4", "unit": "", "name": "large eggs"},
            {"amount": "100", "unit": "g", "name": "smoked salmon, sliced"},
            {"amount": "1", "unit": "tbsp", "name": "unsalted butter"},
            {"amount": "2", "unit": "tbsp", "name": "cream cheese"},
            {"amount": "1", "unit": "tbsp", "name": "chives, chopped"},
            {"amount": "1", "unit": "pinch", "name": "salt and black pepper"},
        ],
        "nutrition": {"calories": 310, "protein": 26, "carbs": 2, "fat": 22},
        "calories": 310,
    },
    "Chorizo and Egg Scramble": {
        "ingredients": [
            {"amount": "4", "unit": "", "name": "large eggs"},
            {"amount": "150", "unit": "g", "name": "chorizo sausage, diced"},
            {"amount": "1", "unit": "tbsp", "name": "unsalted butter"},
            {"amount": "1", "unit": "", "name": "small onion, diced"},
            {"amount": "1", "unit": "", "name": "red bell pepper, diced"},
            {"amount": "1", "unit": "tbsp", "name": "chives, chopped"},
        ],
        "nutrition": {"calories": 420, "protein": 28, "carbs": 6, "fat": 32},
        "calories": 420,
    },
    "Chorizo Breakfast Burrito": {
        "ingredients": [
            {"amount": "2", "unit": "", "name": "large flour tortillas"},
            {"amount": "150", "unit": "g", "name": "chorizo sausage, crumbled"},
            {"amount": "3", "unit": "", "name": "large eggs, scrambled"},
            {"amount": "1/2", "unit": "cup", "name": "cheddar cheese, shredded"},
            {"amount": "1/2", "unit": "cup", "name": "black beans, drained"},
            {"amount": "1", "unit": "", "name": "avocado, sliced"},
            {"amount": "1/4", "unit": "cup", "name": "salsa"},
        ],
        "nutrition": {"calories": 580, "protein": 30, "carbs": 42, "fat": 34},
        "calories": 580,
    },
    "Ham and Gruyere Waffles": {
        "ingredients": [
            {"amount": "2", "unit": "cups", "name": "all-purpose flour"},
            {"amount": "2", "unit": "", "name": "large eggs"},
            {"amount": "1.5", "unit": "cups", "name": "whole milk"},
            {"amount": "1/3", "unit": "cup", "name": "unsalted butter, melted"},
            {"amount": "100", "unit": "g", "name": "ham, diced"},
            {"amount": "100", "unit": "g", "name": "gruyere cheese, shredded"},
            {"amount": "2", "unit": "tsp", "name": "baking powder"},
            {"amount": "1/2", "unit": "tsp", "name": "salt"},
        ],
        "nutrition": {"calories": 480, "protein": 22, "carbs": 42, "fat": 24},
        "calories": 480,
    },
    "Smoked Salmon Frittata": {
        "ingredients": [
            {"amount": "6", "unit": "", "name": "large eggs"},
            {"amount": "100", "unit": "g", "name": "smoked salmon, chopped"},
            {"amount": "1/4", "unit": "cup", "name": "whole milk"},
            {"amount": "1/2", "unit": "cup", "name": "cream cheese, cubed"},
            {"amount": "1", "unit": "", "name": "yellow onion, diced"},
            {"amount": "2", "unit": "cups", "name": "spinach"},
            {"amount": "1", "unit": "tbsp", "name": "olive oil"},
            {"amount": "1", "unit": "tbsp", "name": "fresh dill"},
        ],
        "nutrition": {"calories": 340, "protein": 24, "carbs": 4, "fat": 26},
        "calories": 340,
    },
    "Chorizo Potato Frittata": {
        "ingredients": [
            {"amount": "6", "unit": "", "name": "large eggs"},
            {"amount": "150", "unit": "g", "name": "chorizo sausage, sliced"},
            {"amount": "2", "unit": "", "name": "potatoes, diced and par-boiled"},
            {"amount": "1/4", "unit": "cup", "name": "whole milk"},
            {"amount": "1", "unit": "", "name": "yellow onion, diced"},
            {"amount": "1/2", "unit": "cup", "name": "manchego cheese, shredded"},
            {"amount": "1", "unit": "tbsp", "name": "olive oil"},
            {"amount": "1", "unit": "tbsp", "name": "parsley, chopped"},
        ],
        "nutrition": {"calories": 440, "protein": 26, "carbs": 22, "fat": 28},
        "calories": 440,
    },
    "Baked Eggs with Chorizo": {
        "ingredients": [
            {"amount": "4", "unit": "", "name": "large eggs"},
            {"amount": "150", "unit": "g", "name": "chorizo sausage, sliced"},
            {"amount": "1", "unit": "cup", "name": "crushed tomatoes"},
            {"amount": "1", "unit": "cup", "name": "spinach"},
            {"amount": "1/2", "unit": "cup", "name": "roasted red peppers"},
            {"amount": "50", "unit": "g", "name": "manchego cheese, grated"},
            {"amount": "1", "unit": "tbsp", "name": "olive oil"},
            {"amount": "1", "unit": "pinch", "name": "smoked paprika"},
        ],
        "nutrition": {"calories": 380, "protein": 24, "carbs": 10, "fat": 28},
        "calories": 380,
    },
    "Buffalo Chicken Dip": {
        "ingredients": [
            {"amount": "2", "unit": "cups", "name": "cooked chicken, shredded"},
            {"amount": "1", "unit": "cup", "name": "cream cheese, softened"},
            {"amount": "1/2", "unit": "cup", "name": "buffalo hot sauce"},
            {"amount": "1/2", "unit": "cup", "name": "ranch dressing"},
            {"amount": "1", "unit": "cup", "name": "cheddar cheese, shredded"},
            {"amount": "1", "unit": "tbsp", "name": "unsalted butter"},
        ],
        "nutrition": {"calories": 320, "protein": 22, "carbs": 4, "fat": 24},
        "calories": 320,
    },
    "Smoked Salmon Deviled Eggs": {
        "ingredients": [
            {"amount": "6", "unit": "", "name": "large eggs, hard-boiled"},
            {"amount": "50", "unit": "g", "name": "smoked salmon, finely chopped"},
            {"amount": "2", "unit": "tbsp", "name": "mayonnaise"},
            {"amount": "1", "unit": "tsp", "name": "dijon mustard"},
            {"amount": "1", "unit": "tbsp", "name": "chives, chopped"},
            {"amount": "1", "unit": "tsp", "name": "lemon juice"},
            {"amount": "1", "unit": "pinch", "name": "paprika"},
        ],
        "nutrition": {"calories": 180, "protein": 14, "carbs": 1, "fat": 13},
        "calories": 180,
    },
    "Crab Stuffed Mushrooms": {
        "ingredients": [
            {"amount": "12", "unit": "", "name": "button mushrooms, stemmed"},
            {"amount": "200", "unit": "g", "name": "lump crab meat"},
            {"amount": "1/4", "unit": "cup", "name": "breadcrumbs"},
            {"amount": "2", "unit": "tbsp", "name": "parmesan, grated"},
            {"amount": "2", "unit": "tbsp", "name": "cream cheese"},
            {"amount": "1", "unit": "clove", "name": "garlic, minced"},
            {"amount": "1", "unit": "tbsp", "name": "parsley, chopped"},
            {"amount": "1", "unit": "tbsp", "name": "olive oil"},
        ],
        "nutrition": {"calories": 220, "protein": 18, "carbs": 10, "fat": 12},
        "calories": 220,
    },
    "Sausage Stuffed Mushrooms": {
        "ingredients": [
            {"amount": "12", "unit": "", "name": "button mushrooms, stemmed"},
            {"amount": "200", "unit": "g", "name": "Italian sausage, casings removed"},
            {"amount": "1/4", "unit": "cup", "name": "breadcrumbs"},
            {"amount": "2", "unit": "tbsp", "name": "parmesan, grated"},
            {"amount": "2", "unit": "tbsp", "name": "cream cheese"},
            {"amount": "1", "unit": "clove", "name": "garlic, minced"},
            {"amount": "1", "unit": "tbsp", "name": "parsley, chopped"},
            {"amount": "1", "unit": "tbsp", "name": "olive oil"},
        ],
        "nutrition": {"calories": 280, "protein": 18, "carbs": 10, "fat": 18},
        "calories": 280,
    },
    "Prosciutto Melon Bites": {
        "ingredients": [
            {"amount": "8", "unit": "slices", "name": "prosciutto"},
            {"amount": "1/2", "unit": "", "name": "cantaloupe melon, cubed"},
            {"amount": "100", "unit": "g", "name": "fresh mozzarella, cubed"},
            {"amount": "1", "unit": "tbsp", "name": "extra virgin olive oil"},
            {"amount": "1", "unit": "tbsp", "name": "balsamic glaze"},
            {"amount": "6", "unit": "leaves", "name": "fresh basil"},
            {"amount": "1", "unit": "pinch", "name": "black pepper"},
        ],
        "nutrition": {"calories": 180, "protein": 14, "carbs": 8, "fat": 11},
        "calories": 180,
    },
    "Bacon Wrapped Dates": {
        "ingredients": [
            {"amount": "12", "unit": "", "name": "medjool dates, pitted"},
            {"amount": "6", "unit": "slices", "name": "bacon, halved"},
            {"amount": "60", "unit": "g", "name": "goat cheese"},
            {"amount": "12", "unit": "", "name": "almonds"},
            {"amount": "1", "unit": "tbsp", "name": "honey"},
            {"amount": "1", "unit": "pinch", "name": "black pepper"},
        ],
        "nutrition": {"calories": 260, "protein": 10, "carbs": 28, "fat": 14},
        "calories": 260,
    },
    "Goat Cheese Stuffed Dates": {
        "ingredients": [
            {"amount": "12", "unit": "", "name": "medjool dates, pitted"},
            {"amount": "100", "unit": "g", "name": "goat cheese, softened"},
            {"amount": "12", "unit": "", "name": "walnut halves"},
            {"amount": "2", "unit": "tbsp", "name": "honey"},
            {"amount": "1", "unit": "tsp", "name": "fresh thyme leaves"},
            {"amount": "1", "unit": "pinch", "name": "flaky sea salt"},
        ],
        "nutrition": {"calories": 200, "protein": 6, "carbs": 30, "fat": 8},
        "calories": 200,
    },
    "Manhattan Clam Chowder": {
        "ingredients": [
            {"amount": "2", "unit": "cans", "name": "chopped clams with juice"},
            {"amount": "3", "unit": "", "name": "potatoes, diced"},
            {"amount": "2", "unit": "", "name": "carrots, diced"},
            {"amount": "2", "unit": "stalks", "name": "celery, diced"},
            {"amount": "1", "unit": "", "name": "yellow onion, diced"},
            {"amount": "1", "unit": "can", "name": "crushed tomatoes"},
            {"amount": "2", "unit": "cloves", "name": "garlic, minced"},
            {"amount": "2", "unit": "cups", "name": "clam juice or fish stock"},
            {"amount": "1", "unit": "tsp", "name": "dried thyme"},
            {"amount": "2", "unit": "tbsp", "name": "olive oil"},
        ],
        "nutrition": {"calories": 280, "protein": 18, "carbs": 32, "fat": 8},
        "calories": 280,
    },
    "Bacon Mac and Cheese": {
        "ingredients": [
            {"amount": "400", "unit": "g", "name": "elbow macaroni"},
            {"amount": "200", "unit": "g", "name": "bacon, diced"},
            {"amount": "2", "unit": "cups", "name": "sharp cheddar cheese, shredded"},
            {"amount": "2", "unit": "cups", "name": "whole milk"},
            {"amount": "3", "unit": "tbsp", "name": "unsalted butter"},
            {"amount": "3", "unit": "tbsp", "name": "all-purpose flour"},
            {"amount": "1/2", "unit": "cup", "name": "panko breadcrumbs"},
            {"amount": "1", "unit": "pinch", "name": "salt and black pepper"},
        ],
        "nutrition": {"calories": 680, "protein": 30, "carbs": 58, "fat": 36},
        "calories": 680,
    },
    "Ham and Cheese Roll-Ups": {
        "ingredients": [
            {"amount": "4", "unit": "slices", "name": "deli ham"},
            {"amount": "4", "unit": "slices", "name": "Swiss cheese"},
            {"amount": "2", "unit": "tbsp", "name": "cream cheese, softened"},
            {"amount": "1", "unit": "tsp", "name": "dijon mustard"},
            {"amount": "4", "unit": "", "name": "pickle spears"},
            {"amount": "1", "unit": "pinch", "name": "black pepper"},
        ],
        "nutrition": {"calories": 220, "protein": 18, "carbs": 3, "fat": 15},
        "calories": 220,
    },
    "Muhammara Red Pepper Dip": {
        "ingredients": [
            {"amount": "3", "unit": "", "name": "roasted red peppers"},
            {"amount": "1", "unit": "cup", "name": "walnuts, toasted"},
            {"amount": "1/2", "unit": "cup", "name": "breadcrumbs"},
            {"amount": "2", "unit": "tbsp", "name": "pomegranate molasses"},
            {"amount": "1", "unit": "tbsp", "name": "olive oil"},
            {"amount": "1", "unit": "tsp", "name": "cumin"},
            {"amount": "1", "unit": "tsp", "name": "red pepper flakes"},
            {"amount": "1", "unit": "clove", "name": "garlic"},
        ],
        "nutrition": {"calories": 180, "protein": 4, "carbs": 14, "fat": 13},
        "calories": 180,
    },
}

def main():
    with open(RECIPES_PATH) as f:
        recipes = json.load(f)

    fixed = 0
    not_found = []
    for name, fix in FIXES.items():
        found = False
        for r in recipes:
            if r["name"] == name:
                r["ingredients"] = fix["ingredients"]
                if "nutrition" in fix:
                    r["nutrition"] = fix["nutrition"]
                if "calories" in fix:
                    r["calories"] = fix["calories"]
                fixed += 1
                found = True
                print(f"Fixed: {name}")
                break
        if not found:
            not_found.append(name)

    if not_found:
        print(f"\nNot found (may have different exact name): {not_found}")

    print(f"\nTotal fixed: {fixed}")

    with open(RECIPES_PATH, "w") as f:
        json.dump(recipes, f, indent=2, ensure_ascii=False)
    print(f"Wrote {len(recipes)} recipes")


if __name__ == "__main__":
    main()
