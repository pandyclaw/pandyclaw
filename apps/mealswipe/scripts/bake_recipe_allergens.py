#!/usr/bin/env python3
"""
Bake per-recipe allergen and canonical ID data into recipes.json.

For each recipe, resolve every ingredient string to canonical IDs via
the same normalization pipeline the Swift IngredientResolver uses,
then union the allergens from all resolved canonicals. Write three
new fields per recipe:

  computedCanonicalIDs: [str]    — list of canonical IDs referenced
  computedAllergens:    [str]    — sorted union of allergen tags
  allergenCoverage:     {        — quality of the allergen computation
    total:        int,             # total ingredients in recipe
    resolved:     int,             # ingredients that hit a canonical
    unresolved:   [str]            # raw strings that didn't resolve
  }

Also cross-checks against the manual `tags` field:
  - If tags contain "gluten-free" but computedAllergens contains "gluten"
    → log mismatch (recipe is wrongly labeled gluten-free)
  - Same for dairy-free, vegetarian, vegan
  - Writes a mismatch report to scripts/recipe_tag_mismatches.txt

This is safety-critical: if we ship allergen filters based on manual
tags alone, users with allergies could get hurt. The computed field is
ground truth; tags are advisory/legacy.

Idempotent — re-running produces the same output (assuming the
canonical dictionary hasn't changed).
"""

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RECIPES_PATH = ROOT / "MealSwipe/MealSwipe/Resources/recipes.json"
CANONICAL_PATH = ROOT / "MealSwipe/MealSwipe/Resources/canonical-ingredients.json"
MISMATCH_REPORT = ROOT / "scripts/recipe_tag_mismatches.txt"
UNRESOLVED_REPORT = ROOT / "scripts/unresolved_recipe_ingredients.txt"


# ----------------------------------------------------------------------
# Normalization — must stay in sync with Swift IngredientResolver.normalize
# ----------------------------------------------------------------------

PUNCTUATION = set(",.()[]/;:\"'")
QUANTITY_UNITS = {
    "kg", "g", "mg", "lb", "lbs", "oz", "ml", "l", "cup", "cups",
    "tbsp", "tablespoon", "tablespoons", "tsp", "teaspoon", "teaspoons",
    "pinch", "dash", "handful", "clove", "cloves", "sprig", "sprigs",
    "piece", "pieces", "slice", "slices", "stick", "sticks", "bunch",
    "can", "cans", "jar", "jars", "package", "packages", "pkg",
}
HEDGES = ("about ", "approximately ", "roughly ", "around ")
PREP_PHRASES = [
    " cut into pieces ", " cut into chunks ", " cut into wedges ",
    " cut into rings ", " cut into half moons ", " cut into thick slices ",
    " cut in cubes ",
    " for garnish ", " to serve ", " to taste ", " for serving ",
    " peeled and chopped ", " peeled and diced ", " peeled and sliced ",
    " bone in ", " bone-in ", " skin on ", " skin-on ",
    " boneless ", " skinless ",
    " very finely ", " very thinly ", " very ripe ",
    " roughly chopped ", " finely chopped ", " finely diced ",
    " finely sliced ", " thinly sliced ", " finely grated ", " finely minced ",
]
PREP_WORDS = {
    "chopped", "diced", "sliced", "minced", "grated", "crushed", "cubed",
    "halved", "quartered", "wedged", "shredded", "julienned", "peeled",
    "seeded", "deseeded", "stemmed", "pitted", "drained", "rinsed",
    "softened", "melted", "cooked", "uncooked", "raw", "fresh", "ripe",
    "very", "finely", "roughly", "thinly", "coarsely",
    "large", "small", "medium",
    "whole", "half", "warm", "hot", "cold", "boiling",
    "plus", "extra", "divided", "optional", "preferably",
    "chilled", "frozen", "toasted", "roasted", "blanched",
}


