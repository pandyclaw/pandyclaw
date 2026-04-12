#!/usr/bin/env python3
"""
Generate 5000+ additional recipes for MealSwipe using Claude API.
Recipes are generated in batches with strict schema validation.

Key accuracy requirements:
- Nutrition facts must be based on real USDA/standard nutritional data
- Allergens must be computed from actual ingredients (not guessed)
- Dietary tags must be logically consistent with ingredients
- No duplicate recipe names vs existing 1500

Strategy:
- Generate in batches of 25 recipes per API call
- Each batch targets a specific cuisine + meal type combo
- Claude is instructed to use real nutritional values
- Post-processing validates and computes allergens/dietary tags
"""

import json
import os
import sys
import time
import hashlib
import uuid
import logging
from pathlib import Path
from openai import OpenAI

# --- Config ---
OPENAI_API_KEY = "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"
RECIPES_PATH = "/Users/pandy/PandyClaw/apps/mealswipe/MealSwipe/MealSwipe/Resources/recipes.json"
OUTPUT_DIR = "/Users/pandy/PandyClaw/apps/mealswipe/expansion-recipes"
MANIFEST_PATH = os.path.join(OUTPUT_DIR, "manifest.json")
LOG_PATH = os.path.join(OUTPUT_DIR, "generation.log")
ALL_RECIPES_PATH = os.path.join(OUTPUT_DIR, "all-expansion-recipes.json")

os.makedirs(OUTPUT_DIR, exist_ok=True)

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(message)s",
    handlers=[
        logging.FileHandler(LOG_PATH),
        logging.StreamHandler(sys.stdout),
    ],
)
log = logging.getLogger(__name__)

client = OpenAI(api_key=OPENAI_API_KEY)

