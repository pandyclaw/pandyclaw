#!/usr/bin/env python3
"""Add allergen tags to canonical-ingredients.json.

Rule-based tagger. Safety over convenience: when in doubt, add the tag.
Run: python3 add_allergens.py
"""
import json
import re
import sys
from collections import Counter
from pathlib import Path

FILE = Path(__file__).resolve().parents[1] / "MealSwipe" / "MealSwipe" / "Resources" / "canonical-ingredients.json"

# Valid tag set
VALID_TAGS = {
    "gluten", "wheat", "dairy", "egg", "soy", "peanut", "tree_nut",
    "shellfish", "fish", "sesame", "sulfite", "alcohol", "pork", "beef",
    "meat", "animal_product",
}


def haystack(entry):
    """Build a lowercase searchable string from id, name, aliases, notes."""
    parts = [entry.get("id", ""), entry.get("name", "")]
    parts.extend(entry.get("aliases", []) or [])
    n = entry.get("notes")
    if n:
        parts.append(n)
    return " | ".join(p.lower() for p in parts if p)


def any_of(h, terms):
    """Word-boundary match. Every term is matched as a whole word/phrase
    so 'eel' doesn't hit 'peeled', 'ham' doesn't hit 'graham', etc.
    Multi-word phrases still work since \b anchors at both ends."""
    for t in terms:
        if re.search(r'\b' + re.escape(t) + r'\b', h):
            return True
    return False


# --- Keyword lists ----------------------------------------------------------

GLUTEN_WORDS = [
    "wheat", "barley", "rye", "spelt", "semolina", "farro", "triticale",
    "bulgur", "couscous", "seitan", "malt", "graham", "kamut", "einkorn",
    "durum", "bread flour", "all-purpose flour", "all purpose flour",
    "ap flour", "cake flour", "pastry flour", "self-rising flour",
    "self rising flour", "bread crumb", "breadcrumb", "panko",
    "pasta", "spaghetti", "linguine", "fettuccine", "penne", "rigatoni",
    "macaroni", "orzo", "lasagna", "lasagne", "ravioli", "tortellini",
    "gnocchi", "udon", "ramen", "soba",  # soba often has wheat
    "egg noodle", "chow mein", "lo mein", "wonton", "dumpling wrapper",
    "phyllo", "filo", "puff pastry", "pie crust", "pizza dough",
    "flour tortilla", "pita", "naan", "bagel", "bread", "biscuit",
    "cracker", "pretzel", "croissant", "brioche", "challah", "ciabatta",
    "baguette", "focaccia", "sourdough", "english muffin", "crumpet",
    "cake mix", "pancake mix", "waffle", "muffin", "cookie", "brownie",
    "donut", "doughnut", "scone", "croutons", "stuffing",
    "beer", "ale", "lager", "stout", "porter", "wheat beer",
    "hoisin", "teriyaki",  # typically contain wheat
    "oyster sauce",  # typically contains wheat
    "oats", "oat ", "oatmeal", "rolled oat", "steel cut", "quick oat",
]

WHEAT_WORDS = [
    "wheat", "semolina", "durum", "spelt", "farro", "bulgur", "kamut",
    "einkorn", "triticale", "graham",
    "all-purpose flour", "all purpose flour", "ap flour", "bread flour",
    "cake flour", "pastry flour", "self-rising flour", "self rising flour",
    "bread crumb", "breadcrumb", "panko",
    "pasta", "spaghetti", "linguine", "fettuccine", "penne", "rigatoni",
    "macaroni", "orzo", "lasagna", "lasagne", "ravioli", "tortellini",
    "udon", "ramen", "egg noodle", "chow mein", "lo mein", "wonton",
    "dumpling wrapper", "phyllo", "filo", "puff pastry", "pie crust",
    "pizza dough", "flour tortilla", "pita", "naan", "bagel", "bread",
    "biscuit", "cracker", "pretzel", "croissant", "brioche", "challah",
    "ciabatta", "baguette", "focaccia", "sourdough", "english muffin",
    "crumpet", "cake mix", "pancake mix", "waffle", "muffin", "cookie",
    "brownie", "donut", "doughnut", "scone", "croutons", "stuffing",
    "couscous", "seitan",
]

