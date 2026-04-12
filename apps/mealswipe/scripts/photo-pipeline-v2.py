#!/usr/bin/env python3
"""
Photo pipeline v2 — multi-key Unsplash + aggressive search + GPT audit.

For each recipe:
  1. Try Unsplash with 5 different query strategies (rotating keys)
  2. Try Pexels with 3 query strategies
  3. For each candidate, GPT-4o-mini vision audit (relaxed)
  4. First photo that passes audit → accepted
  5. If all fail → AI fallback

With 5 Unsplash keys: 250 req/hr Unsplash + 200 req/hr Pexels
"""

import json
import os
import sys
import time
import urllib.request
import urllib.parse
import ssl
import logging
from itertools import cycle
from openai import OpenAI

# --- Config ---
with open(os.path.expanduser("~/.openclaw/secrets.json")) as f:
    secrets = json.load(f)

OPENAI_KEY = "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"
UNSPLASH_KEYS = secrets.get("Unsplash_Keys", [secrets.get("Unsplash_Access_Key", "")])
PEXELS_KEY = secrets["Pexel_API"]

RECIPES_PATH = "/Users/pandy/PandyClaw/apps/mealswipe/MealSwipe/MealSwipe/Resources/recipes.json"
EXPANSION_PATH = "/Users/pandy/PandyClaw/apps/mealswipe/expansion-recipes/all-expansion-recipes.json"
AI_PHOTOS_DIR = "/Users/pandy/PandyClaw/apps/mealswipe/generated-photos"
OUTPUT_DIR = "/Users/pandy/PandyClaw/apps/mealswipe/photo-pipeline-v2"
PROGRESS_PATH = os.path.join(OUTPUT_DIR, "progress.json")
LOG_PATH = os.path.join(OUTPUT_DIR, "pipeline.log")

os.makedirs(OUTPUT_DIR, exist_ok=True)

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s %(levelname)s %(message)s",
    handlers=[logging.FileHandler(LOG_PATH), logging.StreamHandler(sys.stdout)],
)
log = logging.getLogger(__name__)

client = OpenAI(api_key=OPENAI_KEY)
unsplash_key_cycle = cycle(UNSPLASH_KEYS)
unsplash_call_count = 0

ctx = ssl.create_default_context()
ctx.check_hostname = False
ctx.verify_mode = ssl.CERT_NONE

# Rate limiting
UNSPLASH_DELAY = 3600 / (len(UNSPLASH_KEYS) * 48)  # stay under 50/hr per key
PEXELS_DELAY = 3600 / 180  # stay under 200/hr


def audit_photo(name: str, cuisine: str, url: str) -> bool:
    """GPT-4o-mini vision: does this photo match the dish? Relaxed."""
    try:
        resp = client.chat.completions.create(
            model="gpt-4o-mini", max_tokens=10,
            messages=[{"role": "user", "content": [
                {"type": "text", "text": f"Recipe: {name} ({cuisine}). Would a user believe this photo is this dish? Minor plating differences OK. Only NO if completely wrong dish. Reply YES or NO only."},
                {"type": "image_url", "image_url": {"url": url, "detail": "low"}},
            ]}],
        )
        return resp.choices[0].message.content.strip().upper().startswith("YES")
    except:
        return True  # fail open


def search_unsplash(query: str, per_page: int = 5) -> list[str]:
    """Search Unsplash, rotating keys."""
    global unsplash_call_count
    key = next(unsplash_key_cycle)
    encoded = urllib.parse.quote(query)
    url = f"https://api.unsplash.com/search/photos?query={encoded}&per_page={per_page}&orientation=squarish&content_filter=high"
    req = urllib.request.Request(url)
    req.add_header("Authorization", f"Client-ID {key}")
    req.add_header("Accept-Version", "v1")
    try:
        resp = urllib.request.urlopen(req, timeout=10, context=ctx)
        data = json.loads(resp.read())
        unsplash_call_count += 1
        return [r["urls"].get("regular", r["urls"].get("small", "")) for r in data.get("results", [])]
    except Exception as e:
        log.debug(f"  Unsplash error: {e}")
        return []


def search_pexels(query: str) -> list[str]:
    encoded = urllib.parse.quote(query)
    url = f"https://api.pexels.com/v1/search?query={encoded}&per_page=5&orientation=square"
    req = urllib.request.Request(url)
    req.add_header("Authorization", PEXELS_KEY)
    try:
        resp = urllib.request.urlopen(req, timeout=10, context=ctx)
        data = json.loads(resp.read())
        return [p["src"].get("large", p["src"].get("medium", "")) for p in data.get("photos", [])]
    except:
        return []


