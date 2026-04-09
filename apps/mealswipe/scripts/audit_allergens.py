#!/usr/bin/env python3
"""Audit and fix systematic allergen tagging errors in canonical-ingredients.json.

Safety-critical: celiac/vegan/allergy users depend on correct tags.
Principle: when uncertain, err on the side of MORE tags (false positives over false negatives).
"""
import json
import os
import sys
from collections import Counter
from copy import deepcopy

HERE = os.path.dirname(os.path.abspath(__file__))
CANON_PATH = os.path.normpath(os.path.join(
    HERE, "..", "MealSwipe", "MealSwipe", "Resources", "canonical-ingredients.json"
))

ALLOWED_TAGS = {
    "gluten", "wheat", "dairy", "egg", "soy", "peanut", "tree_nut",
    "shellfish", "fish", "sesame", "sulfite", "alcohol",
    "pork", "beef", "meat", "animal_product",
}

# ---------- helpers ----------

def norm(tags):
    """Deduplicate, drop invalid, return sorted list."""
    seen = []
    for t in tags:
        if t in ALLOWED_TAGS and t not in seen:
            seen.append(t)
    return sorted(seen)


def set_tags(c, new_tags, reason, changes):
    before = list(c.get("allergens", []))
    after = norm(new_tags)
    if sorted(before) != after:
        changes.append({
            "id": c["id"],
            "before": sorted(before),
            "after": after,
            "reason": reason,
        })
        c["allergens"] = after


def add(c, to_add, reason, changes):
    cur = set(c.get("allergens", []))
    new = cur | set(to_add)
    if new != cur:
        set_tags(c, list(new), reason, changes)


def remove(c, to_remove, reason, changes):
    cur = set(c.get("allergens", []))
    new = cur - set(to_remove)
    if new != cur:
        set_tags(c, list(new), reason, changes)


import re

_WORD_RE = re.compile(r"[a-z0-9]+")

def tokens(c):
    """Return a set of lowercase word tokens from id, name, aliases."""
    parts = [c.get("id", ""), c.get("name", "")] + list(c.get("aliases", []) or [])
    out = set()
    for p in parts:
        for tok in _WORD_RE.findall(p.lower()):
            out.add(tok)
    return out


def id_tokens(c):
    return set(_WORD_RE.findall(c.get("id", "").lower()))


def name_blob(c):
    """DEPRECATED substring blob — kept for backward-compat but avoid."""
    parts = [c.get("id", ""), c.get("name", "")] + list(c.get("aliases", []) or [])
    return " ".join(p.lower() for p in parts)


def has_token(toks, keywords):
    """True if any keyword (single word) is in the token set."""
    return any(k in toks for k in keywords)


# ---------- passes ----------

PLANT_PROTEIN_KEYWORDS = [
    "tofu", "tempeh", "seitan", "edamame", "jackfruit", "soy_curl", "soy curl",
    "textured_vegetable_protein", "tvp", "plant_based", "plant based",
    "beyond", "impossible", "mock_duck", "mock duck", "fu_zhu", "fuzhu",
    "tau_pok", "tau pok", "yuba", "soy_protein", "soy protein",
    "wheat_gluten", "wheat gluten", "vital_wheat_gluten", "vital wheat gluten",
]

CHEESE_KEYWORDS = [
    "cheese", "cheddar", "mozzarella", "feta", "paneer", "ricotta", "gouda",
    "brie", "camembert", "manchego", "halloumi", "queso", "blue_cheese",
    "cream_cheese", "mascarpone", "parmesan", "pecorino", "gruyere", "comte",
    "asiago", "gorgonzola", "roquefort", "stilton", "cotija", "oaxaca",
    "taleggio", "fontina", "provolone", "burrata", "quark", "fromage", "chevre",
]