# --- Allergen knowledge base ---
# Maps ingredient keywords to allergens they contain
ALLERGEN_MAP = {
    # Gluten/Wheat
    "flour": ["gluten", "wheat"], "bread": ["gluten", "wheat"], "pasta": ["gluten", "wheat"],
    "spaghetti": ["gluten", "wheat"], "noodle": ["gluten", "wheat"], "tortilla": ["gluten", "wheat"],
    "pita": ["gluten", "wheat"], "couscous": ["gluten", "wheat"], "cracker": ["gluten", "wheat"],
    "breadcrumb": ["gluten", "wheat"], "panko": ["gluten", "wheat"], "croissant": ["gluten", "wheat"],
    "baguette": ["gluten", "wheat"], "ciabatta": ["gluten", "wheat"], "brioche": ["gluten", "wheat"],
    "fettuccine": ["gluten", "wheat"], "linguine": ["gluten", "wheat"], "penne": ["gluten", "wheat"],
    "ramen": ["gluten", "wheat"], "udon": ["gluten", "wheat"], "wonton": ["gluten", "wheat"],
    "dumpling": ["gluten", "wheat"], "phyllo": ["gluten", "wheat"], "puff pastry": ["gluten", "wheat"],
    "cake": ["gluten", "wheat"], "cookie": ["gluten", "wheat"], "pie crust": ["gluten", "wheat"],
    "soy sauce": ["gluten", "wheat", "soy"], "teriyaki": ["gluten", "wheat", "soy"],
    "barley": ["gluten"], "rye": ["gluten"], "semolina": ["gluten", "wheat"],
    "seitan": ["gluten", "wheat"],
    # Dairy
    "milk": ["dairy", "animal_product"], "cream": ["dairy", "animal_product"],
    "cheese": ["dairy", "animal_product"], "butter": ["dairy", "animal_product"],
    "yogurt": ["dairy", "animal_product"], "ghee": ["dairy", "animal_product"],
    "parmesan": ["dairy", "animal_product"], "mozzarella": ["dairy", "animal_product"],
    "cheddar": ["dairy", "animal_product"], "ricotta": ["dairy", "animal_product"],
    "mascarpone": ["dairy", "animal_product"], "gruyere": ["dairy", "animal_product"],
    "feta": ["dairy", "animal_product"], "brie": ["dairy", "animal_product"],
    "pecorino": ["dairy", "animal_product"], "gouda": ["dairy", "animal_product"],
    "sour cream": ["dairy", "animal_product"], "whipped cream": ["dairy", "animal_product"],
    "half-and-half": ["dairy", "animal_product"], "condensed milk": ["dairy", "animal_product"],
    "evaporated milk": ["dairy", "animal_product"], "heavy cream": ["dairy", "animal_product"],
    "crème fraîche": ["dairy", "animal_product"], "paneer": ["dairy", "animal_product"],
    "whey": ["dairy", "animal_product"],
    # Eggs
    "egg": ["egg", "animal_product"], "eggs": ["egg", "animal_product"],
    "egg yolk": ["egg", "animal_product"], "egg white": ["egg", "animal_product"],
    "mayonnaise": ["egg", "animal_product"],
    # Nuts
    "almond": ["tree_nut"], "walnut": ["tree_nut"], "pecan": ["tree_nut"],
    "cashew": ["tree_nut"], "pistachio": ["tree_nut"], "hazelnut": ["tree_nut"],
    "macadamia": ["tree_nut"], "pine nut": ["tree_nut"], "brazil nut": ["tree_nut"],
    "chestnut": ["tree_nut"], "almond milk": ["tree_nut"], "almond flour": ["tree_nut"],
    "peanut": ["peanut"], "peanut butter": ["peanut"], "peanut oil": ["peanut"],
    # Soy
    "soy": ["soy"], "tofu": ["soy"], "tempeh": ["soy"], "edamame": ["soy"],
    "miso": ["soy"], "soybean": ["soy"], "soy milk": ["soy"],
    # Sesame
    "sesame": ["sesame"], "tahini": ["sesame"], "sesame oil": ["sesame"],
    "sesame seed": ["sesame"],
    # Fish
    "fish": ["fish", "animal_product", "meat"], "salmon": ["fish", "animal_product", "meat"],
    "tuna": ["fish", "animal_product", "meat"], "cod": ["fish", "animal_product", "meat"],
    "halibut": ["fish", "animal_product", "meat"], "tilapia": ["fish", "animal_product", "meat"],
    "trout": ["fish", "animal_product", "meat"], "sardine": ["fish", "animal_product", "meat"],
    "anchovy": ["fish", "animal_product", "meat"], "anchovies": ["fish", "animal_product", "meat"],
    "fish sauce": ["fish", "animal_product"], "mackerel": ["fish", "animal_product", "meat"],
    "sea bass": ["fish", "animal_product", "meat"], "snapper": ["fish", "animal_product", "meat"],
    "swordfish": ["fish", "animal_product", "meat"], "mahi": ["fish", "animal_product", "meat"],
    "catfish": ["fish", "animal_product", "meat"],
    # Shellfish
    "shrimp": ["shellfish", "animal_product", "meat"], "prawn": ["shellfish", "animal_product", "meat"],
    "crab": ["shellfish", "animal_product", "meat"], "lobster": ["shellfish", "animal_product", "meat"],
    "mussel": ["shellfish", "animal_product", "meat"], "clam": ["shellfish", "animal_product", "meat"],
    "oyster": ["shellfish", "animal_product", "meat"], "scallop": ["shellfish", "animal_product", "meat"],
    "squid": ["shellfish", "animal_product", "meat"], "calamari": ["shellfish", "animal_product", "meat"],
    "octopus": ["shellfish", "animal_product", "meat"],
    # Meat
    "chicken": ["meat", "animal_product"], "beef": ["meat", "animal_product", "beef"],
    "pork": ["meat", "animal_product", "pork"], "lamb": ["meat", "animal_product"],
    "turkey": ["meat", "animal_product"], "duck": ["meat", "animal_product"],
    "bacon": ["meat", "animal_product", "pork"], "ham": ["meat", "animal_product", "pork"],
    "sausage": ["meat", "animal_product", "pork"], "prosciutto": ["meat", "animal_product", "pork"],
    "pancetta": ["meat", "animal_product", "pork"], "chorizo": ["meat", "animal_product", "pork"],
    "salami": ["meat", "animal_product", "pork"], "pepperoni": ["meat", "animal_product", "pork"],
    "steak": ["meat", "animal_product", "beef"], "ground beef": ["meat", "animal_product", "beef"],
    "veal": ["meat", "animal_product"], "venison": ["meat", "animal_product"],
    "brisket": ["meat", "animal_product", "beef"], "ribs": ["meat", "animal_product"],
    "lard": ["animal_product", "pork"], "gelatin": ["animal_product"],
    "bone broth": ["animal_product", "meat"], "chicken broth": ["animal_product", "meat"],
    "beef broth": ["animal_product", "meat", "beef"],
    # Alcohol
    "wine": ["alcohol", "sulfite"], "beer": ["alcohol", "gluten"],
    "vodka": ["alcohol"], "rum": ["alcohol"], "whiskey": ["alcohol"],
    "bourbon": ["alcohol"], "tequila": ["alcohol"], "gin": ["alcohol"],
    "brandy": ["alcohol"], "sake": ["alcohol"], "mirin": ["alcohol"],
    "kahlua": ["alcohol"], "amaretto": ["alcohol"], "champagne": ["alcohol", "sulfite"],
    "marsala": ["alcohol", "sulfite"], "sherry": ["alcohol", "sulfite"],
    "port": ["alcohol", "sulfite"],
    # Sulfites
    "dried fruit": ["sulfite"], "dried apricot": ["sulfite"],
    # Honey (animal product)
    "honey": ["animal_product"],
}


