"""Phase 1: Resolution-based allergen audit.
Resolves every recipe ingredient via canonical dict, computes allergens
from ground truth, and compares with current computedAllergens."""
import re
import importlib.util
from pathlib import Path

# Load the keyword maps from fix-recipe-data.py (hyphenated filename)
_spec = importlib.util.spec_from_file_location(
    "fix_recipe_data",
    Path(__file__).parent.parent.parent / "fix-recipe-data.py"
)
_mod = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(_mod)
KEYWORD_ALLERGENS = _mod.KEYWORD_ALLERGENS
BLOCKED_CONTEXTS = _mod.BLOCKED_CONTEXTS
SPECIFIC_OVERRIDES = _mod.SPECIFIC_OVERRIDES


def _keyword_fallback(ingredient_name: str) -> list[str]:
    """Fall back to keyword matching for unresolved ingredients."""
    name = ingredient_name.lower().strip()
    allergens = set()

    # Specific overrides
    for key, cats in SPECIFIC_OVERRIDES.items():
        if key in name:
            allergens.update(cats)

    # Keyword matching with word boundaries
    for keyword, cats in KEYWORD_ALLERGENS.items():
        if not re.search(r'\b' + re.escape(keyword) + r'(?:s|es|ed)?\b', name):
            continue
        blocked = False
        if keyword in BLOCKED_CONTEXTS:
            for context in BLOCKED_CONTEXTS[keyword]:
                if context in name:
                    blocked = True
                    break
        if not blocked:
            allergens.update(cats)

    return sorted(allergens)


def run(recipes, resolver, store):
    """Returns list of per-recipe audit results."""
    results = []

    for r in recipes:
        recipe_allergens = set()
        resolved_items = []
        unresolved_items = []

        for ing in r["ingredients"]:
            ing_name = ing["name"]
            canonical_ids = resolver.resolve_all(ing_name)

            if canonical_ids:
                for cid in canonical_ids:
                    canon_allergens = store.allergens_for(cid)
                    recipe_allergens.update(canon_allergens)
                resolved_items.append({
                    "ingredient": ing_name,
                    "resolved_to": canonical_ids,
                    "allergens": sorted(set().union(*(set(store.allergens_for(cid)) for cid in canonical_ids))),
                })
            else:
                # Keyword fallback
                kw_allergens = _keyword_fallback(ing_name)
                recipe_allergens.update(kw_allergens)
                unresolved_items.append({
                    "ingredient": ing_name,
                    "keyword_allergens": kw_allergens,
                })

        new_allergens = sorted(recipe_allergens)
        old_allergens = sorted(r.get("computedAllergens", []))

        added = sorted(set(new_allergens) - set(old_allergens))
        removed = sorted(set(old_allergens) - set(new_allergens))

        results.append({
            "recipe": r["name"],
            "id": r["id"],
            "allergens_before": old_allergens,
            "allergens_after": new_allergens,
            "added": added,
            "removed": removed,
            "changed": bool(added or removed),
            "resolved": len(resolved_items),
            "unresolved": len(unresolved_items),
            "unresolved_items": [u["ingredient"] for u in unresolved_items],
            "total_ingredients": len(r["ingredients"]),
        })

    return results