def pass1_plant_proteins(canonicals, changes):
    soy_protein_kws = {"tofu", "tempeh", "edamame", "tvp", "yuba", "fuzhu"}
    seitan_kws = {"seitan"}
    for c in canonicals:
        toks = tokens(c)
        cid = c["id"].lower()
        tags = set(c.get("allergens", []))

        if toks & soy_protein_kws or "soy_curl" in cid or "soy_protein" in cid or "textured_vegetable_protein" in cid:
            new = (tags - {"meat", "animal_product", "dairy"}) | {"soy"}
            set_tags(c, list(new), "pass1: plant-based soy protein", changes)
        elif toks & seitan_kws or "wheat_gluten" in cid or "vital_wheat_gluten" in cid:
            new = (tags - {"meat", "animal_product", "dairy"}) | {"gluten", "wheat"}
            set_tags(c, list(new), "pass1: wheat gluten (seitan)", changes)
        elif "jackfruit" in toks:
            new = tags - {"meat", "animal_product", "dairy"}
            set_tags(c, list(new), "pass1: jackfruit is plant", changes)
        elif "beyond" in cid or "impossible" in cid or "plant_based" in cid or "mock_duck" in cid:
            new = tags - {"meat", "animal_product", "dairy"}
            set_tags(c, list(new), "pass1: plant-based meat alternative", changes)


CHEESE_TOKEN_SET = {
    "cheese", "cheddar", "mozzarella", "feta", "paneer", "ricotta", "gouda",
    "brie", "camembert", "manchego", "halloumi", "queso", "mascarpone",
    "parmesan", "pecorino", "gruyere", "comte", "asiago", "gorgonzola",
    "roquefort", "stilton", "cotija", "oaxaca", "taleggio", "fontina",
    "provolone", "burrata", "quark", "fromage", "chevre",
}

def pass2_cheeses(canonicals, changes):
    for c in canonicals:
        toks = tokens(c)
        cid = c["id"].lower()
        if "eggplant" in toks:
            pass
        is_cheese = bool(toks & CHEESE_TOKEN_SET) or "goat_cheese" in cid or "blue_cheese" in cid or "cream_cheese" in cid
        if not is_cheese:
            continue
        if "vegan" in toks or "cashew" in toks:
            continue
        tags = set(c.get("allergens", []))
        if "meat" in tags:
            new = (tags - {"meat"}) | {"dairy", "animal_product"}
            set_tags(c, list(new), "pass2: cheese is dairy, not meat", changes)


def pass3_eggs(canonicals, changes):
    for c in canonicals:
        toks = tokens(c)
        if "eggplant" in toks:
            continue
        if "egg" not in toks and "eggs" not in toks:
            continue
        tags = set(c.get("allergens", []))
        # Remove bogus 'dairy' and 'meat' on egg items
        new = (tags - {"meat", "dairy"}) | {"egg", "animal_product"}
        if new != tags:
            set_tags(c, list(new), "pass3: egg is not meat/dairy", changes)


def pass4_honey_bee(canonicals, changes):
    # Only match if the canonical id itself is a bee product.
    bee_ids = {"honey", "propolis", "royal_jelly", "bee_pollen", "beeswax",
               "carmine", "shellac", "manuka_honey"}
    for c in canonicals:
        cid = c["id"].lower()
        if cid not in bee_ids:
            continue
        tags = set(c.get("allergens", []))
        new = (tags - {"meat", "dairy"}) | {"animal_product"}
        if new != tags:
            set_tags(c, list(new), "pass4: bee product is animal_product, not meat", changes)


