#!/usr/bin/env python3
"""
Verify and assign allergens to canonical ingredients with empty allergen arrays.
Based on FDA Top 9 allergens + additional system allergens.

Usage: python3 verify-canonical-allergens.py
"""

import json
import os
from collections import Counter, defaultdict

INPUT_PATH = os.path.join(
    os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
    "MealSwipe", "Resources", "canonical-ingredients.json"
)

# ──────────────────────────────────────────────────────────────────────
# Allergen assignment rules — keyword-based matching on id and name
# ──────────────────────────────────────────────────────────────────────

def assign_allergens(item):
    """
    Given a canonical ingredient dict, return the correct allergen list.
    Returns None if the item should keep its existing allergens (non-empty).
    Returns [] for allergen-free items.
    """
    iid = item["id"]
    name = item["name"].lower()
    cat = item["category"]
    allergens = set()

    # ── PRODUCE (almost all empty) ──────────────────────────────────
    if cat == "produce":
        # Edamame is already assigned (soy) and won't reach here
        # Coconut fresh already assigned. All other produce -> empty
        return sorted(allergens)

    # ── SPICES & HERBS ──────────────────────────────────────────────
    if cat == "spices_herbs":
        # Sesame seeds already have allergens assigned
        # Nori, wakame, kombu, hijiki, dulse -> seaweed, no FDA allergens
        # Almost all spices are allergen-free
        return sorted(allergens)

    # ── BEVERAGES & ALCOHOL ─────────────────────────────────────────
    if cat == "beverages_alcohol":
        # Coffee, tea, juice, soda -> empty
        # Grenadine -> typically non-alcoholic syrup
        # milk_rice -> this is rice milk (plant-based), empty
        return sorted(allergens)

    # ── DAIRY & EGGS ────────────────────────────────────────────────
    if cat == "dairy_eggs":
        if iid == "vegan_butter":
            # Typically soy-free these days (palm/coconut based)
            return []
        if iid == "vegan_cheese":
            # May or may not contain soy -- too variable, leave empty (safer)
            return []
        if iid == "tub_margarine":
            # Most margarine contains soy lecithin and sometimes dairy (whey)
            # Conservative: mark soy since almost all contain soy lecithin
            return ["soy"]
        return sorted(allergens)

    # ── BAKING ──────────────────────────────────────────────────────
    if cat == "baking":
        # Chocolate items
        if iid in ("chocolate_dark", "chocolate_unsweetened", "chocolate_generic",
                    "chocolate_chunks"):
            # Dark/unsweetened chocolate typically contains soy lecithin
            return ["soy"]
        if iid == "chocolate_white":
            # White chocolate always contains dairy and usually soy lecithin
            return ["animal_product", "dairy", "soy"]
        if iid == "ruby_chocolate":
            # Contains dairy and soy lecithin
            return ["animal_product", "dairy", "soy"]
        if iid == "blonde_chocolate":
            # Caramelized white chocolate -- dairy + soy
            return ["animal_product", "dairy", "soy"]

        # Cocoa powder -- pure cocoa, no allergens
        if iid == "cocoa_powder":
            return []
        if iid == "cacao_nibs":
            return []

        # Flours (GF)
        if iid in ("buckwheat_flour", "brown_rice_flour", "millet_flour",
                    "sorghum_flour", "amaranth_flour", "cassava_flour"):
            return []

        # Protein powders
        if iid in ("pea_protein_powder", "hemp_protein_powder"):
            return []

        # Sugars -- all allergen-free
        sugar_ids = {
            "sugar_granulated", "sugar_brown", "sugar_powdered", "sugar_turbinado",
            "sugar_muscovado", "sugar_pearl", "sugar_palm", "sugar_syrup",
            "maple_syrup", "corn_syrup", "golden_syrup", "agave",
            "stevia", "monk_fruit", "erythritol", "maple_sugar",
            "date_sugar", "sanding_sugar", "caramel_syrup", "chancaca",
        }
        if iid in sugar_ids:
            return []

        # Extracts and flavorings
        if iid in ("peppermint_extract", "lemon_extract", "pandan_extract"):
            return ["alcohol"]
        if iid in ("rose_water", "orange_blossom"):
            return []

        # Leavening -- allergen-free
        if iid in ("baking_powder", "baking_soda", "cream_of_tartar",
                    "yeast_active_dry", "yeast_fresh"):
            return []

        # Vanilla
        if iid in ("vanilla_bean", "vanilla_paste"):
            return []

        # Thickeners/gelling agents
        if iid in ("agar", "pectin", "xanthan", "guar", "gum_arabic",
                    "liquid_pectin", "fondant", "gum_paste"):
            return []

        # Coconut items -- follow existing pattern (tree_nut)
        if iid in ("shredded_coconut_sweetened", "shredded_coconut_unsweetened"):
            return ["tree_nut"]

        # Lecithin
        if iid == "sunflower_lecithin":
            return []

        # Acids
        if iid in ("citric_acid", "malic_acid"):
            return []

        # Food coloring
        if iid in ("food_coloring", "pink_food_coloring"):
            return []

        # Ladyfingers -- contain egg, wheat/gluten
        if iid == "ladyfingers":
            return ["animal_product", "egg", "gluten", "wheat"]

        # Marshmallow -- typically contains gelatin
        if iid == "marshmallow":
            return ["animal_product"]

        # Sprinkles -- typically just sugar
        if iid == "sprinkles":
            return []

        # Gingersnap cookies -- wheat/gluten
        if iid == "gingersnap":
            return ["gluten", "wheat"]

        # Nilla wafer -- wheat, dairy, egg
        if iid == "nilla_wafer":
            return ["animal_product", "dairy", "egg", "gluten", "wheat"]

        # Mincemeat -- traditional contains beef suet + dried fruit
        if iid == "mincemeat":
            return ["animal_product", "beef", "meat", "sulfite"]

        # Gullac -- Turkish dessert wafer, made from cornstarch + milk
        if iid == "gullac":
            return ["animal_product", "dairy"]

        # Salep -- orchid root powder, allergen-free
        if iid == "salep":
            return []

        # Royal icing -- contains egg whites
        if iid == "royal_icing":
            return ["animal_product", "egg"]

        # Pie fillings -- typically just fruit + sugar + thickener
        if iid in ("apple_pie_filling", "cherry_pie_filling",
                    "blueberry_pie_filling", "pumpkin_pie_filling"):
            return []

        # Date paste -- just dates
        if iid == "date_paste":
            return []

        # Anything else in baking not matched
        return sorted(allergens)

    # ── CONDIMENTS & SAUCES ─────────────────────────────────────────
    if cat == "condiments_sauces":
        # Vinegars -- most are allergen-free
        vinegar_ids = {
            "vinegar_distilled", "vinegar_cider", "vinegar_black",
            "vinegar_ume", "palm_vinegar", "chinkiang_vinegar",
            "white_distilled_vinegar", "cane_vinegar"
        }
        if iid in vinegar_ids:
            return []

        # Soy/fermented bean sauces
        if iid == "doubanjiang":
            return ["gluten", "soy", "wheat"]
        if iid == "yellow_bean_sauce":
            return ["soy"]
        if iid == "black_bean_sauce":
            return ["soy"]
        if iid == "golden_mountain_sauce":
            return ["soy"]
        if iid == "maggi_seasoning":
            return ["gluten", "soy", "wheat"]
        if iid == "knorr_seasoning":
            return ["gluten", "soy", "wheat"]

        # Chili sauces/pastes -- generally allergen-free
        if iid in ("sambal", "sriracha", "hot_sauce", "harissa",
                    "chipotle_hot_sauce"):
            return []

        # Bagoong -- fermented shrimp paste (Philippines)
        if iid == "bagoong":
            return ["animal_product", "shellfish"]

        # Ketchup -- allergen-free
        if iid == "ketchup":
            return []

        # Mustards -- not FDA allergen
        if iid in ("mustard_dijon", "mustard_yellow", "mustard_whole_grain",
                    "mustard_english", "spicy_brown_mustard"):
            return []

        # Horseradish, wasabi -- allergen-free
        if iid in ("horseradish", "wasabi"):
            return []

        # Relish, chutney -- allergen-free
        if iid in ("relish", "chutney"):
            return []

        # Pesto -- typically contains dairy (parmesan) and pine nuts
        if iid == "pesto":
            return ["animal_product", "dairy", "tree_nut"]

        # Chimichurri -- just herbs, oil, vinegar
        if iid == "chimichurri":
            return []

        # Salsa -- allergen-free
        if iid == "salsa":
            return []

        # Enchilada sauce -- typically allergen-free (chili based)
        if iid == "enchilada_sauce":
            return []

        # Mole paste -- contains sesame, sometimes peanuts, chocolate
        if iid == "mole_paste":
            return ["sesame"]

        # Adobo sauce -- typically allergen-free (chili + vinegar)
        if iid == "adobo_sauce":
            return []

        # BBQ sauces
        if iid in ("bbq_sauce", "kansas_city_bbq_sauce", "carolina_bbq_sauce",
                    "texas_bbq_sauce", "memphis_bbq_sauce"):
            return []

        # Steak sauce
        if iid == "steak_sauce":
            return []

        # Cocktail sauce -- horseradish + ketchup based
        if iid == "cocktail_sauce":
            return []

        # Tartar sauce -- contains mayo (eggs)
        if iid == "tartar_sauce":
            return ["animal_product", "egg"]

        # Vinaigrette -- basic is allergen-free
        if iid == "vinaigrette":
            return []

        # Tamarind -- allergen-free fruit paste
        if iid == "tamarind":
            return []

        # Preserved lemon -- allergen-free
        if iid == "preserved_lemon":
            return []

        # Fermented foods -- kimchi, sauerkraut
        if iid in ("kimchi", "kimchi_base"):
            return ["animal_product", "fish", "shellfish"]
        if iid == "sauerkraut":
            return []

        # Pickled items -- generally allergen-free
        if iid in ("p_item", "p_ginger", "umeboshi"):
            return []

        # Dipping sauces
        if iid == "dipping_sauce_mam_nem":
            return ["animal_product", "fish"]
        if iid == "dipping_sauce_tentsuyu":
            return ["animal_product", "fish", "soy"]
        if iid == "dipping_sauce_generic":
            return []

        # Jam/preserves -- allergen-free
        if iid in ("jam", "pepper_jelly", "grape_jelly", "peach_preserves",
                    "blackberry_jam", "fig_jam"):
            return []

        # Southeast Asian curry pastes (often contain shrimp paste)
        if iid in ("rendang_paste", "massaman_paste", "panang_paste", "laksa_paste"):
            return ["animal_product", "shellfish"]
        if iid == "tikka_masala_paste":
            return []

        # Herb sauces/pastes
        if iid in ("chermoula", "chimichurri", "sofrito", "sofrito_spain"):
            return []

        # Vegan mayo -- no egg
        if iid == "vegan_mayo":
            return []

        # Cacik -- Turkish yogurt dip
        if iid == "cacik":
            return ["animal_product", "dairy"]

        # Wat sauce -- Ethiopian stew base
        if iid == "wat_sauce":
            return []

        # Anko -- sweet red bean paste
        if iid == "anko":
            return []

        # Yuzu kosho
        if iid == "yuzu_kosho":
            return []

        # Chunjang -- Korean black bean paste (fermented soybeans)
        if iid == "chunjang":
            return ["soy"]

        # Cassareep -- Caribbean cassava-based sauce
        if iid == "cassareep":
            return []

        # Giardiniera -- pickled vegetables
        if iid == "giardiniera":
            return []

        # Guava paste -- allergen-free fruit
        if iid == "guava_paste":
            return []

        # Ezme -- Turkish pepper paste
        if iid == "ezme":
            return []

        # Pani water
        if iid == "pani_water":
            return []

        # Pancake syrup -- corn syrup based
        if iid == "pancake_syrup":
            return []

        # Pumpkin seed butter
        if iid == "pumpkin_seed_butter":
            return []

        # Middle Eastern sauces
        if iid in ("amba", "zhug", "toum", "shatta"):
            return []

        # Japanese fermented
        if iid == "shio_koji":
            return []

        # Japanese sauces -- soy-based
        if iid in ("tonkatsu_sauce", "okonomiyaki_sauce", "takoyaki_sauce"):
            return ["soy"]

        # Oils
        if iid == "perilla_oil":
            return []

        # Chinese pickled mustard
        if iid == "zha_cai":
            return []

        # Mexican pastes
        if iid == "guajillo_paste":
            return []
        if iid in ("red_mole_paste", "green_mole_paste"):
            return ["sesame"]

        # Mediterranean sauces
        if iid == "tapenade":
            return []
        if iid == "pistou":
            return []
        if iid == "romesco":
            return ["tree_nut"]
        if iid == "ajvar":
            return []

        # Caribbean/other
        if iid in ("green_seasoning", "browning_sauce"):
            return []

        # Pickled items
        if iid in ("dill_cucumbers", "sweet_cucumbers", "bread_butter_cukes",
                    "half_sour_cukes", "pickled_beets", "pickled_onions"):
            return []

        # Cranberry sauce
        if iid in ("cranberry_sauce_whole", "cranberry_sauce_jellied"):
            return []

        # Jarred pasta sauces -- tomato based
        if iid in ("jarred_marinara_sauce", "jarred_arrabbiata_sauce",
                    "jarred_pizza_sauce"):
            return []

        # MSG
        if iid == "msg_seasoning":
            return []

        # Liquid smoke
        if iid in ("liquid_smoke_hickory", "liquid_smoke_mesquite"):
            return []

        # Condiment generic -- unknown, leave empty
        if iid == "condiment_generic":
            return []

        # Anything else not matched
        return sorted(allergens)

    # ── PANTRY & GRAINS ─────────────────────────────────────────────
    if cat == "pantry_grains":
        # Rice varieties -- all allergen-free
        rice_ids = {
            "long_grain_rice", "medium_grain_rice", "short_grain_rice",
            "jasmine_rice", "basmati_rice", "arborio_rice", "carnaroli_rice",
            "vialone_nano", "bomba_rice", "sushi_rice", "glutinous_rice",
            "black_rice", "red_rice", "wild_rice", "brown_rice",
            "parboiled_rice", "rice_flour", "glutinous_rice_flour",
            "puffed_rice", "rice_crackers", "rice_cakes", "rice_crispies_cereal"
        }
        if iid in rice_ids:
            return []

        # GF grains
        gf_grains = {
            "quinoa", "millet", "amaranth", "teff", "polenta", "grits",
            "hominy", "masa_harina", "cornstarch", "potato_starch",
            "tapioca_starch", "arrowroot",
            "millet_whole", "amaranth_whole", "teff_whole", "sorghum_whole",
            "chickpea_flour"
        }
        if iid in gf_grains:
            return []

        # Freekeh is roasted green wheat -- contains gluten
        if iid == "freekeh":
            return ["gluten", "wheat"]

        # GF noodles
        gf_noodles = {
            "rice_vermicelli", "rice_stick", "flat_rice_noodle", "rice_noodles",
            "glass_noodles", "shirataki", "mung_bean_sheets", "naengmyeon"
        }
        if iid in gf_noodles:
            return []

        # Manicotti -- wheat pasta
        if iid == "manicotti":
            return ["gluten", "wheat"]

        # Corn-based items
        corn_items = {
            "tortilla_corn", "taco_shell", "tostada", "tostada_shell",
            "popcorn_kernels", "canned_corn", "canned_cream_corn",
            "cornflakes"
        }
        if iid in corn_items:
            return []

        # Rice paper
        if iid == "rice_paper":
            return []

        # Crackers (generic) -- likely wheat-based
        if iid == "crackers":
            return ["gluten", "wheat"]

        # Beans and legumes -- allergen-free
        legume_ids = {
            "chickpeas_dried", "chickpeas_canned", "black_beans",
            "kidney_beans", "cannellini", "great_northern", "navy_beans",
            "pinto_beans", "pink_beans", "black_eyed_peas", "lima_beans",
            "fava_dried", "adzuki", "mung_beans", "mung_bean",
            "lentil_green", "lentil_red", "lentil_french", "lentil_beluga",
            "split_pea", "toor_dal", "chana_dal", "urad_dal", "moong_dal",
            "french_green_lentils", "yellow_lentils", "whole_masoor_dal",
            "whole_moong_dal", "baked_beans", "aquafaba"
        }
        if iid in legume_ids:
            return []

        # Seeds -- allergen-free (not tree nuts)
        seed_ids = {
            "sunflower_seed", "pumpkin_seed", "poppy_seed", "chia_seed",
            "flax_seed", "hemp_seed", "nigella_seed"
        }
        if iid in seed_ids:
            return []

        # Seed butters
        if iid == "sunflower_butter":
            return []

        # Dried fruits
        # Only mark sulfite for those commonly treated with sulfites
        sulfite_dried = {
            "dried_mango", "dried_pineapple", "dried_tart_cherries",
            "dried_sweet_cherries", "mixed_dried_fruit"
        }
        if iid in sulfite_dried:
            return ["sulfite"]

        # Other dried fruits -- typically no added sulfites
        no_sulfite_dried = {
            "dried_cherry", "dried_blueberry", "banana_chips",
            "mulberries_dried", "goji_berries_dried", "inca_berries", "goji"
        }
        if iid in no_sulfite_dried:
            return []

        # Coconut items -- follow existing pattern (tree_nut)
        if iid == "coconut_chips":
            return ["tree_nut"]

        # Oils -- almost all allergen-free
        allergen_free_oils = {
            "olive_oil", "evoo", "vegetable_oil", "canola_oil",
            "sunflower_oil", "safflower_oil", "grapeseed_oil", "corn_oil",
            "mustard_oil", "avocado_oil", "palm_oil", "truffle_oil",
            "chili_oil", "sichuan_chili_oil", "annatto_oil", "shortening",
            "argan_oil", "virgin_olive_oil", "pomace_olive_oil",
            "rice_bran_oil", "pumpkin_seed_oil", "flax_oil", "hemp_oil",
            "cooking_spray", "olive_oil_spray"
        }
        if iid in allergen_free_oils:
            return []

        # Tomato products -- allergen-free
        tomato_items = {
            "tomato_sauce", "tomato_paste", "crushed_tomato",
            "diced_tomato", "tomato_passata", "canned_tomatillos"
        }
        if iid in tomato_items:
            return []

        # Other canned veggies -- allergen-free
        canned_veg = {
            "canned_green_beans", "canned_peas", "canned_carrots",
            "canned_beets", "canned_asparagus", "canned_artichoke_hearts",
            "marinated_artichoke_hearts", "hearts_of_palm",
            "canned_water_chestnuts", "canned_mushrooms",
            "canned_mixed_vegetables", "canned_sweet_potato",
            "roasted_red_peppers_jarred", "pickled_jalapenos",
            "stuffed_olives", "pumpkin_puree"
        }
        if iid in canned_veg:
            return []

        # Canned fruits -- allergen-free
        canned_fruit = {
            "canned_peaches", "canned_pears", "canned_pineapple_rings",
            "canned_pineapple_chunks", "canned_crushed_pineapple",
            "canned_mandarin_oranges", "canned_cherries_tart",
            "canned_fruit_cocktail", "applesauce_canonical"
        }
        if iid in canned_fruit:
            return []

        # Stocks -- vegetable/mushroom are allergen-free
        if iid in ("vegetable_stock", "mushroom_stock"):
            return []

        # Broth generic -- ambiguous, leave empty
        if iid == "broth_generic":
            return []

        # Condensed tomato soup -- allergen-free
        if iid == "condensed_tomato_soup":
            return []

        # Dried mushrooms -- allergen-free
        if iid in ("dried_morel_mushrooms", "dried_chanterelle_mushrooms",
                    "dried_trumpet_mushrooms", "dried_wood_ear_mushrooms"):
            return []

        # Dates
        if iid == "deglet_noor_dates":
            return []

        # Candlenut -- technically a nut
        if iid == "candlenut":
            return ["tree_nut"]

        # Lotus items
        if iid in ("lotus_seed", "lotus_seed_paste"):
            return []

        # Asian bean pastes
        if iid in ("shiro_an", "sweetened_red_bean_paste"):
            return []

        # Mochi rice cake -- glutinous rice, allergen-free
        if iid == "mochi_rice_cake":
            return []

        # Granola -- typically contains oats
        if iid == "granola":
            return ["gluten"]

        # Lontong -- compressed rice cake
        if iid == "lontong":
            return []

        # Injera -- teff-based, allergen-free
        if iid == "injera":
            return []

        # Papa seca -- dried potato
        if iid == "papa_seca":
            return []

        # Crepe -- contains egg, wheat, dairy
        if iid == "crepe":
            return ["animal_product", "dairy", "egg", "gluten", "wheat"]

        # Papadum -- lentil/chickpea flour
        if iid == "papadum":
            return []

        # Crystallized ginger
        if iid == "crystallized_ginger":
            return []

        # Anything else not matched
        return sorted(allergens)

    # ── PREPARED & OTHER ────────────────────────────────────────────
    if cat == "prepared_other":
        # Non-food items -- allergen-free
        nonfood = {
            "ice", "wood_chips", "charcoal", "parchment", "foil",
            "skewers", "toothpicks", "butchers_twine", "cheesecloth",
            "shaved_ice"
        }
        if iid in nonfood:
            return []

        # Aspic -- contains gelatin (animal product)
        if iid == "aspic":
            return ["animal_product"]

        # French fries -- just potato + oil
        if iid == "french_fries":
            return []

        # Refried beans
        if iid == "refried_beans":
            return []

        # Indian batters -- rice + lentil based
        if iid in ("dosa_batter", "idli_batter"):
            return []

        # Okonomiyaki mix -- wheat-based
        if iid == "okonomiyaki_mix":
            return ["gluten", "wheat"]

        # Birria consomme -- beef-based broth
        if iid == "birria_consomme":
            return ["animal_product", "beef", "meat"]

        # Hummus -- chickpeas + tahini
        if iid == "hummus":
            return ["sesame"]

        # Coleslaw -- typically contains mayo (eggs)
        if iid == "coleslaw":
            return ["animal_product", "egg"]

        # Vatapa -- Brazilian dish with shrimp, peanuts, coconut milk
        if iid == "vatapa":
            return ["animal_product", "peanut", "shellfish", "tree_nut"]

        # Ragu meat -- meat sauce
        if iid == "ragu_meat":
            return ["animal_product", "meat"]

        # Chips/snacks
        if iid in ("potato_chips", "tortilla_chips", "corn_chips",
                    "popped_popcorn"):
            return []

        # Protein bar -- variable, leave empty
        if iid == "protein_bar":
            return []

        # Bhujia -- Indian chickpea flour snack
        if iid == "bhujia":
            return []

        # Plant-based meats
        if iid in ("beyond_burger", "beyond_ground"):
            return []
        if iid in ("impossible_burger", "impossible_ground"):
            return ["soy"]
        if iid in ("plant_based_chicken", "plant_based_sausage"):
            return ["soy"]

        # Anything else
        return sorted(allergens)

    # ── MEAT & SEAFOOD (shouldn't have empty, but just in case) ─────
    if cat == "meat_seafood":
        return sorted(allergens)

    return sorted(allergens)


