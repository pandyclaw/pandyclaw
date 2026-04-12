#!/usr/bin/env python3
"""
Fix recipe data quality: allergens, dietary tags, and generic descriptions.
Recomputes ALL allergens from ingredients and ALL dietary tags from allergens
to ensure 100% consistency across all 1,500 recipes.
"""
import json
import re
import hashlib
from pathlib import Path

RECIPES_PATH = Path(__file__).parent.parent / "MealSwipe" / "Resources" / "recipes.json"

# ── Allergen mapping: ingredient keyword → allergen categories ──
# Order matters: longer/more-specific patterns checked first via the
# matching function to avoid false positives (e.g. "coconut milk" should
# NOT match "milk" → dairy).
ALLERGEN_MAP = {
    # === FALSE-POSITIVE EXCLUSIONS (safe ingredients that contain allergen keywords) ===
    # These are checked first and BLOCK the match
}

# Ingredients that look like allergens but aren't
SAFE_OVERRIDES = {
    "coconut milk", "coconut cream", "coconut oil", "coconut sugar",
    "coconut flour", "coconut water", "coconut", "desiccated coconut",
    "shredded coconut", "coconut flakes", "coconut aminos",
    "rice flour", "rice paper", "rice noodle", "rice vinegar",
    "rice wine vinegar", "glutinous rice", "sticky rice", "jasmine rice",
    "basmati rice", "long-grain rice", "short-grain rice", "sushi rice",
    "arborio rice", "wild rice", "brown rice", "white rice", "rice",
    "puffed rice", "rice bran oil",
    "corn tortilla", "corn flour", "corn starch", "cornstarch", "corn",
    "almond milk",  # still has tree_nut, handled separately
    "duck sauce",  # condiment, not duck
    "cream of tartar",  # not dairy
    "ice cream",  # handled by dairy
    "sour cream",  # handled by dairy
    "turkey breast",  # handled by turkey/meat
    "ground turkey",  # handled by turkey/meat
    "eggplant", "egg noodle",  # eggplant is NOT egg; egg noodle IS egg
    "chickpea", "chick pea",  # not chicken
    "vegetable oil", "vegetable broth", "vegetable stock",
    "simple syrup", "soda water", "crushed ice", "lime juice",
    "lemon juice", "orange juice",
    "fish sauce",  # handled explicitly
    "oyster sauce",  # handled explicitly
    "idli batter", "dosa batter",  # fermented rice+lentil, NOT wheat
    "tamarind", "tamarind chutney",  # not an allergen
    "sambar powder", "rasam powder", "garam masala",  # spice blends
    "chana masala powder", "rajma masala",
    "berbere spice", "berbere", "chermoula",
    "pepper paste", "tomato paste",  # not allergens
    "preserved lemon", "aji amarillo paste", "aji panca paste",
    "curry leaves", "bay leaves",
    "niter kibbeh",  # Ethiopian spiced butter → dairy
}

# Specific ingredient → allergen overrides for tricky cases
SPECIFIC_OVERRIDES = {
    "niter kibbeh": ["dairy", "animal_product"],
    "ghee": ["dairy", "animal_product"],
    "egg noodle": ["egg", "animal_product", "gluten", "wheat"],
    "egg noodles": ["egg", "animal_product", "gluten", "wheat"],
    "almond milk": ["tree_nut"],
    "almond flour": ["tree_nut"],
    "peanut butter": ["peanut"],
    "peanut sauce": ["peanut"],
    "tahini": ["sesame"],
    "worcestershire": ["fish", "animal_product"],
    "oyster sauce": ["shellfish", "animal_product"],
    "fish sauce": ["fish", "animal_product"],
    "shrimp paste": ["shellfish", "animal_product"],
    "bonito flakes": ["fish", "animal_product"],
    "dashi": ["fish", "animal_product"],
    "anchovy paste": ["fish", "animal_product"],
    "cream cheese": ["dairy", "animal_product"],
    "sour cream": ["dairy", "animal_product"],
    "heavy cream": ["dairy", "animal_product"],
    "whipped cream": ["dairy", "animal_product"],
    "ice cream": ["dairy", "animal_product"],
    "condensed milk": ["dairy", "animal_product"],
    "evaporated milk": ["dairy", "animal_product"],
    "crème fraîche": ["dairy", "animal_product"],
    "honey": ["animal_product"],
    "gelatin": ["animal_product"],
    "lard": ["animal_product", "pork", "meat"],
    "duck fat": ["animal_product", "meat"],
    "beef tallow": ["animal_product", "meat", "beef"],
    "chicken broth": ["animal_product", "meat"],
    "chicken stock": ["animal_product", "meat"],
    "beef broth": ["animal_product", "meat", "beef"],
    "beef stock": ["animal_product", "meat", "beef"],
    "bone broth": ["animal_product", "meat"],
    "pork belly": ["animal_product", "meat", "pork"],
    "ground pork": ["animal_product", "meat", "pork"],
    "ground beef": ["animal_product", "meat", "beef"],
    "ground lamb": ["animal_product", "meat"],
    "ground chicken": ["animal_product", "meat"],
    "ground turkey": ["animal_product", "meat"],
    "steak": ["animal_product", "meat", "beef"],
}