def pass5_sauces(canonicals, changes):
    # Map of id substring -> required tags
    rules = [
        (["worcestershire"], {"gluten", "fish", "animal_product", "alcohol", "sulfite", "meat"}, None),
        (["soy_sauce", "shoyu"], {"gluten", "wheat", "soy"}, None),
        (["tamari"], {"soy"}, {"gluten", "wheat"}),  # tamari is wheat-free
        (["teriyaki"], {"gluten", "wheat", "soy", "alcohol"}, None),
        (["ponzu"], {"gluten", "wheat", "soy", "fish", "animal_product", "meat"}, None),
        (["hoisin"], {"gluten", "wheat", "soy"}, None),
        (["oyster_sauce"], {"gluten", "wheat", "shellfish", "animal_product", "meat"}, None),
        (["fish_sauce", "nam_pla", "nuoc_mam"], {"fish", "animal_product", "meat"}, None),
        (["gochujang"], {"gluten", "wheat", "soy"}, None),
        (["doenjang"], {"soy", "gluten"}, None),
        (["dashi"], {"fish", "animal_product", "meat"}, None),
        (["bonito"], {"fish", "animal_product", "meat"}, None),
        (["curry_paste_red", "curry_paste_green", "curry_paste_yellow", "red_curry_paste", "green_curry_paste", "yellow_curry_paste"],
            {"fish", "shellfish", "animal_product", "meat"}, None),
        (["tom_yum_paste", "tom_yum"], {"fish", "shellfish", "animal_product", "meat"}, None),
        (["shrimp_paste", "belacan", "terasi"], {"shellfish", "animal_product", "meat"}, None),
        (["xo_sauce", "xo"], {"shellfish", "fish", "animal_product", "meat"}, None),
        (["caesar_dressing", "caesar"], {"fish", "egg", "dairy", "animal_product", "meat"}, None),
        (["ranch_dressing", "ranch"], {"egg", "dairy", "animal_product"}, None),
        (["thousand_island"], {"egg", "dairy", "animal_product"}, None),
        (["kecap_manis"], {"gluten", "wheat", "soy"}, None),
        (["miso"], {"soy"}, None),
        (["sambal_oelek"], set(), None),
    ]
    for c in canonicals:
        cid = c["id"].lower()
        itoks = id_tokens(c)
        for needles, must_have, must_not_have in rules:
            # Match either a full id token OR explicit multi-part id substring
            matched = False
            for n in needles:
                if "_" in n:
                    if n in cid:
                        matched = True
                        break
                else:
                    if n in itoks:
                        matched = True
                        break
            if not matched:
                continue
            cur = set(c.get("allergens", []))
            new = cur | must_have
            if must_not_have:
                new = new - must_not_have
            if new != cur:
                set_tags(c, list(new), f"pass5: sauce rule {needles[0]}", changes)
            break


def pass6_stocks(canonicals, changes):
    for c in canonicals:
        cid = c["id"].lower()
        itoks = id_tokens(c)
        if not (itoks & {"stock", "broth", "bouillon", "consomme"}):
            continue
        tags = set(c.get("allergens", []))
        if "chicken" in itoks:
            new = tags | {"animal_product", "meat"}
            set_tags(c, list(new), "pass6: chicken stock", changes)
        elif "beef" in itoks:
            new = tags | {"animal_product", "meat", "beef"}
            set_tags(c, list(new), "pass6: beef stock", changes)
        elif "fish" in itoks or "seafood" in itoks:
            new = tags | {"fish", "animal_product", "meat"}
            set_tags(c, list(new), "pass6: fish stock", changes)
        elif "bone" in itoks:
            new = tags | {"animal_product", "meat"}
            set_tags(c, list(new), "pass6: bone broth", changes)
        elif itoks & {"vegetable", "veggie", "vegan", "mushroom"}:
            pass
        elif "pork" in itoks or "ham" in itoks:
            new = tags | {"animal_product", "meat", "pork"}
            set_tags(c, list(new), "pass6: pork stock", changes)


def pass7_chocolate(canonicals, changes):
    for c in canonicals:
        blob = name_blob(c)
        cid = c["id"].lower()
        tags = set(c.get("allergens", []))
        if "cocoa_powder" == cid or "cacao_nibs" == cid or "cacao_powder" == cid:
            new = tags - {"dairy", "animal_product", "meat", "soy", "gluten", "wheat", "egg"}
            set_tags(c, list(new), "pass7: pure cocoa/cacao, no allergens", changes)
        elif "white_chocolate" in cid:
            new = (tags - {"meat"}) | {"dairy", "animal_product", "soy"}
            set_tags(c, list(new), "pass7: white chocolate", changes)
        elif "milk_chocolate" in cid:
            new = (tags - {"meat"}) | {"dairy", "animal_product", "soy"}
            set_tags(c, list(new), "pass7: milk chocolate", changes)
        elif "chocolate_chip" in cid or "chocolate_chips" in cid:
            new = (tags - {"meat"}) | {"dairy", "animal_product", "soy"}
            set_tags(c, list(new), "pass7: chocolate chips (safest)", changes)
        elif "dark_chocolate" in cid or "bittersweet" in cid or "semisweet" in cid:
            new = tags - {"meat"}
            set_tags(c, list(new), "pass7: dark chocolate not meat", changes)


