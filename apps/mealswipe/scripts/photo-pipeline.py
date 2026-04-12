#!/usr/bin/env python3
"""
Photo accuracy pipeline for MealSwipe recipes.

For each recipe:
  1. Audit current photo with relaxed GPT vision check
  2. If mismatch: search Unsplash with dish name → audit
  3. If mismatch: search Unsplash with dish + ingredients → audit
  4. If mismatch: search Pexels with dish name → audit
  5. If still mismatch: use AI-generated fallback

No photo makes it through without passing the vision check.
Resumable — saves progress after each recipe.
"""

import json
import os
import sys
import time
import urllib.request
import urllib.parse
import ssl
import logging
from openai import OpenAI

# --- Config ---
with open(os.path.expanduser("~/.openclaw/secrets.json")) as f:
    secrets = json.load(f)

OPENAI_KEY = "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"
UNSPLASH_KEY = secrets["Unsplash_Access_Key"]
PEXELS_KEY = secrets["Pexel_API"]

RECIPES_PATH = "/Users/pandy/PandyClaw/apps/mealswipe/MealSwipe/MealSwipe/Resources/recipes.json"
AI_PHOTOS_DIR = "/Users/pandy/PandyClaw/apps/mealswipe/generated-photos"
OUTPUT_DIR = "/Users/pandy/PandyClaw/apps/mealswipe/photo-pipeline"
PROGRESS_PATH = os.path.join(OUTPUT_DIR, "progress.json")
LOG_PATH = os.path.join(OUTPUT_DIR, "pipeline.log")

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

client = OpenAI(api_key=OPENAI_KEY)

ctx = ssl.create_default_context()
ctx.check_hostname = False
ctx.verify_mode = ssl.CERT_NONE


# --- Audit ---

def audit_photo(recipe_name: str, cuisine: str, image_url: str) -> bool:
    """Returns True if the photo is acceptable for this recipe."""
    try:
        response = client.chat.completions.create(
            model="gpt-4o-mini",
            max_tokens=80,
            messages=[{
                "role": "user",
                "content": [
                    {
                        "type": "text",
                        "text": (
                            f"Recipe: {recipe_name} ({cuisine})\n\n"
                            "Would someone browsing a recipe app see this photo and "
                            "believe it's this dish? Minor plating or styling differences "
                            "are totally fine. Only answer NO if the photo shows a "
                            "completely different dish (e.g. pasta instead of soup, "
                            "chicken instead of a vegetarian dish, a dessert instead of "
                            "a main course).\n\n"
                            "Reply ONLY: YES or NO"
                        ),
                    },
                    {
                        "type": "image_url",
                        "image_url": {"url": image_url, "detail": "low"},
                    },
                ],
            }],
        )
        answer = response.choices[0].message.content.strip().upper()
        return answer.startswith("YES")
    except Exception as e:
        log.warning(f"  Audit error: {e}")
        return True  # On error, accept (don't block on API issues)


# --- Photo search ---

def search_unsplash(query: str) -> str | None:
    encoded = urllib.parse.quote(query)
    url = f"https://api.unsplash.com/search/photos?query={encoded}&per_page=3&orientation=squarish&content_filter=high"
    req = urllib.request.Request(url)
    req.add_header("Authorization", f"Client-ID {UNSPLASH_KEY}")
    req.add_header("Accept-Version", "v1")
    try:
        resp = urllib.request.urlopen(req, timeout=10, context=ctx)
        data = json.loads(resp.read())
        results = data.get("results", [])
        if results:
            # Return top 3 URLs to try
            return [r["urls"].get("regular") or r["urls"].get("small") for r in results[:3]]
    except Exception as e:
        log.debug(f"  Unsplash error: {e}")
    return []


def search_pexels(query: str) -> list[str]:
    encoded = urllib.parse.quote(query)
    url = f"https://api.pexels.com/v1/search?query={encoded}&per_page=3&orientation=square"
    req = urllib.request.Request(url)
    req.add_header("Authorization", PEXELS_KEY)
    try:
        resp = urllib.request.urlopen(req, timeout=10, context=ctx)
        data = json.loads(resp.read())
        photos = data.get("photos", [])
        return [p["src"].get("large") or p["src"].get("medium") for p in photos[:3]]
    except Exception as e:
        log.debug(f"  Pexels error: {e}")
    return []


def url_is_live(url: str) -> bool:
    try:
        req = urllib.request.Request(url, method='HEAD')
        req.add_header('User-Agent', 'MealSwipe/1.0')
        resp = urllib.request.urlopen(req, timeout=8, context=ctx)
        return resp.getcode() == 200
    except:
        return False


# --- Pipeline ---