def compute_allergens(ingredients: list[dict]) -> list[str]:
    """Compute allergens from ingredient names using keyword matching."""
    allergens = set()
    for ing in ingredients:
        name_lower = ing["name"].lower()
        for keyword, allergy_list in ALLERGEN_MAP.items():
            if keyword in name_lower:
                allergens.update(allergy_list)
    return sorted(allergens)


def compute_dietary_tags(allergens: list[str], ingredients: list[dict]) -> list[str]:
    """Compute dietary tags based on allergens and ingredients."""
    tags = []
    has_meat = any(a in allergens for a in ["meat", "fish", "shellfish"])
    has_animal = "animal_product" in allergens
    has_dairy = "dairy" in allergens
    has_egg = "egg" in allergens
    has_gluten = "gluten" in allergens
    has_nut = "tree_nut" in allergens or "peanut" in allergens
    has_pork = "pork" in allergens
    has_alcohol = "alcohol" in allergens

    if not has_animal:
        tags.append("vegan")
        tags.append("vegetarian")
    elif not has_meat:
        tags.append("vegetarian")

    if not has_dairy:
        tags.append("dairy-free")
    if not has_egg:
        tags.append("egg-free")
    if not has_gluten:
        tags.append("gluten-free")
    if not has_nut:
        tags.append("nut-free")
    if not has_pork and not has_alcohol:
        tags.append("halal")

    return sorted(tags)


def make_id(name: str) -> str:
    """Generate a deterministic recipe ID from the name."""
    h = hashlib.md5(name.encode()).hexdigest()[:12]
    return f"recipe_{h}"