DAIRY_WORDS = [
    "milk", "butter", "cream", "yogurt", "yoghurt", "cheese", "ghee",
    "whey", "casein", "lactose", "curd", "quark", "kefir", "buttermilk",
    "half and half", "half-and-half", "condensed milk", "evaporated milk",
    "sour cream", "creme fraiche", "crème fraîche", "mascarpone",
    "ricotta", "mozzarella", "parmesan", "parmigiano", "pecorino",
    "cheddar", "gouda", "brie", "camembert", "feta", "halloumi",
    "gorgonzola", "blue cheese", "bleu cheese", "roquefort", "manchego",
    "asiago", "provolone", "gruyere", "gruyère", "emmental", "fontina",
    "havarti", "monterey jack", "pepper jack", "cream cheese",
    "cottage cheese", "paneer", "queso", "cotija", "oaxaca",
    "ice cream", "gelato", "custard", "pudding",
]

EGG_WORDS = [
    "egg", "eggs", "mayo", "mayonnaise", "aioli", "meringue",
    "egg yolk", "egg white", "egg noodle", "hollandaise", "béarnaise",
    "bearnaise", "custard", "frittata", "omelet", "omelette", "quiche",
    "fresh pasta",
]

SOY_WORDS = [
    "soy", "soybean", "soya", "tofu", "tempeh", "edamame", "miso",
    "natto", "tamari", "shoyu", "soy sauce", "soy milk", "soy protein",
    "textured vegetable protein", "tvp", "soybean oil",
]

PEANUT_WORDS = [
    "peanut", "groundnut", "goober", "satay",
]

TREE_NUT_WORDS = [
    "almond", "walnut", "pecan", "cashew", "pistachio", "hazelnut",
    "filbert", "brazil nut", "macadamia", "pine nut", "pinenut",
    "chestnut", "coconut", "praline", "marzipan", "nutella",
    "nut butter",  # generic
]

SHELLFISH_WORDS = [
    "shrimp", "prawn", "crab", "lobster", "crayfish", "crawfish",
    "langoustine", "mussel", "clam", "oyster", "scallop", "squid",
    "calamari", "octopus", "abalone", "cockle", "whelk", "periwinkle",
    "krill",
]

FISH_WORDS = [
    "salmon", "tuna", "cod", "halibut", "trout", "bass", "sardine",
    "mackerel", "herring", "anchovy", "anchovies", "tilapia", "snapper",
    "grouper", "mahi", "swordfish", "flounder", "sole", "pollock",
    "haddock", "catfish", "perch", "pike", "pompano", "monkfish",
    "barramundi", "branzino", "turbot", "sea bass", "rockfish", "skate",
    "eel", "caviar", "roe", "ikura", "masago", "tobiko", "bottarga",
    "fish sauce", "nam pla", "nuoc mam", "colatura",
    "bonito", "katsuobushi", "dashi", "worcestershire",
    "fish stock", "fumet",
]

SESAME_WORDS = [
    "sesame", "tahini", "gomashio", "za'atar", "zaatar", "furikake",
    "benne",
]

SULFITE_WORDS = [
    "wine", "sherry", "port wine", "marsala", "vermouth", "champagne",
    "prosecco", "sparkling wine", "red wine", "white wine",
    "dried apricot", "dried fig", "raisin", "sultana", "currant",
    "wine vinegar", "balsamic", "sherry vinegar", "champagne vinegar",
    "molasses",
]

ALCOHOL_WORDS = [
    "wine", "beer", "ale", "lager", "stout", "porter", "sake", "mirin",
    "vodka", "gin", "rum", "whiskey", "whisky", "bourbon", "scotch",
    "tequila", "mezcal", "brandy", "cognac", "armagnac", "sherry",
    "port wine", "marsala", "vermouth", "champagne", "prosecco",
    "liqueur", "cointreau", "grand marnier", "kahlua", "amaretto",
    "kirsch", "grappa", "calvados", "chartreuse", "absinthe",
    "vanilla extract", "almond extract", "rum extract",
    "cooking wine", "shaoxing",
]

PORK_WORDS = [
    "pork", "bacon", "pancetta", "prosciutto", "ham", "lardon", "lardo",
    "guanciale", "speck", "capocollo", "coppa", "jamon", "jamón",
    "serrano", "mortadella", "salami",  # often pork
    "pepperoni",  # usually pork/beef
    "chorizo",  # often pork
    "italian sausage", "bratwurst", "kielbasa", "andouille",
    "lard", "pig", "piglet", "suckling", "hog", "sow",
    "spare rib", "pork belly", "pork shoulder", "pork loin",
    "pork chop", "pork tenderloin", "pork butt",
]

