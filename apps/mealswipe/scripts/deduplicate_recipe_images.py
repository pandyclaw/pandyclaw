#!/usr/bin/env python3
"""
Deduplicate recipe images in recipes.json by re-fetching from Pexels.

Finds all resolvedImageURL values shared by multiple recipes, keeps the first
recipe's image, and re-fetches unique images for the rest via the Pexels API.
"""

import json
import os
import sys
import time
import urllib.request
import urllib.parse
import urllib.error
from collections import defaultdict
from pathlib import Path

RECIPES_PATH = Path(__file__).resolve().parent.parent / "MealSwipe" / "MealSwipe" / "Resources" / "recipes.json"
PEXELS_API_KEY = "H6chT3vE1DCkkMXlb5BfAppnIjVokV98QJXfAV0nu3e3xpmVEiTdIK5N"
THROTTLE_SECONDS = 1.0

# Stats
stats = {"refetched": 0, "fallback_unsplash": 0, "fallback_cuisine": 0, "fallback_generic": 0, "failed": 0}


def pexels_search(query: str, per_page: int = 5) -> list[dict]:
    """Search Pexels and return list of photo dicts."""
    url = "https://api.pexels.com/v1/search?" + urllib.parse.urlencode(
        {"query": query, "per_page": per_page}
    )
    req = urllib.request.Request(url, headers={
        "Authorization": PEXELS_API_KEY,
        "User-Agent": "MealSwipe/1.0",
    })
    try:
        with urllib.request.urlopen(req, timeout=15) as resp:
            data = json.loads(resp.read())
            return data.get("photos", [])
    except urllib.error.HTTPError as e:
        print(f"  HTTP {e.code} for query: {query}")
        if e.code == 429:
            print("  Rate limited — waiting 30s")
            time.sleep(30)
        return []
    except Exception as e:
        print(f"  Error: {e}")
        return []


def pick_unique_photo(photos: list[dict], used_urls: set) -> dict | None:
    """Pick the first photo whose large URL isn't already used."""
    for p in photos:
        url = p.get("src", {}).get("large", "")
        if url and url not in used_urls:
            return p
    return None


def fetch_unique_image(recipe: dict, used_urls: set) -> dict | None:
    """Try multiple query strategies to find a unique Pexels image."""
    strategies = []

    # Strategy 1: recipe name + food
    strategies.append((recipe["name"] + " food", "name"))

    # Strategy 2: unsplashQuery + dish
    uq = recipe.get("unsplashQuery", "")
    if uq:
        strategies.append((uq + " dish", "unsplash"))

    # Strategy 3: cuisine + mealType + food plated
    cuisine = recipe.get("cuisine", "")
    meal_type = recipe.get("mealType", "")
    if cuisine or meal_type:
        strategies.append((f"{cuisine} {meal_type} food plated".strip(), "cuisine"))

    # Strategy 4: generic last resort
    strategies.append(("homemade meal plated", "generic"))

    for query, label in strategies:
        photos = pexels_search(query, per_page=5)
        time.sleep(THROTTLE_SECONDS)
        photo = pick_unique_photo(photos, used_urls)
        if photo:
            if label == "unsplash":
                stats["fallback_unsplash"] += 1
            elif label == "cuisine":
                stats["fallback_cuisine"] += 1
            elif label == "generic":
                stats["fallback_generic"] += 1
            return photo

    return None


def main():
    print(f"Loading {RECIPES_PATH}")
    with open(RECIPES_PATH) as f:
        recipes = json.load(f)

    print(f"Total recipes: {len(recipes)}")

    # Build URL -> list of recipe indices
    url_to_indices: dict[str, list[int]] = defaultdict(list)
    for i, r in enumerate(recipes):
        url = r.get("resolvedImageURL", "")
        if url:
            url_to_indices[url].append(i)

    # Collect all used URLs (start with every current URL)
    used_urls: set[str] = set()
    for r in recipes:
        url = r.get("resolvedImageURL", "")
        if url:
            used_urls.add(url)

    # Find duplicate groups
    dup_groups = {url: indices for url, indices in url_to_indices.items() if len(indices) > 1}
    print(f"Duplicate URL groups: {len(dup_groups)}")

    # For each group, keep the first recipe's image, re-fetch for the rest
    to_fix: list[int] = []
    for url, indices in dup_groups.items():
        # Keep first, fix rest
        to_fix.extend(indices[1:])

    print(f"Recipes needing re-fetch: {len(to_fix)}")

    for count, idx in enumerate(to_fix, 1):
        recipe = recipes[idx]
        print(f"[{count}/{len(to_fix)}] {recipe['name'][:60]}...", end=" ", flush=True)

        photo = fetch_unique_image(recipe, used_urls)
        if photo:
            new_url = photo["src"]["large"]
            used_urls.add(new_url)
            recipes[idx]["resolvedImageURL"] = new_url
            recipes[idx]["photographerName"] = photo.get("photographer", "")
            recipes[idx]["photographerURL"] = photo.get("photographer_url", "")
            stats["refetched"] += 1
            print(f"OK")
        else:
            stats["failed"] += 1
            print(f"FAILED (no unique image found)")

    # Verify uniqueness
    final_urls = [r.get("resolvedImageURL", "") for r in recipes]
    final_unique = len(set(u for u in final_urls if u))
    final_with_url = len([u for u in final_urls if u])
    remaining_dups = final_with_url - final_unique

    print(f"\n--- Results ---")
    print(f"Re-fetched: {stats['refetched']}")
    print(f"  - via unsplashQuery fallback: {stats['fallback_unsplash']}")
    print(f"  - via cuisine fallback: {stats['fallback_cuisine']}")
    print(f"  - via generic fallback: {stats['fallback_generic']}")
    print(f"Failed: {stats['failed']}")
    print(f"Final unique URLs: {final_unique}")
    print(f"Remaining duplicates: {remaining_dups}")

    # Atomic write
    tmp_path = str(RECIPES_PATH) + ".tmp"
    with open(tmp_path, "w") as f:
        json.dump(recipes, f, indent=2, ensure_ascii=False)
        f.write("\n")
    os.replace(tmp_path, RECIPES_PATH)
    print(f"Written to {RECIPES_PATH}")


if __name__ == "__main__":
    main()