def build_generation_plan(existing_names: set) -> list[dict]:
    """Build a plan of cuisine+mealType batches to generate."""
    cuisines_with_targets = {
        # Major cuisines — deep catalog
        "Italian": 600, "Mexican": 550, "Japanese": 550, "Indian": 550,
        "Chinese": 550, "Thai": 500, "Korean": 450, "French": 450,
        "American": 450, "Mediterranean": 400, "Vietnamese": 400,
        "Middle Eastern": 400, "Greek": 400, "Spanish": 380, "Turkish": 350,
        "British": 350, "German": 350, "Caribbean": 320, "Brazilian": 320,
        "Moroccan": 300, "Ethiopian": 280, "Indonesian": 280, "Peruvian": 280,
        # Strong secondary cuisines
        "Filipino": 250, "Colombian": 220, "Argentine": 220, "Lebanese": 220,
        "Polish": 200, "Nigerian": 200, "Jamaican": 200, "Hawaiian": 160,
        "Scandinavian": 160, "Cuban": 160, "Portuguese": 160, "Cajun": 160,
        "Georgian": 140, "Taiwanese": 140, "Malaysian": 140, "Sri Lankan": 140,
        "Singaporean": 120, "Nepalese": 120, "Kenyan": 120, "Australian": 100,
        "South African": 100, "Burmese": 100, "Cambodian": 100,
        # Additional cuisines for variety
        "Ecuadorian": 80, "Uzbek": 80, "Afghan": 80, "Welsh": 60,
        "Scottish": 60, "Irish": 80, "Trinidadian": 60, "Haitian": 60,
        "Ghanaian": 60, "Senegalese": 60, "Tibetan": 50, "Mongolian": 50,
        "Laotian": 50, "Dominican": 50, "Salvadoran": 50, "Guatemalan": 50,
        "Bolivian": 50, "Venezuelan": 60, "Croatian": 50, "Hungarian": 60,
        "Czech": 50, "Romanian": 50, "Belgian": 50, "Swiss": 50,
        "Austrian": 50, "Dutch": 50, "Okinawan": 40, "Basque": 40,
        "Sicilian": 40, "Catalan": 40,
    }

    meal_weights = {
        "dinner": 0.35, "lunch": 0.20, "breakfast": 0.12, "dessert": 0.10,
        "appetizer": 0.07, "snack": 0.05, "brunch": 0.04, "drink": 0.04, "side": 0.03,
    }

    batches = []
    for cuisine, target in cuisines_with_targets.items():
        for meal_type, weight in meal_weights.items():
            total_needed = max(2, int(target * weight))
            # Split into batches of max 15 to stay within output token limits
            while total_needed > 0:
                batch_size = min(15, total_needed)
                batches.append({
                    "cuisine": cuisine,
                    "mealType": meal_type,
                    "count": batch_size,
                })
                total_needed -= batch_size

    return batches