BEEF_WORDS = [
    "beef", "steak", "sirloin", "ribeye", "rib-eye", "rib eye",
    "tenderloin", "filet", "fillet mignon", "filet mignon",
    "new york strip", "porterhouse", "t-bone", "t bone",
    "brisket", "chuck", "flank", "skirt", "hanger", "tri-tip", "tri tip",
    "short rib", "oxtail", "ground beef", "hamburger", "minced beef",
    "veal", "corned beef", "pastrami",  # beef
    "cow", "cattle", "bull", "ox ",
]

# Ingredients that get "meat" because they're meat-ish but not beef/pork
POULTRY_WORDS = [
    "chicken", "turkey", "duck", "goose", "quail", "pheasant", "cornish",
    "squab", "partridge", "guinea fowl", "poultry",
]

OTHER_MEAT_WORDS = [
    "lamb", "mutton", "goat", "venison", "bison", "buffalo", "elk",
    "rabbit", "hare", "kangaroo", "ostrich", "frog leg", "alligator",
    "gelatin", "gelatine", "tallow", "suet", "schmaltz", "bone marrow",
    "liver", "kidney", "tripe", "sweetbread", "heart",  # organ meats, generic
    "foie gras", "pate", "pâté", "rillette", "blood sausage",
]

HONEY_WORDS = ["honey"]


