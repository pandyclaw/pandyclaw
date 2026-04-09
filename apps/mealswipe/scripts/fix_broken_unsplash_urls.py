#!/usr/bin/env python3
"""
Replace the 64 defunct source.unsplash.com URLs in recipes.json with
real Unsplash Search API results. The Source API was shut down so
these recipes currently show broken/placeholder images.

For each affected recipe:
  1. Query Unsplash Search API with recipe.unsplashQuery
  2. Take the first landscape result
  3. Update resolvedImageURL, photographerName, photographerURL,
     unsplashDownloadLocation

Rate-limited: 1 request per second to stay under Unsplash's 50/hour
demo key limit while we fix ~64 recipes.

Idempotent — re-running only touches recipes still pointing at the
broken domain.
"""

import json
import time
import urllib.parse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RECIPES_PATH = ROOT / "MealSwipe/MealSwipe/Resources/recipes.json"

# Read the key from Config.swift so we don't ever commit it twice
CONFIG_SWIFT = ROOT / "MealSwipe/MealSwipe/ViewModels/Config.swift"
CLIENT_ID = ""
with open(CONFIG_SWIFT) as f:
    for line in f:
        if "unsplashAccessKey" in line and '"' in line:
            CLIENT_ID = line.split('"')[1]
            break

if not CLIENT_ID:
    raise SystemExit("Could not find Unsplash access key in Config.swift")


def search(query: str):
    params = urllib.parse.urlencode({
        "query": query,
        "per_page": "1",
        "orientation": "landscape",
        "client_id": CLIENT_ID,
    })
    url = f"https://api.unsplash.com/search/photos?{params}"
    try:
        req = urllib.request.Request(url, headers={"Accept-Version": "v1"})
        with urllib.request.urlopen(req, timeout=10) as resp:
            data = json.loads(resp.read())
    except Exception as e:
        print(f"  error: {e}")
        return None
    results = data.get("results", [])
    if not results:
        return None
    first = results[0]
    return {
        "imageURL": first["urls"]["regular"],   # 1080w — matches the Swift loader's expectation
        "photographerName": first["user"]["name"],
        "photographerURL": first["user"]["links"]["html"] + "?utm_source=mealswipe&utm_medium=referral",
        "downloadLocation": first["links"]["download_location"],
    }


def main():
    with open(RECIPES_PATH) as f:
        recipes = json.load(f)

    affected = [
        r for r in recipes
        if (r.get("resolvedImageURL") or "").startswith("https://source.unsplash.com")
    ]
    print(f"Found {len(affected)} recipes with broken source.unsplash.com URLs")
    if not affected:
        return

    fixed = 0
    failed = []

    for i, recipe in enumerate(affected, 1):
        query = (recipe.get("unsplashQuery") or recipe.get("name") or "").strip()
        if not query:
            failed.append((recipe["id"], recipe["name"], "no query"))
            continue

        print(f"[{i}/{len(affected)}] {recipe['name']} — query: {query!r}")
        meta = search(query)

        if meta is None:
            # Fallback: try just the recipe name
            name_query = recipe["name"]
            if name_query != query:
                print(f"  retry with: {name_query!r}")
                time.sleep(1.0)
                meta = search(name_query)

        if meta is None:
            failed.append((recipe["id"], recipe["name"], "no results"))
            print(f"  → no results")
        else:
            recipe["resolvedImageURL"] = meta["imageURL"]
            recipe["photographerName"] = meta["photographerName"]
            recipe["photographerURL"] = meta["photographerURL"]
            recipe["unsplashDownloadLocation"] = meta["downloadLocation"]
            fixed += 1
            print(f"  ✓ {meta['imageURL'][:80]}")

        time.sleep(1.0)  # rate limit

    # Atomic write
    tmp = RECIPES_PATH.with_suffix(".json.tmp")
    with open(tmp, "w") as f:
        json.dump(recipes, f, indent=2, ensure_ascii=False)
    tmp.replace(RECIPES_PATH)

    print(f"\nFixed: {fixed}")
    print(f"Failed: {len(failed)}")
    for rid, name, reason in failed:
        print(f"  {rid}  {name}  ({reason})")


if __name__ == "__main__":
    main()