def pass8_nut_butters(canonicals, changes):
    for c in canonicals:
        cid = c["id"].lower()
        tags = set(c.get("allergens", []))
        if "peanut_butter" in cid or cid == "peanut_butter":
            new = (tags - {"tree_nut", "dairy", "animal_product", "meat"}) | {"peanut"}
            set_tags(c, list(new), "pass8: peanut butter", changes)
        elif "almond_butter" in cid:
            new = (tags - {"peanut", "dairy", "animal_product", "meat"}) | {"tree_nut"}
            set_tags(c, list(new), "pass8: almond butter", changes)
        elif cid == "tahini" or "tahini" in cid:
            new = (tags - {"tree_nut", "peanut", "dairy", "animal_product", "meat"}) | {"sesame"}
            set_tags(c, list(new), "pass8: tahini is sesame", changes)
        elif "sunflower_butter" in cid or "sunbutter" in cid:
            new = tags - {"tree_nut", "peanut", "dairy", "animal_product", "meat"}
            set_tags(c, list(new), "pass8: sunflower butter", changes)
        elif "nutella" in cid or "hazelnut_spread" in cid or "chocolate_hazelnut" in cid:
            new = (tags - {"meat"}) | {"tree_nut", "dairy", "animal_product", "soy"}
            set_tags(c, list(new), "pass8: nutella", changes)
        elif "cashew_butter" in cid:
            new = (tags - {"peanut", "dairy", "meat"}) | {"tree_nut"}
            set_tags(c, list(new), "pass8: cashew butter", changes)


def pass9_processed_meats(canonicals, changes):
    pork_kws = ["pancetta", "prosciutto", "bacon", "italian_sausage",
                "kielbasa", "salami", "mortadella", "bologna", "guanciale",
                "speck", "serrano_ham", "capicola", "coppa"]
    for c in canonicals:
        cid = c["id"].lower()
        blob = name_blob(c)
        tags = set(c.get("allergens", []))
        if any(k in cid for k in pork_kws):
            new = tags | {"pork", "meat", "animal_product"}
            set_tags(c, list(new), "pass9: pork cured meat", changes)
        elif "chorizo" in cid:
            new = tags | {"pork", "meat", "animal_product"}
            set_tags(c, list(new), "pass9: chorizo", changes)
        elif "pepperoni" in cid:
            new = tags | {"pork", "beef", "meat", "animal_product"}
            set_tags(c, list(new), "pass9: pepperoni", changes)
        elif "hot_dog" in cid or "hotdog" in cid or "frankfurter" in cid:
            new = tags | {"meat", "animal_product"}
            set_tags(c, list(new), "pass9: hot dog", changes)


def pass10_rice(canonicals, changes):
    for c in canonicals:
        cid = c["id"].lower()
        blob = name_blob(c)
        tags = set(c.get("allergens", []))
        # Rice-family items that should have NO gluten/wheat
        rice_clean = False
        if cid in ("jasmine_rice", "basmati_rice", "arborio_rice", "sushi_rice",
                   "white_rice", "brown_rice", "black_rice", "red_rice",
                   "wild_rice", "long_grain_rice", "short_grain_rice",
                   "glutinous_rice", "sticky_rice", "rice", "rice_noodles",
                   "rice_vinegar", "rice_flour", "rice_paper", "rice_vermicelli",
                   "rice_stick", "rice_cake", "mochi", "mochiko"):
            rice_clean = True
        if rice_clean:
            new = tags - {"gluten", "wheat", "meat", "animal_product", "dairy", "egg", "soy"}
            set_tags(c, list(new), "pass10: rice product, no allergens", changes)


def pass11_noodles(canonicals, changes):
    for c in canonicals:
        cid = c["id"].lower()
        tags = set(c.get("allergens", []))
        # clean gluten-free noodles
        if cid in ("glass_noodles", "cellophane_noodles", "mung_bean_noodles",
                   "shirataki", "shirataki_noodles", "konjac_noodles"):
            new = tags - {"gluten", "wheat", "meat", "animal_product", "dairy", "egg"}
            set_tags(c, list(new), "pass11: gluten-free Asian noodle", changes)
            continue
        # wheat pasta
        wheat_pasta = ["spaghetti", "penne", "fusilli", "rigatoni", "linguine",
                       "fettuccine", "tagliatelle", "pappardelle", "orzo",
                       "farfalle", "ziti", "macaroni", "bucatini", "angel_hair",
                       "lasagna_noodles", "lasagne", "cavatappi", "conchiglie",
                       "campanelle", "gemelli", "rotini", "ditalini", "orecchiette",
                       "udon", "somen", "ramen", "lo_mein", "chow_mein", "soba"]
        if any(k == cid or k in cid for k in wheat_pasta):
            if "gluten_free" in cid or "gf_" in cid:
                continue
            new = tags | {"gluten", "wheat"}
            if "fresh" in cid or "egg" in cid or cid in ("ramen", "lo_mein", "chow_mein"):
                new = new | {"egg", "animal_product"}
            set_tags(c, list(new), "pass11: wheat pasta/noodle", changes)


