"""Phase 2: Ingredient integrity audit.
Checks name-vs-ingredient consistency, duplicate names, identical ingredient sets."""
from collections import Counter


# Recipe name keywords that imply specific ingredients must be present
NAME_INGREDIENT_KEYWORDS = {
    "chicken": ["chicken"],
    "beef": ["beef", "steak", "brisket", "oxtail", "sirloin", "ribeye", "chuck", "flank"],
    "pork": ["pork", "bacon", "ham", "prosciutto", "pancetta", "guanciale", "chorizo", "sausage", "lardons"],
    "lamb": ["lamb", "mutton"],
    "duck": ["duck"],
    "turkey": ["turkey"],
    "salmon": ["salmon"],
    "tuna": ["tuna"],
    "shrimp": ["shrimp", "prawn"],
    "crab": ["crab"],
    "lobster": ["lobster"],
    "clam": ["clam"],
    "oyster": ["oyster"],
    "mussel": ["mussel"],
    "fish": ["fish", "cod", "tilapia", "halibut", "snapper", "bass", "trout",
             "sardine", "anchov", "mackerel", "bream", "hake", "catfish"],
    "meatball": ["ground", "mince", "beef", "pork", "lamb", "turkey", "chicken"],
    "bacon": ["bacon"],
    "sausage": ["sausage", "chorizo", "kielbasa", "bratwurst", "andouille"],
    "steak": ["steak", "ribeye", "sirloin", "tenderloin", "strip"],
}


def run(recipes):
    """Returns dict of issues grouped by category."""
    issues = {
        "name_ingredient_mismatch": [],
        "duplicate_names": [],
        "identical_ingredients": [],
        "few_ingredients": [],
    }

    # 1. Name-vs-ingredient check
    for r in recipes:
        name_lower = r["name"].lower()
        ings_text = " ".join(i["name"].lower() for i in r["ingredients"])

        for name_kw, ing_keywords in NAME_INGREDIENT_KEYWORDS.items():
            # Check if recipe name contains this keyword
            if name_kw not in name_lower:
                continue
            # Skip false positives: "eggplant" != "egg", "chickpea" != "chicken"
            if name_kw == "chicken" and ("chickpea" in name_lower or "chick pea" in name_lower):
                continue
            # Check if any expected ingredient keyword appears
            found = any(ik in ings_text for ik in ing_keywords)
            if not found:
                issues["name_ingredient_mismatch"].append({
                    "recipe": r["name"],
                    "expected_keyword": name_kw,
                    "ingredients": [i["name"] for i in r["ingredients"]],
                })

    # 2. Duplicate names
    name_counts = Counter(r["name"] for r in recipes)
    for name, count in name_counts.items():
        if count > 1:
            ids = [r["id"] for r in recipes if r["name"] == name]
            issues["duplicate_names"].append({
                "name": name, "count": count, "ids": ids,
            })

    # 3. Identical ingredient sets
    def ing_hash(r):
        return tuple(sorted(i["name"].lower().strip() for i in r["ingredients"]))

    hash_groups: dict[tuple, list[str]] = {}
    for r in recipes:
        h = ing_hash(r)
        hash_groups.setdefault(h, []).append(r["name"])

    for h, names in hash_groups.items():
        if len(names) > 1:
            issues["identical_ingredients"].append({
                "count": len(names),
                "recipes": names[:10],
                "sample_ingredients": list(h)[:5],
            })

    # 4. Few ingredients
    for r in recipes:
        if len(r["ingredients"]) < 3:
            issues["few_ingredients"].append({
                "recipe": r["name"],
                "count": len(r["ingredients"]),
            })

    return issues