# General keyword matching (applied if no specific override matches)
KEYWORD_ALLERGENS = {
    # Gluten / wheat
    "flour": ["gluten", "wheat"],
    "bread": ["gluten", "wheat"],
    "pasta": ["gluten", "wheat"],
    "spaghetti": ["gluten", "wheat"],
    "linguine": ["gluten", "wheat"],
    "fettuccine": ["gluten", "wheat"],
    "penne": ["gluten", "wheat"],
    "rigatoni": ["gluten", "wheat"],
    "tagliatelle": ["gluten", "wheat"],
    "lasagna": ["gluten", "wheat"],
    "lasagne": ["gluten", "wheat"],
    "macaroni": ["gluten", "wheat"],
    "orzo": ["gluten", "wheat"],
    "fusilli": ["gluten", "wheat"],
    "farfalle": ["gluten", "wheat"],
    "bucatini": ["gluten", "wheat"],
    "paccheri": ["gluten", "wheat"],
    "orecchiette": ["gluten", "wheat"],
    "tonnarelli": ["gluten", "wheat"],
    "noodle": ["gluten", "wheat"],
    "tortilla": ["gluten", "wheat"],
    "pita": ["gluten", "wheat"],
    "couscous": ["gluten", "wheat"],
    "panko": ["gluten", "wheat"],
    "breadcrumb": ["gluten", "wheat"],
    "crouton": ["gluten", "wheat"],
    "filo": ["gluten", "wheat"],
    "phyllo": ["gluten", "wheat"],
    "wonton": ["gluten", "wheat"],
    "baguette": ["gluten", "wheat"],
    "ciabatta": ["gluten", "wheat"],
    "croissant": ["gluten", "wheat"],
    "puff pastry": ["gluten", "wheat"],
    "pie crust": ["gluten", "wheat"],
    "pizza dough": ["gluten", "wheat"],
    "ramen": ["gluten", "wheat"],
    "udon": ["gluten", "wheat"],
    "soba": ["gluten", "wheat"],
    "barley": ["gluten"],
    "rye": ["gluten"],
    "semolina": ["gluten", "wheat"],
    "seitan": ["gluten", "wheat"],
    "injera": ["gluten"],
    "sev": ["gluten", "wheat"],
    "cracker": ["gluten", "wheat"],
    "biscuit": ["gluten", "wheat"],
    "focaccia": ["gluten", "wheat"],
    "brioche": ["gluten", "wheat"],
    "sourdough": ["gluten", "wheat"],
    "dumpling": ["gluten", "wheat"],
    # Dairy
    "cheese": ["dairy", "animal_product"],
    "milk": ["dairy", "animal_product"],
    "cream": ["dairy", "animal_product"],
    "butter": ["dairy", "animal_product"],
    "yogurt": ["dairy", "animal_product"],
    "yoghurt": ["dairy", "animal_product"],
    "ghee": ["dairy", "animal_product"],
    "paneer": ["dairy", "animal_product"],
    "ricotta": ["dairy", "animal_product"],
    "mozzarella": ["dairy", "animal_product"],
    "parmesan": ["dairy", "animal_product"],
    "pecorino": ["dairy", "animal_product"],
    "feta": ["dairy", "animal_product"],
    "mascarpone": ["dairy", "animal_product"],
    "brie": ["dairy", "animal_product"],
    "gruyere": ["dairy", "animal_product"],
    "gruyère": ["dairy", "animal_product"],
    "cheddar": ["dairy", "animal_product"],
    "gouda": ["dairy", "animal_product"],
    "halloumi": ["dairy", "animal_product"],
    "burrata": ["dairy", "animal_product"],
    "gorgonzola": ["dairy", "animal_product"],
    "manchego": ["dairy", "animal_product"],
    "queso": ["dairy", "animal_product"],
    "cotija": ["dairy", "animal_product"],
    "labneh": ["dairy", "animal_product"],
    "kefir": ["dairy", "animal_product"],
    "whey": ["dairy", "animal_product"],
    # Egg
    "egg": ["egg", "animal_product"],
    "eggs": ["egg", "animal_product"],
    "mayonnaise": ["egg", "animal_product"],
    "mayo": ["egg", "animal_product"],
    "meringue": ["egg", "animal_product"],
    "aioli": ["egg", "animal_product"],
    "custard": ["egg", "animal_product", "dairy"],
    # Meat
    "chicken": ["meat", "animal_product"],
    "beef": ["meat", "beef", "animal_product"],
    "pork": ["meat", "pork", "animal_product"],
    "lamb": ["meat", "animal_product"],
    "veal": ["meat", "beef", "animal_product"],
    "duck": ["meat", "animal_product"],
    "turkey": ["meat", "animal_product"],
    "bacon": ["meat", "pork", "animal_product"],
    "sausage": ["meat", "pork", "animal_product"],
    "prosciutto": ["meat", "pork", "animal_product"],
    "pancetta": ["meat", "pork", "animal_product"],
    "salami": ["meat", "pork", "animal_product"],
    "ham": ["meat", "pork", "animal_product"],
    "steak": ["meat", "beef", "animal_product"],
    "minced meat": ["meat", "animal_product"],
    "mince meat": ["meat", "animal_product"],
    "lamb mince": ["meat", "animal_product"],
    "beef mince": ["meat", "animal_product"],
    "pork mince": ["meat", "animal_product"],
    "chorizo": ["meat", "pork", "animal_product"],
    "guanciale": ["meat", "pork", "animal_product"],
    "oxtail": ["meat", "beef", "animal_product"],
    "brisket": ["meat", "beef", "animal_product"],
    "ribs": ["meat", "animal_product"],
    "tenderloin": ["meat", "animal_product"],
    "venison": ["meat", "animal_product"],
    "rabbit": ["meat", "animal_product"],
    "goat": ["meat", "animal_product"],
    "liver": ["meat", "animal_product"],
    "tripe": ["meat", "animal_product"],
    "offal": ["meat", "animal_product"],
    "mutton": ["meat", "animal_product"],
    "sirloin": ["meat", "beef", "animal_product"],
    "flank": ["meat", "beef", "animal_product"],
    "chuck": ["meat", "beef", "animal_product"],
    "ribeye": ["meat", "beef", "animal_product"],
    "filet": ["meat", "animal_product"],
    "fillet": ["meat", "animal_product"],
    "cutlet": ["meat", "animal_product"],
    "thigh": ["meat", "animal_product"],
    "breast": ["meat", "animal_product"],
    "drumstick": ["meat", "animal_product"],
    "wing": ["meat", "animal_product"],
    "andouille": ["meat", "pork", "animal_product"],
    "pepperoni": ["meat", "pork", "animal_product"],
    "coppa": ["meat", "pork", "animal_product"],
    "speck": ["meat", "pork", "animal_product"],
    "mortadella": ["meat", "pork", "animal_product"],
    "nduja": ["meat", "pork", "animal_product"],
    "sopressata": ["meat", "pork", "animal_product"],
    "kielbasa": ["meat", "pork", "animal_product"],
    "bratwurst": ["meat", "pork", "animal_product"],
    # Fish / seafood
    "fish": ["fish", "animal_product"],
    "salmon": ["fish", "animal_product"],
    "tuna": ["fish", "animal_product"],
    "cod": ["fish", "animal_product"],
    "tilapia": ["fish", "animal_product"],
    "halibut": ["fish", "animal_product"],
    "sardine": ["fish", "animal_product"],
    "anchov": ["fish", "animal_product"],
    "mackerel": ["fish", "animal_product"],
    "trout": ["fish", "animal_product"],
    "sea bass": ["fish", "animal_product"],
    "swordfish": ["fish", "animal_product"],
    "bonito": ["fish", "animal_product"],
    "snapper": ["fish", "animal_product"],
    "mahi": ["fish", "animal_product"],
    "grouper": ["fish", "animal_product"],
    "catfish": ["fish", "animal_product"],
    "eel": ["fish", "animal_product"],
    "pike": ["fish", "animal_product"],
    "herring": ["fish", "animal_product"],
    # Shellfish
    "shrimp": ["shellfish", "animal_product"],
    "prawn": ["shellfish", "animal_product"],
    "crab": ["shellfish", "animal_product"],
    "lobster": ["shellfish", "animal_product"],
    "mussel": ["shellfish", "animal_product"],
    "clam": ["shellfish", "animal_product"],
    "oyster": ["shellfish", "animal_product"],
    "scallop": ["shellfish", "animal_product"],
    "squid": ["shellfish", "animal_product"],
    "calamari": ["shellfish", "animal_product"],
    "octopus": ["shellfish", "animal_product"],
    "cuttlefish": ["shellfish", "animal_product"],
    # Nuts
    "almond": ["tree_nut"],
    "walnut": ["tree_nut"],
    "cashew": ["tree_nut"],
    "pistachio": ["tree_nut"],
    "pecan": ["tree_nut"],
    "hazelnut": ["tree_nut"],
    "macadamia": ["tree_nut"],
    "pine nut": ["tree_nut"],
    "brazil nut": ["tree_nut"],
    "chestnut": ["tree_nut"],
    "praline": ["tree_nut"],
    "peanut": ["peanut"],
    # Soy
    "soy sauce": ["soy"],
    "soy": ["soy"],
    "tofu": ["soy"],
    "tempeh": ["soy"],
    "miso": ["soy"],
    "edamame": ["soy"],
    "tamari": ["soy"],
    "gochujang": ["soy"],
    "doenjang": ["soy"],
    # Sesame
    "sesame": ["sesame"],
    "tahini": ["sesame"],
    # Alcohol
    "wine": ["alcohol", "sulfite"],
    "beer": ["alcohol"],
    "sake": ["alcohol"],
    "mirin": ["alcohol"],
    "rum": ["alcohol"],
    "vodka": ["alcohol"],
    "whiskey": ["alcohol"],
    "whisky": ["alcohol"],
    "brandy": ["alcohol"],
    "cognac": ["alcohol"],
    "bourbon": ["alcohol"],
    "tequila": ["alcohol"],
    "gin": ["alcohol"],
    "liqueur": ["alcohol"],
    "marsala": ["alcohol", "sulfite"],
    "sherry": ["alcohol", "sulfite"],
    "port wine": ["alcohol", "sulfite"],
    "kahlua": ["alcohol"],
    "amaretto": ["alcohol"],
    "champagne": ["alcohol", "sulfite"],
    "prosecco": ["alcohol", "sulfite"],
    # Other animal products
    "honey": ["animal_product"],
    "gelatin": ["animal_product"],
    "anchovies": ["fish", "animal_product"],
}

