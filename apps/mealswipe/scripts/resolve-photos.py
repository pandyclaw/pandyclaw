#!/usr/bin/env python3
"""
Resolve real Unsplash/Pexels photos for expansion recipes.
Searches Unsplash first (priority), falls back to Pexels.

Uses the existing API keys from secrets.json.
Free tier: Unsplash 50 req/hr, Pexels 200 req/hr.
"""

import json
import os
import sys
import time
import urllib.request
import urllib.parse
import logging

# --- Config ---
with open(os.path.expanduser("~/.openclaw/secrets.json")) as f:
    secrets = json.load(f)

UNSPLASH_KEY = secrets["Unsplash_Access_Key"]
PEXELS_KEY = secrets["Pexel_API"]
EXPANSION_PATH = "/Users/pandy/PandyClaw/apps/mealswipe/expansion-recipes/all-expansion-recipes.json"
OUTPUT_PATH = "/Users/pandy/PandyClaw/apps/mealswipe/expansion-recipes/all-expansion-recipes.json"
PROGRESS_PATH = "/Users/pandy/PandyClaw/apps/mealswipe/expansion-recipes/photo-resolve-progress.json"
LOG_PATH = "/Users/pandy/PandyClaw/apps/mealswipe/expansion-recipes/photo-resolve.log"

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(message)s",
    handlers=[
        logging.FileHandler(LOG_PATH),
        logging.StreamHandler(sys.stdout),
    ],
)
log = logging.getLogger(__name__)


def search_unsplash(query: str) -> str | None:
    """Search Unsplash for a food photo. Returns the image URL or None."""
    encoded = urllib.parse.quote(query)
    url = f"https://api.unsplash.com/search/photos?query={encoded}&per_page=1&orientation=squarish&content_filter=high"
    req = urllib.request.Request(url)
    req.add_header("Authorization", f"Client-ID {UNSPLASH_KEY}")
    req.add_header("Accept-Version", "v1")
    try:
        resp = urllib.request.urlopen(req, timeout=10)
        data = json.loads(resp.read())
        results = data.get("results", [])
        if results:
            # Use the regular size (1080w) — good balance of quality vs size
            return results[0]["urls"].get("regular") or results[0]["urls"].get("small")
    except Exception as e:
        log.debug(f"Unsplash failed for '{query}': {e}")
    return None


def search_pexels(query: str) -> str | None:
    """Search Pexels for a food photo. Returns the image URL or None."""
    encoded = urllib.parse.quote(query)
    url = f"https://api.pexels.com/v1/search?query={encoded}&per_page=1&orientation=square"
    req = urllib.request.Request(url)
    req.add_header("Authorization", PEXELS_KEY)
    try:
        resp = urllib.request.urlopen(req, timeout=10)
        data = json.loads(resp.read())
        photos = data.get("photos", [])
        if photos:
            return photos[0]["src"].get("large") or photos[0]["src"].get("medium")
    except Exception as e:
        log.debug(f"Pexels failed for '{query}': {e}")
    return None


def build_query(recipe: dict) -> str:
    """Build a search query from the recipe name and cuisine."""
    name = recipe["name"]
    cuisine = recipe["cuisine"]
    # Use dish name + cuisine for specificity
    return f"{name} {cuisine} food"


def load_progress() -> set:
    if os.path.exists(PROGRESS_PATH):
        with open(PROGRESS_PATH) as f:
            return set(json.load(f))
    return set()


def save_progress(done: set):
    with open(PROGRESS_PATH, "w") as f:
        json.dump(list(done), f)


def main():
    with open(EXPANSION_PATH) as f:
        recipes = json.load(f)

    done = load_progress()
    remaining = [r for r in recipes if r["id"] not in done and not r.get("resolvedImageURL")]

    log.info(f"Total: {len(recipes)} | Already resolved: {len(done)} | Remaining: {len(remaining)}")

    unsplash_found = 0
    pexels_found = 0
    not_found = 0
    recipe_map = {r["id"]: r for r in recipes}

    for i, recipe in enumerate(remaining):
        rid = recipe["id"]
        name = recipe["name"]
        query = build_query(recipe)

        log.info(f"[{len(done)+1}/{len(recipes)}] {name}")

        # Try Unsplash first
        url = search_unsplash(query)
        if url:
            recipe_map[rid]["resolvedImageURL"] = url
            unsplash_found += 1
            log.info(f"  Unsplash: found")
        else:
            # Try with just the dish name
            url = search_unsplash(recipe["name"])
            if url:
                recipe_map[rid]["resolvedImageURL"] = url
                unsplash_found += 1
                log.info(f"  Unsplash (name only): found")
            else:
                # Fall back to Pexels
                url = search_pexels(query)
                if url:
                    recipe_map[rid]["resolvedImageURL"] = url
                    pexels_found += 1
                    log.info(f"  Pexels: found")
                else:
                    url = search_pexels(recipe["name"])
                    if url:
                        recipe_map[rid]["resolvedImageURL"] = url
                        pexels_found += 1
                        log.info(f"  Pexels (name only): found")
                    else:
                        not_found += 1
                        log.warning(f"  No photo found")

        done.add(rid)

        # Save progress every 10 recipes
        if len(done) % 10 == 0:
            save_progress(done)
            updated = list(recipe_map.values())
            with open(OUTPUT_PATH, "w") as f:
                json.dump(updated, f, indent=2)

        # Rate limiting — Unsplash is 50/hr, be conservative
        time.sleep(3)

        if (i + 1) % 50 == 0:
            log.info(f"")
            log.info(f"=== CHECKPOINT: {len(done)}/{len(recipes)} ===")
            log.info(f"  Unsplash: {unsplash_found} | Pexels: {pexels_found} | Not found: {not_found}")
            log.info(f"")

    # Final save
    save_progress(done)
    updated = list(recipe_map.values())
    with open(OUTPUT_PATH, "w") as f:
        json.dump(updated, f, indent=2)

    log.info(f"")
    log.info(f"=== COMPLETE ===")
    log.info(f"  Unsplash: {unsplash_found}")
    log.info(f"  Pexels: {pexels_found}")
    log.info(f"  Not found: {not_found}")
    log.info(f"  Total resolved: {unsplash_found + pexels_found}/{len(remaining)}")


if __name__ == "__main__":
    main()
