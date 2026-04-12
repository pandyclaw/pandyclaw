#!/usr/bin/env python3
"""
Targeted recipe generation — fills gaps in the catalog.
Focuses on under-represented meal types, new cuisines, and practical categories.
"""

import json
import os
import sys
import time
import hashlib
import logging
from openai import OpenAI

# Reuse the post-processing from the main generator
sys.path.insert(0, "/Users/pandy/PandyClaw/apps/mealswipe")
from generate_recipes_lib import compute_allergens, compute_dietary_tags, ALLERGEN_MAP

OPENAI_KEY = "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"
RECIPES_PATH = "/Users/pandy/PandyClaw/apps/mealswipe/MealSwipe/MealSwipe/Resources/recipes.json"
EXPANSION_PATH = "/Users/pandy/PandyClaw/apps/mealswipe/expansion-recipes/all-expansion-recipes.json"
OUTPUT_PATH = EXPANSION_PATH
LOG_PATH = "/Users/pandy/PandyClaw/apps/mealswipe/expansion-recipes/targeted.log"

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(message)s",
    handlers=[logging.FileHandler(LOG_PATH), logging.StreamHandler(sys.stdout)],
)
log = logging.getLogger(__name__)

client = OpenAI(api_key=OPENAI_KEY)

# --- Batches to generate ---
BATCHES = [
    # DRINKS — cocktails, smoothies, coffees, teas, mocktails
    {"category": "Classic cocktails", "meal_type": "drink", "count": 15, "cuisine": "American"},
    {"category": "Tropical cocktails", "meal_type": "drink", "count": 15, "cuisine": "Caribbean"},
    {"category": "Italian aperitifs and cocktails", "meal_type": "drink", "count": 10, "cuisine": "Italian"},
    {"category": "Japanese drinks (sake cocktails, matcha, ramune)", "meal_type": "drink", "count": 10, "cuisine": "Japanese"},
    {"category": "Mexican drinks (margaritas, horchata, agua fresca)", "meal_type": "drink", "count": 12, "cuisine": "Mexican"},
    {"category": "Smoothies and health drinks", "meal_type": "drink", "count": 15, "cuisine": "American"},
    {"category": "Coffee drinks (lattes, frappes, affogato)", "meal_type": "drink", "count": 12, "cuisine": "Italian"},
    {"category": "Tea-based drinks (chai, bubble tea, iced teas)", "meal_type": "drink", "count": 12, "cuisine": "Indian"},
    {"category": "Mocktails and non-alcoholic drinks", "meal_type": "drink", "count": 15, "cuisine": "American"},
    {"category": "Hot chocolate and warm drinks", "meal_type": "drink", "count": 10, "cuisine": "French"},
    {"category": "Korean drinks (soju cocktails, banana milk, sikhye)", "meal_type": "drink", "count": 10, "cuisine": "Korean"},
    {"category": "Middle Eastern drinks (Turkish coffee, ayran, jallab)", "meal_type": "drink", "count": 10, "cuisine": "Middle Eastern"},
    {"category": "Milkshakes and floats", "meal_type": "drink", "count": 10, "cuisine": "American"},
    {"category": "Wine-based drinks (sangria, mulled wine, spritzers)", "meal_type": "drink", "count": 10, "cuisine": "Spanish"},
    {"category": "Tiki drinks and rum cocktails", "meal_type": "drink", "count": 10, "cuisine": "Caribbean"},

    # DESSERTS — cakes, pastries, ice cream, candy, puddings
    {"category": "French pastries (croissants, eclairs, tarts)", "meal_type": "dessert", "count": 15, "cuisine": "French"},
    {"category": "Italian desserts (panna cotta, cannoli, sfogliatella)", "meal_type": "dessert", "count": 12, "cuisine": "Italian"},
    {"category": "Japanese desserts (mochi, dorayaki, taiyaki)", "meal_type": "dessert", "count": 12, "cuisine": "Japanese"},
    {"category": "Mexican desserts (churros, tres leches, flan varieties)", "meal_type": "dessert", "count": 12, "cuisine": "Mexican"},
    {"category": "Indian desserts (gulab jamun, barfi, kheer varieties)", "meal_type": "dessert", "count": 12, "cuisine": "Indian"},
    {"category": "American pies and cobblers", "meal_type": "dessert", "count": 12, "cuisine": "American"},
    {"category": "Chocolate desserts (brownies, mousse, lava cake)", "meal_type": "dessert", "count": 15, "cuisine": "French"},
    {"category": "Ice cream and frozen treats (gelato, sorbet, popsicles)", "meal_type": "dessert", "count": 15, "cuisine": "Italian"},
    {"category": "Cookie varieties from around the world", "meal_type": "dessert", "count": 15, "cuisine": "American"},
    {"category": "Middle Eastern desserts (baklava, kunafa, basbousa)", "meal_type": "dessert", "count": 12, "cuisine": "Middle Eastern"},
    {"category": "Thai desserts (mango sticky rice, tub tim krob)", "meal_type": "dessert", "count": 10, "cuisine": "Thai"},
    {"category": "Korean desserts (bingsu, hotteok, songpyeon)", "meal_type": "dessert", "count": 10, "cuisine": "Korean"},
    {"category": "No-bake desserts", "meal_type": "dessert", "count": 12, "cuisine": "American"},
    {"category": "British desserts (sticky toffee, Eton mess, crumble)", "meal_type": "dessert", "count": 10, "cuisine": "British"},
    {"category": "Turkish desserts (lokum, revani, tulumba)", "meal_type": "dessert", "count": 10, "cuisine": "Turkish"},

    # SNACKS
    {"category": "Party snacks and finger food", "meal_type": "snack", "count": 15, "cuisine": "American"},
    {"category": "Asian street food snacks", "meal_type": "snack", "count": 15, "cuisine": "Thai"},
    {"category": "Healthy protein snacks", "meal_type": "snack", "count": 12, "cuisine": "American"},
    {"category": "Dips and spreads with accompaniments", "meal_type": "snack", "count": 12, "cuisine": "Mediterranean"},
    {"category": "Latin American street snacks", "meal_type": "snack", "count": 12, "cuisine": "Mexican"},

    # BRUNCH
    {"category": "Brunch favorites (eggs benedict, french toast, pancakes)", "meal_type": "brunch", "count": 15, "cuisine": "American"},
    {"category": "Brunch from around the world", "meal_type": "brunch", "count": 15, "cuisine": "Mediterranean"},

    # SIDES
    {"category": "Salads from around the world", "meal_type": "side", "count": 15, "cuisine": "Mediterranean"},
    {"category": "Vegetable side dishes", "meal_type": "side", "count": 15, "cuisine": "American"},
    {"category": "Rice and grain sides", "meal_type": "side", "count": 12, "cuisine": "Indian"},

    # PRACTICAL CATEGORIES
    {"category": "15-minute weeknight meals", "meal_type": "dinner", "count": 15, "cuisine": "American"},
    {"category": "One-pot meals", "meal_type": "dinner", "count": 15, "cuisine": "Italian"},
    {"category": "Sheet pan dinners", "meal_type": "dinner", "count": 15, "cuisine": "American"},
    {"category": "Slow cooker recipes", "meal_type": "dinner", "count": 15, "cuisine": "American"},
    {"category": "Budget meals under 5 ingredients", "meal_type": "dinner", "count": 15, "cuisine": "American"},
    {"category": "Kid-friendly meals", "meal_type": "dinner", "count": 15, "cuisine": "American"},
    {"category": "Date night dinners", "meal_type": "dinner", "count": 12, "cuisine": "French"},
    {"category": "Meal prep recipes that freeze well", "meal_type": "lunch", "count": 15, "cuisine": "American"},
    {"category": "High-protein meals for fitness", "meal_type": "lunch", "count": 15, "cuisine": "American"},

    # UNDER-REPRESENTED CUISINES — dinner focus
    {"category": "Filipino dinner recipes", "meal_type": "dinner", "count": 15, "cuisine": "Filipino"},
    {"category": "Filipino breakfast and snacks", "meal_type": "breakfast", "count": 10, "cuisine": "Filipino"},
    {"category": "Colombian recipes", "meal_type": "dinner", "count": 15, "cuisine": "Colombian"},
    {"category": "Nigerian recipes", "meal_type": "dinner", "count": 15, "cuisine": "Nigerian"},
    {"category": "Jamaican recipes", "meal_type": "dinner", "count": 15, "cuisine": "Jamaican"},
    {"category": "Cuban recipes", "meal_type": "dinner", "count": 15, "cuisine": "Cuban"},
    {"category": "Malaysian recipes", "meal_type": "dinner", "count": 15, "cuisine": "Malaysian"},
    {"category": "Taiwanese recipes", "meal_type": "dinner", "count": 15, "cuisine": "Taiwanese"},
    {"category": "Sri Lankan recipes", "meal_type": "dinner", "count": 15, "cuisine": "Sri Lankan"},
    {"category": "Hawaiian recipes (poke, loco moco, kalua)", "meal_type": "dinner", "count": 12, "cuisine": "Hawaiian"},
    {"category": "Cajun and Creole recipes", "meal_type": "dinner", "count": 15, "cuisine": "Cajun"},
    {"category": "Portuguese recipes", "meal_type": "dinner", "count": 15, "cuisine": "Portuguese"},
    {"category": "Argentine recipes (empanadas, asado, milanesa)", "meal_type": "dinner", "count": 15, "cuisine": "Argentine"},
    {"category": "Scandinavian recipes", "meal_type": "dinner", "count": 15, "cuisine": "Scandinavian"},
    {"category": "Polish recipes", "meal_type": "dinner", "count": 15, "cuisine": "Polish"},
    {"category": "Georgian recipes (khachapuri, khinkali)", "meal_type": "dinner", "count": 15, "cuisine": "Georgian"},
    {"category": "Lebanese recipes", "meal_type": "dinner", "count": 15, "cuisine": "Lebanese"},
    {"category": "Venezuelan recipes (arepas, cachapas, pabellon)", "meal_type": "dinner", "count": 12, "cuisine": "Venezuelan"},
    {"category": "Hungarian recipes (goulash, langos, chicken paprikash)", "meal_type": "dinner", "count": 12, "cuisine": "Hungarian"},
    {"category": "Irish recipes (Irish stew, colcannon, boxty)", "meal_type": "dinner", "count": 12, "cuisine": "Irish"},
]

