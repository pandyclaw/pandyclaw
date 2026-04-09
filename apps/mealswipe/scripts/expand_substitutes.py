#!/usr/bin/env python3
"""
expand_substitutes.py — Populate substitutes for canonical ingredients.

Expands the substitutes field for canonicals that currently have empty arrays.
Only references IDs that exist in the dictionary. Preserves existing substitutes.

Sources: Serious Eats, King Arthur, ATK, NYT Cooking, BBC Good Food,
The Flavor Bible, On Food and Cooking (Harold McGee).
"""

import json
import sys
from pathlib import Path

CANONICAL_PATH = Path(__file__).resolve().parent.parent / \
    "MealSwipe" / "MealSwipe" / "Resources" / "canonical-ingredients.json"

# ── Substitution map ─────────────────────────────────────────────────────────
# Key = canonical ID, Value = list of substitute canonical IDs to ADD
# Only listed if the canonical currently has empty substitutes.
# Existing subs are preserved (merged, not overwritten).

SUBS = {
    # ═══════════════════════════════════════════════════════════════════════
    # PRODUCE
    # ═══════════════════════════════════════════════════════════════════════

    # Alliums & aromatics
    "garlic_paste": ["garlic"],
    "ginger_paste": ["ginger"],
    "galangal": ["ginger", "lemongrass"],
    "lemongrass": ["lemon_zest", "ginger"],
    "leek": ["shallot", "scallion", "yellow_onion"],

    # Tomatoes & nightshades
    "tomatillo": ["tomato", "lime_juice"],
    "thai_eggplant": ["eggplant", "zucchini"],
    "roasted_red_pepper": ["bell_pepper"],

    # Peppers — hot
    "habanero": ["scotch_bonnet"],
    "scotch_bonnet": ["habanero"],
    "fresno": ["jalapeno", "red_pepper_flakes"],
    "poblano": ["anaheim", "bell_pepper"],
    "anaheim": ["poblano", "bell_pepper"],
    "thai_chili": ["serrano", "arbol"],
    "shishito": ["padron"],
    "padron": ["shishito"],
    "ghost_pepper": ["habanero"],
    "banana_pepper": [],

    # Leafy greens
    "romaine": ["lettuce", "endive"],
    "swiss_chard": ["spinach", "kale", "collard_greens"],
    "collard_greens": ["kale", "swiss_chard", "mustard_greens"],
    "mustard_greens": ["kale", "arugula", "collard_greens"],
    "bok_choy": ["napa_cabbage", "swiss_chard", "yu_choy"],
    "napa_cabbage": ["cabbage", "bok_choy"],
    "red_cabbage": ["cabbage", "napa_cabbage"],
    "watercress": ["arugula", "spinach"],
    "endive": ["radicchio", "frisee", "romaine"],
    "radicchio": ["endive", "red_cabbage"],
    "frisee": ["arugula", "endive"],

    # Root vegetables
    "celeriac": ["celery", "turnip", "parsnip"],
    "parsnip": ["carrot", "turnip", "celeriac"],
    "turnip": ["rutabaga", "potato", "parsnip"],
    "rutabaga": ["turnip", "parsnip"],
    "radish": ["turnip", "daikon"],
    "daikon": ["radish", "turnip", "jicama"],
    "beet": ["carrot", "turnip"],
    "yam": ["sweet_potato"],
    "taro": ["potato", "yam"],
    "cassava": ["potato", "taro"],
    "jicama": ["water_chestnut", "daikon"],
    "lotus_root": ["water_chestnut", "jicama"],
    "water_chestnut": ["jicama", "celery"],
    "bamboo_shoots": ["water_chestnut", "celery"],

    # Squash & gourds
    "butternut_squash": ["sweet_potato", "acorn_squash", "kabocha", "pumpkin"],
    "acorn_squash": ["butternut_squash", "delicata", "kabocha"],
    "kabocha": ["butternut_squash", "acorn_squash", "sweet_potato"],
    "delicata": ["acorn_squash", "butternut_squash"],
    "spaghetti_squash": ["zucchini"],
    "pumpkin": ["butternut_squash", "kabocha", "sweet_potato"],
    "yellow_squash": ["zucchini"],
    "bitter_melon": [],  # no good sub
    "chayote": ["zucchini"],

    # Brassicas
    "broccolini": ["broccoli", "asparagus", "gai_lan"],
    "broccoli_rabe": ["broccolini", "mustard_greens", "kale"],
    "romanesco": ["cauliflower", "broccoli"],
    "brussels_sprouts": ["cabbage", "broccoli"],
    "kohlrabi": ["turnip", "jicama"],

    # Beans & peas (fresh)
    "long_beans": ["green_beans"],
    "snow_peas": ["sugar_snap_peas", "green_beans"],
    "sugar_snap_peas": ["snow_peas", "green_beans"],
    "edamame": ["english_peas", "fava_fresh", "lima_beans"],
    "fava_fresh": ["edamame", "lima_beans", "english_peas"],

    # Mushrooms
    "cremini": ["button_mushroom", "portobello"],
    "portobello": ["cremini", "eggplant"],
    "dried_shiitake": ["shiitake", "dried_porcini"],
    "oyster_mushroom": ["shiitake", "cremini", "maitake"],
    "enoki": ["bean_sprouts", "oyster_mushroom"],
    "maitake": ["oyster_mushroom", "shiitake"],
    "chanterelle": ["oyster_mushroom"],
    "porcini_fresh": ["shiitake", "cremini"],
    "dried_porcini": ["dried_shiitake"],
    "morel": [],  # truly unique
    "wood_ear": ["shiitake"],

    # Other vegetables
    "okra": [],  # unique thickening property
    "artichoke": ["hearts_of_palm", "asparagus"],
    "fennel": ["celery"],
    "plantain": ["banana"],
    "bean_sprouts": ["enoki"],
    "alfalfa_sprouts": ["microgreens", "bean_sprouts"],
    "microgreens": ["alfalfa_sprouts", "arugula"],

    # Fresh herbs
    "thai_basil": ["basil", "mint"],
    "tarragon": ["chervil", "dill"],
    "chervil": ["tarragon", "parsley"],
    "marjoram_fresh": ["oregano_fresh", "thyme_fresh"],
    "curry_leaves": [],  # no real substitute
    "kaffir_lime_leaves": ["lime_zest", "lemon_zest"],
    "pandan": [],  # unique, no sub
    "shiso": ["mint", "basil"],
    "rice_paddy_herb": ["cilantro", "basil"],
    "sawtooth_herb": ["cilantro"],
    "epazote": [],  # unique Mexican herb
    "sorrel": ["spinach", "arugula"],
    "lavender": [],  # unique floral

    # Citrus
    "lemon_juice": ["lime_juice", "vinegar_ww"],
    "lemon_zest": ["lime_zest", "orange_zest"],
    "lime_juice": ["lemon_juice", "vinegar_rice"],
    "lime_zest": ["lemon_zest"],
    "orange": ["grapefruit"],
    "orange_juice": ["grapefruit_juice", "pineapple_juice"],
    "orange_zest": ["lemon_zest", "lime_zest"],
    "grapefruit": ["orange", "pomelo"],
    "yuzu": ["lemon", "lime", "grapefruit"],

    # Common fruits
    "apple": ["pear"],
    "pear": ["apple"],
    "banana": ["plantain"],
    "strawberry": ["raspberry", "blueberry"],
    "raspberry": ["blackberry", "strawberry"],
    "blueberry": ["blackberry", "raspberry"],
    "blackberry": ["raspberry", "blueberry"],
    "cherry": ["cranberry"],
    "grape": [],
    "peach": ["nectarine", "apricot", "mango"],
    "nectarine": ["peach", "apricot"],
    "plum": ["apricot", "peach"],
    "apricot": ["peach", "nectarine", "plum"],
    "mango": ["peach", "papaya", "pineapple"],
    "pineapple": ["mango"],
    "papaya": ["mango"],
    "kiwi": [],
    "watermelon": ["cantaloupe", "honeydew"],
    "cantaloupe": ["honeydew", "watermelon"],
    "honeydew": ["cantaloupe"],
    "pomegranate": [],
    "fig": ["date"],
    "date": ["fig", "prune"],
    "coconut_fresh": ["dried_coconut"],
    "dragon_fruit": [],
    "lychee": ["longan", "rambutan"],
    "longan": ["lychee"],
    "rambutan": ["lychee", "longan"],
    "passion_fruit": [],
    "persimmon": [],
    "quince": ["apple", "pear"],
    "rhubarb": [],
    "cranberry": ["cherry"],
    "gooseberry": [],

    # Olives, capers, sundried
    "olive_green": ["olive_black", "caper"],
    "olive_black": ["olive_green"],
    "caper": ["olive_green"],
    "sundried_tomato": ["tomato_paste", "roasted_red_pepper"],

    # Frozen produce
    "frozen_broccoli": ["broccoli"],
    "frozen_cauliflower": ["cauliflower"],
    "frozen_spinach": ["spinach"],
    "frozen_edamame": ["edamame"],
    "frozen_stir_fry_mix": ["mixed_vegetables"],
    "frozen_hash_browns": ["potato"],
    "frozen_mixed_berries": ["frozen_strawberries"],
    "frozen_strawberries": ["strawberry", "frozen_mixed_berries"],
    "frozen_mango_chunks": ["mango"],
    "frozen_pineapple_chunks": ["pineapple"],
    "frozen_peach_slices": ["peach"],
    "frozen_cherries": ["cherry"],

    # Regional/specialty produce
    "aji_amarillo": ["aji_dulce"],
    "aji_panca": [],
    "aji_limo": ["aji_amarillo"],
    "ackee": [],
    "nopal": [],
    "banana_leaves": ["foil", "parchment"],
    "jackfruit": [],
    "callaloo": ["spinach", "swiss_chard"],
    "aji_dulce": ["bell_pepper"],
    "rocoto": ["habanero"],
    "breadfruit": ["potato"],
    "calabaza": ["butternut_squash", "pumpkin"],
    "guava": [],
    "chadon_beni": ["cilantro"],
    "huacatay": [],
    "water_spinach": ["spinach", "bok_choy"],
    "barberry": ["cranberry"],
    "huitlacoche": [],
    "fiddlehead_ferns": ["asparagus"],
    "ramps": ["scallion", "leek"],
    "garlic_scapes": ["scallion", "garlic"],
    "pea_shoots": ["spinach", "watercress"],
    "purslane": ["spinach", "watercress"],
    "dandelion_greens": ["arugula", "mustard_greens"],
    "mizuna": ["arugula", "tatsoi"],
    "tatsoi": ["spinach", "bok_choy"],
    "komatsuna": ["bok_choy", "spinach"],
    "yu_choy": ["bok_choy", "gai_lan"],
    "gai_lan": ["broccolini", "broccoli"],
    "pomelo": ["grapefruit"],
    "kumquat": [],
    "finger_lime": ["lime"],

    # ═══════════════════════════════════════════════════════════════════════
    # MEAT & SEAFOOD
    # ═══════════════════════════════════════════════════════════════════════

    # Chicken
    "chicken_wing": ["chicken_drumstick"],
    "chicken_drumstick": ["chicken_thigh", "chicken_wing"],
    "chicken_leg_quarter": ["chicken_thigh", "chicken_drumstick"],
    "chicken_tender": ["chicken_breast"],
    "ground_chicken": ["ground_turkey"],
    "rotisserie_chicken": ["chicken_breast"],
    "chicken_carcass": ["bones_generic"],
    "chicken_liver": [],
    "chicken_gizzard": [],

    # Beef
    "stew_beef": ["beef_chuck", "beef_short_rib"],
    "beef_brisket": ["beef_chuck", "pork_shoulder"],
    "beef_short_rib": ["beef_chuck", "oxtail"],
    "ribeye": ["ny_strip", "beef_sirloin"],
    "beef_tenderloin": ["ny_strip", "ribeye"],
    "flank_steak": ["skirt_steak", "hanger_steak"],
    "skirt_steak": ["flank_steak", "hanger_steak"],
    "hanger_steak": ["flank_steak", "skirt_steak"],
    "flat_iron": ["flank_steak", "beef_sirloin"],
    "ny_strip": ["ribeye", "beef_sirloin"],
    "t_bone": ["ny_strip", "ribeye"],
    "beef_shank": ["oxtail", "beef_chuck"],
    "oxtail": ["beef_shank", "beef_short_rib"],
    "beef_cheek": ["beef_chuck", "oxtail"],
    "beef_tongue": [],
    "beef_ribs": ["beef_short_rib"],
    "corned_beef": ["pastrami"],
    "pastrami": ["corned_beef"],
    "beef_tripe": [],
    "beef_liver": [],
    "beef_marrow_bones": ["beef_bones"],
    "beef_bones": ["beef_marrow_bones", "chicken_carcass"],
    "beef_top_round": ["beef_sirloin", "flank_steak"],

    # Veal
    "veal_shank": ["beef_shank", "lamb_shank"],
    "veal_shoulder": ["beef_chuck", "pork_shoulder"],
    "ground_veal": ["ground_beef", "ground_pork"],
    "veal_cutlet": ["chicken_breast", "pork_chop"],

    # Pork
    "pork_loin": ["pork_tenderloin", "pork_chop"],
    "pork_tenderloin": ["chicken_breast", "pork_loin"],
    "pork_chop": ["pork_loin", "chicken_thigh"],
    "baby_back_ribs": ["spare_ribs", "country_ribs"],
    "spare_ribs": ["baby_back_ribs", "country_ribs"],
    "country_ribs": ["pork_shoulder", "spare_ribs"],
    "pork_hock": ["pork_shoulder"],
    "pork_trotter": [],
    "pork_rinds": [],
    "pork_jowl": ["guanciale", "bacon"],
    "guanciale": ["pancetta", "bacon"],
    "speck": ["prosciutto", "pancetta"],
    "jamon": ["prosciutto", "speck"],
    "capicola": ["prosciutto"],
    "salami": ["chorizo_cured", "capicola"],
    "chorizo_cured": ["salami"],
    "chorizo_fresh": ["italian_sausage", "merguez"],
    "mortadella": [],
    "lardo": [],
    "italian_sausage": ["chorizo_fresh", "bratwurst"],
    "breakfast_sausage": ["italian_sausage", "ground_pork"],
    "bratwurst": ["italian_sausage", "kielbasa"],
    "kielbasa": ["andouille", "bratwurst"],
    "andouille": ["kielbasa", "chorizo_fresh"],
    "merguez": ["chorizo_fresh", "italian_sausage"],
    "longaniza": ["chorizo_fresh"],
    "chinese_sausage": [],
    "hot_dog": ["bratwurst", "kielbasa"],

    # Lamb & game
    "lamb_shoulder": ["beef_chuck", "lamb_leg"],
    "lamb_leg": ["lamb_shoulder"],
    "lamb_shank": ["beef_shank", "veal_shank"],
    "lamb_loin": ["lamb_chop", "beef_tenderloin"],
    "lamb_rack": ["lamb_chop", "lamb_loin"],
    "lamb_chop": ["lamb_rack", "lamb_loin"],
    "lamb_neck": ["lamb_shoulder", "oxtail"],
    "lamb_breast": ["lamb_shoulder"],
    "ground_lamb": ["ground_beef", "ground_turkey"],
    "lamb_liver": [],
    "mutton": ["lamb_shoulder"],
    "goat": ["lamb_shoulder", "beef_chuck"],
    "venison": ["beef_sirloin"],
    "rabbit": ["chicken_breast"],
    "bison": ["beef_sirloin", "ground_beef"],
    "elk": ["venison", "beef_sirloin"],
    "wild_boar": ["pork_shoulder"],

    # Poultry
    "duck_whole": ["chicken_whole"],
    "duck_breast": ["chicken_breast"],
    "duck_leg": ["chicken_thigh"],
    "duck_fat": ["butter_unsalted", "lard", "schmaltz"],
    "goose": ["duck_whole"],
    "quail": [],
    "pheasant": ["chicken_whole"],
    "turkey_whole": ["chicken_whole"],
    "turkey_breast": ["chicken_breast"],
    "ground_turkey": ["ground_chicken", "ground_beef"],

    # Fish
    "smoked_salmon": ["smoked_trout"],
    "tuna_canned": ["canned_salmon"],
    "halibut": ["cod", "sea_bass"],
    "tilapia": ["cod", "sole", "catfish"],
    "catfish": ["tilapia", "cod"],
    "sea_bass": ["branzino", "snapper", "halibut"],
    "branzino": ["sea_bass", "snapper"],
    "snapper": ["sea_bass", "branzino", "grouper"],
    "sole": ["flounder", "tilapia"],
    "flounder": ["sole", "tilapia"],
    "haddock": ["cod"],
    "monkfish": ["lobster"],
    "mahi_mahi": ["swordfish", "halibut"],
    "grouper": ["snapper", "halibut"],
    "swordfish": ["mahi_mahi", "tuna_fresh"],
    "mackerel": ["sardine", "herring"],
    "sardine": ["mackerel", "herring", "anchovy"],
    "herring": ["mackerel", "sardine"],
    "trout": ["salmon"],
    "sea_bream": ["snapper", "branzino"],
    "barramundi": ["sea_bass", "snapper"],
    "hake": ["cod"],
    "pangasius": ["tilapia", "cod"],
    "salt_cod": ["cod"],
    "smoked_trout": ["smoked_salmon"],
    "smoked_mackerel": ["smoked_trout"],

    # Shellfish
    "dried_shrimp": ["shrimp_paste"],
    "shrimp_paste": ["fish_sauce", "anchovy_paste"],
    "mussel": ["clam"],
    "clam": ["mussel"],
    "oyster": [],
    "lobster": ["crab", "shrimp"],
    "lobster_tail": ["lobster", "shrimp"],
    "langoustine": ["shrimp", "lobster"],
    "crayfish": ["shrimp"],
    "squid": ["cuttlefish"],
    "octopus": [],
    "cuttlefish": ["squid"],
    "abalone": [],
    "sea_urchin": [],

    # Plant proteins
    "seitan": ["tofu", "tempeh"],
    "natto": [],

    # Canned fish
    "canned_salmon": ["tuna_canned"],
    "canned_tuna_water": ["canned_tuna_oil", "canned_albacore_tuna"],
    "canned_tuna_oil": ["canned_tuna_water", "canned_albacore_tuna"],
    "canned_albacore_tuna": ["canned_tuna_water"],
    "sardines_in_water": ["canned_mackerel"],
    "canned_mackerel": ["sardines_in_water"],
    "canned_crab": ["crab"],
    "smoked_oysters": [],

    # ═══════════════════════════════════════════════════════════════════════
    # DAIRY & EGGS
    # ═══════════════════════════════════════════════════════════════════════
    "milk_2": ["milk_whole", "milk_skim"],
    "milk_skim": ["milk_2"],
    "light_cream": ["half_and_half", "heavy_cream"],
    "labneh": ["yogurt_greek", "cream_cheese"],
    "kefir": ["buttermilk", "yogurt_plain"],
    "condensed_milk": [],
    "evaporated_milk": ["heavy_cream", "milk_whole"],
    "dry_milk": [],
    "butter_clarified": ["butter_unsalted"],
    "cultured_butter": ["butter_unsalted"],
    "grana_padano": ["parmesan"],
    "asiago": ["parmesan", "pecorino_romano"],
    "burrata": ["mozzarella_fresh"],
    "buffalo_mozzarella": ["mozzarella_fresh"],
    "ricotta_salata": ["feta", "cotija"],
    "quark": ["yogurt_greek", "fromage_blanc", "cottage_cheese"],
    "monterey_jack": ["mozzarella_low", "colby", "cheddar"],
    "pepper_jack": ["monterey_jack"],
    "colby": ["cheddar", "monterey_jack"],
    "american_cheese": ["cheddar", "colby"],
    "swiss_cheese": ["gruyere", "emmental"],
    "comte": ["gruyere", "emmental"],
    "raclette": ["gruyere", "fontina"],
    "fontina": ["gruyere", "provolone"],
    "taleggio": ["fontina", "brie"],
    "provolone": ["mozzarella_low", "monterey_jack"],
    "gouda": ["edam", "cheddar"],
    "smoked_gouda": ["gouda"],
    "edam": ["gouda"],
    "havarti": ["monterey_jack", "fontina"],
    "manchego": ["pecorino_romano", "parmesan"],
    "halloumi": ["paneer"],
    "queso_fresco": ["feta", "ricotta_salata"],
    "queso_blanco": ["queso_fresco", "paneer"],
    "cotija": ["feta", "parmesan", "ricotta_salata"],
    "queso_oaxaca": ["mozzarella_low"],
    "paneer": ["halloumi", "tofu"],
    "gorgonzola": ["blue_cheese", "roquefort"],
    "roquefort": ["blue_cheese", "gorgonzola"],
    "stilton": ["blue_cheese", "gorgonzola"],
    "brie": ["camembert"],
    "camembert": ["brie"],
    "egg_yolk": [],
    "egg_white": [],
    "quail_egg": ["egg"],
    "duck_egg": ["egg"],
    "century_egg": [],
    "salted_duck_egg": [],
    "emmental": ["swiss_cheese", "gruyere"],
    "fromage_blanc": ["quark", "yogurt_greek"],
    "skyr": ["yogurt_greek"],
    "clotted_cream": ["creme_fraiche", "heavy_cream"],
    "lactose_free_milk": ["milk_whole"],
    "vegan_butter": ["coconut_oil", "olive_oil"],
    "vegan_cheese": [],
    "cashew_cream": ["coconut_cream", "heavy_cream"],
    "stick_margarine": ["butter_unsalted"],
    "tub_margarine": ["butter_unsalted"],

    # ═══════════════════════════════════════════════════════════════════════
    # PANTRY & GRAINS
    # ═══════════════════════════════════════════════════════════════════════

    # Rice
    "medium_grain_rice": ["sushi_rice", "arborio_rice"],
    "short_grain_rice": ["sushi_rice", "medium_grain_rice"],
    "carnaroli_rice": ["arborio_rice", "vialone_nano"],
    "vialone_nano": ["arborio_rice", "carnaroli_rice"],
    "bomba_rice": ["arborio_rice", "carnaroli_rice"],
    "sushi_rice": ["short_grain_rice", "medium_grain_rice"],
    "glutinous_rice": [],
    "black_rice": [],
    "red_rice": ["brown_rice"],
    "wild_rice": ["brown_rice", "farro"],
    "parboiled_rice": ["long_grain_rice", "basmati_rice"],
    "rice_flour": ["glutinous_rice_flour"],
    "glutinous_rice_flour": ["rice_flour", "tapioca_starch"],

    # Grains
    "oats_steelcut": ["oats_rolled"],
    "oats_instant": ["oats_rolled"],
    "pearl_couscous": ["orzo", "farro"],
    "freekeh": ["bulgur", "farro"],
    "farro": ["barley", "wheat_berries", "freekeh"],
    "millet": ["quinoa", "couscous"],
    "buckwheat": ["quinoa", "millet"],
    "amaranth": ["quinoa", "millet"],
    "teff": [],
    "rye_berries": ["wheat_berries", "farro"],
    "wheat_berries": ["farro", "rye_berries"],
    "grits": ["polenta"],
    "hominy": ["corn"],
    "masa_harina": [],

    # Pasta — long
    "linguine": ["spaghetti", "fettuccine"],
    "pappardelle": ["tagliatelle", "fettuccine"],
    "tagliatelle": ["fettuccine", "pappardelle"],
    "bucatini": ["spaghetti"],
    "angel_hair": ["spaghetti", "rice_vermicelli"],

    # Pasta — short
    "rigatoni": ["penne", "ziti"],
    "ziti": ["penne", "rigatoni"],
    "farfalle": ["fusilli", "penne"],
    "fusilli": ["penne", "farfalle"],
    "orzo": ["pearl_couscous", "ditalini"],
    "ditalini": ["orzo", "elbow_macaroni"],
    "orecchiette": ["fusilli", "pasta_shells"],
    "cavatappi": ["fusilli", "penne"],
    "pasta_shells": ["orecchiette", "fusilli"],
    "elbow_macaroni": ["ditalini", "penne"],

    # Pasta — filled/sheet
    "lasagna_sheets": [],
    "cannelloni": ["manicotti"],
    "manicotti": ["cannelloni"],
    "gnocchi": ["pasta_shells"],
    "tortellini": ["ravioli"],
    "ravioli": ["tortellini"],

    # Asian noodles
    "udon": ["ramen", "lo_mein"],
    "soba": ["ramen", "spaghetti"],
    "somen": ["angel_hair", "rice_vermicelli"],
    "rice_vermicelli": ["rice_stick", "glass_noodles"],
    "rice_stick": ["flat_rice_noodle", "rice_vermicelli"],
    "flat_rice_noodle": ["rice_stick", "fettuccine"],
    "glass_noodles": ["rice_vermicelli"],
    "lo_mein": ["udon", "spaghetti"],
    "chow_mein": ["lo_mein"],
    "hokkien": ["udon", "lo_mein"],
    "shirataki": [],

    # Legumes
    "chickpeas_dried": ["chickpeas_canned"],
    "great_northern": ["cannellini", "navy_beans"],
    "navy_beans": ["great_northern", "cannellini"],
    "pink_beans": ["pinto_beans"],
    "black_eyed_peas": [],
    "lima_beans": ["cannellini", "edamame", "fava_dried"],
    "fava_dried": ["lima_beans", "cannellini"],
    "adzuki": [],
    "mung_beans": ["lentil_green"],

    # Lentils & dal
    "lentil_red": ["lentil_green"],
    "lentil_french": ["lentil_green"],
    "lentil_beluga": ["lentil_french", "lentil_green"],
    "split_pea": ["lentil_green", "lentil_red"],
    "toor_dal": ["chana_dal", "lentil_red"],
    "chana_dal": ["toor_dal", "split_pea"],
    "urad_dal": ["moong_dal"],
    "moong_dal": ["urad_dal", "lentil_red"],

    # Flour
    "pastry_flour": ["cake_flour", "ap_flour"],
    "00_flour": ["ap_flour", "bread_flour"],
    "durum_flour": ["semolina", "bread_flour"],
    "whole_wheat_flour": ["spelt_flour", "ap_flour"],
    "rye_flour": ["whole_wheat_flour"],
    "spelt_flour": ["whole_wheat_flour"],
    "almond_flour": [],
    "coconut_flour": [],
    "chickpea_flour": [],
    "potato_starch": ["cornstarch", "tapioca_starch"],
    "tapioca_starch": ["cornstarch", "potato_starch", "arrowroot"],
    "arrowroot": ["cornstarch", "tapioca_starch"],
    "oat_flour": ["whole_wheat_flour", "ap_flour"],

    # Bread & flatbread
    "bread_white": ["sourdough", "baguette"],
    "ciabatta": ["baguette", "sourdough"],
    "focaccia": ["ciabatta", "pita"],
    "lavash": ["pita", "tortilla_flour"],
    "taco_shell": ["tortilla_corn", "tostada"],
    "tostada": ["taco_shell", "tortilla_corn"],
    "phyllo": [],
    "puff_pastry": [],
    "wonton_wrappers": ["dumpling_wrappers", "spring_roll_wrappers"],
    "dumpling_wrappers": ["wonton_wrappers"],
    "spring_roll_wrappers": ["rice_paper"],
    "rice_paper": ["spring_roll_wrappers"],
    "flatbread": ["naan", "pita"],
    "croutons": ["breadcrumbs", "stale_bread"],
    "stale_bread": ["breadcrumbs", "croutons"],
    "crackers": ["breadcrumbs"],

    # Nuts
    "almond": ["cashew", "hazelnut"],
    "walnut": ["pecan"],
    "pecan": ["walnut"],
    "pistachio": [],
    "cashew": ["almond", "macadamia"],
    "hazelnut": ["almond"],
    "macadamia": ["cashew"],
    "brazil_nut": [],
    "pine_nut": ["cashew", "almond"],
    "peanut": [],
    "chestnut": [],

    # Seeds
    "sunflower_seed": ["pumpkin_seed"],
    "pumpkin_seed": ["sunflower_seed"],
    "sesame_seed": ["black_sesame"],
    "black_sesame": ["sesame_seed"],
    "poppy_seed": [],
    "chia_seed": ["flax_seed"],
    "flax_seed": ["chia_seed"],
    "hemp_seed": ["sunflower_seed"],
    "nigella_seed": [],

    # Nut butters
    "almond_butter": ["peanut_butter", "cashew_butter"],
    "cashew_butter": ["almond_butter", "peanut_butter"],
    "sunflower_butter": ["peanut_butter", "almond_butter"],

    # Dried fruit
    "raisin": ["dried_cranberry", "dried_cherry"],
    "dried_cranberry": ["raisin", "dried_cherry"],
    "dried_apricot": ["dried_mango"],
    "dried_cherry": ["dried_cranberry", "raisin"],
    "dried_blueberry": ["dried_cranberry"],
    "prune": ["date", "dried_fig"],
    "dried_fig": ["date", "prune"],
    "dried_mango": ["dried_apricot"],
    "dried_coconut": ["coconut_fresh"],
    "goji": [],

    # Oils — neutral
    "olive_oil": ["avocado_oil", "vegetable_oil"],
    "evoo": ["olive_oil"],
    "vegetable_oil": ["canola_oil", "sunflower_oil", "grapeseed_oil"],
    "canola_oil": ["vegetable_oil", "sunflower_oil"],
    "sunflower_oil": ["canola_oil", "vegetable_oil"],
    "safflower_oil": ["sunflower_oil", "canola_oil"],
    "grapeseed_oil": ["canola_oil", "vegetable_oil"],
    "corn_oil": ["vegetable_oil", "canola_oil"],
    "coconut_oil": ["vegetable_oil", "butter_unsalted"],
    "mustard_oil": [],
    "palm_oil": ["coconut_oil", "vegetable_oil"],
    "chili_oil": ["sichuan_chili_oil", "red_pepper_flakes"],
    "sichuan_chili_oil": ["chili_oil"],
    "annatto_oil": [],

    # Fats
    "shortening": ["lard", "butter_unsalted", "coconut_oil"],
    "lard": ["shortening", "butter_unsalted"],
    "tallow": ["lard", "shortening"],
    "schmaltz": ["duck_fat", "butter_unsalted"],

    # Tomato products
    "pumpkin_puree": ["butternut_squash", "sweet_potato"],

    # Coconut products
    "coconut_cream": ["coconut_milk", "heavy_cream"],
    "coconut_water": [],

    # Stocks & broths
    "veal_stock": ["beef_stock", "chicken_stock"],
    "fish_stock": ["dashi", "vegetable_stock"],
    "mushroom_stock": ["vegetable_stock", "beef_stock"],
    "dashi": ["fish_stock", "vegetable_stock"],
    "dashi_powder": ["dashi", "fish_stock"],
    "water": [],
    "bouillon": ["chicken_stock", "vegetable_stock"],
    "broth_generic": ["chicken_stock", "vegetable_stock"],
    "pork_broth": ["chicken_stock"],

    # Prepared bread/dough
    "pizza_dough": ["flatbread", "naan"],
    "crepe": [],

    # Canned vegetables
    "canned_corn": ["corn"],
    "canned_green_beans": ["green_beans"],
    "canned_peas": ["english_peas"],
    "canned_artichoke_hearts": ["artichoke"],
    "marinated_artichoke_hearts": ["canned_artichoke_hearts"],
    "hearts_of_palm": ["artichoke"],
    "canned_water_chestnuts": ["water_chestnut"],
    "canned_mushrooms": ["button_mushroom"],
    "roasted_red_peppers_jarred": ["roasted_red_pepper", "bell_pepper"],

    # ═══════════════════════════════════════════════════════════════════════
    # SPICES & HERBS
    # ═══════════════════════════════════════════════════════════════════════
    "salt": [],
    "pepper_black": ["pepper_white"],
    "pepper_white": ["pepper_black"],
    "pepper_pink": [],
    "pepper_green": ["pepper_black"],
    "sichuan_peppercorn": [],
    "long_pepper": ["pepper_black"],
    "grains_of_paradise": ["pepper_black"],

    # Dried chili peppers & powders
    "ancho_powder": ["chili_powder", "chipotle_powder"],
    "chipotle_powder": ["smoked_paprika", "ancho_powder"],
    "aleppo": ["urfa", "red_pepper_flakes", "gochugaru"],
    "urfa": ["aleppo"],
    "gochugaru": ["aleppo", "red_pepper_flakes"],
    "kashmiri": ["paprika"],
    "ancho_dried": ["guajillo", "pasilla"],
    "guajillo": ["ancho_dried", "pasilla"],
    "pasilla": ["ancho_dried", "guajillo"],
    "chipotle_dried": ["chipotle_adobo"],
    "chipotle_adobo": ["chipotle_powder", "smoked_paprika"],
    "arbol": ["thai_dried_chili", "cayenne"],
    "cascabel": ["guajillo"],
    "morita": ["chipotle_dried"],
    "thai_dried_chili": ["arbol"],
    "tianjin_chili": ["arbol", "thai_dried_chili"],

    # Ground spices
    "cumin_seed": ["cumin_ground"],
    "coriander_seed": ["coriander_ground"],
    "fresh_turmeric": ["turmeric"],
    "cinnamon_stick": ["cinnamon_ground"],
    "mace": ["nutmeg"],
    "cloves_ground": ["cloves_whole", "allspice"],
    "cardamom_ground": ["cardamom_pod"],
    "black_cardamom": [],
    "fennel_seed": ["anise_seed", "star_anise"],
    "anise_seed": ["fennel_seed", "star_anise"],
    "caraway": ["fennel_seed", "cumin_seed"],
    "ajwain": ["caraway"],
    "fenugreek_seed": [],
    "fenugreek_leaf": [],
    "mustard_seed": ["mustard_ground"],
    "mustard_ground": ["mustard_seed"],
    "ginger_ground": ["ginger"],

    # Spice blends
    "ras_el_hanout": ["garam_masala", "baharat"],
    "berbere": [],
    "harissa_powder": ["cayenne", "red_pepper_flakes"],
    "shichimi": ["red_pepper_flakes"],
    "old_bay": ["cajun_seasoning"],
    "cajun_seasoning": ["creole_seasoning", "old_bay"],
    "creole_seasoning": ["cajun_seasoning"],
    "italian_seasoning": ["herbes_de_provence", "dried_basil"],
    "herbes_de_provence": ["italian_seasoning", "dried_thyme"],
    "poultry_seasoning": ["dried_sage", "dried_thyme"],
    "jerk_seasoning": [],
    "taco_seasoning": ["chili_powder", "cumin_ground"],
    "dukkah": [],
    "baharat": ["ras_el_hanout", "garam_masala"],
    "adobo": ["sazon"],
    "sazon": ["adobo"],
    "achiote": ["turmeric", "paprika"],

    # Dried herbs
    "dried_oregano": ["dried_basil", "italian_seasoning", "dried_marjoram"],
    "dried_mint": ["mint"],
    "dried_sage": ["sage_fresh", "poultry_seasoning"],
    "dried_dill": ["dill"],
    "dried_tarragon": ["tarragon"],
    "dried_marjoram": ["dried_oregano", "dried_thyme"],
    "dried_bay": ["bay_leaf_fresh", "dried_thyme"],
    "dried_parsley": ["parsley"],
    "dried_cilantro": ["cilantro"],
    "dried_lemongrass": ["lemongrass", "lemon_zest"],
    "dried_savory": ["dried_thyme", "dried_marjoram"],

    # Sea vegetables
    "nori": ["wakame"],
    "wakame": ["nori"],
    "kombu": [],
    "hijiki": ["wakame"],
    "dulse": ["nori"],
    "bonito_flakes": [],
    "furikake": [],

    # Regional spice blends
    "shawarma_spice": ["baharat"],
    "juniper": [],
    "mastic": [],
    "dried_lime": ["lime_zest"],

    # Additional dried chilies
    "dried_ancho_chilies": ["ancho_dried", "guajillo"],
    "dried_guajillo_chilies": ["guajillo"],
    "dried_pasilla_chilies": ["pasilla"],
    "dried_chipotle_chilies": ["chipotle_dried"],

    # Additional spice powders
    "garlic_powder_canonical": ["garlic"],
    "onion_powder_canonical": ["yellow_onion"],
    "dried_minced_onion": ["onion_powder_canonical", "yellow_onion"],
    "celery_salt": ["celery_seed"],
    "celery_seed": ["celery_salt"],
    "yellow_mustard_seed": ["mustard_seed", "brown_mustard_seed"],
    "brown_mustard_seed": ["yellow_mustard_seed", "mustard_seed"],
    "black_mustard_seed": ["brown_mustard_seed", "mustard_seed"],
    "dill_seed": ["caraway", "celery_seed"],
    "ceylon_cinnamon": ["cinnamon_ground"],
    "cassia_cinnamon": ["cinnamon_ground"],
    "vietnamese_cinnamon": ["cinnamon_ground"],
    "whole_allspice": ["allspice"],
    "chinese_five_spice": ["five_spice"],
    "jamaican_curry_powder": ["curry_powder"],
    "chaat_masala": [],
    "lemon_pepper": [],
    "montreal_steak_seasoning": [],
    "everything_bagel_seasoning": [],
    "fajita_seasoning": ["taco_seasoning"],

    # ═══════════════════════════════════════════════════════════════════════
    # CONDIMENTS & SAUCES
    # ═══════════════════════════════════════════════════════════════════════
    "vinegar_distilled": ["vinegar_ww"],
    "vinegar_sherry": ["vinegar_rw", "vinegar_balsamic"],
    "vinegar_champagne": ["vinegar_ww", "vinegar_rice"],
    "vinegar_malt": ["vinegar_cider"],
    "vinegar_black": [],
    "vinegar_coconut": ["vinegar_cider", "vinegar_rice"],
    "vinegar_ume": [],
    "dark_soy": ["soy_sauce"],
    "sweet_soy": ["soy_sauce", "ketjap_manis"],
    "coconut_aminos": ["tamari", "soy_sauce"],
    "mushroom_sauce": ["oyster_sauce"],
    "ponzu": ["soy_sauce", "lime_juice"],
    "mirin": ["sake", "rice_wine"],
    "sake": ["white_wine", "mirin"],
    "shaoxing": ["sherry", "sake"],
    "doenjang": ["miso_red"],
    "ssamjang": ["gochujang", "doenjang"],
    "doubanjiang": ["gochujang"],
    "tianmianjiang": ["hoisin"],
    "yellow_bean_sauce": ["miso_white"],
    "black_bean_sauce": ["hoisin"],
    "ketjap_manis": ["sweet_soy", "soy_sauce"],
    "anchovy_paste": ["anchovy", "fish_sauce"],
    "xo_sauce": [],

    "mustard_yellow": ["mustard_dijon"],
    "mustard_english": ["mustard_dijon"],
    "aioli": ["mayonnaise"],
    "hot_sauce": ["sriracha", "sambal", "cayenne"],
    "harissa": ["sambal", "gochujang", "sriracha"],
    "horseradish": ["wasabi"],
    "wasabi": ["horseradish"],
    "relish": [],
    "chutney": [],
    "pesto": ["chimichurri"],
    "chimichurri": ["pesto"],
    "salsa": [],
    "enchilada_sauce": ["tomato_sauce"],
    "mole_paste": [],
    "adobo_sauce": ["chipotle_adobo"],
    "bbq_sauce": [],
    "tartar_sauce": ["mayonnaise", "aioli"],
    "ranch": ["mayonnaise"],
    "vinaigrette": [],

    # Fermented & pickled
    "pomegranate_molasses": [],
    "tamarind": ["lime_juice"],
    "preserved_lemon": ["lemon_zest", "lemon"],
    "kimchi": ["sauerkraut"],
    "sauerkraut": ["kimchi"],

    # Curry pastes
    "yellow_curry_paste": ["green_curry_paste", "red_curry_paste"],
    "massaman_paste": ["red_curry_paste"],
    "panang_paste": ["red_curry_paste"],
    "laksa_paste": ["red_curry_paste"],

    # Vinegar variants
    "chinkiang_vinegar": ["vinegar_balsamic"],
    "white_distilled_vinegar": ["vinegar_distilled"],

    # Additional condiments
    "liquid_smoke_hickory": ["liquid_smoke_mesquite", "smoked_paprika"],
    "liquid_smoke_mesquite": ["liquid_smoke_hickory"],
    "spicy_brown_mustard": ["mustard_dijon", "mustard_whole_grain"],
    "honey_mustard": ["mustard_dijon"],
    "yuzu_kosho": ["wasabi"],
    "tonkatsu_sauce": ["worcestershire", "bbq_sauce"],
    "maggi_seasoning": ["soy_sauce"],
    "tapenade": ["olive_black"],
    "romesco": [],
    "dulce_de_leche": ["cajeta"],
    "cajeta": ["dulce_de_leche"],
    "balsamic_glaze": ["vinegar_balsamic"],

    # Pickles
    "dill_cucumbers": ["sweet_cucumbers"],
    "sweet_cucumbers": ["dill_cucumbers"],

    # Jarred sauces
    "jarred_marinara_sauce": ["tomato_sauce"],
    "jarred_alfredo_sauce": [],
    "jarred_pizza_sauce": ["tomato_sauce"],

    # ═══════════════════════════════════════════════════════════════════════
    # BAKING
    # ═══════════════════════════════════════════════════════════════════════
    "sugar_turbinado": ["sugar_granulated", "sugar_muscovado"],
    "sugar_muscovado": ["sugar_brown"],
    "sugar_pearl": [],
    "sugar_coconut": ["sugar_brown"],
    "sugar_palm": ["sugar_coconut", "sugar_brown"],
    "sugar_syrup": [],
    "molasses": ["golden_syrup", "honey"],
    "corn_syrup": ["golden_syrup", "honey"],
    "golden_syrup": ["corn_syrup", "honey"],
    "agave": ["honey", "maple_syrup"],
    "stevia": ["monk_fruit", "erythritol"],
    "monk_fruit": ["stevia", "erythritol"],
    "erythritol": ["stevia", "monk_fruit"],
    "rose_water": [],
    "orange_blossom": [],
    "baking_powder": [],
    "baking_soda": [],
    "cream_of_tartar": [],
    "yeast_instant": ["yeast_active_dry"],
    "yeast_active_dry": ["yeast_instant"],
    "yeast_fresh": ["yeast_instant", "yeast_active_dry"],
    "sourdough_starter": [],
    "chocolate_white": [],
    "chocolate_unsweetened": ["cocoa_powder"],
    "chocolate_chips": ["chocolate_dark"],
    "cacao_nibs": [],
    "vanilla_bean": ["vanilla_extract", "vanilla_paste"],
    "vanilla_paste": ["vanilla_extract", "vanilla_bean"],
    "peppermint_extract": [],
    "lemon_extract": ["lemon_zest"],
    "food_coloring": [],
    "gelatin": ["agar"],
    "agar": ["gelatin"],
    "pectin": [],
    "xanthan": ["guar"],
    "guar": ["xanthan"],
    "graham_crackers": [],
    "ladyfingers": [],
    "marshmallow": [],
    "marzipan": [],

    # Additional baking flours
    "buckwheat_flour": ["whole_wheat_flour"],
    "brown_rice_flour": ["rice_flour"],
    "millet_flour": ["rice_flour"],
    "sorghum_flour": ["rice_flour"],
    "amaranth_flour": ["buckwheat_flour"],
    "cassava_flour": ["tapioca_starch"],
    "self_raising_flour": ["ap_flour"],

    # ═══════════════════════════════════════════════════════════════════════
    # BEVERAGES & ALCOHOL
    # ═══════════════════════════════════════════════════════════════════════

    # Wine for cooking
    "red_wine": ["beef_stock"],
    "white_wine": ["chicken_stock", "vinegar_ww"],
    "rose_wine": ["white_wine"],
    "sparkling_wine": ["white_wine"],
    "port": ["red_wine", "brandy"],
    "sherry": ["marsala", "madeira"],
    "madeira": ["marsala", "sherry"],
    "marsala": ["sherry", "madeira"],
    "vermouth": ["white_wine"],
    "beer": ["chicken_stock"],
    "hard_cider": ["apple_juice", "beer"],
    "brandy": ["whiskey", "rum"],
    "rum": ["brandy", "bourbon_whiskey"],
    "whiskey": ["brandy", "bourbon_whiskey"],
    "vodka": [],
    "gin": [],
    "tequila": ["mezcal"],
    "mezcal": ["tequila"],
    "pisco": ["brandy"],
    "cachaca": ["rum"],
    "absinthe": [],
    "bitters": [],
    "grand_marnier": ["amaretto"],
    "amaretto": ["almond_extract"],
    "kahlua": ["coffee"],
    "frangelico": [],
    "rice_wine": ["mirin", "sake"],

    # Tea & coffee
    "coffee": ["espresso_coffee"],
    "tea_black": ["black_tea"],
    "tea_green": ["green_tea"],
    "tea_jasmine": ["green_tea"],
    "black_tea": ["tea_black"],
    "green_tea": ["tea_green"],
    "cold_brew_concentrate": ["espresso_coffee"],
    "espresso_coffee": ["coffee"],
    "ground_coffee": ["espresso_coffee"],
    "decaf_coffee": ["coffee"],
    "chicory_coffee": ["coffee"],

    # Plant milks
    "milk_almond": ["milk_oat", "milk_soy"],
    "milk_soy": ["milk_almond", "milk_oat"],
    "milk_oat": ["milk_almond", "milk_soy"],
    "milk_rice": ["milk_almond"],

    # Juices & sodas
    "apple_juice": [],
    "cranberry_juice": [],
    "tomato_juice": [],
    "soda_water": ["mineral_water"],
    "cola": [],
    "ginger_ale": ["soda_water"],
    "lemon_lime_soda": ["soda_water"],
    "mineral_water": ["soda_water"],
    "grapefruit_juice": ["orange_juice"],
    "pineapple_juice": ["orange_juice"],
    "grenadine": [],

    # Spirits (additional)
    "bourbon_whiskey": ["whiskey"],
    "scotch_whisky": ["whiskey"],
    "japanese_whisky": ["whiskey"],
    "canadian_whisky": ["whiskey"],
    "tequila_blanco": ["tequila"],
    "tequila_reposado": ["tequila"],
    "tequila_anejo": ["tequila"],

    # ═══════════════════════════════════════════════════════════════════════
    # PREPARED & OTHER
    # ═══════════════════════════════════════════════════════════════════════
    "ice": [],
    "ice_cream": [],
    "whipped_cream": [],
    "wood_chips": [],
    "charcoal": [],
    "parchment": [],
    "foil": [],
    "skewers": [],
    "toothpicks": [],
    "butchers_twine": [],
    "cheesecloth": [],
    "aspic": [],
    "french_fries": ["potato"],
    "refried_beans": ["pinto_beans", "black_beans"],
    "hummus": [],
    "tortilla_chips": ["corn_chips"],
    "corn_chips": ["tortilla_chips"],
    "pita_chips": ["crackers"],
    "potato_chips": [],

    # Plant-based proteins
    "beyond_burger": ["impossible_burger"],
    "impossible_burger": ["beyond_burger"],
    "beyond_ground": ["impossible_ground"],
    "impossible_ground": ["beyond_ground"],
    "plant_based_chicken": ["tofu", "seitan"],
    "plant_based_sausage": [],
    "plant_based_bacon": [],
    "soy_curls": ["seitan", "tofu"],
}


