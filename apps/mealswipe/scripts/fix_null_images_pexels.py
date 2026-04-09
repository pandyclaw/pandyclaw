#!/usr/bin/env python3
"""
Fetch Pexels images for the 500 new recipes that shipped with
resolvedImageURL: null. Uses the recipe's unsplashQuery as the
search term (it's already a good English food description).

Pexels allows 200 requests/minute so we can batch this aggressively.
"""

import json
import time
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
        return None
    photos = data.get("photos", [])
    if not photos:
        return None
    first = photos[0]
    return {
        "imageURL": first["src"]["large"],
        "photographerName": first["photographer"],
        "photographerURL": first["photographer_url"],
    }


def main():
    with open(RECIPES_PATH) as f:
        recipes = json.load(f)

    null_image = [r for r in recipes if r.get("resolvedImageURL") is None]
    print(f"Recipes with null images: {len(null_image)}")

    fixed = 0
    failed = []

    for i, recipe in enumerate(null_image, 1):
        query = recipe.get("unsplashQuery") or recipe.get("name", "")
        if i % 50 == 0:
            print(f"  [{i}/{len(null_image)}] ...")

        meta = search_pexels(query)
        if meta is None:
            # Fallback: just the recipe name
            meta = search_pexels(recipe["name"] + " food")
            time.sleep(0.35)

        if meta:
            recipe["resolvedImageURL"] = meta["imageURL"]
            recipe["photographerName"] = meta["photographerName"]
            recipe["photographerURL"] = meta["photographerURL"]
            fixed += 1
        else:
            failed.append(recipe["name"])

        time.sleep(0.35)

    tmp = RECIPES_PATH.with_suffix(".json.tmp")
    with open(tmp, "w") as f:
        json.dump(recipes, f, indent=2, ensure_ascii=False)
    tmp.replace(RECIPES_PATH)

    print(f"\nFixed: {fixed}")
    print(f"Failed: {len(failed)}")
    for name in failed[:20]:
        print(f"  {name}")


if __name__ == "__main__":
    main()
