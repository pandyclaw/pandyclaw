#!/usr/bin/env python3 -u
"""
verify_recipe_images.py — Verify and fix Pexels-sourced recipe images in MealSwipe.

Uses burst-then-pause strategy to work around Cloudflare bot management:
- Burst: 25 requests at 2s intervals (~50s)
- Pause: 120s cooldown to let CF window reset
- Repeat

Supports checkpoint/resume.
"""

import json
import os
import re
import sys
import time
import tempfile
from pathlib import Path

import requests as req_lib

# ── Config ──────────────────────────────────────────────────────────────────
RECIPES_PATH = Path(__file__).parent.parent / "MealSwipe" / "MealSwipe" / "Resources" / "recipes.json"
REPORT_PATH = Path(__file__).parent / "image_verification_report.txt"
CHECKPOINT_PATH = Path(__file__).parent / ".image_verify_checkpoint.json"

PEXELS_API_KEY = "H6chT3vE1DCkkMXlb5BfAppnIjVokV98QJXfAV0nu3e3xpmVEiTdIK5N"

# Burst-pause strategy
BURST_SIZE = 25       # requests per burst
BURST_DELAY = 2.0     # seconds between requests in a burst
BURST_PAUSE = 120.0   # seconds between bursts
RETRY_PAUSE = 180.0   # seconds to wait on 429 before retrying

GENERIC_FOOD_WORDS = {
    "food", "dish", "meal", "plate", "bowl", "cook", "cooking", "recipe",
    "cuisine", "dinner", "lunch", "breakfast", "appetizer", "dessert",
    "delicious", "gourmet", "homemade", "restaurant", "served", "plated",
    "salad", "soup", "stew", "pasta", "rice", "bread", "meat", "fish",
    "seafood", "vegetable", "fruit", "baked", "grilled", "fried", "roasted",
    "sushi", "noodle", "noodles", "curry", "taco", "tacos", "pizza",
    "sandwich", "burger", "cake", "pie",
}

STOP_WORDS = {
    "a", "an", "the", "and", "or", "with", "in", "on", "of", "de", "di",
    "al", "alla", "e", "le", "la", "el", "los", "las", "du", "des", "au",
    "aux", "en", "con", "y", "style", "inspired", "classic", "traditional",
    "homemade", "easy", "simple", "quick",
}


# ── HTTP Session ────────────────────────────────────────────────────────────

def new_session():
    s = req_lib.Session()
    s.headers.update({
        "Authorization": PEXELS_API_KEY,
        "User-Agent": "MealSwipe/1.0",
        "Accept": "application/json",
        "Accept-Language": "en-US,en;q=0.9",
    })
    return s

session = new_session()
burst_count = 0  # requests in current burst
total_requests = 0


def burst_throttle():
    """Enforce burst-pause pattern."""
    global burst_count, session
    burst_count += 1
    if burst_count >= BURST_SIZE:
        print(f"  -- Burst of {BURST_SIZE} done, pausing {BURST_PAUSE:.0f}s --")
        time.sleep(BURST_PAUSE)
        session = new_session()  # fresh session = fresh CF cookies
        burst_count = 0
    else:
        time.sleep(BURST_DELAY)


def pexels_get(url: str) -> dict | None:
    """GET with burst-pause throttle and 429 recovery."""
    global total_requests, burst_count, session
    for attempt in range(3):
        try:
            resp = session.get(url, timeout=15)
            total_requests += 1

            if resp.status_code == 200:
                return resp.json()
            elif resp.status_code == 429:
                print(f"    [429] Cloudflare blocked, sleeping {RETRY_PAUSE:.0f}s + fresh session...")
                time.sleep(RETRY_PAUSE)
                session = new_session()
                burst_count = 0
                continue
            elif resp.status_code == 404:
                return None
            else:
                print(f"    [HTTP {resp.status_code}] {url}")
                return None
        except req_lib.exceptions.RequestException as e:
            print(f"    [ERR] {e}")
            time.sleep(10)
    return None


# ── Helpers ─────────────────────────────────────────────────────────────────

def extract_photo_id(url: str) -> str | None:
    m = re.search(r"pexels-photo-(\d+)", url)
    if m:
        return m.group(1)
    m = re.search(r"/photos/(\d+)/", url)
    if m:
        return m.group(1)
    return None


def extract_key_words(name: str) -> set[str]:
    name = re.sub(r"\(.*?\)", "", name)
    words = set()
    for w in re.split(r"[\s\-/,]+", name.lower()):
        w = re.sub(r"[^a-z]", "", w)
        if len(w) >= 2 and w not in STOP_WORDS:
            words.add(w)
    return words


