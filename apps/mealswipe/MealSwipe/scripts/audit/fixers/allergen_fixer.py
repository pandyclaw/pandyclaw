"""Recompute allergens and dietary tags for all recipes using canonical resolution."""


def compute_dietary_tags(allergens: list[str]) -> list[str]:
    """Derive dietary tags from allergens — single source of truth."""
    a = set(allergens)
    tags = []
    if "animal_product" not in a:
        tags.extend(["vegan", "vegetarian"])
    elif not a & {"meat", "fish", "shellfish"}:
        tags.append("vegetarian")
    if "dairy" not in a:
        tags.append("dairy-free")
    if "egg" not in a:
        tags.append("egg-free")
    if "gluten" not in a and "wheat" not in a:
        tags.append("gluten-free")
    if "peanut" not in a and "tree_nut" not in a:
        tags.append("nut-free")
    if "pork" not in a and "alcohol" not in a:
        tags.append("halal")
    return sorted(tags)


def fix(recipes, p1_results):
    """Apply allergen fixes from Phase 1 results and recompute dietary tags."""
    stats = {"allergens_changed": 0, "dietary_changed": 0}

    result_by_id = {r["id"]: r for r in p1_results}

    for recipe in recipes:
        rid = recipe["id"]
        p1 = result_by_id.get(rid)
        if not p1:
            continue

        # Update allergens
        new_allergens = p1["allergens_after"]
        if sorted(recipe.get("computedAllergens", [])) != new_allergens:
            recipe["computedAllergens"] = new_allergens
            stats["allergens_changed"] += 1

        # Recompute dietary tags
        new_tags = compute_dietary_tags(new_allergens)
        # Preserve low-carb (nutrition-based, not allergen-derived)
        old_tags = recipe.get("dietaryTags", [])
        if "low-carb" in old_tags:
            new_tags.append("low-carb")
            new_tags = sorted(set(new_tags))

        if sorted(old_tags) != sorted(new_tags):
            recipe["dietaryTags"] = new_tags
            stats["dietary_changed"] += 1

    return stats