PROMPT = """Generate exactly {count} unique {category} recipes as a JSON array.

These should be {cuisine} cuisine, meal type: {meal_type}.

CRITICAL ACCURACY REQUIREMENTS:
1. Each recipe MUST be a REAL dish that exists — no invented recipes.
2. Use specific ingredient names (e.g., "boneless skinless chicken thighs" not "chicken").
3. Nutrition values must be realistic: protein × 4 + carbs × 4 + fat × 9 ≈ total calories (within 15%).
4. Prep and cook times must be realistic for the actual cooking method.

DO NOT include any of these existing recipes: {existing}

Schema for each recipe:
{{
  "name": "Dish Name",
  "cuisine": "{cuisine}",
  "moodCategory": "Comforting" | "Healthy" | "Adventurous" | "Quick",
  "prepTime": <minutes>,
  "cookTime": <minutes>,
  "difficulty": 1 | 2 | 3,
  "calories": <per serving>,
  "servings": <integer>,
  "description": "<1-2 sentences>",
  "ingredients": [{{"amount": "<number>", "unit": "<unit>", "name": "<ingredient>"}}],
  "steps": ["<step 1>", ...],
  "tags": ["<2-4 tags>"],
  "mealType": "{meal_type}",
  "nutrition": {{"calories": <same as top>, "protein": <g>, "carbs": <g>, "fat": <g>}},
  "rating": <4.0-4.9>,
  "ratingCount": <50-2000>
}}

Return ONLY the JSON array."""