def pass12_plant_milks(canonicals, changes):
    rules = {
        "almond_milk": {"tree_nut"},
        "oat_milk": {"gluten"},
        "soy_milk": {"soy"},
        "soymilk": {"soy"},
        "coconut_milk": {"tree_nut"},
        "coconut_cream": {"tree_nut"},
        "rice_milk": set(),
        "cashew_milk": {"tree_nut"},
        "hemp_milk": set(),
        "pea_milk": set(),
        "hazelnut_milk": {"tree_nut"},
        "macadamia_milk": {"tree_nut"},
    }
    for c in canonicals:
        cid = c["id"].lower()
        if cid not in rules:
            continue
        cur = set(c.get("allergens", []))
        new = (cur - {"dairy", "animal_product", "meat"}) | rules[cid]
        set_tags(c, list(new), f"pass12: plant milk {cid}", changes)


def pass13_sulfite(canonicals, changes):
    kws = ["wine_vinegar", "balsamic", "apple_cider_vinegar", "cider_vinegar",
           "dried_apricot", "raisin", "sultana", "currant", "dried_fig",
           "dried_cranberry", "molasses", "prune"]
    wine_ids = ["red_wine", "white_wine", "rose_wine", "champagne", "prosecco",
                "sherry", "port_wine", "marsala", "vermouth", "sake",
                "shaoxing", "mirin", "cooking_wine"]
    for c in canonicals:
        cid = c["id"].lower()
        if any(k in cid for k in kws) or any(k in cid for k in wine_ids):
            add(c, {"sulfite"}, "pass13: sulfite", changes)


def pass0_repair(canonicals, changes):
    """Repair known damage from an earlier buggy audit run:
    - spurious 'alcohol' tags on non-alcohol items (ginger, durum, breadcrumbs, chicken...)
    - missing 'meat' tag on ham (stripped by buggy honey-pattern match)
    """
    # Whitelist of ids known to be wrongly tagged 'alcohol' by an earlier buggy
    # substring match. Only remove alcohol from these specific items.
    spurious_alcohol_ids = {
        "ginger", "ginger_paste", "ginger_ground", "p_ginger",
        "gari", "gingersnap",
        "durum_flour", "durum", "durum_wheat", "breadcrumbs", "panko",
        "chicken_drumstick", "drumstick", "ribeye",
        "scotch_bonnet", "habanero", "jalapeno",
    }
    for c in canonicals:
        cid = c["id"].lower()
        tags = set(c.get("allergens", []))
        if cid in spurious_alcohol_ids and "alcohol" in tags:
            new = tags - {"alcohol"}
            set_tags(c, list(new), "pass0: repair spurious alcohol tag", changes)
        if cid == "ham":
            tags2 = set(c.get("allergens", []))
            if "meat" not in tags2:
                new = tags2 | {"meat", "animal_product", "pork"}
                set_tags(c, list(new), "pass0: ham must be meat", changes)


def pass14_alcohol(canonicals, changes):
    # Exact id-token matches only (avoid gin/rum colliding with ginger/durum)
    alc_tokens = {"mirin", "sake", "shaoxing", "beer", "champagne", "prosecco",
                  "vodka", "rum", "gin", "tequila", "bourbon", "whiskey", "whisky",
                  "brandy", "cognac", "vermouth", "marsala", "sherry",
                  "kahlua", "amaretto", "absinthe", "campari", "aperol",
                  "chambord", "wine", "port", "madeira", "mezcal", "frangelico",
                  "makgeolli", "soju", "baijiu", "ouzo", "pastis", "sambuca",
                  "cachaca", "pisco", "grappa", "calvados", "armagnac", "liqueur"}
    # Multi-word id substrings
    alc_id_subs = ["red_wine", "white_wine", "rose_wine", "cooking_wine",
                   "port_wine", "vanilla_extract", "almond_extract", "triple_sec",
                   "grand_marnier", "rice_wine"]
    for c in canonicals:
        cid = c["id"].lower()
        itoks = id_tokens(c)
        matched = bool(itoks & alc_tokens) or any(s in cid for s in alc_id_subs)
        if matched:
            add(c, {"alcohol"}, "pass14: alcohol", changes)