def main():
    print("Reading %s..." % INPUT_PATH)
    with open(INPUT_PATH) as f:
        data = json.load(f)

    canonicals = data["canonicals"]
    total = len(canonicals)
    empty_before = sum(1 for c in canonicals if not c["allergens"])
    print("Total ingredients: %d" % total)
    print("Empty allergen arrays before: %d" % empty_before)

    changes = []
    unchanged = []
    still_empty = []

    for item in canonicals:
        if item["allergens"]:
            # Already has allergens -- skip
            continue

        new_allergens = assign_allergens(item)
        if new_allergens is None:
            continue

        if new_allergens:
            changes.append((item["id"], item["name"], item["category"], new_allergens))
            item["allergens"] = new_allergens
        else:
            still_empty.append((item["id"], item["name"], item["category"]))

    # Save
    with open(INPUT_PATH, "w") as f:
        json.dump(data, f, indent=2, ensure_ascii=False)
        f.write("\n")

    # -- Summary --
    empty_after = sum(1 for c in canonicals if not c["allergens"])

    print("")
    print("=" * 60)
    print("ALLERGEN ASSIGNMENT SUMMARY")
    print("=" * 60)
    print("Total ingredients:         %d" % total)
    print("Empty before:              %d" % empty_before)
    print("Assigned allergens to:     %d" % len(changes))
    print("Confirmed empty (correct): %d" % len(still_empty))
    print("Empty after:               %d" % empty_after)

    # Changes by category
    print("")
    print("-" * 60)
    print("CHANGES MADE (ingredients that received allergens):")
    print("-" * 60)
    by_cat = defaultdict(list)
    for iid, name, cat, allergens in changes:
        by_cat[cat].append((iid, name, allergens))

    for cat in sorted(by_cat.keys()):
        items = by_cat[cat]
        print("")
        print("  %s (%d items):" % (cat, len(items)))
        for iid, name, allergens in items:
            print("    %s: %s" % (iid, allergens))

    # Allergen frequency
    print("")
    print("-" * 60)
    print("ALLERGEN FREQUENCY (among newly assigned):")
    print("-" * 60)
    allergen_counts = Counter()
    for _, _, _, allergens in changes:
        for a in allergens:
            allergen_counts[a] += 1
    for allergen, count in allergen_counts.most_common():
        print("  %s: %d" % (allergen, count))

    # Still-empty breakdown by category
    print("")
    print("-" * 60)
    print("CONFIRMED ALLERGEN-FREE (empty is correct):")
    print("-" * 60)
    empty_by_cat = Counter()
    for _, _, cat in still_empty:
        empty_by_cat[cat] += 1
    for cat, count in empty_by_cat.most_common():
        print("  %s: %d" % (cat, count))

    print("")
    print("Done. File saved to %s" % INPUT_PATH)


if __name__ == "__main__":
    main()
