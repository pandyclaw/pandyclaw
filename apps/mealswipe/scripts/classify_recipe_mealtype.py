#!/usr/bin/env python3
"""
Classify existing recipes in recipes.json with a `mealType` field.
Uses name keywords, tag presence, calorie range, and cooking time as
heuristics. Result quality is best-effort; edge cases default to
`dinner` (the safe fallback for an unlabeled main).

Idempotent — re-running on a recipe that already has mealType set
does NOT change it.
"""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RECIPES_PATH = ROOT / "MealSwipe/MealSwipe/Resources/recipes.json"

# Keyword → meal type rules, applied in order. First match wins.
NAME_RULES = [
    (["cake", "cookie", "pie", "tart", "mousse", "tiramisu", "cheesecake",
      "brownie", "donut", "doughnut", "churro", "ice cream", "sorbet",
      "gelato", "pudding", "custard", "flan", "creme brulee", "crème brûlée",
      "macaron", "macaroon", "eclair", "éclair", "strudel", "baklava",
      "kulfi", "mochi", "dorayaki", "gulab jamun", "jalebi", "halwa",
      "rasmalai", "kheer", "laddu", "barfi", "alfajor", "tres leches",
      "paleta", "panna cotta", "zabaglione", "cannoli", "sfogliatella",
      "bombolone", "kladdkaka", "loukoumades", "basbousa", "kunafa",
      "kunefe", "maamoul", "ghriba", "fudge", "toffee", "caramel",
      "meringue", "marshmallow", "parfait", "affogato", "beignet",
      "sweet bun", "sweet roll", "shortbread", "scone", "biscotti",
      "madeleine", "profiterole", "mille-feuille", "mooncake", "bingsu",
      "halo halo", "rice pudding", "sticky rice mango", "chocolate truffle"],
     "dessert"),

    (["cocktail", "margarita", "mojito", "martini", "old fashioned",
      "negroni", "daiquiri", "manhattan", "whiskey sour", "gimlet",
      "aperol spritz", "sangria", "mulled wine", "hot toddy",
      "smoothie", "milkshake", "milk shake", "latte", "cappuccino",
      "matcha latte", "chai latte", "hot chocolate", "hot cocoa",
      "iced tea", "iced coffee", "cold brew", "lemonade", "agua fresca",
      "horchata", "lassi", "ayran", "boba", "bubble tea",
      "punch", "mocktail", "spritz", "julep"],
     "drink"),

    (["pancake", "waffle", "french toast", "oatmeal", "porridge", "granola",
      "muesli", "overnight oats", "avocado toast", "breakfast burrito",
      "breakfast taco", "breakfast sandwich", "scramble", "scrambled eggs",
      "fried eggs", "poached eggs", "omelette", "omelet", "eggs benedict",
      "breakfast hash", "chilaquiles", "huevos rancheros", "huevos",
      "congee", "jook", "ful medames", "shakshuka", "kaya toast",
      "nasi lemak", "idli", "dosa", "appam", "english breakfast",
      "full english", "bacon and eggs", "breakfast sausage",
      "breakfast pizza", "breakfast bowl", "breakfast potato", "hash brown"],
     "breakfast"),

    (["dutch baby", "strata", "quiche", "savory tart", "baked eggs",
      "benedict", "hollandaise", "croissant", "cinnamon roll",
      "coffee cake", "monkey bread", "brioche french toast"],
     "brunch"),

    (["dip", "salsa", "guacamole", "hummus", "baba ganoush", "tapenade",
      "bruschetta", "crostini", "deviled egg", "stuffed mushroom",
      "spring roll", "egg roll", "samosa", "pakora", "bhaji",
      "empanada", "arancini", "supplì", "croquette",
      "mini pizza", "slider", "bao", "gyoza", "shumai", "siu mai",
      "wonton fried", "taquito", "nacho", "potato skin",
      "jalapeno popper", "mozzarella stick", "chicken wing",
      "buffalo wing", "bbq wing", "crudité", "cheese board",
      "antipasto", "tapas", "mezze"],
     "appetizer"),

    (["popcorn", "trail mix", "energy ball", "protein ball", "granola bar",
      "muesli bar", "kale chip", "veggie chip", "fruit leather",
      "roasted chickpea", "roasted nut", "candied nut", "spiced nut",
      "chex mix", "party mix", "edamame snack"],
     "snack"),

    (["mashed potato", "roasted potato", "potato salad", "coleslaw",
      "glazed carrot", "creamed spinach", "green bean side",
      "brussels sprout", "cornbread", "dinner roll", "rice pilaf",
      "side salad", "house salad"],
     "side"),
]

TAG_RULES = [
    ("dessert", "dessert"),
    ("breakfast", "breakfast"),
    ("brunch", "brunch"),
    ("drink", "drink"),
    ("cocktail", "drink"),
    ("beverage", "drink"),
    ("snack", "snack"),
    ("appetizer", "appetizer"),
    ("starter", "appetizer"),
    ("finger-food", "appetizer"),
    ("side", "side"),
    ("side-dish", "side"),
    ("lunch", "lunch"),
    ("dinner", "dinner"),
]


def classify(recipe) -> str:
    if recipe.get("mealType"):
        return recipe["mealType"]

    name = recipe.get("name", "").lower()
    tags = [t.lower() for t in recipe.get("tags", [])]
    calories = recipe.get("calories", 0)

    for keywords, meal_type in NAME_RULES:
        for kw in keywords:
            if kw in name:
                return meal_type

    for tag, meal_type in TAG_RULES:
        if tag in tags:
            return meal_type

    if "salad" in name and calories < 500:
        return "lunch"

    if "soup" in name or "stew" in name or "chowder" in name:
        return "lunch"

    return "dinner"


def main():
    with open(RECIPES_PATH) as f:
        recipes = json.load(f)

    classification_count = {}
    changed = 0
    already_set = 0

    for recipe in recipes:
        if recipe.get("mealType"):
            already_set += 1
            classification_count[recipe["mealType"]] = classification_count.get(recipe["mealType"], 0) + 1
            continue
        meal_type = classify(recipe)
        recipe["mealType"] = meal_type
        classification_count[meal_type] = classification_count.get(meal_type, 0) + 1
        changed += 1

    tmp = RECIPES_PATH.with_suffix(".json.tmp")
    with open(tmp, "w") as f:
        json.dump(recipes, f, indent=2, ensure_ascii=False)
    tmp.replace(RECIPES_PATH)

    print(f"Recipes classified: {changed} (already set: {already_set})")
    print(f"\nDistribution:")
    for mt in ["breakfast", "brunch", "lunch", "dinner", "dessert", "snack", "appetizer", "drink", "side"]:
        n = classification_count.get(mt, 0)
        pct = n * 100 / len(recipes) if recipes else 0
        print(f"  {mt:12s}: {n:4d}  ({pct:.1f}%)")


if __name__ == "__main__":
    main()