def main():
    # Load dictionary
    with open(CANONICAL_PATH, "r", encoding="utf-8") as f:
        data = json.load(f)

    canonicals = data["canonicals"]
    id_set = {c["id"] for c in canonicals}

    # Validate all substitute IDs exist in dictionary
    invalid_refs = []
    for src_id, sub_ids in SUBS.items():
        if src_id not in id_set:
            invalid_refs.append(f"  Source '{src_id}' does not exist in dictionary")
        for sub_id in sub_ids:
            if sub_id not in id_set:
                invalid_refs.append(
                    f"  Sub '{sub_id}' (for '{src_id}') does not exist in dictionary"
                )

    if invalid_refs:
        print("ERROR: Invalid references found:")
        for ref in invalid_refs:
            print(ref)
        print(f"\nTotal invalid: {len(invalid_refs)}")
        sys.exit(1)

    # Apply substitutions
    added_count = 0
    newly_populated = 0
    skipped_already_has = 0
    items_with_no_sub = 0

    for canon in canonicals:
        cid = canon["id"]
        if cid not in SUBS:
            continue

        new_subs = SUBS[cid]
        existing = set(canon.get("substitutes", []))
        was_empty = len(existing) == 0

        # Remove self-references from new subs
        new_subs_clean = [s for s in new_subs if s != cid]

        # Merge: add new subs that aren't already present
        merged = list(existing)
        for s in new_subs_clean:
            if s not in existing:
                merged.append(s)
                added_count += 1

        if was_empty and len(merged) > 0:
            newly_populated += 1
        elif was_empty and len(merged) == 0:
            items_with_no_sub += 1
        elif not was_empty:
            skipped_already_has += 1

        canon["substitutes"] = merged

    # Count final stats
    total = len(canonicals)
    with_subs = sum(1 for c in canonicals if c.get("substitutes"))
    without_subs = total - with_subs

    # Write atomically
    tmp_path = CANONICAL_PATH.with_suffix(".tmp")
    with open(tmp_path, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=2, ensure_ascii=False)
        f.write("\n")
    tmp_path.replace(CANONICAL_PATH)

    # Report
    print("=== Substitutes Expansion Report ===")
    print(f"Total canonicals: {total}")
    print(f"Newly populated with subs: {newly_populated}")
    print(f"Individual sub links added: {added_count}")
    print(f"Explicitly left empty (no valid sub): {items_with_no_sub}")
    print(f"Already had subs (preserved): {skipped_already_has}")
    print(f"Now have subs: {with_subs}")
    print(f"Still empty: {without_subs}")
    print()

    # Top 30 examples of new subs
    print("=== Top 30 Examples of New Substitutions ===")
    count = 0
    for canon in canonicals:
        cid = canon["id"]
        if cid in SUBS and SUBS[cid] and canon.get("substitutes"):
            print(f"  {canon['name']} ({cid}) -> {canon['substitutes']}")
            count += 1
            if count >= 30:
                break


if __name__ == "__main__":
    main()