def normalize(raw: str) -> str:
    s = raw.lower()
    s = "".join(" " if c in PUNCTUATION else c for c in s)
    s = " ".join(s.split())  # collapse whitespace

    # Hedge words
    for hedge in HEDGES:
        if s.startswith(hedge):
            s = s[len(hedge):]

    # Strip leading quantity: digits, fractions, spaces, dots, slashes,
    # and unicode fraction glyphs.
    i = 0
    while i < len(s):
        c = s[i]
        if c.isdigit() or c in ".-/ " or c in "½¼¾⅓⅔⅛⅜⅝⅞":
            i += 1
        else:
            break
    if i > 0:
        s = s[i:].lstrip()
        for unit in QUANTITY_UNITS:
            if s.startswith(unit + " "):
                s = s[len(unit) + 1:]
                break
            if s == unit:
                return ""

    # Strip multi-word prep phrases
    padded = " " + s + " "
    for phrase in PREP_PHRASES:
        while phrase in padded:
            padded = padded.replace(phrase, " ")

    # Strip single prep words (whole-word)
    tokens = padded.split()
    tokens = [t for t in tokens if t not in PREP_WORDS]
    return " ".join(tokens).strip()


def split_compound(raw: str):
    """Split compound ingredient strings into alternative parts."""
    lower = raw.lower()
    if " or " not in lower and "," not in lower and "/" not in lower:
        return [raw]

    # First split on " or "
    or_parts = re.split(r"\s+or\s+", lower)

    # Then split comma-separated parts, but only if the post-comma
    # token isn't a prep modifier.
    prep_after_comma = PREP_WORDS | {"bone", "bone-in", "skin", "skin-on",
                                     "cut", "for", "to", "about", "plus"}
    final = []
    for p in or_parts:
        pieces = [x.strip() for x in p.split(",")]
        current = pieces[0]
        for token in pieces[1:]:
            first_word = token.strip().split(" ")[0] if token.strip() else ""
            if first_word in prep_after_comma:
                current += ", " + token
            else:
                final.append(current)
                current = token
        if current:
            final.append(current)

    return [p.strip() for p in final if p.strip()] or [raw]


# ----------------------------------------------------------------------
# Resolver
# ----------------------------------------------------------------------

class Resolver:
    def __init__(self, canonical_path):
        with open(canonical_path) as f:
            self.bundle = json.load(f)
        self.canonicals = {c["id"]: c for c in self.bundle["canonicals"]}
        # Alias index — cleaned alias -> canonical id. First writer wins.
        self.alias_index = {}
        for c in self.bundle["canonicals"]:
            implicit = [c["name"].lower(), c["id"].replace("_", " ")]
            for alias in list(c.get("aliases", [])) + implicit:
                cleaned = normalize(alias)
                if cleaned and cleaned not in self.alias_index:
                    self.alias_index[cleaned] = c["id"]

    def resolve_single(self, raw: str):
        cleaned = normalize(raw)
        if not cleaned:
            return None
        if cleaned in self.alias_index:
            return self.alias_index[cleaned]
        words = cleaned.split()
        if len(words) > 1:
            for start in range(len(words)):
                candidate = " ".join(words[start:])
                if candidate in self.alias_index:
                    return self.alias_index[candidate]
            for end_off in range(1, len(words)):
                candidate = " ".join(words[:len(words) - end_off])
                if candidate in self.alias_index:
                    return self.alias_index[candidate]
        cleaned_tokens = set(words)
        for cid, c in self.canonicals.items():
            primary = normalize(c["name"])
            primary_tokens = set(primary.split())
            if primary_tokens and primary_tokens.issubset(cleaned_tokens):
                return cid
        return None

    def resolve_all(self, raw: str):
        parts = split_compound(raw)
        ids = []
        seen = set()
        for p in parts:
            cid = self.resolve_single(p)
            if cid and cid not in seen:
                ids.append(cid)
                seen.add(cid)
        return ids

    def allergens(self, canonical_id):
        return self.canonicals.get(canonical_id, {}).get("allergens", [])


# ----------------------------------------------------------------------
# Bake
# ----------------------------------------------------------------------

