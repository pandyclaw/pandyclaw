#!/usr/bin/env python3
"""
Upload recipes from recipes.json (and optionally expansion recipes) to Supabase.
Uses the service role key for full write access.

Usage:
    python3 upload-recipes-to-supabase.py                    # upload bundled 1500
    python3 upload-recipes-to-supabase.py --include-expansion # + expansion recipes
"""

import json
import os
import sys
import time
import argparse
from supabase import create_client

# --- Config ---
# Read from secrets
with open(os.path.expanduser("~/.openclaw/secrets.json")) as f:
    secrets = json.load(f)

SUPABASE_URL = secrets["Supabase_MealSwipe_URL"]
# Service role key is needed for writes past RLS.
# If not in secrets, you'll need to add it from Supabase dashboard > Settings > API
SUPABASE_SERVICE_KEY = secrets.get("Supabase_MealSwipe_Secret", secrets.get("Supabase_MealSwipe_Publishable"))

RECIPES_PATH = os.path.join(os.path.dirname(__file__), "..", "MealSwipe", "MealSwipe", "Resources", "recipes.json")
EXPANSION_PATH = os.path.join(os.path.dirname(__file__), "..", "expansion-recipes", "all-expansion-recipes.json")

BATCH_SIZE = 100  # Supabase upsert batch size


def transform_recipe(r: dict) -> dict:
    """Transform a recipe from the app's camelCase JSON to Supabase snake_case."""
    return {
        "id": r["id"],
        "name": r["name"],
        "cuisine": r["cuisine"],
        "mood_category": r.get("moodCategory", "Comforting"),
        "meal_type": r.get("mealType"),
        "prep_time": r.get("prepTime", 0),
        "cook_time": r.get("cookTime", 0),
        "difficulty": r.get("difficulty", 2),
        "calories": r.get("calories", 0),
        "servings": r.get("servings", 2),
        "description": r.get("description", ""),
        "rating": r.get("rating", 4.0),
        "rating_count": r.get("ratingCount", 0),
        "image_url": r.get("resolvedImageURL") or r.get("imageURL"),
        "tags": r.get("tags", []),
        "dietary_tags": r.get("dietaryTags", []),
        "computed_allergens": r.get("computedAllergens", []),
        "computed_canonical_ids": r.get("computedCanonicalIDs", []),
        "allergen_coverage": r.get("allergenCoverage"),
        "ingredients": r.get("ingredients", []),
        "steps": r.get("steps", []),
        "nutrition": r.get("nutrition", {}),
        "is_active": True,
    }


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--include-expansion", action="store_true")
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()

    # Load recipes
    with open(RECIPES_PATH) as f:
        recipes = json.load(f)
    print(f"Loaded {len(recipes)} bundled recipes")

    if args.include_expansion and os.path.exists(EXPANSION_PATH):
        with open(EXPANSION_PATH) as f:
            expansion = json.load(f)
        print(f"Loaded {len(expansion)} expansion recipes")
        # Deduplicate by ID
        seen_ids = {r["id"] for r in recipes}
        for r in expansion:
            if r["id"] not in seen_ids:
                recipes.append(r)
                seen_ids.add(r["id"])
        print(f"Total after dedup: {len(recipes)}")

    # Transform
    rows = [transform_recipe(r) for r in recipes]

    if args.dry_run:
        print(f"DRY RUN: would upload {len(rows)} recipes")
        print(f"Sample: {json.dumps(rows[0], indent=2)[:500]}")
        return

    # Connect to Supabase
    client = create_client(SUPABASE_URL, SUPABASE_SERVICE_KEY)

    # Batch upsert
    total = len(rows)
    uploaded = 0
    failed = 0

    for i in range(0, total, BATCH_SIZE):
        batch = rows[i:i + BATCH_SIZE]
        try:
            client.table("recipes").upsert(batch, on_conflict="id").execute()
            uploaded += len(batch)
            print(f"  Uploaded {uploaded}/{total}")
        except Exception as e:
            failed += len(batch)
            print(f"  FAILED batch at {i}: {e}")
        time.sleep(0.5)  # gentle rate limiting

    # Bump catalog version
    try:
        client.rpc("bump_catalog_version").execute()
        print("Bumped catalog version")
    except Exception as e:
        print(f"Failed to bump version: {e}")

    print(f"\nDone! Uploaded: {uploaded}, Failed: {failed}")


if __name__ == "__main__":
    main()