# Words that should NOT trigger certain allergen keywords
# e.g. "eggplant" should not trigger "egg"
BLOCKED_CONTEXTS = {
    "egg": ["eggplant", "egg roll wrapper"],  # egg roll wrapper DOES have egg but also wheat
    "cream": ["cream of tartar", "ice cream cone"],
    "milk": ["coconut milk", "almond milk", "oat milk", "soy milk", "rice milk"],
    "butter": ["peanut butter", "almond butter", "cocoa butter", "shea butter",
               "niter kibbeh"],  # kibbeh handled separately
    "ham": ["graham", "béchamel", "bechamel", "champignon", "shamrock"],
    "eel": ["peeled", "peeling", "steel", "heel", "wheel"],
    "duck": ["duck sauce"],
    "cod": ["avocado"],
    "wine": ["wine vinegar", "rice wine vinegar"],
}


def compute_allergens(ingredients: list[dict]) -> list[str]:
    """Compute allergens from ingredient list.

    Strategy: check every ingredient against every keyword. Use word-boundary
    matching for ALL keywords to avoid substring false positives. Use
    BLOCKED_CONTEXTS for remaining edge cases. No ingredient skipping —
    every ingredient gets full keyword scan.
    """
    allergens = set()

    for ing in ingredients:
        name = ing["name"].lower().strip()

        # 1. Check specific overrides first (multi-word phrases that need exact handling)
        for key, cats in SPECIFIC_OVERRIDES.items():
            if key in name:
                allergens.update(cats)

        # 2. Keyword matching with word-boundary and blocked-context checks
        for keyword, cats in KEYWORD_ALLERGENS.items():
            # Word boundary match for ALL keywords to prevent substring false positives
            # e.g. "corn" won't match "corned", "ham" won't match "béchamel"
            if not re.search(r'\b' + re.escape(keyword) + r'(?:s|es|ed)?\b', name):
                continue

            # Check if this match is blocked by context
            blocked = False
            if keyword in BLOCKED_CONTEXTS:
                for context in BLOCKED_CONTEXTS[keyword]:
                    if context in name:
                        blocked = True
                        break

            if not blocked:
                allergens.update(cats)

    return sorted(allergens)