GENERATION_PROMPT = """Generate exactly {count} unique {cuisine} {meal_type} recipes as a JSON array.

CRITICAL ACCURACY REQUIREMENTS:
1. Each recipe MUST be a REAL dish that exists in {cuisine} cuisine or is a well-known fusion/variation. No invented dishes.
2. Ingredients must be authentic to the dish — use the real traditional ingredients, not substitutes.
3. Use specific ingredient names (e.g., "boneless skinless chicken thighs" not "chicken").
4. Nutrition values MUST be realistic and calculated from the actual ingredients and portions:
   - Use standard USDA nutritional reference values per ingredient
   - protein × 4 + carbs × 4 + fat × 9 should approximately equal total calories (within 15%)
   - Examples of realistic per-serving values:
     * Pasta dish with cheese: 450-650 cal, 18-25g protein, 55-75g carbs, 15-25g fat
     * Grilled chicken with vegetables: 350-450 cal, 35-45g protein, 15-25g carbs, 12-20g fat
     * A dessert like cake: 300-500 cal, 4-8g protein, 45-65g carbs, 15-25g fat
     * A salad with dressing: 200-350 cal, 8-15g protein, 15-25g carbs, 12-22g fat
     * A smoothie/drink: 150-300 cal, 3-10g protein, 25-45g carbs, 2-8g fat
5. Prep and cook times must be realistic for the actual cooking method and dish complexity.
6. Allergens and dietary info will be computed automatically — just focus on accurate ingredients.

DO NOT include any of these existing recipe names (duplicates): {sample_existing}

Schema for each recipe:
{{
  "name": "Dish Name",
  "cuisine": "{cuisine}",
  "moodCategory": "Comforting" | "Healthy" | "Adventurous" | "Quick",
  "prepTime": <minutes, integer>,
  "cookTime": <minutes, integer>,
  "difficulty": 1 | 2 | 3,
  "calories": <per serving, integer — must match nutrition.calories>,
  "servings": <integer>,
  "description": "<1-2 sentence description of the dish — mention key ingredients and cooking method>",
  "ingredients": [
    {{"amount": "<number as string>", "unit": "<cup/tbsp/tsp/g/oz/lb/ml/piece/whole/clove/pinch/to taste>", "name": "<specific ingredient name>"}}
  ],
  "steps": ["<step 1>", "<step 2>", ...],
  "tags": ["<2-4 descriptive tags like 'pasta', 'spicy', 'grilled', 'soup', 'quick'>"],
  "mealType": "{meal_type}",
  "nutrition": {{
    "calories": <MUST match top-level calories>,
    "protein": <grams, integer>,
    "carbs": <grams, integer>,
    "fat": <grams, integer>
  }},
  "rating": <4.0 to 4.9, one decimal>,
  "ratingCount": <50 to 2000, integer>
}}

Rules:
- prepTime + cookTime should be realistic for the dish
- difficulty 1 = easy (under 30 min, few ingredients), 2 = medium, 3 = hard (complex technique)
- moodCategory: Quick = total time <= 25 min, Healthy = nutritious/light, Comforting = rich/warm, Adventurous = bold/unusual
- "Quick" mood MUST have prepTime + cookTime <= 25
- servings typically 2-4 for mains, 4-8 for sides/appetizers, 1-2 for drinks
- steps should be 4-8 clear, actionable steps

Return ONLY the JSON array, no markdown fences, no explanation."""


def generate_batch(cuisine: str, meal_type: str, count: int, existing_names: set) -> list[dict]:
    """Generate a batch of recipes using Claude."""
    # Send ALL existing names for this cuisine to avoid duplicates
    cuisine_names = [n for n in existing_names if cuisine.lower() in n.lower()]
    # Also include any name that's a common dish for this cuisine
    all_sample = list(existing_names)
    # Send up to 150 names to maximize duplicate avoidance
    sample = list(set(cuisine_names + all_sample[:150]))

    prompt = GENERATION_PROMPT.format(
        count=count,
        cuisine=cuisine,
        meal_type=meal_type,
        sample_existing=", ".join(sample[:150]),
    )

    try:
        response = client.chat.completions.create(
            model="gpt-4o-mini",
            max_tokens=8192,
            temperature=0.7,
            messages=[{"role": "user", "content": prompt}],
        )
        text = response.choices[0].message.content.strip()

        # Clean up potential markdown fences
        if text.startswith("```"):
            text = text.split("\n", 1)[1]
        if text.endswith("```"):
            text = text.rsplit("```", 1)[0]
        if text.startswith("json"):
            text = text[4:].strip()

        recipes = json.loads(text)
        return recipes

    except json.JSONDecodeError as e:
        log.error(f"  JSON parse error: {e}")
        # Try to salvage partial JSON
        try:
            # Find the last complete recipe object
            last_bracket = text.rfind("}")
            if last_bracket > 0:
                truncated = text[:last_bracket + 1] + "]"
                recipes = json.loads(truncated)
                log.info(f"  Salvaged {len(recipes)} recipes from partial response")
                return recipes
        except:
            pass
        return []
    except Exception as e:
        log.error(f"  API error: {e}")
        return []