def make_id(name):
    h = hashlib.md5(name.encode()).hexdigest()[:12]
    return f"recipe_{h}"


def post_process(recipe, existing_names):
    required = ["name", "cuisine", "moodCategory", "prepTime", "cookTime",
                 "difficulty", "calories", "servings", "description",
                 "ingredients", "steps", "tags", "mealType", "nutrition"]
    for field in required:
        if field not in recipe:
            return None

    name = recipe["name"].strip()
    if name.lower() in {n.lower() for n in existing_names}:
        return None

    recipe["id"] = make_id(name)
    recipe["prepTime"] = int(recipe.get("prepTime", 10))
    recipe["cookTime"] = int(recipe.get("cookTime", 15))
    recipe["difficulty"] = max(1, min(3, int(recipe.get("difficulty", 2))))
    recipe["calories"] = int(recipe.get("calories", 300))
    recipe["servings"] = int(recipe.get("servings", 2))

    if "nutrition" in recipe:
        recipe["nutrition"]["calories"] = recipe["calories"]
        recipe["nutrition"]["protein"] = int(recipe["nutrition"].get("protein", 15))
        recipe["nutrition"]["carbs"] = int(recipe["nutrition"].get("carbs", 30))
        recipe["nutrition"]["fat"] = int(recipe["nutrition"].get("fat", 10))
        computed_cal = (recipe["nutrition"]["protein"] * 4 +
                       recipe["nutrition"]["carbs"] * 4 +
                       recipe["nutrition"]["fat"] * 9)
        if abs(computed_cal - recipe["calories"]) > recipe["calories"] * 0.3:
            recipe["calories"] = computed_cal
            recipe["nutrition"]["calories"] = computed_cal

    total_time = recipe["prepTime"] + recipe["cookTime"]
    if recipe["moodCategory"] == "Quick" and total_time > 30:
        recipe["moodCategory"] = "Comforting"

    valid_ingredients = []
    for ing in recipe.get("ingredients", []):
        if isinstance(ing, dict) and "name" in ing:
            entry = {"amount": str(ing.get("amount", "1")), "unit": str(ing.get("unit", "piece")), "name": str(ing["name"])}
            if ing.get("note"):
                entry["note"] = str(ing["note"])
            valid_ingredients.append(entry)
    recipe["ingredients"] = valid_ingredients
    if len(valid_ingredients) < 2:
        return None

    recipe["computedAllergens"] = compute_allergens(valid_ingredients)
    recipe["dietaryTags"] = compute_dietary_tags(recipe["computedAllergens"], valid_ingredients)
    recipe["allergenCoverage"] = {"total": len(valid_ingredients), "resolved": len(valid_ingredients), "unresolved": []}
    recipe["imageName"] = name.lower().replace(" ", "-").replace("'", "")[:40]
    recipe["unsplashQuery"] = f"{name} {recipe['cuisine']} food"
    recipe["resolvedImageURL"] = None
    recipe["rating"] = round(float(recipe.get("rating", 4.3)), 1)
    recipe["ratingCount"] = int(recipe.get("ratingCount", 200))
    recipe["isNew"] = False
    recipe["trending"] = False
    recipe["isTrending"] = False
    recipe["computedCanonicalIDs"] = []

    return recipe


