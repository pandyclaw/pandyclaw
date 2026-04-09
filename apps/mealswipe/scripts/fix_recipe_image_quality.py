#!/usr/bin/env python3
"""
Fix low-resolution / blurry recipe images in recipes.json by upgrading
the URLs to higher-quality endpoints where the hosting service supports
it.

Fixes:
  1. TheMealDB: strip /preview suffix (serves a thumbnail). Removing it
     gives the full resolution image from the same endpoint.
  2. Wikipedia thumbnails: bump /960px- to /1600px- for sharper display.
     Wikipedia generates thumbs on demand for any width up to the
     original image's size so this is safe.
  3. source.unsplash.com (the defunct Source API): flag for manual
     replacement — we can't rescue these here, but at least we stop
     silently shipping broken images.

Idempotent — safe to re-run.
"""

import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RECIPES_PATH = ROOT / "MealSwipe/MealSwipe/Resources/recipes.json"
BROKEN_REPORT = ROOT / "scripts/recipes_with_broken_images.txt"


def fix_url(url: str) -> tuple[str, str]:
    """Return (new_url, action_taken). Action is one of:
    mealdb_preview_stripped / wiki_upscaled / source_unsplash_broken / unchanged
    """
    if not url:
        return url, "unchanged"

    # TheMealDB preview → full res
    if "themealdb.com" in url and url.endswith("/preview"):
        return url[: -len("/preview")], "mealdb_preview_stripped"

    # Wikipedia 960px thumbnail → 1600px
    # Format: .../thumb/X/XX/Name.jpg/960px-Name.jpg
    m = re.search(r"/(\d+)px-([^/]+)$", url)
    if m and "upload.wikimedia.org" in url and "/thumb/" in url:
        width = int(m.group(1))
        if width < 1600:
            new_tail = f"/1600px-{m.group(2)}"
            return url[: m.start()] + new_tail, "wiki_upscaled"

    # Defunct Unsplash Source API — images don't load
    if "source.unsplash.com" in url:
        return url, "source_unsplash_broken"

    return url, "unchanged"


def main():
    with open(RECIPES_PATH) as f:
        recipes = json.load(f)

    counts = {
        "mealdb_preview_stripped": 0,
        "wiki_upscaled": 0,
        "source_unsplash_broken": 0,
        "unchanged": 0,
    }
    broken_recipes = []

    for recipe in recipes:
        url = recipe.get("resolvedImageURL", "")
        new_url, action = fix_url(url)
        counts[action] += 1
        if new_url != url:
            recipe["resolvedImageURL"] = new_url
        if action == "source_unsplash_broken":
            broken_recipes.append((recipe.get("id"), recipe.get("name"), url))

    # Atomic write
    tmp = RECIPES_PATH.with_suffix(".json.tmp")
    with open(tmp, "w") as f:
        json.dump(recipes, f, indent=2, ensure_ascii=False)
    tmp.replace(RECIPES_PATH)

    # Broken-image report for follow-up replacement
    with open(BROKEN_REPORT, "w") as f:
        f.write(f"Recipes with broken source.unsplash.com URLs ({len(broken_recipes)})\n")
        f.write("=" * 80 + "\n\n")
        f.write("These recipes use the defunct Unsplash Source API. Images won't\n")
        f.write("load. Replace with proper Unsplash Search API URLs (with attribution)\n")
        f.write("or another CC-licensed source.\n\n")
        for rid, name, url in broken_recipes:
            f.write(f"  {rid}  |  {name}\n    {url}\n\n")

    print(f"Recipes processed: {len(recipes)}")
    print(f"  TheMealDB /preview stripped:    {counts['mealdb_preview_stripped']}")
    print(f"  Wikipedia 960px → 1600px:       {counts['wiki_upscaled']}")
    print(f"  source.unsplash.com broken:     {counts['source_unsplash_broken']} (flagged)")
    print(f"  Unchanged (already good):       {counts['unchanged']}")
    print(f"\nBroken image report: {BROKEN_REPORT}")


if __name__ == "__main__":
    main()
