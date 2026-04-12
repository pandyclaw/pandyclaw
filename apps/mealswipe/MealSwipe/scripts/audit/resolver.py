"""Python port of IngredientResolver.swift — resolves free-form ingredient
strings to canonical IDs using the bundled canonical-ingredients.json."""
import re
from .canonical_store import CanonicalStore


# Prep modifiers that follow a comma — don't split on these
PREP_AFTER_COMMA = {
    "chopped", "diced", "sliced", "minced", "grated", "crushed",
    "cubed", "halved", "quartered", "wedged", "shredded",
    "julienned", "peeled", "seeded", "deseeded", "stemmed",
    "pitted", "drained", "rinsed", "softened", "melted",
    "cooked", "uncooked", "raw", "whole", "finely", "roughly",
    "thinly", "coarsely", "very", "cut", "bone", "bone-in",
    "skin", "skin-on", "boneless", "skinless", "for", "to",
    "about", "approximately", "plus", "divided", "optional",
    "preferably", "ripe", "fresh", "dried", "toasted",
    "roasted", "charred", "blanched", "poached", "pureed",
    "mashed", "smashed", "warm", "hot", "cold",
}

# Multi-word prep phrases to strip
PREP_PHRASES = [
    "cut into pieces", "cut into chunks", "cut into wedges", "cut into rings",
    "cut into half moons", "cut into thick slices", "cut in cubes",
    "for garnish", "to serve", "to taste", "for serving",
    "peeled and chopped", "peeled and diced", "peeled and sliced",
    "bone in", "bone-in", "skin on", "skin-on", "boneless", "skinless",
    "very finely", "very thinly", "very ripe",
    "roughly chopped", "finely chopped", "finely diced", "finely sliced",
    "thinly sliced", "finely grated", "finely minced",
]

# Single prep words to strip
PREP_WORDS = [
    "chopped", "diced", "sliced", "minced", "grated", "crushed", "cubed",
    "halved", "quartered", "wedged", "shredded", "julienned", "peeled",
    "seeded", "deseeded", "stemmed", "pitted", "drained", "rinsed",
    "softened", "melted", "cooked", "uncooked", "raw", "fresh", "ripe",
    "very", "finely", "roughly", "thinly", "coarsely",
    "large", "small", "medium",
    "whole", "half", "warm", "hot", "cold", "boiling", "room temperature",
    "plus extra", "extra", "divided", "optional", "preferably",
    "chilled", "frozen",
]

# Units to strip after quantities
UNITS = [
    "kg", "g", "mg", "lb", "lbs", "oz", "ml", "l", "cup", "cups",
    "tbsp", "tablespoon", "tablespoons", "tsp", "teaspoon", "teaspoons",
    "pinch", "dash", "handful", "clove", "cloves", "sprig", "sprigs",
    "piece", "pieces", "slice", "slices", "stick", "sticks", "bunch",
    "can", "cans", "jar", "jars", "package", "packages", "pkg",
]