def tag_entry(entry):
    h = haystack(entry)
    cat = entry.get("category", "")
    tags = set()

    # --- Gluten / wheat
    if any_of(h, GLUTEN_WORDS):
        tags.add("gluten")
    if any_of(h, WHEAT_WORDS):
        tags.add("wheat")
        tags.add("gluten")  # wheat implies gluten

    # --- Dairy
    if any_of(h, DAIRY_WORDS):
        # Exclude false positives: coconut milk, almond milk, soy milk, oat milk, rice milk, cashew milk
        fp = False
        for plant in ["coconut milk", "coconut cream", "almond milk", "soy milk",
                      "oat milk", "rice milk", "cashew milk", "hemp milk",
                      "pea milk", "hazelnut milk", "macadamia milk"]:
            if plant in h:
                # Only a false positive if the whole entry is about the plant milk
                name = (entry.get("id", "") + " " + entry.get("name", "")).lower()
                if plant.split()[0] in name and "milk" in name:
                    fp = True
                    break
        # peanut butter / nut butter / cocoa butter / shea butter / apple butter are not dairy
        name_lc = (entry.get("id", "") + " " + entry.get("name", "")).lower()
        non_dairy_butters = ["peanut butter", "almond butter", "cashew butter",
                             "nut butter", "cocoa butter", "shea butter",
                             "apple butter", "sunflower butter", "seed butter",
                             "tahini"]
        if any(b in name_lc for b in non_dairy_butters):
            # Only dairy-exclude if the ingredient *is* one of these
            fp = True
        # "buttercup", "butterhead lettuce", "butternut" false positives
        if "butternut" in name_lc or "butterhead" in name_lc or "buttercup" in name_lc:
            fp = True
        # "cream of tartar" is not dairy
        if "cream of tartar" in name_lc:
            fp = True
        # coconut cream check
        if "coconut" in name_lc and ("milk" in name_lc or "cream" in name_lc):
            fp = True

        if not fp:
            tags.add("dairy")

    # Category catch-all: anything in dairy_eggs defaults to dairy unless
    # it's specifically an egg-only product.
    if cat == "dairy_eggs":
        name_lc_de = (entry.get("id", "") + " " + entry.get("name", "")).lower()
        egg_only_markers = ["egg white", "egg yolk", "whole egg", "eggs",
                            "egg substitute", "egg replacer", "egg_white",
                            "egg_yolk", "whole_egg"]
        # If it's literally just "egg"/"eggs", only tag egg
        if name_lc_de.strip() in ("egg eggs", "eggs eggs", "egg egg"):
            pass
        is_egg_only = (
            any(m in name_lc_de for m in egg_only_markers)
            and "nog" not in name_lc_de
            and "cream" not in name_lc_de
            and "butter" not in name_lc_de
            and "cheese" not in name_lc_de
            and "milk" not in name_lc_de
            and "yogurt" not in name_lc_de
        )
        if not is_egg_only:
            tags.add("dairy")

    # --- Egg
    if any_of(h, EGG_WORDS):
        # false positive: eggplant
        name_lc = (entry.get("id", "") + " " + entry.get("name", "")).lower()
        if "eggplant" in name_lc or "egg plant" in name_lc:
            pass
        else:
            tags.add("egg")

    # --- Soy
    if any_of(h, SOY_WORDS):
        tags.add("soy")

    # --- Peanut
    if any_of(h, PEANUT_WORDS):
        tags.add("peanut")

    # --- Tree nut
    if any_of(h, TREE_NUT_WORDS):
        tags.add("tree_nut")

    # --- Shellfish
    if any_of(h, SHELLFISH_WORDS):
        tags.add("shellfish")

    # --- Fish
    if any_of(h, FISH_WORDS):
        tags.add("fish")

    # --- Sesame
    if any_of(h, SESAME_WORDS):
        tags.add("sesame")

    # --- Sulfite
    if any_of(h, SULFITE_WORDS):
        tags.add("sulfite")

    # --- Alcohol
    if any_of(h, ALCOHOL_WORDS):
        tags.add("alcohol")

    # --- Pork
    if any_of(h, PORK_WORDS):
        tags.add("pork")

    # --- Beef
    if any_of(h, BEEF_WORDS):
        # False positives: "beefsteak tomato", "beef_tomato"
        name_lc = (entry.get("id", "") + " " + entry.get("name", "")).lower()
        if "tomato" in name_lc:
            pass
        else:
            tags.add("beef")

    # Poultry / other meats -> "meat"
    poultry = any_of(h, POULTRY_WORDS)
    other_meat = any_of(h, OTHER_MEAT_WORDS)

    # Category-based meat detection: meat_seafood category
    if cat == "meat_seafood":
        # If none of the specific tags hit yet for this entry, still tag as meat
        # We'll add meat below based on any meat-ish indicator.
        pass

    # --- Compositional: meat
    if ("beef" in tags or "pork" in tags or "fish" in tags or
            "shellfish" in tags or poultry or other_meat):
        tags.add("meat")

    # If in meat_seafood category but nothing matched, still tag meat (catch-all safety)
    if cat == "meat_seafood" and "meat" not in tags:
        # e.g., generic "stock", "bone broth" etc
        tags.add("meat")

    # --- Compositional: animal_product
    if any(t in tags for t in ("dairy", "egg", "meat", "fish", "shellfish",
                                "beef", "pork")):
        tags.add("animal_product")

    # Honey and gelatin -> animal_product
    if any_of(h, HONEY_WORDS):
        tags.add("animal_product")
    if "gelatin" in h or "gelatine" in h:
        tags.add("meat")
        tags.add("animal_product")

    # Bee pollen, royal jelly
    if "bee pollen" in h or "royal jelly" in h or "beeswax" in h:
        tags.add("animal_product")

    # Worcestershire -> fish (anchovy)
    if "worcestershire" in h:
        tags.update(["fish", "meat", "animal_product"])

    # Caesar dressing -> egg + fish + dairy likely
    if "caesar" in h and "dress" in h:
        tags.update(["egg", "fish", "dairy", "animal_product", "meat"])

    # Stock cubes / bouillon catch-all: commercial often contains gluten/soy/dairy
    name_lc = (entry.get("id", "") + " " + entry.get("name", "")).lower()
    if ("bouillon" in name_lc or "stock cube" in name_lc or
            "stock_cube" in name_lc or "broth cube" in name_lc):
        tags.update(["gluten", "soy"])

    # --- Targeted false-positive corrections -------------------------------
    eid = entry.get("id", "")
    name_lc2 = (eid + " " + entry.get("name", "")).lower()

    # Serrano pepper (produce) — not pork (serrano ham is a different canonical)
    if eid == "serrano" or "pepper" in name_lc2 or "chile" in name_lc2 or "chili" in name_lc2:
        if cat == "produce":
            tags.discard("pork")
            tags.discard("meat")
            tags.discard("animal_product")

    # Butter lettuce, butterhead lettuce — not dairy
    if "lettuce" in name_lc2:
        tags.discard("dairy")
        tags.discard("animal_product")

    # Oyster mushroom — not shellfish
    if "mushroom" in name_lc2 and cat == "produce":
        tags.discard("shellfish")
        tags.discard("meat")
        tags.discard("animal_product")

    # Artichoke hearts — "heart" is the vegetable center, not organ meat
    if "artichoke" in name_lc2:
        tags.discard("meat")
        tags.discard("animal_product")

    # Kidney beans, cannellini (kidney-shaped), pigeon peas (toor dal) — legumes, not meat
    if cat == "pantry_grains" and any(x in name_lc2 for x in
            ["kidney bean", "kidney_bean", "cannellini", "toor", "pigeon pea",
             "lima", "butter bean", "butter_bean", "hemp"]):
        tags.discard("meat")
        tags.discard("pork")
        tags.discard("beef")
        tags.discard("dairy")
        tags.discard("animal_product")

    # Poultry seasoning — herb blend, no actual poultry
    if "seasoning" in name_lc2 and cat == "spices_herbs":
        tags.discard("meat")
        tags.discard("animal_product")
        tags.discard("pork")
        tags.discard("beef")

    # Vegan mayo / vegan anything — remove egg/dairy/meat
    if "vegan" in name_lc2:
        tags.discard("egg")
        tags.discard("dairy")
        tags.discard("meat")
        tags.discard("fish")
        tags.discard("shellfish")
        tags.discard("pork")
        tags.discard("beef")
        tags.discard("animal_product")

    # Mushroom sauce (vegetarian oyster alias) — it's vegetarian; don't tag shellfish/meat
    if eid == "mushroom_sauce":
        tags.discard("shellfish")
        tags.discard("meat")
        tags.discard("animal_product")

    # Steak sauce — A1 etc is plant-based despite "steak" in name
    if eid == "steak_sauce":
        tags.discard("beef")
        tags.discard("meat")
        tags.discard("animal_product")

    # Fish in meat_seafood: remove "beef" (from "steak" aliases like "salmon steak")
    # and "pork" (from "ham" anywhere). Fish should only have fish/meat/animal_product.
    if cat == "meat_seafood":
        # Determine if this canonical is fish-category vs meat-category
        is_fish = "fish" in tags or "shellfish" in tags
        is_fish_by_name = any(w in name_lc2 for w in [
            "fish", "salmon", "tuna", "cod", "halibut", "trout", "bass",
            "sardine", "mackerel", "herring", "anchov", "tilapia", "snapper",
            "grouper", "mahi", "swordfish", "flounder", "sole", "pollock",
            "haddock", "catfish", "perch", "pike", "monkfish", "branzino",
            "turbot", "rockfish", "eel", "caviar", "roe",
        ])
        if is_fish or is_fish_by_name:
            tags.discard("beef")
            tags.discard("pork")

    # Alcohol spirits — "coconut rum" etc shouldn't tag tree_nut
    if cat == "beverages_alcohol":
        # Only keep tree_nut if the canonical itself is nut-based
        if not any(w in name_lc2 for w in ["almond", "hazelnut", "coconut",
                                             "cashew", "walnut", "pistachio",
                                             "pecan", "nut"]):
            tags.discard("tree_nut")
            tags.discard("peanut")

    # Soy sauce — contains wheat (tamari is the wheat-free one, separate canonical)
    if eid == "soy_sauce":
        tags.update(["gluten", "wheat"])

    # Validate
    bad = tags - VALID_TAGS
    if bad:
        raise ValueError(f"invalid tags {bad} on {entry.get('id')}")

    # Stable order: sort alphabetically
    return sorted(tags)