# ---------- main ----------

def main():
    with open(CANON_PATH, "r") as f:
        data = json.load(f)

    canonicals = data["canonicals"]
    before_snapshot = {c["id"]: sorted(c.get("allergens", [])) for c in canonicals}
    before_tag_counts = Counter()
    for c in canonicals:
        for t in c.get("allergens", []):
            before_tag_counts[t] += 1

    all_changes = {}
    passes = [
        ("pass0_repair", pass0_repair),
        ("pass1_plant_proteins", pass1_plant_proteins),
        ("pass2_cheeses", pass2_cheeses),
        ("pass3_eggs", pass3_eggs),
        ("pass4_honey_bee", pass4_honey_bee),
        ("pass5_sauces", pass5_sauces),
        ("pass6_stocks", pass6_stocks),
        ("pass7_chocolate", pass7_chocolate),
        ("pass8_nut_butters", pass8_nut_butters),
        ("pass9_processed_meats", pass9_processed_meats),
        ("pass10_rice", pass10_rice),
        ("pass11_noodles", pass11_noodles),
        ("pass12_plant_milks", pass12_plant_milks),
        ("pass13_sulfite", pass13_sulfite),
        ("pass14_alcohol", pass14_alcohol),
    ]
    pass_counts = {}
    for name, fn in passes:
        changes = []
        fn(canonicals, changes)
        # collapse multi-changes per id within a pass: keep last after but record
        pass_counts[name] = len(changes)
        for ch in changes:
            all_changes.setdefault(ch["id"], []).append((name, ch["before"], ch["after"], ch["reason"]))

    # Normalize all allergen arrays (dedupe, valid only, sorted)
    for c in canonicals:
        c["allergens"] = norm(c.get("allergens", []))

    # Validation
    for c in canonicals:
        assert "allergens" in c, f"missing allergens: {c['id']}"
        for t in c["allergens"]:
            assert t in ALLOWED_TAGS, f"invalid tag {t} in {c['id']}"

    # Atomic write
    tmp = CANON_PATH + ".tmp"
    with open(tmp, "w") as f:
        json.dump(data, f, indent=2, ensure_ascii=False)
        f.write("\n")
    os.replace(tmp, CANON_PATH)

    # Report
    after_tag_counts = Counter()
    for c in canonicals:
        for t in c["allergens"]:
            after_tag_counts[t] += 1

    changed_ids = [cid for cid in before_snapshot
                   if before_snapshot[cid] != sorted(next(x["allergens"] for x in canonicals if x["id"] == cid))]
    # Faster recompute:
    after_map = {c["id"]: c["allergens"] for c in canonicals}
    changed_ids = [cid for cid in before_snapshot if before_snapshot[cid] != after_map[cid]]

    print(f"Total canonicals audited: {len(canonicals)}")
    print(f"Total canonicals changed: {len(changed_ids)}")
    print()
    print("Per-pass change counts:")
    for name, n in pass_counts.items():
        print(f"  {name}: {n}")
    print()
    print("Tag distribution before -> after:")
    for t in sorted(ALLOWED_TAGS):
        b = before_tag_counts.get(t, 0)
        a = after_tag_counts.get(t, 0)
        delta = a - b
        sign = "+" if delta >= 0 else ""
        print(f"  {t:16s} {b:5d} -> {a:5d}  ({sign}{delta})")
    print()
    print("Sample of 30 changes:")
    for i, cid in enumerate(changed_ids[:30]):
        print(f"  {cid}")
        print(f"    before: {before_snapshot[cid]}")
        print(f"    after:  {after_map[cid]}")

    # Write a full changelog
    log_path = os.path.join(HERE, "audit_allergens_report.txt")
    with open(log_path, "w") as f:
        f.write(f"Audited: {len(canonicals)}  Changed: {len(changed_ids)}\n\n")
        for cid in changed_ids:
            f.write(f"{cid}\n")
            f.write(f"  before: {before_snapshot[cid]}\n")
            f.write(f"  after:  {after_map[cid]}\n")
            for name, b, a, reason in all_changes.get(cid, []):
                f.write(f"  [{name}] {reason}\n")
            f.write("\n")
    print(f"\nFull report: {log_path}")


if __name__ == "__main__":
    main()
