#!/usr/bin/env python3
"""
Smart gap-filler: generates recipes ONLY for under-represented cuisines
and meal types. Stops when each cuisine hits its target.
"""

import json
import os
import sys
import time
import hashlib
import logging
from collections import Counter
from openai import OpenAI

sys.path.insert(0, "/Users/pandy/PandyClaw/apps/mealswipe")
from generate_recipes_lib import compute_allergens, compute_dietary_tags

OPENAI_KEY = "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"
RECIPES_PATH = "/Users/pandy/PandyClaw/apps/mealswipe/MealSwipe/MealSwipe/Resources/recipes.json"
EXPANSION_PATH = "/Users/pandy/PandyClaw/apps/mealswipe/expansion-recipes/all-expansion-recipes.json"
LOG_PATH = "/Users/pandy/PandyClaw/apps/mealswipe/expansion-recipes/gaps.log"

# Target: every cuisine should have at least this many recipes
MIN_PER_CUISINE = 120
# Overall target
TOTAL_TARGET = 8500

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(message)s",
    handlers=[logging.FileHandler(LOG_PATH), logging.StreamHandler(sys.stdout)],
)
log = logging.getLogger(__name__)

client = OpenAI(api_key=OPENAI_KEY)

MEAL_TYPES = ["dinner", "lunch", "breakfast", "dessert", "appetizer", "drink", "snack", "side", "brunch"]

PROMPT = """Generate exactly {count} unique {cuisine} {meal_type} recipes as a JSON array.

Focus on REAL dishes that actually exist in {cuisine} cuisine — both well-known classics and lesser-known regional specialties. Include homestyle family recipes, street food, and restaurant dishes.

CRITICAL: These recipes must NOT already exist in our database. Avoid these dishes: {existing}

ACCURACY REQUIREMENTS:
1. Every recipe must be a REAL dish. No invented recipes.
2. Use specific ingredient names.
3. Nutrition: protein×4 + carbs×4 + fat×9 ≈ total calories (within 15%).
4. Realistic prep/cook times for the actual cooking method.
5. 4-8 clear, actionable cooking steps.

Schema:
{{
  "name": "Dish Name",
  "cuisine": "{cuisine}",
  "moodCategory": "Comforting" | "Healthy" | "Adventurous" | "Quick",
  "prepTime": <minutes>,
  "cookTime": <minutes>,
  "difficulty": 1 | 2 | 3,
  "calories": <per serving>,
  "servings": <integer>,
  "description": "<1-2 sentences describing the dish>",
  "ingredients": [{{"amount": "<number>", "unit": "<unit>", "name": "<specific ingredient>"}}],
  "steps": ["<step>", ...],
  "tags": ["<2-4 tags>"],
  "mealType": "{meal_type}",
  "nutrition": {{"calories": <same>, "protein": <g>, "carbs": <g>, "fat": <g>}},
  "rating": <4.0-4.9>,
  "ratingCount": <50-2000>
}}

Return ONLY the JSON array."""


def make_id(name):
    return f"recipe_{hashlib.md5(name.encode()).hexdigest()[:12]}"