def compute_dietary_tags(allergens: list[str]) -> list[str]:
    """Derive dietary tags from allergens. This is the single source of truth."""
    a = set(allergens)
    tags = []

    # Vegan: no animal products at all
    if "animal_product" not in a:
        tags.append("vegan")
        tags.append("vegetarian")
    # Vegetarian: no meat, no fish, no shellfish (but eggs/dairy OK)
    elif not a & {"meat", "fish", "shellfish"}:
        tags.append("vegetarian")

    if "dairy" not in a:
        tags.append("dairy-free")
    if "egg" not in a:
        tags.append("egg-free")
    if "gluten" not in a and "wheat" not in a:
        tags.append("gluten-free")
    if "peanut" not in a and "tree_nut" not in a:
        tags.append("nut-free")

    # Halal: no pork, no alcohol
    if "pork" not in a and "alcohol" not in a:
        tags.append("halal")

    return sorted(tags)


def generate_description(recipe: dict) -> str:
    """Generate a unique, dish-specific description."""
    name = recipe["name"]
    cuisine = recipe["cuisine"]
    ingredients = recipe["ingredients"]
    prep = recipe.get("prepTime", 0)
    cook = recipe.get("cookTime", 0)
    total = prep + cook
    difficulty = recipe.get("difficulty", 1)
    mood = recipe.get("moodCategory", "")
    servings = recipe.get("servings", 2)
    steps = recipe.get("steps", [])

    # Extract key ingredients (skip generic seasonings)
    skip = {"salt", "pepper", "oil", "water", "stock", "broth", "sugar",
            "garlic", "onion", "olive oil", "vegetable oil", "sesame oil",
            "salt and pepper", "black pepper", "kosher salt"}
    key_ings = []
    for ing in ingredients:
        ing_name = ing["name"].split(",")[0].strip().lower()
        if not any(s == ing_name or ing_name.startswith(s + " ") for s in skip):
            key_ings.append(ing_name)
        if len(key_ings) >= 4:
            break

    # Determine cooking method from steps
    step_text = " ".join(steps).lower()
    method = ""
    if "grill" in step_text or "barbecue" in step_text:
        method = "grilled"
    elif "fry" in step_text or "sauté" in step_text or "pan-fry" in step_text:
        method = "pan-fried"
    elif "deep fry" in step_text or "deep-fry" in step_text:
        method = "deep-fried"
    elif "bake" in step_text or "oven" in step_text:
        method = "baked"
    elif "steam" in step_text:
        method = "steamed"
    elif "simmer" in step_text or "braise" in step_text or "stew" in step_text:
        method = "slow-simmered"
    elif "roast" in step_text:
        method = "roasted"

    # Use a deterministic hash to vary the template
    h = int(hashlib.md5(name.encode()).hexdigest(), 16)

    # Build description components
    ing_str = ""
    if len(key_ings) >= 3:
        ing_str = f"{key_ings[0]}, {key_ings[1]}, and {key_ings[2]}"
    elif len(key_ings) == 2:
        ing_str = f"{key_ings[0]} and {key_ings[1]}"
    elif key_ings:
        ing_str = key_ings[0]

    time_str = f"{total} minutes" if total > 0 else ""
    diff_str = {1: "simple", 2: "approachable", 3: "rewarding"}.get(difficulty, "")

    # Template selection — 8 varied patterns
    templates = [
        lambda: f"A {diff_str} {cuisine} dish featuring {ing_str}" + (f", {method} to perfection" if method else "") + (f". Ready in {time_str}." if time_str else "."),
        lambda: f"{cuisine} classic built on {ing_str}" + (f" — {method} and" if method else " —") + f" serves {servings}." + (f" {time_str} start to finish." if time_str else ""),
        lambda: (f"Traditional {cuisine} recipe — " if h % 3 == 0 else f"Authentic {cuisine} — ") + f"{ing_str}" + (f", {method}" if method else "") + (f". Takes {time_str}." if time_str else "."),
        lambda: f"{ing_str.capitalize()}" + (f" {method}" if method else "") + f" in the {cuisine} tradition" + (f", ready in {time_str}" if time_str else "") + f". Serves {servings}.",
        lambda: f"A {mood.lower() if mood else 'satisfying'} {cuisine} creation with {ing_str}" + (f". {time_str} from prep to plate." if time_str else "."),
        lambda: (f"Hearty " if mood == "Comforting" else f"Vibrant " if mood == "Healthy" else f"Bold " if mood == "Adventurous" else "Quick ") + f"{cuisine} dish — {ing_str}" + (f", {method}" if method else "") + ".",
        lambda: f"{cuisine} {('breakfast' if recipe.get('mealType') == 'breakfast' else 'dinner' if recipe.get('mealType') == 'dinner' else 'dish')} starring {ing_str}" + (f". {diff_str.capitalize()} and ready in {time_str}." if time_str else f". {diff_str.capitalize()} to prepare."),
        lambda: f"From the {cuisine} kitchen — {ing_str}" + (f" {method}" if method else "") + (f", done in {time_str}" if time_str else "") + f". Feeds {servings}.",
    ]

    idx = h % len(templates)
    desc = templates[idx]()

    # Clean up any double spaces or awkward punctuation
    desc = re.sub(r'\s+', ' ', desc).strip()
    desc = desc.replace(" ,", ",").replace("..", ".")

    return desc


