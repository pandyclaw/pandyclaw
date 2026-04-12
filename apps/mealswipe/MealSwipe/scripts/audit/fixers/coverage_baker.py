"""Bake computedCanonicalIDs and allergenCoverage into recipes.
This enables the Swift isSafe() method to work correctly."""


def bake(recipes, resolver):
    """Populate computedCanonicalIDs and allergenCoverage for every recipe."""
    stats = {"baked": 0}

    for recipe in recipes:
        all_ids = []
        unresolved = []
        seen = set()

        for ing in recipe["ingredients"]:
            canonical_ids = resolver.resolve_all(ing["name"])
            if canonical_ids:
                for cid in canonical_ids:
                    if cid not in seen:
                        all_ids.append(cid)
                        seen.add(cid)
            else:
                unresolved.append(ing["name"])

        recipe["computedCanonicalIDs"] = all_ids
        recipe["allergenCoverage"] = {
            "total": len(recipe["ingredients"]),
            "resolved": len(recipe["ingredients"]) - len(unresolved),
            "unresolved": unresolved,
        }
        stats["baked"] += 1

    return stats
