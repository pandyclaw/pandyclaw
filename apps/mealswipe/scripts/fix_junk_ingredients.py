#!/usr/bin/env python3
"""
Fix two classes of broken recipe ingredient entries:

1. Parser swap bug: the ingredient name ended up in the `unit` field
   and the prep modifier in the `name` field. Example:
     {amount: "3", unit: "limes", name: "juiced"}
   Fixed to:
     {amount: "3", unit: "", name: "limes, juiced"}

2. Real ingredients that need canonical aliases: add aliases to
   canonical-ingredients.json so the resolver can match them.

Idempotent.
"""

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RECIPES_PATH = ROOT / "MealSwipe/MealSwipe/Resources/recipes.json"
CANONICAL_PATH = ROOT / "MealSwipe/MealSwipe/Resources/canonical-ingredients.json"

# Names that are clearly prep modifiers, not ingredient names.
# If recipe.ingredient.name is one of these, the real ingredient
# is probably in the unit field.
PREP_ONLY_NAMES = {
    "juiced", "halved", "julienned", "sliced", "diced", "minced",
    "finely chopped", "thinly sliced", "peeled and diced", "warmed",
    "split open", "split lengthwise", "separated", "250g each",
}

# Names that are dangling fragments — need context from the unit field
DANGLING_NAMES = {
    "bulb sliced": lambda unit: f"{unit} bulb, sliced",
    "pod": lambda unit: f"{unit} pod",
    "leaf": lambda unit: f"{unit} leaf",
    "leaves": lambda unit: f"{unit} leaves",
    "legs": lambda unit: f"{unit} legs",
    "steaks": lambda unit: f"{unit} steaks",
    "strips": lambda unit: f"{unit} strips",
}

# Real ingredients needing canonical aliases
# Format: raw_name -> (canonical_id, alias_to_add)
ALIAS_ADDITIONS = {
    "German mustard": ("whole_grain_mustard", "german mustard"),
    "chile powder": ("chili_powder", "chile powder"),
    "chili": ("chili_pepper", "chili"),
    "chili paste": ("chili_paste", "chili paste"),
    "tonkatsu pork cutlet": ("pork_loin", "tonkatsu pork cutlet"),
    "smoked pork ribs": ("pork_ribs", "smoked pork ribs"),
    "natural sausage casing": ("sausage_generic", "natural sausage casing"),
    "ya cai preserved mustard": ("preserved_vegetables", "ya cai preserved mustard"),
}

# New canonicals for ingredients that have no reasonable existing match
NEW_CANONICALS = [
    {
        "id": "rasam_powder",
        "name": "Rasam Powder",
        "category": "spices_herbs",
        "allergens": [],
        "aliases": ["rasam powder", "rasam masala", "rasam spice mix"],
        "substitutes": ["sambar_powder"],
    },
    {
        "id": "sambar_powder",
        "name": "Sambar Powder",
        "category": "spices_herbs",
        "allergens": [],
        "aliases": ["sambar powder", "sambhar powder", "sambar masala", "sambhar masala"],
        "substitutes": ["rasam_powder", "curry_powder"],
    },
]


def fix_recipes(recipes):
    fixed = 0
    for recipe in recipes:
        for ing in recipe.get("ingredients", []):
            name = ing.get("name", "")
            unit = ing.get("unit", "")

            # Case 1: name is a bare prep modifier
            if name in PREP_ONLY_NAMES and unit:
                ing["name"] = f"{unit}, {name}" if name not in ("250g each",) else unit
                ing["unit"] = ""
                fixed += 1

            # Case 2: name is a dangling fragment
            elif name in DANGLING_NAMES and unit:
                ing["name"] = DANGLING_NAMES[name](unit)
                ing["unit"] = ""
                fixed += 1

            # Case 3: compound string that should resolve better
            # "green pepper, sliced into rings" — already resolves
            # "smoked sausage (Pinkel or Kochwurst)" — compound split handles it
            # "thin beef round slices (about 150g each)" — resolver should catch "beef round"
            # "tubular pasta (pastitsio no. 2)" — resolver should catch "pasta"

    return fixed


def fix_canonicals(canonical_data):
    by_id = {c["id"]: c for c in canonical_data["canonicals"]}
    added_aliases = 0
    added_canonicals = 0

    # Add aliases to existing canonicals
    for raw_name, (cid, alias) in ALIAS_ADDITIONS.items():
        if cid in by_id:
            existing = {a.lower() for a in by_id[cid].get("aliases", [])}
            if alias.lower() not in existing:
                by_id[cid].setdefault("aliases", []).append(alias)
                added_aliases += 1
        else:
            print(f"  skip alias for missing canonical: {cid}")

    # Add new canonicals
    existing_ids = {c["id"] for c in canonical_data["canonicals"]}
    for new in NEW_CANONICALS:
        if new["id"] not in existing_ids:
            canonical_data["canonicals"].append(new)
            added_canonicals += 1

    return added_aliases, added_canonicals


def main():
    with open(RECIPES_PATH) as f:
        recipes = json.load(f)
    with open(CANONICAL_PATH) as f:
        canonical_data = json.load(f)

    # Fix recipes
    fixed = fix_recipes(recipes)
    print(f"Recipe ingredient entries fixed: {fixed}")

    # Fix canonicals
    added_aliases, added_canonicals = fix_canonicals(canonical_data)
    print(f"Canonical aliases added: {added_aliases}")
    print(f"New canonicals added: {added_canonicals}")

    # Atomic writes
    tmp = RECIPES_PATH.with_suffix(".json.tmp")
    with open(tmp, "w") as f:
        json.dump(recipes, f, indent=2, ensure_ascii=False)
    tmp.replace(RECIPES_PATH)

    tmp = CANONICAL_PATH.with_suffix(".json.tmp")
    with open(tmp, "w") as f:
        json.dump(canonical_data, f, indent=2, ensure_ascii=False)
    tmp.replace(CANONICAL_PATH)

    print("Done. Re-run bake_recipe_allergens.py to update computed fields.")


if __name__ == "__main__":
    main()