def main():
    with open(RECIPES_PATH) as f:
        bundled = json.load(f)
    existing_names = {r["name"] for r in bundled}

    all_new = []
    if os.path.exists(EXPANSION_PATH):
        with open(EXPANSION_PATH) as f:
            all_new = json.load(f)
        existing_names.update(r["name"] for r in all_new)

    log.info(f"Starting with {len(all_new)} expansion recipes, {len(existing_names)} total names")
    log.info(f"Batches to process: {len(BATCHES)}")

    for i, batch in enumerate(BATCHES):
        category = batch["category"]
        meal_type = batch["meal_type"]
        cuisine = batch["cuisine"]
        count = batch["count"]

        # Send existing names for this cuisine to avoid dupes
        cuisine_existing = [n for n in existing_names if True]
        sample = list(cuisine_existing)[:120]

        log.info(f"[{i+1}/{len(BATCHES)}] {category} ({cuisine}/{meal_type}) x{count}")

        prompt = PROMPT.format(
            count=count, category=category, cuisine=cuisine,
            meal_type=meal_type, existing=", ".join(sample[:100])
        )

        try:
            response = client.chat.completions.create(
                model="gpt-4o-mini", max_tokens=8192, temperature=0.8,
                messages=[{"role": "user", "content": prompt}],
            )
            text = response.choices[0].message.content.strip()
            if text.startswith("```"):
                text = text.split("\n", 1)[1]
            if text.endswith("```"):
                text = text.rsplit("```", 1)[0]
            if text.startswith("json"):
                text = text[4:].strip()

            recipes = json.loads(text)
            valid = 0
            for r in recipes:
                processed = post_process(r, existing_names)
                if processed:
                    all_new.append(processed)
                    existing_names.add(processed["name"])
                    valid += 1
            log.info(f"  Got {len(recipes)}, kept {valid}")
        except Exception as e:
            log.error(f"  Error: {e}")

        # Save after each batch
        with open(OUTPUT_PATH, "w") as f:
            json.dump(all_new, f, indent=2)

        time.sleep(3)

    log.info(f"\n=== DONE === Total expansion: {len(all_new)}")
    from collections import Counter
    mt = Counter(r.get("mealType", "dinner") for r in all_new)
    log.info(f"By meal type: {dict(mt.most_common())}")


if __name__ == "__main__":
    main()