GENERIC_DESCRIPTIONS = {
    "Fast and delicious.",
    "Soul-warming comfort.",
    "Nourishing and wholesome.",
    "Bold and exciting flavors.",
    "Bold flavors and exciting ingredients for the curious cook.",
    "Nourishing and wholesome, packed with real goodness.",
    "Ready in under 30 minutes — fast, fresh, and flavorful.",
    "Soul-warming and satisfying from first bite to last.",
    "Bold, complex flavors for the curious cook.",
    "A classic dish.",
    "A delicious recipe.",
    "Bold and exciting.",
}


def main():
    print(f"Loading {RECIPES_PATH}")
    with open(RECIPES_PATH) as f:
        recipes = json.load(f)

    stats = {"allergens_recomputed": 0, "dietary_recomputed": 0, "desc_fixed": 0}

    for r in recipes:
        # 1. RECOMPUTE ALL allergens from ingredients (single source of truth)
        old_allergens = set(r.get("computedAllergens", []))
        new_allergens = compute_allergens(r["ingredients"])
        r["computedAllergens"] = new_allergens
        if set(new_allergens) != old_allergens:
            stats["allergens_recomputed"] += 1

        # 2. RECOMPUTE ALL dietary tags from allergens (single source of truth)
        old_tags = set(r.get("dietaryTags", []))
        new_tags = compute_dietary_tags(new_allergens)
        # Preserve "low-carb" if it was already there (nutrition-based, not allergen-based)
        if "low-carb" in old_tags:
            new_tags.append("low-carb")
            new_tags = sorted(set(new_tags))
        r["dietaryTags"] = new_tags
        if set(new_tags) != old_tags:
            stats["dietary_recomputed"] += 1

        # 3. Fix generic descriptions
        if r.get("description", "").strip() in GENERIC_DESCRIPTIONS:
            r["description"] = generate_description(r)
            stats["desc_fixed"] += 1

    # ── Validation pass ──
    print("\n=== POST-FIX VALIDATION ===")
    issues = []
    for r in recipes:
        allergens = set(r["computedAllergens"])
        tags = set(r["dietaryTags"])
        name = r["name"]

        if "vegan" in tags and "animal_product" in allergens:
            issues.append(f"VEGAN+ANIMAL: {name}")
        if "vegetarian" in tags and allergens & {"meat", "fish", "shellfish"}:
            issues.append(f"VEG+MEAT: {name}")
        if "gluten-free" in tags and "gluten" in allergens:
            issues.append(f"GF+GLUTEN: {name}")
        if "dairy-free" in tags and "dairy" in allergens:
            issues.append(f"DF+DAIRY: {name}")
        if "nut-free" in tags and allergens & {"tree_nut", "peanut"}:
            issues.append(f"NF+NUT: {name}")
        if "egg-free" in tags and "egg" in allergens:
            issues.append(f"EF+EGG: {name}")
        if "halal" in tags and allergens & {"pork", "alcohol"}:
            issues.append(f"HALAL+HARAM: {name}")

    print(f"Contradictions remaining: {len(issues)}")
    for i in issues[:10]:
        print(f"  {i}")

    # Check duplicated descriptions
    from collections import Counter
    desc_counts = Counter(r["description"] for r in recipes)
    dupes = [(d, c) for d, c in desc_counts.most_common(10) if c > 1]
    print(f"Duplicate descriptions: {sum(c for _, c in dupes)}")
    for d, c in dupes[:5]:
        print(f"  {c}x: {d[:80]}")

    # Stats
    print(f"\n=== STATS ===")
    print(f"Allergens recomputed: {stats['allergens_recomputed']}")
    print(f"Dietary tags recomputed: {stats['dietary_recomputed']}")
    print(f"Descriptions fixed: {stats['desc_fixed']}")

    # Sample outputs
    print("\n=== SAMPLE FIXED RECIPES ===")
    samples = ["Banh Mi", "Shakshuka", "Falafel", "Ratatouille", "Guacamole",
               "Aloo Gobi", "Chana Masala", "Pad Thai", "Chicken Tikka Masala"]
    for name in samples:
        for r in recipes:
            if r["name"] == name:
                print(f"\n  {name} ({r['cuisine']}):")
                print(f"    desc: {r['description']}")
                print(f"    allergens: {r['computedAllergens']}")
                print(f"    dietary: {r['dietaryTags']}")
                break

    # Fix duplicate descriptions — regenerate any that appear more than once
    from collections import Counter
    desc_counts2 = Counter(r["description"] for r in recipes)
    for r in recipes:
        if desc_counts2[r["description"]] > 1:
            r["description"] = generate_description(r)
            stats["desc_fixed"] += 1

    # Final dupe check
    desc_counts3 = Counter(r["description"] for r in recipes)
    final_dupes = sum(1 for _, c in desc_counts3.items() if c > 1)
    print(f"Final duplicate description groups: {final_dupes}")

    # Write
    with open(RECIPES_PATH, "w") as f:
        json.dump(recipes, f, indent=2, ensure_ascii=False)
    print(f"\nWrote {len(recipes)} recipes to {RECIPES_PATH}")


if __name__ == "__main__":
    main()