def bake(recipes, resolver):
    mismatches = []
    total_ingredients = 0
    total_resolved = 0
    all_unresolved = set()

    for recipe in recipes:
        ingredients = recipe.get("ingredients", [])
        total_ingredients += len(ingredients)

        canonical_ids = []
        allergen_set = set()
        unresolved = []

        for ing in ingredients:
            raw_name = ing.get("name", "")
            ids = resolver.resolve_all(raw_name)
            if ids:
                total_resolved += 1
                for cid in ids:
                    if cid not in canonical_ids:
                        canonical_ids.append(cid)
                    for allergen in resolver.allergens(cid):
                        allergen_set.add(allergen)
            else:
                unresolved.append(raw_name)
                all_unresolved.add(raw_name)

        recipe["computedCanonicalIDs"] = canonical_ids
        recipe["computedAllergens"] = sorted(allergen_set)
        recipe["allergenCoverage"] = {
            "total": len(ingredients),
            "resolved": len(ingredients) - len(unresolved),
            "unresolved": unresolved,
        }

        # Cross-check manual tags against computed reality
        tags = [t.lower() for t in recipe.get("tags", [])]
        if "gluten-free" in tags and "gluten" in allergen_set:
            mismatches.append((recipe["id"], recipe["name"], "gluten-free", "gluten"))
        if "dairy-free" in tags and "dairy" in allergen_set:
            mismatches.append((recipe["id"], recipe["name"], "dairy-free", "dairy"))
        if "vegan" in tags and "animal_product" in allergen_set:
            mismatches.append((recipe["id"], recipe["name"], "vegan", "animal_product"))
        if "vegetarian" in tags and "meat" in allergen_set:
            mismatches.append((recipe["id"], recipe["name"], "vegetarian", "meat"))

    return mismatches, total_ingredients, total_resolved, all_unresolved


def main():
    resolver = Resolver(CANONICAL_PATH)
    with open(RECIPES_PATH) as f:
        recipes = json.load(f)

    print(f"Loaded {len(resolver.canonicals)} canonicals")
    print(f"Baking {len(recipes)} recipes...")

    mismatches, total_ing, total_resolved, unresolved = bake(recipes, resolver)

    # Atomic write
    tmp = RECIPES_PATH.with_suffix(".json.tmp")
    with open(tmp, "w") as f:
        json.dump(recipes, f, indent=2, ensure_ascii=False)
    tmp.replace(RECIPES_PATH)

    # Reports
    coverage_pct = (total_resolved / total_ing * 100) if total_ing else 0
    print(f"\nIngredient coverage: {total_resolved}/{total_ing} = {coverage_pct:.1f}%")
    print(f"Unique unresolved strings: {len(unresolved)}")
    print(f"Tag mismatches: {len(mismatches)}")

    with open(MISMATCH_REPORT, "w") as f:
        f.write(f"Recipe tag vs computed-allergen mismatches ({len(mismatches)} total)\n")
        f.write("=" * 80 + "\n\n")
        f.write("Recipes where the manually-set tag contradicts the computed allergens.\n")
        f.write("These are potential safety bugs — the recipe claims to be safe but the\n")
        f.write("ingredients actually contain the allergen the tag claims it lacks.\n\n")
        for rid, name, tag, allergen in mismatches:
            f.write(f"  {rid}  |  {name}\n")
            f.write(f"    tag: {tag}  ->  but has allergen: {allergen}\n\n")

    with open(UNRESOLVED_REPORT, "w") as f:
        f.write(f"Unresolved recipe ingredient strings ({len(unresolved)} unique)\n")
        f.write("=" * 80 + "\n\n")
        for s in sorted(unresolved):
            f.write(f"  {s}\n")

    print(f"\nReports:")
    print(f"  {MISMATCH_REPORT}")
    print(f"  {UNRESOLVED_REPORT}")

    # Sample mismatches for stdout
    if mismatches:
        print(f"\nSample mismatches (first 15):")
        for rid, name, tag, allergen in mismatches[:15]:
            print(f"  {name}: tag='{tag}' but contains {allergen}")


if __name__ == "__main__":
    main()