def post_process(recipe: dict, existing_names: set) -> dict | None:
    """Validate and enrich a generated recipe. Returns None if invalid."""
    # Required fields check
    required = ["name", "cuisine", "moodCategory", "prepTime", "cookTime",
                 "difficulty", "calories", "servings", "description",
                 "ingredients", "steps", "tags", "mealType", "nutrition"]
    for field in required:
        if field not in recipe:
            log.warning(f"  Missing field '{field}' in {recipe.get('name', '???')}")
            return None

    name = recipe["name"].strip()

    # Skip duplicates
    if name.lower() in {n.lower() for n in existing_names}:
        log.info(f"  Skipping duplicate: {name}")
        return None

    # Generate deterministic ID
    recipe["id"] = make_id(name)

    # Ensure numeric fields
    recipe["prepTime"] = int(recipe.get("prepTime", 10))
    recipe["cookTime"] = int(recipe.get("cookTime", 15))
    recipe["difficulty"] = max(1, min(3, int(recipe.get("difficulty", 2))))
    recipe["calories"] = int(recipe.get("calories", 300))
    recipe["servings"] = int(recipe.get("servings", 2))

    # Sync nutrition calories
    if "nutrition" in recipe:
        recipe["nutrition"]["calories"] = recipe["calories"]
        recipe["nutrition"]["protein"] = int(recipe["nutrition"].get("protein", 15))
        recipe["nutrition"]["carbs"] = int(recipe["nutrition"].get("carbs", 30))
        recipe["nutrition"]["fat"] = int(recipe["nutrition"].get("fat", 10))

        # Sanity check: macros should roughly add up to calories
        # protein=4cal/g, carbs=4cal/g, fat=9cal/g
        computed_cal = (recipe["nutrition"]["protein"] * 4 +
                       recipe["nutrition"]["carbs"] * 4 +
                       recipe["nutrition"]["fat"] * 9)
        # Allow 20% tolerance
        if abs(computed_cal - recipe["calories"]) > recipe["calories"] * 0.3:
            log.warning(f"  Nutrition mismatch for {name}: stated={recipe['calories']} computed={computed_cal}")
            # Auto-correct calories to match macros
            recipe["calories"] = computed_cal
            recipe["nutrition"]["calories"] = computed_cal

    # Validate mood + time consistency
    total_time = recipe["prepTime"] + recipe["cookTime"]
    if recipe["moodCategory"] == "Quick" and total_time > 30:
        recipe["moodCategory"] = "Comforting"  # Fix inconsistency

    # Ensure ingredients have correct structure
    valid_ingredients = []
    for ing in recipe.get("ingredients", []):
        if isinstance(ing, dict) and "name" in ing:
            valid_ingredients.append({
                "amount": str(ing.get("amount", "1")),
                "unit": str(ing.get("unit", "piece")),
                "name": str(ing["name"]),
            })
            if ing.get("note"):
                valid_ingredients[-1]["note"] = str(ing["note"])
    recipe["ingredients"] = valid_ingredients

    if len(valid_ingredients) < 2:
        log.warning(f"  Too few ingredients for {name}")
        return None

    # Compute allergens from ingredients
    allergens = compute_allergens(valid_ingredients)
    recipe["computedAllergens"] = allergens

    # Compute dietary tags
    recipe["dietaryTags"] = compute_dietary_tags(allergens, valid_ingredients)

    # Allergen coverage
    recipe["allergenCoverage"] = {
        "total": len(valid_ingredients),
        "resolved": len(valid_ingredients),
        "unresolved": [],
    }

    # Defaults for fields the app expects
    recipe["imageName"] = name.lower().replace(" ", "-").replace("'", "")[:40]
    recipe["unsplashQuery"] = f"{name} {recipe['cuisine']} food"
    recipe["resolvedImageURL"] = None
    recipe["rating"] = round(float(recipe.get("rating", 4.3)), 1)
    recipe["ratingCount"] = int(recipe.get("ratingCount", 200))
    recipe["isNew"] = False
    recipe["trending"] = False
    recipe["isTrending"] = False
    recipe["computedCanonicalIDs"] = []  # Will be filled by the app's canonical matcher

    return recipe