def is_match(recipe_name: str, alt_text: str) -> bool:
    if not alt_text:
        return False
    alt_lower = alt_text.lower()
    key_words = extract_key_words(recipe_name)
    if any(w in alt_lower for w in key_words):
        return True
    alt_words = set(re.split(r"[\s\-/,]+", alt_lower))
    if alt_words & GENERIC_FOOD_WORDS:
        return True
    return False


def build_pexels_image_url(photo: dict) -> str:
    src = photo.get("src", {})
    return src.get("large") or src.get("large2x") or src.get("original", "")


def save_checkpoint(data: dict):
    with open(CHECKPOINT_PATH, "w") as f:
        json.dump(data, f)


def load_checkpoint() -> dict | None:
    if CHECKPOINT_PATH.exists():
        with open(CHECKPOINT_PATH) as f:
            return json.load(f)
    return None


# ── Main ────────────────────────────────────────────────────────────────────

def main():
    print(f"Loading recipes from {RECIPES_PATH}")
    with open(RECIPES_PATH) as f:
        recipes = json.load(f)

    all_urls = {r.get("resolvedImageURL", "") for r in recipes}

    # Phase 1: Identify Pexels-sourced recipes
    pexels_entries = []
    for i, r in enumerate(recipes):
        url = r.get("resolvedImageURL") or ""
        if "images.pexels.com" in url:
            pexels_entries.append((i, r["id"], r["name"]))

    print(f"Total recipes: {len(recipes)}")
    print(f"Pexels-sourced: {len(pexels_entries)}")

    # Load checkpoint
    checkpoint = load_checkpoint()
    checked_ids: dict[str, str] = {}
    if checkpoint:
        checked_ids = checkpoint.get("checked", {})
        print(f"Resuming from checkpoint: {len(checked_ids)} already checked")

    # Phase 2: Verify
    print("\n=== Phase 2: Verifying photo alt text ===")
    mismatches = []
    verified = 0
    errors = 0

    for seq, (idx, rid, name) in enumerate(pexels_entries):
        recipe = recipes[idx]

        if rid in checked_ids:
            status = checked_ids[rid]
            if status == "ok":
                verified += 1
            elif status in ("missing", "error"):
                mismatches.append((idx, recipe, f"({status})"))
            else:
                mismatches.append((idx, recipe, status))
            continue

        photo_id = extract_photo_id(recipe["resolvedImageURL"])
        if not photo_id:
            errors += 1
            checked_ids[rid] = "error"
            continue

        data = pexels_get(f"https://api.pexels.com/v1/photos/{photo_id}")
        burst_throttle()

        if data is None:
            print(f"  [{seq+1}/{len(pexels_entries)}] MISSING: {name} (photo {photo_id})")
            mismatches.append((idx, recipe, "(photo not found)"))
            checked_ids[rid] = "missing"
        else:
            alt = data.get("alt", "") or ""
            if is_match(name, alt):
                verified += 1
                checked_ids[rid] = "ok"
                if seq % 50 == 0 or seq < 3:
                    print(f"  [{seq+1}/{len(pexels_entries)}] OK: {name}")
            else:
                print(f"  [{seq+1}/{len(pexels_entries)}] MISMATCH: {name}")
                print(f"      alt: \"{alt}\"")
                mismatches.append((idx, recipe, alt))
                checked_ids[rid] = alt if alt else "mismatch"

        # Checkpoint every 25
        if total_requests % 25 == 0:
            save_checkpoint({"checked": checked_ids})
            remaining = len(pexels_entries) - len(checked_ids)
            print(f"  ... checkpoint ({len(checked_ids)} done, {remaining} left, {total_requests} API calls)")

    save_checkpoint({"checked": checked_ids})
    print(f"\nPhase 2 results: {verified} verified, {len(mismatches)} mismatches, {errors} errors")

    # Phase 3: Re-fetch
    print(f"\n=== Phase 3: Re-fetching {len(mismatches)} mismatched images ===")
    fixed = 0
    unfixed = []
    changes = []

    for seq, (idx, recipe, old_alt) in enumerate(mismatches):
        name = recipe["name"]
        cuisine = recipe.get("cuisine", "")
        meal_type = recipe.get("mealType", "")

        # Strategy 1: name + food
        query = f"{name} food dish"
        data = pexels_get(f"https://api.pexels.com/v1/search?query={req_lib.utils.quote(query)}&per_page=3")
        burst_throttle()

        found = False
        if data and data.get("photos"):
            key_words = extract_key_words(name)
            for photo in data["photos"]:
                new_url = build_pexels_image_url(photo)
                photo_alt = photo.get("alt", "") or ""
                if new_url and new_url not in all_urls:
                    if any(w in photo_alt.lower() for w in key_words) or not key_words:
                        old_url = recipe["resolvedImageURL"]
                        all_urls.discard(old_url)
                        all_urls.add(new_url)
                        recipes[idx]["resolvedImageURL"] = new_url
                        recipes[idx]["photographerName"] = photo.get("photographer", "")
                        recipes[idx]["photographerURL"] = photo.get("photographer_url", "")
                        changes.append((name, old_url, new_url, photo_alt))
                        fixed += 1
                        found = True
                        print(f"  [{seq+1}/{len(mismatches)}] FIXED: {name}")
                        break

        if found:
            continue

        # Strategy 2: cuisine + meal type
        if cuisine or meal_type:
            query2 = f"{cuisine} {meal_type} food plated".strip()
            data2 = pexels_get(f"https://api.pexels.com/v1/search?query={req_lib.utils.quote(query2)}&per_page=3")
            burst_throttle()

            if data2 and data2.get("photos"):
                for photo in data2["photos"]:
                    new_url = build_pexels_image_url(photo)
                    photo_alt = photo.get("alt", "") or ""
                    alt_words = set(re.split(r"[\s\-/,]+", photo_alt.lower()))
                    if new_url and new_url not in all_urls and (alt_words & GENERIC_FOOD_WORDS):
                        old_url = recipe["resolvedImageURL"]
                        all_urls.discard(old_url)
                        all_urls.add(new_url)
                        recipes[idx]["resolvedImageURL"] = new_url
                        recipes[idx]["photographerName"] = photo.get("photographer", "")
                        recipes[idx]["photographerURL"] = photo.get("photographer_url", "")
                        changes.append((name, old_url, new_url, photo_alt))
                        fixed += 1
                        found = True
                        print(f"  [{seq+1}/{len(mismatches)}] FIXED (fallback): {name}")
                        break

        if not found:
            unfixed.append((name, old_alt))
            print(f"  [{seq+1}/{len(mismatches)}] UNFIXED: {name}")

    print(f"\nPhase 3 results: {fixed} fixed, {len(unfixed)} unfixed")

    # Atomic write
    if changes:
        print(f"\nWriting updated recipes to {RECIPES_PATH}")
        tmp_fd, tmp_path = tempfile.mkstemp(
            dir=RECIPES_PATH.parent, suffix=".json", prefix=".recipes_tmp_"
        )
        try:
            with os.fdopen(tmp_fd, "w") as f:
                json.dump(recipes, f, indent=2, ensure_ascii=False)
                f.write("\n")
            os.replace(tmp_path, RECIPES_PATH)
            print("  Written successfully (atomic replace).")
        except Exception as e:
            print(f"  ERROR writing: {e}")
            if os.path.exists(tmp_path):
                os.unlink(tmp_path)
            sys.exit(1)
    else:
        print("\nNo changes to write.")

    # Phase 4: Report
    print(f"\nWriting report to {REPORT_PATH}")
    with open(REPORT_PATH, "w") as f:
        f.write("MealSwipe Recipe Image Verification Report\n")
        f.write("=" * 50 + "\n\n")
        f.write(f"Total Pexels-sourced recipes checked: {len(pexels_entries)}\n")
        f.write(f"Verified (alt text matched): {verified}\n")
        f.write(f"Mismatches found: {len(mismatches)}\n")
        f.write(f"Successfully re-fetched: {fixed}\n")
        f.write(f"Could not fix: {len(unfixed)}\n")
        f.write(f"Errors (no photo ID): {errors}\n\n")

        if unfixed:
            f.write("--- Unfixed Recipes ---\n")
            for name, alt in unfixed:
                f.write(f"  - {name}  (alt: \"{alt}\")\n")
            f.write("\n")

        f.write("--- Sample Changes (up to 20) ---\n")
        for name, old_url, new_url, new_alt in changes[:20]:
            f.write(f"\n  Recipe: {name}\n")
            f.write(f"    Old URL: {old_url}\n")
            f.write(f"    New URL: {new_url}\n")
            f.write(f"    New alt: \"{new_alt}\"\n")

    # Clean up checkpoint
    if CHECKPOINT_PATH.exists():
        CHECKPOINT_PATH.unlink()

    print(f"\nTotal API requests: {total_requests}")
    print("Done.")


if __name__ == "__main__":
    main()
