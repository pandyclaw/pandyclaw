#!/usr/bin/env python3
"""
Fix remaining 39 broken recipe images using the Pexels API as primary
source (Unsplash rate-limited). Pexels has excellent food photography
and a generous API quota.

License: Pexels photos are free to use, no attribution required
(but we'll store photographer info anyway for best practice).
"""

import json
import time
import re
import urllib.parse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RECIPES_PATH = ROOT / "MealSwipe/MealSwipe/Resources/recipes.json"

PEXELS_KEY = "H6chT3vE1DCkkMXlb5BfAppnIjVokV98QJXfAV0nu3e3xpmVEiTdIK5N"


def search_pexels(query: str):
    params = urllib.parse.urlencode({
        "query": query,
        "per_page": "1",
        "orientation": "landscape",
    })
    url = f"https://api.pexels.com/v1/search?{params}"
    try:
        req = urllib.request.Request(url, headers={
            "Authorization": PEXELS_KEY,
            "User-Agent": "MealSwipe/1.0",
        })
        with urllib.request.urlopen(req, timeout=10) as resp:
            data = json.loads(resp.read())
    except Exception as e:
        print(f"    pexels error: {e}")
        return None
    photos = data.get("photos", [])
    if not photos:
        return None
    first = photos[0]
    return {
        "imageURL": first["src"]["large"],  # 940px wide, good quality
        "photographerName": first["photographer"],
        "photographerURL": first["photographer_url"],
    }


def build_queries(recipe):
    """Generate progressively broader search queries."""
    name = recipe.get("name", "")
    cuisine = recipe.get("cuisine", "")
    description = recipe.get("description", "")
    meal_type = recipe.get("mealType", "dinner")
    tags = recipe.get("tags", [])

    queries = []

    # 1. English part of name + food
    english = re.sub(r'[^\x00-\x7F]+', '', name).strip()
    if english:
        queries.append(f"{english} food")

    # 2. Key food words from name + description
    food_words = []
    text = f"{name} {description}".lower()
    for w in ["chicken", "beef", "pork", "lamb", "fish", "shrimp", "tofu",
              "rice", "pasta", "bread", "soup", "stew", "salad", "cake",
              "cookie", "pie", "curry", "noodle", "dumpling", "pancake",
              "oxtail", "mushroom", "bean", "lentil", "potato", "egg",
              "cheese", "cream", "chocolate", "fruit", "vegetable",
              "fritter", "fried", "grilled", "roasted", "baked",
              "pigeon", "duck", "sweet", "dessert", "spinach", "kale",
              "squash", "pepper", "chili", "sausage", "meatball",
              "crepe", "flatbread", "corn", "coconut", "almond"]:
        if w in text:
            food_words.append(w)
    if food_words:
        queries.append(f"{cuisine} {' '.join(food_words[:3])}")
        queries.append(f"{' '.join(food_words[:2])} dish")

    # 3. Cuisine + meal type
    queries.append(f"{cuisine} {meal_type} food")

    # 4. Cuisine + "traditional dish"
    queries.append(f"{cuisine} traditional dish")

    # 5. Just meal type
    queries.append(f"homemade {meal_type}")

    return queries


def main():
    with open(RECIPES_PATH) as f:
        recipes = json.load(f)

    broken = [
        r for r in recipes
        if (r.get("resolvedImageURL") or "").startswith("https://source.unsplash.com")
           or r.get("resolvedImageURL") is None
    ]
    # Only fix the ones that are actually source.unsplash.com broken
    broken = [r for r in recipes if (r.get("resolvedImageURL") or "").startswith("https://source.unsplash.com")]

    print(f"Broken recipes: {len(broken)}")

    fixed = 0
    still_broken = []

    for i, recipe in enumerate(broken, 1):
        queries = build_queries(recipe)
        print(f"[{i}/{len(broken)}] {recipe['name']}")
        found = False

        for q in queries:
            meta = search_pexels(q)
            time.sleep(0.3)  # Pexels allows 200 req/min
            if meta:
                recipe["resolvedImageURL"] = meta["imageURL"]
                recipe["photographerName"] = meta["photographerName"]
                recipe["photographerURL"] = meta["photographerURL"]
                recipe["unsplashDownloadLocation"] = None
                fixed += 1
                found = True
                print(f"  -> found: {q!r}")
                break

        if not found:
            still_broken.append(recipe["name"])
            print(f"  -> STILL BROKEN")

    # Atomic write
    tmp = RECIPES_PATH.with_suffix(".json.tmp")
    with open(tmp, "w") as f:
        json.dump(recipes, f, indent=2, ensure_ascii=False)
    tmp.replace(RECIPES_PATH)

    print(f"\nFixed: {fixed}")
    print(f"Still broken: {len(still_broken)}")
    for name in still_broken:
        print(f"  {name}")


if __name__ == "__main__":
    main()