def build_queries(recipe: dict) -> list[str]:
    """Generate multiple search queries from most specific to least."""
    name = recipe["name"]
    cuisine = recipe["cuisine"]
    ingredients = recipe.get("ingredients", [])
    top_ing = " ".join(i["name"].split(",")[0] for i in ingredients[:2])
    meal_type = recipe.get("mealType", "dinner")

    return [
        f"{name} food photography",           # most specific
        f"{name} {cuisine} dish",             # with cuisine
        f"{name} recipe",                      # recipe context
        f"{name} {top_ing}",                   # with ingredients
        f"{cuisine} {meal_type} {name}",       # full context
    ]


def process_recipe(recipe: dict, progress: dict) -> str:
    """Find the best real photo for a recipe. Returns URL or AI fallback marker."""
    name = recipe["name"]
    cuisine = recipe["cuisine"]
    current_url = recipe.get("resolvedImageURL", "")

    # Step 1: Check if current URL passes audit
    if current_url:
        if audit_photo(name, cuisine, current_url):
            log.info(f"  ✓ Original passes")
            progress["stats"]["kept_original"] += 1
            return current_url

    log.info(f"  ✗ Original failed — searching...")

    # Step 2: Try Unsplash with multiple queries
    queries = build_queries(recipe)
    for q in queries:
        urls = search_unsplash(q, per_page=3)
        time.sleep(UNSPLASH_DELAY)
        for url in urls:
            if audit_photo(name, cuisine, url):
                log.info(f"  ✓ Unsplash match: '{q}'")
                progress["stats"]["found_unsplash"] += 1
                return url
            time.sleep(0.5)  # GPT rate limit

    # Step 3: Try Pexels with multiple queries
    for q in queries[:3]:
        urls = search_pexels(q)
        time.sleep(PEXELS_DELAY)
        for url in urls:
            if audit_photo(name, cuisine, url):
                log.info(f"  ✓ Pexels match: '{q}'")
                progress["stats"]["found_pexels"] += 1
                return url
            time.sleep(0.5)

    # Step 4: AI fallback
    ai_path = os.path.join(AI_PHOTOS_DIR, f"{recipe['id']}.jpg")
    if os.path.exists(ai_path):
        log.info(f"  → AI fallback")
        progress["stats"]["ai_fallback"] += 1
        return f"__AI_FALLBACK__{recipe['id']}"

    log.warning(f"  ! No photo found")
    progress["stats"]["no_photo"] += 1
    return current_url or ""


def load_progress():
    if os.path.exists(PROGRESS_PATH):
        with open(PROGRESS_PATH) as f:
            return json.load(f)
    return {"completed": {}, "stats": {
        "kept_original": 0, "found_unsplash": 0,
        "found_pexels": 0, "ai_fallback": 0, "no_photo": 0
    }}


def save_progress(progress):
    with open(PROGRESS_PATH, "w") as f:
        json.dump(progress, f, indent=2)


def main():
    # Load both bundled and expansion recipes
    all_recipes = []

    with open(RECIPES_PATH) as f:
        bundled = json.load(f)
        all_recipes.extend(bundled)

    if os.path.exists(EXPANSION_PATH):
        with open(EXPANSION_PATH) as f:
            expansion = json.load(f)
            all_recipes.extend(expansion)

    progress = load_progress()
    completed = progress["completed"]
    remaining = [r for r in all_recipes if r["id"] not in completed]

    log.info(f"Total recipes: {len(all_recipes)} | Done: {len(completed)} | Remaining: {len(remaining)}")
    log.info(f"Unsplash keys: {len(UNSPLASH_KEYS)} ({len(UNSPLASH_KEYS)*50}/hr)")

    for i, recipe in enumerate(remaining):
        idx = len(completed) + 1
        log.info(f"[{idx}/{len(all_recipes)}] {recipe['name']} ({recipe['cuisine']})")

        final_url = process_recipe(recipe, progress)
        completed[recipe["id"]] = final_url
        save_progress(progress)

        if idx % 50 == 0:
            s = progress["stats"]
            log.info(f"")
            log.info(f"=== CHECKPOINT {idx}/{len(all_recipes)} ===")
            log.info(f"  Original kept: {s['kept_original']}")
            log.info(f"  Unsplash found: {s['found_unsplash']}")
            log.info(f"  Pexels found: {s['found_pexels']}")
            log.info(f"  AI fallback: {s['ai_fallback']}")
            log.info(f"  No photo: {s['no_photo']}")
            log.info(f"  Unsplash API calls: {unsplash_call_count}")
            log.info(f"")

    # Final report
    s = progress["stats"]
    log.info(f"\n=== COMPLETE ===")
    log.info(f"  Original kept: {s['kept_original']}")
    log.info(f"  Unsplash found: {s['found_unsplash']}")
    log.info(f"  Pexels found: {s['found_pexels']}")
    log.info(f"  AI fallback: {s['ai_fallback']}")
    log.info(f"  No photo: {s['no_photo']}")
    log.info(f"  Total Unsplash API calls: {unsplash_call_count}")


if __name__ == "__main__":
    main()