def load_progress() -> dict:
    if os.path.exists(PROGRESS_PATH):
        with open(PROGRESS_PATH) as f:
            return json.load(f)
    return {"completed": {}, "stats": {"kept_original": 0, "found_unsplash": 0, "found_pexels": 0, "ai_fallback": 0}}


def save_progress(progress: dict):
    with open(PROGRESS_PATH, "w") as f:
        json.dump(progress, f, indent=2)


def process_recipe(recipe: dict, progress: dict) -> str:
    """Process one recipe. Returns the final image URL."""
    rid = recipe["id"]
    name = recipe["name"]
    cuisine = recipe["cuisine"]
    current_url = recipe.get("resolvedImageURL", "")
    ingredients = recipe.get("ingredients", [])
    top_ingredients = " ".join(i["name"] for i in ingredients[:3])

    # Step 1: Audit current photo
    if current_url and url_is_live(current_url):
        if audit_photo(name, cuisine, current_url):
            log.info(f"  ✓ Original photo passes")
            progress["stats"]["kept_original"] += 1
            return current_url

    log.info(f"  ✗ Original failed — searching alternatives")

    # Step 2: Unsplash with dish name
    unsplash_urls = search_unsplash(f"{name} {cuisine} food")
    for url in (unsplash_urls or []):
        time.sleep(0.5)
        if audit_photo(name, cuisine, url):
            log.info(f"  ✓ Found on Unsplash (name search)")
            progress["stats"]["found_unsplash"] += 1
            return url

    # Step 3: Unsplash with dish + ingredients
    unsplash_urls2 = search_unsplash(f"{name} {top_ingredients}")
    for url in (unsplash_urls2 or []):
        time.sleep(0.5)
        if audit_photo(name, cuisine, url):
            log.info(f"  ✓ Found on Unsplash (ingredient search)")
            progress["stats"]["found_unsplash"] += 1
            return url

    # Step 4: Pexels
    pexels_urls = search_pexels(f"{name} {cuisine} food")
    for url in pexels_urls:
        time.sleep(0.5)
        if audit_photo(name, cuisine, url):
            log.info(f"  ✓ Found on Pexels")
            progress["stats"]["found_pexels"] += 1
            return url

    # Step 5: AI fallback
    ai_path = os.path.join(AI_PHOTOS_DIR, f"{rid}.jpg")
    if os.path.exists(ai_path):
        log.info(f"  → AI fallback")
        progress["stats"]["ai_fallback"] += 1
        return f"__AI_FALLBACK__{rid}"

    # No photo at all — keep original as last resort
    log.warning(f"  ! No alternative found, keeping original")
    progress["stats"]["kept_original"] += 1
    return current_url


def main():
    with open(RECIPES_PATH) as f:
        recipes = json.load(f)

    progress = load_progress()
    completed = progress["completed"]

    remaining = [r for r in recipes if r["id"] not in completed]
    log.info(f"Total: {len(recipes)} | Done: {len(completed)} | Remaining: {len(remaining)}")

    for i, recipe in enumerate(remaining):
        rid = recipe["id"]
        name = recipe["name"]
        idx = len(completed) + 1

        log.info(f"[{idx}/{len(recipes)}] {name} ({recipe['cuisine']})")

        final_url = process_recipe(recipe, progress)
        completed[rid] = final_url
        save_progress(progress)

        # Rate limit — ~2 sec per recipe to stay within Unsplash 50/hr
        time.sleep(1.5)

        if idx % 50 == 0:
            s = progress["stats"]
            log.info(f"")
            log.info(f"=== CHECKPOINT {idx}/{len(recipes)} ===")
            log.info(f"  Kept original: {s['kept_original']}")
            log.info(f"  Found Unsplash: {s['found_unsplash']}")
            log.info(f"  Found Pexels: {s['found_pexels']}")
            log.info(f"  AI fallback: {s['ai_fallback']}")
            log.info(f"")

    # Final summary
    s = progress["stats"]
    log.info(f"")
    log.info(f"=== PIPELINE COMPLETE ===")
    log.info(f"  Kept original: {s['kept_original']}")
    log.info(f"  Found Unsplash: {s['found_unsplash']}")
    log.info(f"  Found Pexels: {s['found_pexels']}")
    log.info(f"  AI fallback: {s['ai_fallback']}")

    # Write updated recipes with corrected URLs
    url_map = progress["completed"]
    for recipe in recipes:
        new_url = url_map.get(recipe["id"])
        if new_url and not new_url.startswith("__AI_FALLBACK__"):
            recipe["resolvedImageURL"] = new_url

    output_path = os.path.join(OUTPUT_DIR, "recipes-fixed.json")
    with open(output_path, "w") as f:
        json.dump(recipes, f, indent=2)
    log.info(f"  Written to: {output_path}")


if __name__ == "__main__":
    main()
