#!/usr/bin/env python3
"""
Fast parallel recipe generator — 5 concurrent API calls.
Targets 5,500+ recipes to reach 10K total.
"""

import json
import os
import sys
import time
import hashlib
import logging
import asyncio
from openai import AsyncOpenAI

sys.path.insert(0, "/Users/pandy/PandyClaw/apps/mealswipe")
from generate_recipes_lib import compute_allergens, compute_dietary_tags

OPENAI_KEY = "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"
RECIPES_PATH = "/Users/pandy/PandyClaw/apps/mealswipe/MealSwipe/MealSwipe/Resources/recipes.json"
EXPANSION_PATH = "/Users/pandy/PandyClaw/apps/mealswipe/expansion-recipes/all-expansion-recipes.json"
LOG_PATH = "/Users/pandy/PandyClaw/apps/mealswipe/expansion-recipes/fast.log"
TARGET = 8500
CONCURRENCY = 5

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(message)s",
                    handlers=[logging.FileHandler(LOG_PATH), logging.StreamHandler(sys.stdout)])
log = logging.getLogger()

client = AsyncOpenAI(api_key=OPENAI_KEY)

MEAL_TYPES = ["dinner", "lunch", "breakfast", "dessert", "appetizer", "drink", "snack", "side", "brunch"]

PROMPT = """Generate exactly 15 unique {cuisine} {meal_type} recipes as a JSON array.
Include both well-known classics and lesser-known regional/homestyle dishes.

DO NOT include: {existing}

Each recipe needs: name, cuisine ("{cuisine}"), moodCategory (Comforting/Healthy/Adventurous/Quick),
prepTime, cookTime (minutes), difficulty (1-3), calories, servings, description (1-2 sentences),
ingredients (amount/unit/name), steps (4-8), tags (2-4), mealType ("{meal_type}"),
nutrition (calories/protein/carbs/fat in grams), rating (4.0-4.9), ratingCount (50-2000).

Nutrition must be accurate: protein*4 + carbs*4 + fat*9 ≈ calories.
Return ONLY the JSON array."""


def make_id(name):
    return f"recipe_{hashlib.md5(name.encode()).hexdigest()[:12]}"


def post_process(recipe, existing_names):
    required = ["name", "cuisine", "ingredients", "steps", "nutrition", "mealType"]
    for f in required:
        if f not in recipe: return None
    name = recipe["name"].strip()
    if name.lower() in existing_names: return None

    recipe["id"] = make_id(name)
    def safe_int(val, default):
        if isinstance(val, int): return val
        try: return int(str(val).split()[0])
        except: return default
    recipe["prepTime"] = safe_int(recipe.get("prepTime", 10), 10)
    recipe["cookTime"] = safe_int(recipe.get("cookTime", 15), 15)
    recipe["difficulty"] = max(1, min(3, safe_int(recipe.get("difficulty", 2), 2)))
    recipe["calories"] = safe_int(recipe.get("calories", 300), 300)
    recipe["servings"] = safe_int(recipe.get("servings", 2), 2)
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
            if ing.get("note"): entry["note"] = str(ing["note"])
            valid_ingredients.append(entry)
    recipe["ingredients"] = valid_ingredients
    if len(valid_ingredients) < 2: return None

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


async def generate_batch(cuisine, meal_type, existing_sample):
    prompt = PROMPT.format(cuisine=cuisine, meal_type=meal_type, existing=", ".join(existing_sample[:80]))
    try:
        response = await client.chat.completions.create(
            model="gpt-4o-mini", max_tokens=8192, temperature=0.85,
            messages=[{"role": "user", "content": prompt}],
        )
        text = response.choices[0].message.content.strip()
        if text.startswith("```"): text = text.split("\n", 1)[1]
        if text.endswith("```"): text = text.rsplit("```", 1)[0]
        if text.startswith("json"): text = text[4:].strip()
        try:
            return json.loads(text)
        except json.JSONDecodeError:
            last = text.rfind("}")
            if last > 0:
                try: return json.loads(text[:last+1] + "]")
                except: pass
            return []
    except Exception as e:
        log.error(f"  API error: {e}")
        return []


