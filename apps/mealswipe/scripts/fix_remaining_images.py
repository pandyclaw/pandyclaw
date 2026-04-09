#!/usr/bin/env python3
"""
Fix remaining broken recipe images by trying broader English search
queries on Unsplash. The previous pass failed on 39 recipes whose
unsplashQuery used niche regional dish names that Unsplash has no
photos for (Rfissa, Kaab El Ghazal, Makouda, etc.).

Strategy:
1. Try the recipe's description keywords instead of the dish name
2. Try generic food category terms ("moroccan soup", "german bread")
3. Try two different Unsplash API keys (user has two apps)
"""

import json
import time
import re
import urllib.parse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RECIPES_PATH = ROOT / "MealSwipe/MealSwipe/Resources/recipes.json"

# Two Unsplash API keys from the user's developer apps
API_KEYS = [
    "3UH4HcRDMDxpbnSxzkQEXWPFVUFprNXmD-iPO0-T5qw",
    "HY3zGqg6Woqkk3KJgCrwq8wbB73mZ30Xe0RWjGYniok",
]
key_idx = 0


def search_unsplash(query: str):
    global key_idx
    key = API_KEYS[key_idx % len(API_KEYS)]
    key_idx += 1
    params = urllib.parse.urlencode({
        "query": query,
        "per_page": "1",
        "orientation": "landscape",
        "client_id": key,
    })
    url = f"https://api.unsplash.com/search/photos?{params}"
    try:
        req = urllib.request.Request(url, headers={"Accept-Version": "v1"})
        with urllib.request.urlopen(req, timeout=10) as resp:
            data = json.loads(resp.read())
    except Exception as e:
        return None
    results = data.get("results", [])
    if not results:
        return None
    first = results[0]
    return {
        "imageURL": first["urls"]["regular"],
        "photographerName": first["user"]["name"],
        "photographerURL": first["user"]["links"]["html"] + "?utm_source=mealswipe&utm_medium=referral",
        "downloadLocation": first["links"]["download_location"],
    }


def build_fallback_queries(recipe):
    """Generate progressively broader search queries for a recipe."""
    name = recipe.get("name", "")
    cuisine = recipe.get("cuisine", "")
    description = recipe.get("description", "")
    tags = recipe.get("tags", [])
    meal_type = recipe.get("mealType", "dinner")

    queries = []

    # 1. Original unsplashQuery (already failed, but try with alt key)
    orig = recipe.get("unsplashQuery", "")
    if orig:
        queries.append(orig)

    # 2. Just the English part of the name + "food"
    # Strip non-ASCII characters to get the English descriptor
    english_name = re.sub(r'[^\x00-\x7F]+', '', name).strip()
    if english_name and english_name != name:
        queries.append(f"{english_name} food")

    # 3. Cuisine + key food words from description
    food_words = []
    for w in ["chicken", "beef", "pork", "lamb", "fish", "shrimp", "tofu",
              "rice", "pasta", "bread", "soup", "stew", "salad", "cake",
              "cookie", "pie", "curry", "noodle", "dumpling", "pancake",
              "oxtail", "mushroom", "bean", "lentil", "potato", "egg",
              "cheese", "cream", "chocolate", "fruit", "vegetable"]:
        if w in description.lower() or w in name.lower():
            food_words.append(w)
    if food_words:
        queries.append(f"{cuisine} {' '.join(food_words[:3])} dish")

    # 4. Cuisine + meal type
    queries.append(f"{cuisine} {meal_type} food plated")

    # 5. Just cuisine + "traditional food"
    queries.append(f"{cuisine} traditional food")

    # 6. Generic meal type
    queries.append(f"{meal_type} food photography")

    return queries


def main():
    with open(RECIPES_PATH) as f:
        recipes = json.load(f)

    broken = [
        r for r in recipes
        if (r.get("resolvedImageURL") or "").startswith("https://source.unsplash.com")
    ]
    print(f"Broken recipes to fix: {len(broken)}")

    fixed = 0
    still_broken = []

    for i, recipe in enumerate(broken, 1):
        queries = build_fallback_queries(recipe)
        print(f"[{i}/{len(broken)}] {recipe['name']}")
        found = False

        for q in queries:
            meta = search_unsplash(q)
            time.sleep(0.6)
            if meta:
                recipe["resolvedImageURL"] = meta["imageURL"]
                recipe["photographerName"] = meta["photographerName"]
                recipe["photographerURL"] = meta["photographerURL"]
                recipe["unsplashDownloadLocation"] = meta["downloadLocation"]
                fixed += 1
                found = True
                print(f"  -> found via: {q!r}")
                break

        if not found:
            still_broken.append(recipe["name"])
            print(f"  -> STILL BROKEN after {len(queries)} queries")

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
