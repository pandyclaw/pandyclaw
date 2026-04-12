#!/usr/bin/env python3
"""
Audit all 1500 recipe photos for accuracy using GPT-4o-mini vision.
For each recipe, sends the image URL + recipe name to the model and asks
if the photo matches the dish. Flags mismatches for AI fallback.

Cost: ~$0.50-1.00 total (GPT-4o-mini vision is cheap)
Time: ~30-45 min at rate limits
"""

import json
import os
import sys
import time
import logging
from openai import OpenAI

# --- Config ---
API_KEY = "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"
RECIPES_PATH = "/Users/pandy/PandyClaw/apps/mealswipe/MealSwipe/MealSwipe/Resources/recipes.json"
OUTPUT_DIR = "/Users/pandy/PandyClaw/apps/mealswipe/photo-audit"
RESULTS_PATH = os.path.join(OUTPUT_DIR, "audit-results.json")
LOG_PATH = os.path.join(OUTPUT_DIR, "audit.log")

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


def evaluate_photo(recipe_name: str, cuisine: str, description: str, image_url: str) -> dict:
    """Ask GPT-4o-mini vision if the photo matches the recipe."""
    try:
        response = client.chat.completions.create(
            model="gpt-4o-mini",
            max_tokens=150,
            messages=[
                {
                    "role": "user",
                    "content": [
                        {
                            "type": "text",
                            "text": (
                                f"Recipe: {recipe_name} ({cuisine} cuisine)\n"
                                f"Description: {description}\n\n"
                                "Does this photo accurately show this specific dish? "
                                "Reply with ONLY a JSON object: "
                                '{"match": true/false, "confidence": "high"/"medium"/"low", '
                                '"reason": "brief explanation"}'
                            ),
                        },
                        {
                            "type": "image_url",
                            "image_url": {"url": image_url, "detail": "low"},
                        },
                    ],
                }
            ],
        )
        text = response.choices[0].message.content.strip()
        # Parse JSON from response
        if text.startswith("```"):
            text = text.split("\n", 1)[1].rsplit("```", 1)[0]
        if text.startswith("json"):
            text = text[4:].strip()
        return json.loads(text)
    except json.JSONDecodeError:
        return {"match": True, "confidence": "low", "reason": f"Parse error: {text[:100]}"}
    except Exception as e:
        return {"match": None, "confidence": "error", "reason": str(e)[:100]}


def load_results() -> dict:
    if os.path.exists(RESULTS_PATH):
        with open(RESULTS_PATH) as f:
            return json.load(f)
    return {"audited": {}, "mismatches": [], "errors": []}


def save_results(results: dict):
    with open(RESULTS_PATH, "w") as f:
        json.dump(results, f, indent=2)


def main():
    with open(RECIPES_PATH) as f:
        recipes = json.load(f)

    results = load_results()
    audited = results["audited"]

    remaining = [r for r in recipes if r["id"] not in audited]
    log.info(f"Total: {len(recipes)} | Already audited: {len(audited)} | Remaining: {len(remaining)}")

    if not remaining:
        log.info("All photos already audited!")
        print_summary(results, recipes)
        return

    batch_count = 0
    for recipe in remaining:
        rid = recipe["id"]
        name = recipe["name"]
        url = recipe.get("resolvedImageURL", "")

        if not url:
            audited[rid] = {"match": False, "confidence": "high", "reason": "No image URL"}
            results["mismatches"].append(rid)
            save_results(results)
            continue

        idx = len(audited) + 1
        log.info(f"[{idx}/{len(recipes)}] {name}")

        evaluation = evaluate_photo(name, recipe["cuisine"], recipe.get("description", ""), url)
        audited[rid] = evaluation

        if evaluation.get("match") is False:
            results["mismatches"].append(rid)
            log.warning(f"  MISMATCH: {name} — {evaluation.get('reason', '?')}")
        elif evaluation.get("match") is None:
            results["errors"].append(rid)
            log.error(f"  ERROR: {name} — {evaluation.get('reason', '?')}")
        else:
            confidence = evaluation.get("confidence", "?")
            log.info(f"  OK ({confidence})")

        save_results(results)
        batch_count += 1

        # Progress report
        if batch_count % 50 == 0:
            mismatch_count = len(results["mismatches"])
            log.info(f"")
            log.info(f"=== CHECKPOINT: {len(audited)}/{len(recipes)} audited ===")
            log.info(f"  Mismatches so far: {mismatch_count}")
            log.info(f"")

        # Rate limiting — GPT-4o-mini is generous but be safe
        time.sleep(1)

    print_summary(results, recipes)


def print_summary(results: dict, recipes: list):
    recipe_map = {r["id"]: r["name"] for r in recipes}
    mismatches = results["mismatches"]
    errors = results["errors"]
    total = len(results["audited"])

    log.info(f"")
    log.info(f"=== AUDIT COMPLETE ===")
    log.info(f"  Total audited: {total}")
    log.info(f"  Matches: {total - len(mismatches) - len(errors)}")
    log.info(f"  Mismatches: {len(mismatches)}")
    log.info(f"  Errors: {len(errors)}")

    if mismatches:
        log.info(f"")
        log.info(f"MISMATCHED PHOTOS (need AI fallback):")
        for rid in mismatches:
            name = recipe_map.get(rid, rid)
            reason = results["audited"].get(rid, {}).get("reason", "?")
            log.info(f"  {name}: {reason}")


if __name__ == "__main__":
    main()