def post_process(recipe, existing_names):
    required = ["name", "cuisine", "ingredients", "steps", "nutrition", "mealType"]
    for f in required:
        if f not in recipe:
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
    recipe["moodCategory"] = recipe.get("moodCategory", "Comforting")
    recipe["description"] = recipe.get("description", "")
    recipe["tags"] = recipe.get("tags", [])
    recipe["rating"] = round(float(recipe.get("rating", 4.3)), 1)
    recipe["ratingCount"] = int(recipe.get("ratingCount", 200))

    if "nutrition" in recipe:
        recipe["nutrition"]["calories"] = recipe["calories"]
        recipe["nutrition"]["protein"] = int(recipe["nutrition"].get("protein", 15))
        recipe["nutrition"]["carbs"] = int(recipe["nutrition"].get("carbs", 30))
        recipe["nutrition"]["fat"] = int(recipe["nutrition"].get("fat", 10))
        computed = (recipe["nutrition"]["protein"] * 4 + recipe["nutrition"]["carbs"] * 4 + recipe["nutrition"]["fat"] * 9)
        if recipe["calories"] > 0 and abs(computed - recipe["calories"]) > recipe["calories"] * 0.3:
            recipe["calories"] = computed
            recipe["nutrition"]["calories"] = computed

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

    all_recipes = bundled + all_new
    cuisine_counts = Counter(r["cuisine"] for r in all_recipes)

    # Build gap list — cuisines under target
    gaps = {}
    for cuisine, count in cuisine_counts.items():
        if count < MIN_PER_CUISINE:
            gaps[cuisine] = MIN_PER_CUISINE - count

    # Also add new cuisines not yet in the catalog
    new_cuisines = {
        "Venezuelan": 80, "Hungarian": 80, "Irish": 80, "Singaporean": 80,
        "Nepalese": 60, "Kenyan": 60, "South African": 60, "Burmese": 60,
        "Cambodian": 60, "Ecuadorian": 50, "Afghan": 50, "Dominican": 50,
        "Salvadoran": 50, "Bolivian": 50, "Croatian": 50, "Belgian": 50,
        "Swiss": 50, "Austrian": 50, "Dutch": 50, "Okinawan": 40,
        "Basque": 40, "Sicilian": 40, "Catalan": 40, "Trinidadian": 40,
    }
    for c, target in new_cuisines.items():
        if c not in cuisine_counts:
            gaps[c] = target

    log.info(f"Starting: {len(all_new)} expansion, {len(existing_names)} total names")
    log.info(f"Gaps to fill: {len(gaps)} cuisines, ~{sum(gaps.values())} recipes needed")
    log.info(f"Overall target: {TOTAL_TARGET}, current: {len(all_new)}, remaining: {TOTAL_TARGET - len(all_new)}")

    batch_num = 0
    for cuisine, needed in sorted(gaps.items(), key=lambda x: -x[1]):
        if len(all_new) >= TOTAL_TARGET:
            log.info("Reached overall target!")
            break

        # Get existing names for this cuisine to avoid dupes
        cuisine_existing = [r["name"] for r in all_recipes if r["cuisine"] == cuisine]

        # Split across meal types
        for meal_type in MEAL_TYPES:
            remaining_for_cuisine = needed - sum(1 for r in all_new if r["cuisine"] == cuisine)
            if remaining_for_cuisine <= 0:
                break
            if len(all_new) >= TOTAL_TARGET:
                break

            count = min(15, max(5, remaining_for_cuisine // 3))
            batch_num += 1

            log.info(f"[Batch {batch_num}] {cuisine}/{meal_type} x{count} (total: {len(all_new)}, gap: {remaining_for_cuisine})")

            prompt = PROMPT.format(
                count=count, cuisine=cuisine, meal_type=meal_type,
                existing=", ".join(cuisine_existing[:80])
            )

            try:
                response = client.chat.completions.create(
                    model="gpt-4o-mini", max_tokens=8192, temperature=0.85,
                    messages=[{"role": "user", "content": prompt}],
                )
                text = response.choices[0].message.content.strip()
                if text.startswith("```"): text = text.split("\n", 1)[1]
                if text.endswith("```"): text = text.rsplit("```", 1)[0]
                if text.startswith("json"): text = text[4:].strip()

                try:
                    recipes = json.loads(text)
                except json.JSONDecodeError:
                    last = text.rfind("}")
                    if last > 0:
                        try:
                            recipes = json.loads(text[:last+1] + "]")
                        except:
                            recipes = []
                    else:
                        recipes = []

                valid = 0
                for r in recipes:
                    processed = post_process(r, existing_names)
                    if processed:
                        all_new.append(processed)
                        existing_names.add(processed["name"])
                        cuisine_existing.append(processed["name"])
                        valid += 1

                log.info(f"  Got {len(recipes)}, kept {valid}")
            except Exception as e:
                log.error(f"  Error: {e}")

            with open(EXPANSION_PATH, "w") as f:
                json.dump(all_new, f, indent=2)

            time.sleep(3)

    # Final report
    all_final = bundled + all_new
    log.info(f"\n=== DONE ===")
    log.info(f"Total expansion: {len(all_new)}")
    log.info(f"Total catalog: {len(all_final)}")
    cc = Counter(r["cuisine"] for r in all_final)
    log.info(f"Cuisines: {len(cc)}")
    still_under = {c: n for c, n in cc.items() if n < MIN_PER_CUISINE}
    if still_under:
        log.info(f"Still under {MIN_PER_CUISINE}: {still_under}")


if __name__ == "__main__":
    main()