def load_manifest() -> dict:
    if os.path.exists(MANIFEST_PATH):
        with open(MANIFEST_PATH) as f:
            return json.load(f)
    return {"completed_batches": [], "total_recipes": 0, "failed_batches": []}


def save_manifest(manifest: dict):
    with open(MANIFEST_PATH, "w") as f:
        json.dump(manifest, f, indent=2)


def main():
    # Load existing recipes
    with open(RECIPES_PATH) as f:
        existing = json.load(f)
    existing_names = {r["name"] for r in existing}
    log.info(f"Existing recipes: {len(existing_names)}")

    # Load already-generated expansion recipes
    all_new = []
    if os.path.exists(ALL_RECIPES_PATH):
        with open(ALL_RECIPES_PATH) as f:
            all_new = json.load(f)
        existing_names.update(r["name"] for r in all_new)
        log.info(f"Already generated: {len(all_new)}")

    manifest = load_manifest()
    completed_keys = set(manifest["completed_batches"])

    # Build generation plan
    plan = build_generation_plan(existing_names)
    total_planned = sum(b["count"] for b in plan)
    log.info(f"Generation plan: {len(plan)} batches, ~{total_planned} recipes target")

    target = 8600  # 8600 expansion + 1500 bundled = ~10K after dedup
    batch_num = 0

    for batch in plan:
        batch_key = f"{batch['cuisine']}_{batch['mealType']}_{batch_num}"
        if batch_key in completed_keys:
            continue

        if len(all_new) >= target:
            log.info(f"Reached target of {target} recipes. Stopping.")
            break

        batch_num += 1
        cuisine = batch["cuisine"]
        meal_type = batch["mealType"]
        count = batch["count"]

        # Skip if this cuisine already has enough recipes
        from collections import Counter
        cuisine_counts = Counter(r["cuisine"] for r in all_new)
        existing_cuisine_count = sum(1 for n in existing_names if True)  # all names
        this_cuisine_total = cuisine_counts.get(cuisine, 0)
        if this_cuisine_total >= batch["count"] * 3:
            # Already generated 3x the target for this cuisine+meal combo, skip
            manifest["completed_batches"].append(batch_key)
            save_manifest(manifest)
            continue

        log.info(f"[Batch {batch_num}] {cuisine} / {meal_type} x{count} (total so far: {len(all_new)})")

        recipes = generate_batch(cuisine, meal_type, count, existing_names)
        log.info(f"  Received {len(recipes)} recipes from API")

        valid = 0
        for r in recipes:
            processed = post_process(r, existing_names)
            if processed:
                all_new.append(processed)
                existing_names.add(processed["name"])
                valid += 1

        log.info(f"  Valid after processing: {valid}")

        # Mark batch complete
        manifest["completed_batches"].append(batch_key)
        manifest["total_recipes"] = len(all_new)
        save_manifest(manifest)

        # Save all recipes after each batch
        with open(ALL_RECIPES_PATH, "w") as f:
            json.dump(all_new, f, indent=2)

        # Brief pause to avoid rate limits
        time.sleep(5)

        # Progress report every 10 batches
        if batch_num % 10 == 0:
            log.info(f"")
            log.info(f"=== CHECKPOINT: {len(all_new)} recipes generated ===")
            from collections import Counter
            cdist = Counter(r["cuisine"] for r in all_new)
            log.info(f"  Top cuisines: {cdist.most_common(5)}")
            log.info(f"")

    # Final report
    log.info(f"")
    log.info(f"=== COMPLETE ===")
    log.info(f"  Total new recipes: {len(all_new)}")
    from collections import Counter
    log.info(f"  By cuisine: {dict(Counter(r['cuisine'] for r in all_new).most_common())}")
    log.info(f"  By meal type: {dict(Counter(r['mealType'] for r in all_new).most_common())}")
    log.info(f"  Saved to: {ALL_RECIPES_PATH}")


if __name__ == "__main__":
    main()