async def main():
    with open(RECIPES_PATH) as f: bundled = json.load(f)
    existing_names = {r["name"].lower() for r in bundled}

    all_new = []
    if os.path.exists(EXPANSION_PATH):
        with open(EXPANSION_PATH) as f: all_new = json.load(f)
        existing_names.update(r["name"].lower() for r in all_new)

    log.info(f"Starting: {len(all_new)} expansion, target {TARGET}")

    # Build batch queue — all cuisine+mealtype combos that need more
    from collections import Counter
    all_recipes = bundled + all_new
    cc = Counter(r["cuisine"] for r in all_recipes)

    batches = []
    # Cuisines under 120 — fill them up
    cuisines_needed = {c: max(0, 120 - n) for c, n in cc.items() if n < 120}
    # Add new cuisines
    new_cuisines = ["Venezuelan","Hungarian","Irish","Singaporean","Nepalese","Kenyan",
                    "South African","Burmese","Cambodian","Ecuadorian","Afghan","Dominican",
                    "Salvadoran","Bolivian","Croatian","Belgian","Swiss","Austrian","Dutch",
                    "Basque","Catalan","Trinidadian","Haitian","Ghanaian","Senegalese"]
    for c in new_cuisines:
        if c not in cc: cuisines_needed[c] = 80

    # Also add more to medium cuisines (120-250) to bulk up
    for c, n in cc.items():
        if 120 <= n < 250:
            cuisines_needed[c] = cuisines_needed.get(c, 0) + (250 - n)

    # Build batch list
    for cuisine, needed in cuisines_needed.items():
        for mt in MEAL_TYPES:
            if needed <= 0: break
            batch_size = min(15, max(5, needed // 3))
            batches.append((cuisine, mt))
            needed -= batch_size

    # Also add practical/fun categories
    practical = [
        ("American", "dinner"), ("American", "dinner"), ("American", "lunch"),
        ("Italian", "dinner"), ("Mexican", "dinner"), ("Japanese", "dinner"),
        ("Indian", "dinner"), ("Thai", "dinner"), ("Chinese", "dinner"),
        ("Korean", "dinner"), ("French", "dessert"), ("Italian", "dessert"),
        ("American", "dessert"), ("American", "drink"), ("Mexican", "drink"),
        ("Caribbean", "drink"), ("Japanese", "drink"), ("American", "breakfast"),
        ("American", "snack"), ("Mediterranean", "appetizer"),
    ] * 5  # repeat to generate more
    batches.extend(practical)

    log.info(f"Total batches: {len(batches)}")

    # Process in parallel chunks
    sem = asyncio.Semaphore(CONCURRENCY)
    batch_num = 0
    save_lock = asyncio.Lock()

    async def process_one(cuisine, meal_type):
        nonlocal batch_num, all_new
        async with sem:
            batch_num += 1
            if len(all_new) >= TARGET:
                return

            sample = list(existing_names)[:80]
            recipes = await generate_batch(cuisine, meal_type, sample)

            valid = 0
            async with save_lock:
                for r in recipes:
                    processed = post_process(r, existing_names)
                    if processed:
                        all_new.append(processed)
                        existing_names.add(processed["name"].lower())
                        valid += 1

                if batch_num % 10 == 0:
                    with open(EXPANSION_PATH, "w") as f:
                        json.dump(all_new, f)
                    log.info(f"[{batch_num}] {cuisine}/{meal_type} +{valid} → total {len(all_new)}")

    tasks = [process_one(c, mt) for c, mt in batches]
    await asyncio.gather(*tasks)

    # Final save
    with open(EXPANSION_PATH, "w") as f:
        json.dump(all_new, f, indent=2)

    log.info(f"\n=== DONE === Expansion: {len(all_new)} | Total: {len(all_new)+1500}")
    from collections import Counter as C2
    log.info(f"By cuisine: {dict(C2(r['cuisine'] for r in all_new).most_common(10))}")
    log.info(f"By meal type: {dict(C2(r.get('mealType','dinner') for r in all_new).most_common())}")


if __name__ == "__main__":
    asyncio.run(main())