def reorder_with_allergens(entry, allergens):
    """Return a new dict with allergens inserted after category."""
    out = {}
    inserted = False
    for k, v in entry.items():
        if k == "allergens":
            continue  # drop any existing, we'll reinsert fresh
        out[k] = v
        if k == "category" and not inserted:
            out["allergens"] = allergens
            inserted = True
    if not inserted:
        out["allergens"] = allergens
    return out


def main():
    data = json.loads(FILE.read_text())
    canonicals = data["canonicals"]

    counter = Counter()
    new_canonicals = []
    for entry in canonicals:
        tags = tag_entry(entry)
        for t in tags:
            counter[t] += 1
        new_canonicals.append(reorder_with_allergens(entry, tags))

    data["canonicals"] = new_canonicals
    FILE.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")

    print(f"Total canonicals processed: {len(new_canonicals)}")
    print("\nTag distribution:")
    for tag in sorted(VALID_TAGS):
        print(f"  {tag:16s} {counter.get(tag, 0)}")

    # Sample 20 across categories
    print("\nSample (20 across categories):")
    by_cat = {}
    for e in new_canonicals:
        by_cat.setdefault(e["category"], []).append(e)
    picks = []
    cats = list(by_cat.keys())
    i = 0
    while len(picks) < 20 and cats:
        c = cats[i % len(cats)]
        lst = by_cat[c]
        if lst:
            picks.append(lst.pop(0))
        else:
            cats.remove(c)
            continue
        i += 1
    for p in picks:
        print(f"  [{p['category']:18s}] {p['id']:30s} {p['allergens']}")


if __name__ == "__main__":
    main()
