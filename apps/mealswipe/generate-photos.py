#!/usr/bin/env python3
"""
Generate food photos for all MealSwipe recipes using DALL-E 3.
- Saves as compressed JPEG (~80% quality) for reasonable app bundle size
- Tracks progress in manifest.json for resumability
- Rate-limited to stay within DALL-E 3 limits (5 RPM)
- Logs everything to generation.log
"""

import json
import os
import sys
import time
import urllib.request
import logging
from pathlib import Path
from PIL import Image
from io import BytesIO

from openai import OpenAI

# --- Config ---
API_KEY = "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"
RECIPES_PATH = "/Users/pandy/PandyClaw/apps/mealswipe/MealSwipe/MealSwipe/Resources/recipes.json"
OUTPUT_DIR = "/Users/pandy/PandyClaw/apps/mealswipe/generated-photos"
MANIFEST_PATH = os.path.join(OUTPUT_DIR, "manifest.json")
LOG_PATH = os.path.join(OUTPUT_DIR, "generation.log")
JPEG_QUALITY = 82  # Good balance of quality vs file size
TARGET_SIZE = (768, 768)  # Enough for @3x retina detail views, not overkill
RATE_LIMIT_DELAY = 13  # seconds between requests (safe for 5 RPM)
REVIEW_INTERVAL = 50  # Print review checkpoint every N images

# --- Setup ---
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

client = OpenAI(api_key=API_KEY)


def build_prompt(recipe: dict) -> str:
    """Build a DALL-E prompt tailored to the specific dish."""
    name = recipe["name"]
    cuisine = recipe["cuisine"]
    desc = recipe.get("description", "")
    meal_type = recipe.get("mealType", "dinner")

    # Truncate description to key visual details (DALL-E has prompt limits)
    desc_short = desc[:150] if desc else ""

    # Meal-type specific styling hints
    plating = {
        "breakfast": "morning light, clean white plate, breakfast table setting",
        "brunch": "bright natural light, casual elegant plating",
        "lunch": "natural daylight, fresh vibrant colors",
        "dinner": "warm moody lighting, elegant plating, dark background",
        "dessert": "dramatic lighting, dessert plate, garnished beautifully",
        "snack": "casual appetizing presentation, small plate or board",
        "appetizer": "elegant small plate, garnished, restaurant style",
        "drink": "tall glass or cocktail glass, condensation droplets, bar lighting",
    }.get(meal_type, "warm moody lighting, elegant plating")

    return (
        f"Professional food photography of {name}. "
        f"{desc_short}. "
        f"Authentic {cuisine} cuisine. "
        f"Shot from 45-degree angle, {plating}, shallow depth of field, "
        f"high detail, appetizing, editorial food magazine quality. "
        f"Photorealistic, no text, no watermarks, no logos."
    )


def load_manifest() -> dict:
    """Load progress manifest or create empty one."""
    if os.path.exists(MANIFEST_PATH):
        with open(MANIFEST_PATH) as f:
            return json.load(f)
    return {"completed": {}, "failed": [], "total": 0, "cost_estimate": 0.0}


def save_manifest(manifest: dict):
    with open(MANIFEST_PATH, "w") as f:
        json.dump(manifest, f, indent=2)


def generate_image(recipe: dict, output_path: str) -> bool:
    """Generate and save one food photo. Returns True on success."""
    prompt = build_prompt(recipe)

    try:
        result = client.images.generate(
            model="dall-e-3",
            prompt=prompt,
            size="1024x1024",
            quality="standard",
            n=1,
        )

        url = result.data[0].url

        # Download the image
        img_data = urllib.request.urlopen(url).read()

        # Resize and save as compressed JPEG
        img = Image.open(BytesIO(img_data))
        img = img.resize(TARGET_SIZE, Image.LANCZOS)
        img = img.convert("RGB")  # Ensure no alpha channel for JPEG
        img.save(output_path, "JPEG", quality=JPEG_QUALITY, optimize=True)

        file_size_kb = os.path.getsize(output_path) / 1024
        log.info(f"  Saved: {output_path} ({file_size_kb:.0f} KB)")
        return True

    except Exception as e:
        log.error(f"  FAILED: {recipe['name']} — {e}")
        return False


def main():
    # Load recipes
    with open(RECIPES_PATH) as f:
        recipes = json.load(f)

    manifest = load_manifest()
    manifest["total"] = len(recipes)

    completed = manifest["completed"]
    failed = manifest["failed"]

    remaining = [r for r in recipes if r["id"] not in completed]
    log.info(f"Total: {len(recipes)} | Already done: {len(completed)} | Remaining: {len(remaining)}")

    if not remaining:
        log.info("All images already generated!")
        return

    start_time = time.time()
    batch_count = 0

    for i, recipe in enumerate(remaining):
        rid = recipe["id"]
        name = recipe["name"]
        output_path = os.path.join(OUTPUT_DIR, f"{rid}.jpg")

        idx = len(completed) + 1
        log.info(f"[{idx}/{len(recipes)}] Generating: {name} ({recipe['cuisine']})")

        success = generate_image(recipe, output_path)

        if success:
            completed[rid] = {
                "name": name,
                "cuisine": recipe["cuisine"],
                "file": f"{rid}.jpg",
            }
            manifest["cost_estimate"] = len(completed) * 0.04
        else:
            if rid not in failed:
                failed.append(rid)

        # Save manifest after every image (resumability)
        save_manifest(manifest)
        batch_count += 1

        # Review checkpoint
        if batch_count % REVIEW_INTERVAL == 0:
            elapsed = time.time() - start_time
            rate = batch_count / (elapsed / 60)
            eta_min = (len(remaining) - batch_count) / rate if rate > 0 else 0
            log.info(f"")
            log.info(f"=== CHECKPOINT: {len(completed)}/{len(recipes)} done ===")
            log.info(f"  Rate: {rate:.1f} img/min | ETA: {eta_min:.0f} min")
            log.info(f"  Cost so far: ${manifest['cost_estimate']:.2f}")
            log.info(f"  Failed: {len(failed)}")
            log.info(f"")

        # Rate limiting
        if batch_count < len(remaining):
            time.sleep(RATE_LIMIT_DELAY)

    # Final summary
    elapsed = time.time() - start_time
    log.info(f"")
    log.info(f"=== COMPLETE ===")
    log.info(f"  Generated: {len(completed)}/{len(recipes)}")
    log.info(f"  Failed: {len(failed)}")
    log.info(f"  Cost: ~${manifest['cost_estimate']:.2f}")
    log.info(f"  Time: {elapsed/60:.0f} minutes")

    if failed:
        log.info(f"  Failed IDs: {failed}")


if __name__ == "__main__":
    main()