class IngredientResolver:
    def __init__(self, store: CanonicalStore):
        self.store = store
        self.alias_index: dict[str, str] = {}
        self._build_index()

    def _build_index(self):
        for c in self.store.all_items():
            cid = c["id"]
            implicit = [
                c["name"].lower(),
                cid.replace("_", " "),
            ]
            for alias in c.get("aliases", []) + implicit:
                cleaned = self.normalize(alias)
                if cleaned and cleaned not in self.alias_index:
                    self.alias_index[cleaned] = cid

    def resolve_all(self, raw_string: str) -> list[str]:
        """Resolve a free-form ingredient to ALL canonical IDs (for allergens)."""
        parts = self.split_compound(raw_string)
        ids = []
        seen = set()
        for part in parts:
            cid = self._resolve_single(part)
            if cid and cid not in seen:
                ids.append(cid)
                seen.add(cid)
        return ids

    def resolve(self, raw_string: str) -> str | None:
        """Resolve to the first canonical ID (for pantry matching)."""
        ids = self.resolve_all(raw_string)
        return ids[0] if ids else None

    def _resolve_single(self, raw_string: str) -> str | None:
        cleaned = self.normalize(raw_string)
        if not cleaned:
            return None

        # 1. Direct alias hit
        if cleaned in self.alias_index:
            return self.alias_index[cleaned]

        # 2. Substring trimming
        words = cleaned.split()
        if len(words) > 1:
            # Trailing substrings
            for start in range(len(words)):
                candidate = " ".join(words[start:])
                if candidate in self.alias_index:
                    return self.alias_index[candidate]
            # Leading substrings
            for end_offset in range(1, len(words)):
                candidate = " ".join(words[:len(words) - end_offset])
                if candidate in self.alias_index:
                    return self.alias_index[candidate]

        # 3. Token-containment fallback
        cleaned_tokens = set(words)
        for c in self.store.all_items():
            primary = self.normalize(c["name"])
            primary_tokens = set(primary.split())
            if primary_tokens and primary_tokens.issubset(cleaned_tokens):
                return c["id"]

        return None

    @staticmethod
    def split_compound(raw: str) -> list[str]:
        """Split compound ingredient strings like 'X, Y, or Z'."""
        lower = raw.lower()
        if " or " not in lower and "," not in lower and "/" not in lower:
            return [raw]

        # Split on " or "
        or_parts = []
        working = lower
        while " or " in working:
            idx = working.index(" or ")
            or_parts.append(working[:idx])
            working = working[idx + 4:]
        or_parts.append(working)

        if len(or_parts) == 1:
            or_parts = [lower]

        # Split each part on ingredient commas
        final = []
        for part in or_parts:
            final.extend(IngredientResolver._split_on_ingredient_commas(part))

        cleaned = [p.strip() for p in final if p.strip()]
        return cleaned if cleaned else [raw]

    @staticmethod
    def _split_on_ingredient_commas(input_str: str) -> list[str]:
        tokens = input_str.split(",")
        parts = []
        current = ""
        for idx, token in enumerate(tokens):
            if idx == 0:
                current = token
                continue
            trimmed = token.strip()
            first_word = trimmed.split()[0] if trimmed.split() else ""
            if first_word in PREP_AFTER_COMMA:
                current += ", " + token
            else:
                parts.append(current)
                current = token
        if current:
            parts.append(current)
        return parts

    @staticmethod
    def normalize(raw: str) -> str:
        s = raw.lower()

        # Replace punctuation with spaces
        s = re.sub(r'[,.\(\)\[\]/;:"\']', ' ', s)

        # Collapse whitespace
        s = " ".join(s.split())

        # Strip leading quantity
        s = IngredientResolver._strip_leading_quantity(s)

        # Strip prep words
        s = IngredientResolver._strip_prep_words(s)

        return s.strip()

    @staticmethod
    def _strip_leading_quantity(s: str) -> str:
        # Drop leading hedge words
        for hedge in ["about ", "approximately ", "roughly ", "around "]:
            if s.startswith(hedge):
                s = s[len(hedge):]

        # Consume leading digits/fractions/spaces/dots
        idx = 0
        fraction_chars = set("½¼¾⅓⅔⅛⅜⅝⅞")
        while idx < len(s):
            c = s[idx]
            if c.isdigit() or c in "./-  " or c in fraction_chars:
                idx += 1
            else:
                break

        if idx > 0:
            s = s[idx:]
            # Try to consume a unit token
            for unit in UNITS:
                if s.startswith(unit + " "):
                    s = s[len(unit) + 1:]
                    break
                if s == unit:
                    return ""

        return s

    @staticmethod
    def _strip_prep_words(s: str) -> str:
        s = " " + s + " "

        # Multi-word phrases first
        for phrase in PREP_PHRASES:
            padded = " " + phrase + " "
            while padded in s:
                s = s.replace(padded, " ")

        # Single words
        for word in PREP_WORDS:
            padded = " " + word + " "
            while padded in s:
                s = s.replace(padded, " ")

        return " ".join(s.split())
