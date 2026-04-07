#!/usr/bin/env python3
"""
Fix broken recipe photos in MealSwipe/Resources/recipes.json.

~46% of recipes have resolvedImageURL pointing at source.unsplash.com, an API
that Unsplash shut down in June 2024. At runtime those URLs fail and the app
falls through to a generic Pexels text search, producing random or wrong
photos (e.g. a pho bowl shown for Chao Tom Shrimp Cakes).

Strategy, per recipe with a dead URL:
  1. Wikipedia API — canonical pageimage for the dish name. Most named ethnic
     dishes have a Wikipedia page with a real photo. This is the most
     accurate source for "named dish" queries.
  2. Wikipedia — try an alternate search based on the English label in
     recipe.unsplashQuery if step 1 failed.
  3. Pexels API — specific query "<name> dish food". Lower accuracy floor,
     but better than a dead URL.
  4. Leave the field None so the client falls back to the gradient+symbol.

Writes back to recipes.json in-place. Idempotent-safe: only touches recipes
whose resolvedImageURL is currently a source.unsplash.com URL.

Run:
    python3 fix_recipe_photos.py
"""
from __future__ import annotations

import json
import sys
import time
import urllib.parse
import urllib.request
from pathlib import Path

RECIPES_PATH = Path(__file__).parent.parent / "MealSwipe" / "MealSwipe" / "Resources" / "recipes.json"
PEXELS_KEY = "H6chT3vE1DCkkMXlb5BfAppnIjVokV98QJXfAV0nu3e3xpmVEiTdIK5N"

WIKIPEDIA_UA = "MealSwipe-RecipePhotoFixer/1.0 (hello@mealswipe.app)"


def http_get_json(url: str, headers: dict | None = None, timeout: int = 8) -> dict | None:
    req = urllib.request.Request(url, headers=headers or {})
    try:
        with urllib.request.urlopen(req, timeout=timeout) as r:
            if r.status != 200:
                return None
            return json.loads(r.read().decode("utf-8"))
    except Exception:
        return None


def wiki_pageimage(title: str) -> str | None:
    """Return the URL of the lead image for a Wikipedia article title, if any."""
    params = {
        "action": "query",
        "format": "json",
        "prop": "pageimages",
        "piprop": "original",
        "titles": title,
        "redirects": 1,
    }
    url = "https://en.wikipedia.org/w/api.php?" + urllib.parse.urlencode(params)
    data = http_get_json(url, headers={"User-Agent": WIKIPEDIA_UA})
    if not data:
        return None
    pages = data.get("query", {}).get("pages", {})
    for _, page in pages.items():
        orig = page.get("original")
        if orig and orig.get("source"):
            return orig["source"]
    return None


def wiki_search_then_image(query: str) -> str | None:
    """Search Wikipedia for a query, return the lead image of the top hit."""
    params = {
        "action": "query",
        "format": "json",
        "list": "search",
        "srsearch": query,
        "srlimit": 1,
    }
    url = "https://en.wikipedia.org/w/api.php?" + urllib.parse.urlencode(params)
    data = http_get_json(url, headers={"User-Agent": WIKIPEDIA_UA})
    if not data:
        return None
    hits = data.get("query", {}).get("search", [])
    if not hits:
        return None
    return wiki_pageimage(hits[0]["title"])


def pexels_photo(query: str) -> str | None:
    """Return a landscape photo URL for a query from Pexels, or None."""
    params = {"query": query, "per_page": 1, "orientation": "landscape"}
    url = "https://api.pexels.com/v1/search?" + urllib.parse.urlencode(params)
    data = http_get_json(url, headers={"Authorization": PEXELS_KEY})
    if not data:
        return None
    photos = data.get("photos", [])
    if not photos:
        return None
    return photos[0].get("src", {}).get("large")


def resolve_photo(name: str, unsplash_query: str, cuisine: str) -> tuple[str | None, str]:
    """Return (new_url, source_tag) where source_tag is 'wiki' / 'pexels' / 'none'."""
    # 1. Wikipedia direct title
    img = wiki_pageimage(name)
    if img:
        return img, "wiki-direct"

    # 2. Wikipedia search — use unsplashQuery if it looks like a distinct phrase
    if unsplash_query and unsplash_query.lower() != name.lower():
        img = wiki_search_then_image(unsplash_query)
        if img:
            return img, "wiki-search"
    else:
        img = wiki_search_then_image(f"{name} dish")
        if img:
            return img, "wiki-search"

    # 3. Pexels fallback
    queries = [f"{name} dish food", unsplash_query, name]
    for q in queries:
        if not q:
            continue
        img = pexels_photo(q)
        if img:
            return img, "pexels"

    return None, "none"


def main() -> int:
    print(f"Loading {RECIPES_PATH}")
    data = json.loads(RECIPES_PATH.read_text())
    total = len(data)
    print(f"Loaded {total} recipes")

    targets = [
        (i, r) for i, r in enumerate(data)
        if "source.unsplash.com" in (r.get("resolvedImageURL") or "")
    ]
    print(f"Found {len(targets)} recipes with dead source.unsplash.com URLs\n")

    stats = {"wiki-direct": 0, "wiki-search": 0, "pexels": 0, "none": 0}

    for n, (idx, r) in enumerate(targets, 1):
        name = r["name"]
        q = r.get("unsplashQuery", "")
        c = r.get("cuisine", "")
        new_url, source = resolve_photo(name, q, c)
        stats[source] += 1
        tag = "✓" if new_url else "✗"
        print(f"[{n:>4}/{len(targets)}] {tag} {source:12s}  {name}")
        if new_url:
            data[idx]["resolvedImageURL"] = new_url
            # Also clear the stale photographer fields so the attribution
            # strip doesn't show wrong credit.
            data[idx].pop("photographerName", None)
            data[idx].pop("photographerURL", None)
            data[idx].pop("unsplashDownloadLocation", None)
        # Be a good citizen
        time.sleep(0.12)
        # Periodic save so a ctrl-c doesn't lose progress
        if n % 25 == 0:
            RECIPES_PATH.write_text(json.dumps(data, indent=2, ensure_ascii=False))
            print(f"  (progress saved)")

    RECIPES_PATH.write_text(json.dumps(data, indent=2, ensure_ascii=False))
    print("\nFinal stats:")
    for k, v in stats.items():
        print(f"  {k:12s} {v}")
    print(f"\nSaved {RECIPES_PATH}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
