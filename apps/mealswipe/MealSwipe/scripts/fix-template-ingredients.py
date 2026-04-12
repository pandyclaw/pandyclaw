#!/usr/bin/env python3
"""
Fix 372 recipes that have copy-pasted template ingredients not matching their dish.
Identifies duplicate ingredient groups, keeps the first recipe in each group,
and generates accurate ingredients for the rest based on recipe name + cuisine.
"""
import json
import sys
import re
import random
from pathlib import Path
from collections import defaultdict

SCRIPTS_DIR = Path(__file__).parent
RECIPES_PATH = SCRIPTS_DIR.parent / "MealSwipe" / "Resources" / "recipes.json"

# Import allergen/dietary computation from fix-recipe-data.py
sys.path.insert(0, str(SCRIPTS_DIR))
from importlib import import_module
frd = import_module("fix-recipe-data")
compute_allergens = frd.compute_allergens
compute_dietary_tags = frd.compute_dietary_tags

# ─────────────────────────────────────────────────────────────────────
#  INGREDIENT TEMPLATES — keyword in recipe name → ingredients list
#  Each ingredient: (amount, unit, name)
#  Order: most-specific patterns first (checked top-down, first match wins)
# ─────────────────────────────────────────────────────────────────────

INGREDIENT_TEMPLATES = {
    # ── SPECIFIC NAMED DISHES ──
    "cacio e pepe": [
        ("200", "g", "spaghetti"), ("100", "g", "pecorino romano, grated"),
        ("2", "tsp", "black pepper, coarsely ground"), ("1", "tbsp", "olive oil"),
        ("1", "tsp", "salt"),
    ],
    "osso buco": [
        ("4", "", "veal shanks"), ("2", "cups", "beef stock"), ("1", "cup", "white wine"),
        ("2", "", "carrots, diced"), ("2", "stalks", "celery, diced"),
        ("1", "", "onion, diced"), ("3", "cloves", "garlic"), ("2", "tbsp", "olive oil"),
    ],
    "carbonara": [
        ("200", "g", "spaghetti"), ("150", "g", "guanciale, diced"),
        ("3", "", "egg yolks"), ("50", "g", "pecorino romano, grated"),
        ("1", "tsp", "black pepper"),
    ],
    "tiramisu": [
        ("6", "", "egg yolks"), ("250", "g", "mascarpone"), ("200", "g", "ladyfingers"),
        ("1", "cup", "espresso, cooled"), ("3", "tbsp", "granulated sugar"),
        ("2", "tbsp", "cocoa powder"), ("2", "tbsp", "marsala wine"),
    ],
    "cannoli": [
        ("2", "cups", "ricotta cheese, drained"), ("1", "cup", "powdered sugar"),
        ("1/2", "cup", "mini chocolate chips"), ("1", "tsp", "vanilla extract"),
        ("6", "", "cannoli shells"), ("1/4", "cup", "chopped pistachios"),
    ],
    "affogato": [
        ("2", "scoops", "vanilla gelato"), ("2", "shots", "hot espresso"),
        ("1", "tbsp", "amaretto liqueur"),
    ],
    "panna cotta": [
        ("2", "cups", "heavy cream"), ("1/3", "cup", "granulated sugar"),
        ("1", "tsp", "vanilla extract"), ("1.5", "tsp", "gelatin powder"),
        ("1", "cup", "mixed berries"), ("2", "tbsp", "honey"),
    ],
    "creme brulee": [
        ("2", "cups", "heavy cream"), ("5", "", "egg yolks"),
        ("1/3", "cup", "granulated sugar"), ("1", "tsp", "vanilla extract"),
        ("2", "tbsp", "sugar for topping"),
    ],
    "shakshuka": [
        ("4", "", "large eggs"), ("1", "can", "crushed tomatoes"),
        ("1", "", "red bell pepper, diced"), ("1", "", "onion, diced"),
        ("2", "cloves", "garlic, minced"), ("1", "tsp", "cumin"),
        ("1", "tsp", "smoked paprika"), ("2", "tbsp", "olive oil"),
    ],
    "hummus": [
        ("1", "can", "chickpeas, drained"), ("3", "tbsp", "tahini"),
        ("2", "tbsp", "lemon juice"), ("1", "clove", "garlic"),
        ("2", "tbsp", "olive oil"), ("1/2", "tsp", "cumin"),
        ("1", "pinch", "salt"),
    ],
    "baba ganoush": [
        ("2", "", "eggplants"), ("3", "tbsp", "tahini"),
        ("2", "tbsp", "lemon juice"), ("1", "clove", "garlic"),
        ("2", "tbsp", "olive oil"), ("1", "pinch", "smoked paprika"),
    ],
    "guacamole": [
        ("3", "", "ripe avocados"), ("1", "", "lime, juiced"),
        ("1/2", "", "red onion, diced"), ("1", "", "jalapeno, minced"),
        ("1/4", "cup", "cilantro, chopped"), ("1", "", "tomato, diced"),
        ("1", "pinch", "salt"),
    ],
    "tzatziki": [
        ("1", "cup", "Greek yogurt"), ("1", "", "cucumber, grated and squeezed"),
        ("1", "clove", "garlic, minced"), ("1", "tbsp", "olive oil"),
        ("1", "tbsp", "fresh dill, chopped"), ("1", "tbsp", "lemon juice"),
    ],
    "spanakopita": [
        ("300", "g", "spinach, chopped"), ("200", "g", "feta cheese, crumbled"),
        ("1", "", "onion, diced"), ("3", "", "large eggs"),
        ("8", "sheets", "phyllo dough"), ("3", "tbsp", "olive oil"),
        ("1/4", "tsp", "nutmeg"),
    ],
    "croque madame": [
        ("2", "slices", "brioche bread"), ("2", "slices", "ham"),
        ("1/2", "cup", "gruyere cheese, shredded"), ("1", "", "large egg"),
        ("1", "tbsp", "dijon mustard"), ("1", "tbsp", "unsalted butter"),
        ("1", "cup", "bechamel sauce"),
    ],
    "croque monsieur": [
        ("2", "slices", "brioche bread"), ("2", "slices", "ham"),
        ("1/2", "cup", "gruyere cheese, shredded"), ("1", "tbsp", "dijon mustard"),
        ("1", "tbsp", "unsalted butter"), ("1", "cup", "bechamel sauce"),
    ],
    "eggs benedict": [
        ("2", "", "English muffins, halved"), ("4", "", "large eggs"),
        ("4", "slices", "Canadian bacon"), ("3", "tbsp", "unsalted butter"),
        ("2", "", "egg yolks"), ("1", "tbsp", "lemon juice"),
        ("1", "pinch", "cayenne pepper"),
    ],
    "eggs florentine": [
        ("2", "", "English muffins, halved"), ("4", "", "large eggs"),
        ("2", "cups", "fresh spinach"), ("3", "tbsp", "unsalted butter"),
        ("2", "", "egg yolks"), ("1", "tbsp", "lemon juice"),
        ("1", "pinch", "cayenne pepper"),
    ],
    "eggs in purgatory": [
        ("4", "", "large eggs"), ("1", "can", "San Marzano tomatoes"),
        ("1", "", "onion, sliced"), ("2", "cloves", "garlic, sliced"),
        ("1", "tsp", "red pepper flakes"), ("2", "tbsp", "olive oil"),
        ("1/4", "cup", "parmesan, grated"),
    ],
    "baked eggs": [
        ("4", "", "large eggs"), ("150", "g", "chorizo sausage, sliced"),
        ("1", "cup", "crushed tomatoes"), ("1", "cup", "spinach"),
        ("50", "g", "manchego cheese"), ("1", "tbsp", "olive oil"),
        ("1", "tsp", "smoked paprika"),
    ],
    "french toast": [
        ("4", "slices", "thick brioche bread"), ("3", "", "large eggs"),
        ("1/2", "cup", "whole milk"), ("1", "tsp", "vanilla extract"),
        ("1", "tsp", "ground cinnamon"), ("2", "tbsp", "unsalted butter"),
        ("2", "tbsp", "maple syrup"),
    ],
    "challah french toast": [
        ("4", "slices", "challah bread"), ("3", "", "large eggs"),
        ("1/2", "cup", "whole milk"), ("1", "tsp", "vanilla extract"),
        ("1", "tsp", "ground cinnamon"), ("2", "tbsp", "unsalted butter"),
        ("2", "tbsp", "maple syrup"),
    ],
    "sourdough french toast": [
        ("4", "slices", "sourdough bread"), ("3", "", "large eggs"),
        ("1/2", "cup", "whole milk"), ("1", "tsp", "vanilla extract"),
        ("1/2", "tsp", "ground cinnamon"), ("2", "tbsp", "unsalted butter"),
        ("2", "tbsp", "maple syrup"),
    ],
    "coconut french toast": [
        ("4", "slices", "thick bread"), ("3", "", "large eggs"),
        ("1/2", "cup", "coconut milk"), ("1/2", "cup", "shredded coconut"),
        ("1", "tsp", "vanilla extract"), ("2", "tbsp", "unsalted butter"),
        ("2", "tbsp", "maple syrup"),
    ],
    "brioche french toast": [
        ("4", "slices", "brioche bread"), ("3", "", "large eggs"),
        ("1/2", "cup", "heavy cream"), ("1", "tsp", "vanilla extract"),
        ("1", "tsp", "ground cinnamon"), ("2", "tbsp", "unsalted butter"),
        ("2", "tbsp", "powdered sugar"),
    ],
    "dutch baby": [
        ("3", "", "large eggs"), ("1/2", "cup", "all-purpose flour"),
        ("1/2", "cup", "whole milk"), ("2", "tbsp", "unsalted butter"),
        ("1", "tbsp", "granulated sugar"), ("1", "tsp", "vanilla extract"),
        ("1", "pinch", "salt"),
    ],
    "apple cinnamon dutch baby": [
        ("3", "", "large eggs"), ("1/2", "cup", "all-purpose flour"),
        ("1/2", "cup", "whole milk"), ("1", "", "apple, thinly sliced"),
        ("2", "tbsp", "unsalted butter"), ("1", "tsp", "ground cinnamon"),
        ("2", "tbsp", "brown sugar"),
    ],
    "peach dutch baby": [
        ("3", "", "large eggs"), ("1/2", "cup", "all-purpose flour"),
        ("1/2", "cup", "whole milk"), ("2", "", "peaches, sliced"),
        ("2", "tbsp", "unsalted butter"), ("1", "tbsp", "granulated sugar"),
        ("1", "tsp", "vanilla extract"),
    ],
    "savory dutch baby": [
        ("3", "", "large eggs"), ("1/2", "cup", "all-purpose flour"),
        ("1/2", "cup", "whole milk"), ("1/2", "cup", "gruyere cheese, shredded"),
        ("2", "tbsp", "unsalted butter"), ("1", "tbsp", "fresh herbs, chopped"),
        ("1", "pinch", "salt and pepper"),
    ],
    "galaktoboureko": [
        ("4", "cups", "whole milk"), ("3/4", "cup", "semolina"), ("3", "", "large eggs"),
        ("3/4", "cup", "granulated sugar"), ("1", "tsp", "vanilla extract"),
        ("12", "sheets", "phyllo dough"), ("1/2", "cup", "unsalted butter, melted"),
    ],
    "mpougatsa": [
        ("3", "cups", "whole milk"), ("1/2", "cup", "semolina"),
        ("1/3", "cup", "granulated sugar"), ("2", "", "egg yolks"),
        ("1", "tsp", "vanilla extract"), ("8", "sheets", "phyllo dough"),
        ("1/4", "cup", "unsalted butter, melted"), ("1", "tsp", "ground cinnamon"),
    ],
    "portokalopita": [
        ("6", "sheets", "phyllo dough"), ("3", "", "large eggs"),
        ("1", "cup", "Greek yogurt"), ("3/4", "cup", "granulated sugar"),
        ("1/2", "cup", "olive oil"), ("2", "", "oranges, zested and juiced"),
        ("1", "tsp", "baking powder"),
    ],
    "melomakarona": [
        ("2", "cups", "all-purpose flour"), ("1/2", "cup", "olive oil"),
        ("1/4", "cup", "orange juice"), ("1/4", "cup", "brandy"),
        ("1/2", "cup", "honey"), ("1/2", "cup", "walnuts, crushed"),
        ("1", "tsp", "ground cinnamon"), ("1/4", "tsp", "ground cloves"),
    ],
    "loukoumades": [
        ("2", "cups", "all-purpose flour"), ("1", "packet", "active dry yeast"),
        ("1", "cup", "warm water"), ("1", "pinch", "salt"),
        ("3", "cups", "vegetable oil for frying"), ("1/2", "cup", "honey"),
        ("1", "tsp", "ground cinnamon"),
    ],
    "gulab jamun": [
        ("1", "cup", "milk powder"), ("1/4", "cup", "all-purpose flour"),
        ("1/4", "tsp", "baking soda"), ("3", "tbsp", "whole milk"),
        ("1", "tbsp", "ghee"), ("1", "cup", "granulated sugar"),
        ("3", "cups", "water"), ("3", "", "cardamom pods"),
    ],
    "jalebi": [
        ("1", "cup", "all-purpose flour"), ("2", "tbsp", "cornstarch"),
        ("1/4", "tsp", "saffron threads"), ("1", "cup", "yogurt"),
        ("1", "cup", "granulated sugar"), ("1/2", "cup", "water"),
        ("3", "cups", "vegetable oil for frying"), ("1", "tsp", "cardamom powder"),
    ],
    "churros": [
        ("1", "cup", "water"), ("2", "tbsp", "unsalted butter"),
        ("1", "cup", "all-purpose flour"), ("1", "pinch", "salt"),
        ("3", "cups", "vegetable oil for frying"), ("1/4", "cup", "granulated sugar"),
        ("1", "tsp", "ground cinnamon"), ("1/2", "cup", "chocolate sauce for dipping"),
    ],
    "zeppole": [
        ("1", "cup", "water"), ("1/2", "cup", "unsalted butter"),
        ("1", "cup", "all-purpose flour"), ("4", "", "large eggs"),
        ("3", "cups", "vegetable oil for frying"), ("1/4", "cup", "powdered sugar"),
        ("1", "cup", "pastry cream"),
    ],
    "hotteok": [
        ("2", "cups", "all-purpose flour"), ("1", "packet", "active dry yeast"),
        ("3/4", "cup", "warm water"), ("1/4", "cup", "brown sugar"),
        ("2", "tbsp", "chopped peanuts"), ("1", "tsp", "ground cinnamon"),
        ("2", "tbsp", "vegetable oil"),
    ],
    "conchas": [
        ("3.5", "cups", "all-purpose flour"), ("1/2", "cup", "granulated sugar"),
        ("1", "packet", "active dry yeast"), ("1/2", "cup", "warm milk"),
        ("2", "", "large eggs"), ("1/3", "cup", "unsalted butter, softened"),
        ("1", "tsp", "vanilla extract"),
    ],
    "tres leches": [
        ("1", "cup", "all-purpose flour"), ("5", "", "large eggs"),
        ("1", "cup", "granulated sugar"), ("1", "can", "evaporated milk"),
        ("1", "can", "condensed milk"), ("1", "cup", "heavy cream"),
        ("1", "tsp", "vanilla extract"),
    ],
    "flan de leche": [
        ("1", "can", "condensed milk"), ("1", "can", "evaporated milk"),
        ("4", "", "large eggs"), ("1", "tsp", "vanilla extract"),
        ("1/2", "cup", "granulated sugar for caramel"), ("1", "pinch", "salt"),
    ],
    "flan de huevo": [
        ("2", "cups", "whole milk"), ("4", "", "large eggs"),
        ("1/3", "cup", "granulated sugar"), ("1", "tsp", "vanilla extract"),
        ("1/4", "cup", "sugar for caramel"), ("1", "strip", "lemon zest"),
    ],
    "crema catalana": [
        ("2", "cups", "whole milk"), ("4", "", "egg yolks"),
        ("1/3", "cup", "granulated sugar"), ("2", "tbsp", "cornstarch"),
        ("1", "strip", "lemon zest"), ("1", "stick", "cinnamon"),
        ("2", "tbsp", "sugar for topping"),
    ],
    "suspiro": [
        ("1", "can", "condensed milk"), ("4", "", "egg yolks"),
        ("1", "tsp", "vanilla extract"), ("4", "", "egg whites"),
        ("1/2", "cup", "granulated sugar"), ("2", "tbsp", "port wine"),
    ],
    "mochi ice cream": [
        ("1", "cup", "glutinous rice flour"), ("1/4", "cup", "granulated sugar"),
        ("3/4", "cup", "water"), ("1", "pint", "ice cream, assorted flavors"),
        ("1/4", "cup", "cornstarch for dusting"),
    ],
    "banh flan": [
        ("1", "can", "condensed milk"), ("4", "", "large eggs"),
        ("1.5", "cups", "whole milk"), ("1", "tsp", "vanilla extract"),
        ("1/3", "cup", "granulated sugar for caramel"),
        ("1", "tbsp", "strong brewed coffee"),
    ],
    "coconut pandan custard": [
        ("1.5", "cups", "coconut milk"), ("4", "", "egg yolks"),
        ("1/3", "cup", "palm sugar"), ("1", "tsp", "pandan extract"),
        ("1", "tbsp", "cornstarch"), ("1", "pinch", "salt"),
    ],
    "malabi": [
        ("2", "cups", "whole milk"), ("3", "tbsp", "cornstarch"),
        ("2", "tbsp", "granulated sugar"), ("1", "tbsp", "rose water"),
        ("2", "tbsp", "crushed pistachios"), ("2", "tbsp", "raspberry syrup"),
    ],
    "kheer": [
        ("1/3", "cup", "basmati rice"), ("4", "cups", "whole milk"),
        ("1/3", "cup", "granulated sugar"), ("4", "", "cardamom pods"),
        ("2", "tbsp", "slivered almonds"), ("1", "tbsp", "raisins"),
        ("1", "pinch", "saffron threads"),
    ],
    "rice pudding": [
        ("1/3", "cup", "short-grain rice"), ("4", "cups", "whole milk"),
        ("1/3", "cup", "granulated sugar"), ("2", "tbsp", "cornstarch"),
        ("1", "tsp", "vanilla extract"), ("1", "tsp", "ground cinnamon"),
    ],
    "arroz con leche": [
        ("1/2", "cup", "long-grain rice"), ("3", "cups", "whole milk"),
        ("1", "can", "condensed milk"), ("1", "stick", "cinnamon"),
        ("1", "strip", "orange zest"), ("1/2", "tsp", "ground cinnamon"),
    ],
    "sweet potato pudding": [
        ("2", "cups", "sweet potato, mashed"), ("1", "can", "coconut milk"),
        ("1/2", "cup", "brown sugar"), ("1", "tsp", "vanilla extract"),
        ("1/2", "tsp", "ground cinnamon"), ("1/4", "tsp", "nutmeg"),
        ("1/4", "cup", "raisins"),
    ],
    "mango pomelo sago": [
        ("2", "", "ripe mangoes, diced"), ("1", "", "pomelo, segmented"),
        ("1/4", "cup", "sago pearls"), ("1", "cup", "coconut milk"),
        ("3", "tbsp", "granulated sugar"), ("1/2", "cup", "ice"),
    ],
    "bingsu": [
        ("2", "cups", "shaved ice"), ("1/4", "cup", "sweetened red beans"),
        ("1/2", "cup", "condensed milk"), ("1/4", "cup", "mochi pieces"),
        ("1/4", "cup", "fresh fruit"), ("2", "tbsp", "matcha powder"),
    ],
    "che ba mau": [
        ("1/4", "cup", "mung beans"), ("1/4", "cup", "red beans"),
        ("1/4", "cup", "pandan jelly, cubed"), ("1", "cup", "coconut milk"),
        ("3", "tbsp", "granulated sugar"), ("1", "cup", "crushed ice"),
    ],
    "umm ali": [
        ("4", "sheets", "puff pastry, torn"), ("3", "cups", "whole milk"),
        ("1/2", "cup", "heavy cream"), ("1/3", "cup", "granulated sugar"),
        ("1/4", "cup", "mixed nuts, chopped"), ("1/4", "cup", "raisins"),
        ("1/2", "tsp", "ground cinnamon"),
    ],
    "sticky toffee": [
        ("1", "cup", "medjool dates, pitted and chopped"), ("1", "tsp", "baking soda"),
        ("1/4", "cup", "unsalted butter"), ("3/4", "cup", "brown sugar"),
        ("2", "", "large eggs"), ("1.5", "cups", "all-purpose flour"),
        ("1/2", "cup", "heavy cream"), ("1", "tsp", "vanilla extract"),
    ],
    "basbousa": [
        ("2", "cups", "semolina"), ("1", "cup", "granulated sugar"),
        ("1/2", "cup", "yogurt"), ("1/2", "cup", "unsalted butter, melted"),
        ("1/2", "cup", "coconut flakes"), ("1", "tsp", "baking powder"),
        ("1/2", "cup", "simple syrup"), ("1", "tbsp", "rose water"),
    ],
    "revani": [
        ("1.5", "cups", "semolina"), ("3/4", "cup", "granulated sugar"),
        ("3", "", "large eggs"), ("1/2", "cup", "yogurt"),
        ("1/4", "cup", "unsalted butter, melted"), ("1", "tsp", "baking powder"),
        ("1/2", "cup", "simple syrup"), ("1", "tbsp", "lemon juice"),
    ],
    "kunefe": [
        ("200", "g", "kataifi pastry"), ("200", "g", "mozzarella, shredded"),
        ("1/2", "cup", "unsalted butter, melted"), ("1/2", "cup", "simple syrup"),
        ("1", "tbsp", "rose water"), ("2", "tbsp", "crushed pistachios"),
    ],
    "knafeh": [
        ("200", "g", "kataifi pastry"), ("250", "g", "akkawi cheese, desalted"),
        ("1/2", "cup", "unsalted butter, melted"), ("1/2", "cup", "simple syrup"),
        ("1", "tbsp", "orange blossom water"), ("2", "tbsp", "crushed pistachios"),
    ],
    "rasmalai": [
        ("1", "L", "whole milk"), ("2", "tbsp", "lemon juice"),
        ("2", "cups", "milk for rabri"), ("1/2", "cup", "granulated sugar"),
        ("4", "", "cardamom pods"), ("1", "pinch", "saffron threads"),
        ("2", "tbsp", "slivered pistachios"),
    ],
    "gajar ka halwa": [
        ("4", "cups", "carrots, grated"), ("3", "cups", "whole milk"),
        ("1/2", "cup", "granulated sugar"), ("3", "tbsp", "ghee"),
        ("1/4", "cup", "cashews"), ("1/4", "cup", "raisins"),
        ("4", "", "cardamom pods"),
    ],
    "pistachio gelato": [
        ("2", "cups", "whole milk"), ("1", "cup", "heavy cream"),
        ("3/4", "cup", "pistachios, shelled"), ("4", "", "egg yolks"),
        ("1/2", "cup", "granulated sugar"), ("1", "pinch", "salt"),
    ],
    "pistachio kulfi": [
        ("2", "cups", "whole milk"), ("1/2", "cup", "heavy cream"),
        ("1/3", "cup", "granulated sugar"), ("1/2", "cup", "pistachios, ground"),
        ("4", "", "cardamom pods"), ("1", "pinch", "saffron threads"),
    ],
    "hazelnut semifreddo": [
        ("4", "", "egg yolks"), ("1/2", "cup", "granulated sugar"),
        ("1.5", "cups", "heavy cream"), ("3/4", "cup", "hazelnuts, toasted"),
        ("2", "tbsp", "frangelico liqueur"), ("1", "tsp", "vanilla extract"),
    ],
    "black forest cake": [
        ("2", "cups", "all-purpose flour"), ("3/4", "cup", "cocoa powder"),
        ("1.5", "cups", "granulated sugar"), ("3", "", "large eggs"),
        ("1", "cup", "buttermilk"), ("2", "cups", "heavy cream, whipped"),
        ("2", "cups", "dark cherries"), ("2", "tbsp", "kirsch"),
    ],
    "bee sting cake": [
        ("2.5", "cups", "all-purpose flour"), ("1/2", "cup", "granulated sugar"),
        ("1", "packet", "active dry yeast"), ("1/2", "cup", "warm milk"),
        ("1", "", "large egg"), ("1/4", "cup", "unsalted butter"),
        ("1/2", "cup", "sliced almonds"), ("1/4", "cup", "honey"),
    ],
    "baumkuchen": [
        ("1", "cup", "unsalted butter"), ("1", "cup", "granulated sugar"),
        ("6", "", "large eggs"), ("1", "cup", "all-purpose flour"),
        ("1/2", "cup", "cornstarch"), ("1", "tsp", "vanilla extract"),
        ("100", "g", "dark chocolate for glaze"),
    ],
    "strawberry shortcake": [
        ("2", "cups", "all-purpose flour"), ("1/4", "cup", "granulated sugar"),
        ("1", "tbsp", "baking powder"), ("1/3", "cup", "unsalted butter"),
        ("3/4", "cup", "heavy cream"), ("2", "cups", "fresh strawberries"),
        ("1", "cup", "whipped cream"),
    ],
    "matcha tiramisu": [
        ("6", "", "egg yolks"), ("250", "g", "mascarpone"),
        ("200", "g", "ladyfingers"), ("2", "tbsp", "matcha powder"),
        ("1", "cup", "warm milk"), ("3", "tbsp", "granulated sugar"),
    ],
    "mango sticky rice": [
        ("1.5", "cups", "glutinous rice, soaked"), ("1", "cup", "coconut milk"),
        ("1/4", "cup", "granulated sugar"), ("2", "", "ripe mangoes, sliced"),
        ("1", "pinch", "salt"), ("1", "tbsp", "toasted sesame seeds"),
    ],
    "moroccan orange": [
        ("4", "", "navel oranges, sliced"), ("1", "tsp", "ground cinnamon"),
        ("2", "tbsp", "orange blossom water"), ("2", "tbsp", "honey"),
        ("2", "tbsp", "slivered almonds"), ("1", "tbsp", "fresh mint"),
    ],
    "opera cake": [
        ("6", "", "egg whites"), ("1/2", "cup", "almond flour"),
        ("1/2", "cup", "powdered sugar"), ("1/4", "cup", "all-purpose flour"),
        ("1/2", "cup", "strong espresso"), ("200", "g", "dark chocolate"),
        ("1/2", "cup", "unsalted butter"),
    ],
    "paris-brest": [
        ("1/2", "cup", "water"), ("1/4", "cup", "unsalted butter"),
        ("1/2", "cup", "all-purpose flour"), ("3", "", "large eggs"),
        ("1", "cup", "praline cream"), ("1/4", "cup", "sliced almonds"),
        ("1", "tbsp", "powdered sugar"),
    ],
    "caneles": [
        ("1", "cup", "whole milk"), ("2", "", "egg yolks"), ("1", "", "egg white"),
        ("1/2", "cup", "granulated sugar"), ("1/2", "cup", "all-purpose flour"),
        ("1", "tbsp", "rum"), ("1", "tbsp", "vanilla extract"),
        ("1", "tbsp", "unsalted butter"),
    ],
    "clafoutis": [
        ("2", "cups", "fresh cherries, pitted"), ("3", "", "large eggs"),
        ("1/2", "cup", "all-purpose flour"), ("1/2", "cup", "whole milk"),
        ("1/3", "cup", "granulated sugar"), ("1", "tsp", "vanilla extract"),
        ("1", "tbsp", "unsalted butter"),
    ],
    "profiteroles": [
        ("1/2", "cup", "water"), ("1/4", "cup", "unsalted butter"),
        ("1/2", "cup", "all-purpose flour"), ("2", "", "large eggs"),
        ("1", "cup", "vanilla ice cream"), ("1/2", "cup", "dark chocolate, melted"),
    ],
    "financiers": [
        ("1/2", "cup", "almond flour"), ("1/2", "cup", "powdered sugar"),
        ("1/4", "cup", "all-purpose flour"), ("3", "", "egg whites"),
        ("1/4", "cup", "unsalted butter, browned"), ("1", "pinch", "salt"),
    ],
    "madeleines": [
        ("2", "", "large eggs"), ("1/2", "cup", "granulated sugar"),
        ("1", "cup", "all-purpose flour"), ("1/2", "cup", "unsalted butter, melted"),
        ("1", "tsp", "vanilla extract"), ("1", "tsp", "lemon zest"),
        ("1/2", "tsp", "baking powder"),
    ],
    "shortbread": [
        ("1", "cup", "unsalted butter, softened"), ("1/2", "cup", "powdered sugar"),
        ("2", "cups", "all-purpose flour"), ("1/4", "tsp", "salt"),
    ],
    "ricotta cookies": [
        ("1", "cup", "ricotta cheese"), ("1", "cup", "granulated sugar"),
        ("1/2", "cup", "unsalted butter"), ("2", "", "large eggs"),
        ("2.5", "cups", "all-purpose flour"), ("1", "tsp", "vanilla extract"),
        ("1", "cup", "powdered sugar for glaze"),
    ],
    "polvorones": [
        ("2", "cups", "all-purpose flour"), ("1", "cup", "lard or butter"),
        ("3/4", "cup", "powdered sugar"), ("1", "tsp", "ground cinnamon"),
        ("1", "tsp", "vanilla extract"), ("1", "pinch", "salt"),
    ],
    "alfajores": [
        ("2", "cups", "cornstarch"), ("1", "cup", "all-purpose flour"),
        ("1/2", "cup", "unsalted butter"), ("1/3", "cup", "powdered sugar"),
        ("2", "", "egg yolks"), ("1", "cup", "dulce de leche"),
        ("1/2", "cup", "shredded coconut"),
    ],
    "coconut drops": [
        ("2", "cups", "shredded coconut"), ("1", "cup", "brown sugar"),
        ("1/2", "cup", "all-purpose flour"), ("1", "tsp", "ground ginger"),
        ("1/4", "tsp", "nutmeg"), ("1/4", "cup", "water"),
    ],
    "lebkuchen": [
        ("2", "cups", "all-purpose flour"), ("1/2", "cup", "honey"),
        ("1/3", "cup", "brown sugar"), ("1", "", "large egg"),
        ("1/2", "cup", "almonds, ground"), ("1", "tsp", "ground cinnamon"),
        ("1/2", "tsp", "ground cloves"), ("1/4", "tsp", "ground allspice"),
    ],
    "dorayaki": [
        ("1", "cup", "all-purpose flour"), ("2", "", "large eggs"),
        ("1/3", "cup", "granulated sugar"), ("2", "tbsp", "honey"),
        ("1", "tsp", "baking soda"), ("1/2", "cup", "sweet red bean paste"),
    ],
    "yakgwa": [
        ("2", "cups", "all-purpose flour"), ("1/4", "cup", "sesame oil"),
        ("1/4", "cup", "honey"), ("2", "tbsp", "rice wine"),
        ("1", "tbsp", "ground ginger"), ("3", "cups", "vegetable oil for frying"),
        ("1/2", "cup", "honey syrup for soaking"),
    ],
    "ma'amoul": [
        ("2", "cups", "semolina"), ("1/2", "cup", "unsalted butter, melted"),
        ("1/4", "cup", "granulated sugar"), ("1/4", "cup", "rose water"),
        ("1", "cup", "date paste"), ("1/2", "tsp", "ground cinnamon"),
        ("1", "tbsp", "powdered sugar"),
    ],
    "dabo kolo": [
        ("2", "cups", "all-purpose flour"), ("2", "tbsp", "vegetable oil"),
        ("1", "tbsp", "berbere spice"), ("1", "tbsp", "granulated sugar"),
        ("1/4", "cup", "water"), ("1", "pinch", "salt"),
    ],
    "brigadeiros": [
        ("1", "can", "condensed milk"), ("2", "tbsp", "cocoa powder"),
        ("1", "tbsp", "unsalted butter"), ("1/2", "cup", "chocolate sprinkles"),
    ],
    "beijinhos": [
        ("1", "can", "condensed milk"), ("1", "tbsp", "unsalted butter"),
        ("1", "cup", "shredded coconut"), ("1/4", "cup", "granulated sugar"),
    ],
    "cocada": [
        ("2", "cups", "shredded coconut"), ("1", "can", "condensed milk"),
        ("2", "tbsp", "unsalted butter"), ("1", "tsp", "vanilla extract"),
    ],
    "sellou": [
        ("2", "cups", "toasted flour"), ("1", "cup", "almonds, toasted and ground"),
        ("1/2", "cup", "sesame seeds, toasted"), ("1/2", "cup", "honey"),
        ("1/4", "cup", "unsalted butter, melted"), ("1", "tsp", "ground cinnamon"),
        ("1/2", "tsp", "ground anise"),
    ],
    "peanut butter bars": [
        ("1", "cup", "peanut butter"), ("1", "cup", "oats"),
        ("1/2", "cup", "honey"), ("1/2", "cup", "dark chocolate chips"),
        ("2", "tbsp", "coconut oil"), ("1", "tsp", "vanilla extract"),
    ],
    "ladoo": [
        ("2", "cups", "chickpea flour"), ("1/2", "cup", "ghee"),
        ("3/4", "cup", "powdered sugar"), ("4", "", "cardamom pods, ground"),
        ("2", "tbsp", "chopped cashews"), ("2", "tbsp", "raisins"),
    ],
    "besan barfi": [
        ("1.5", "cups", "chickpea flour"), ("1/2", "cup", "ghee"),
        ("3/4", "cup", "granulated sugar"), ("1/4", "cup", "water"),
        ("4", "", "cardamom pods, ground"), ("2", "tbsp", "slivered almonds"),
    ],
    "turkish delight": [
        ("2", "cups", "granulated sugar"), ("1/2", "cup", "cornstarch"),
        ("1.5", "cups", "water"), ("1", "tbsp", "rose water"),
        ("1/4", "cup", "powdered sugar"), ("1", "drop", "red food coloring"),
    ],
    "rum cake": [
        ("2", "cups", "all-purpose flour"), ("1.5", "cups", "granulated sugar"),
        ("4", "", "large eggs"), ("1/2", "cup", "dark rum"),
        ("1/2", "cup", "unsalted butter"), ("1", "cup", "chopped walnuts"),
        ("1", "tsp", "vanilla extract"),
    ],
    "tarta de santiago": [
        ("2.5", "cups", "almond flour"), ("1", "cup", "granulated sugar"),
        ("4", "", "large eggs"), ("1", "tbsp", "lemon zest"),
        ("1", "tsp", "ground cinnamon"), ("1", "tbsp", "powdered sugar"),
    ],
    "lemon bars": [
        ("1", "cup", "all-purpose flour"), ("1/2", "cup", "unsalted butter"),
        ("1/4", "cup", "powdered sugar"), ("3", "", "large eggs"),
        ("1", "cup", "granulated sugar"), ("1/3", "cup", "fresh lemon juice"),
        ("1", "tbsp", "lemon zest"),
    ],
    "lemon olive oil cake": [
        ("1.5", "cups", "all-purpose flour"), ("3/4", "cup", "granulated sugar"),
        ("3", "", "large eggs"), ("1/2", "cup", "extra virgin olive oil"),
        ("1/3", "cup", "whole milk"), ("2", "tbsp", "lemon zest"),
        ("1/4", "cup", "lemon juice"), ("1", "tsp", "baking powder"),
    ],
    "banana bread": [
        ("3", "", "ripe bananas, mashed"), ("1/3", "cup", "unsalted butter, melted"),
        ("3/4", "cup", "granulated sugar"), ("1", "", "large egg"),
        ("1.5", "cups", "all-purpose flour"), ("1", "tsp", "baking soda"),
        ("1", "tsp", "vanilla extract"),
    ],
    "carrot cake": [
        ("2", "cups", "grated carrots"), ("1.5", "cups", "all-purpose flour"),
        ("1", "cup", "granulated sugar"), ("3", "", "large eggs"),
        ("3/4", "cup", "vegetable oil"), ("1", "tsp", "ground cinnamon"),
        ("1", "tsp", "baking soda"), ("8", "oz", "cream cheese frosting"),
    ],
    "eton mess": [
        ("2", "cups", "fresh strawberries, quartered"), ("1", "cup", "heavy cream"),
        ("4", "", "meringue nests, crushed"), ("2", "tbsp", "granulated sugar"),
        ("1", "tsp", "vanilla extract"),
    ],
    "victoria sponge": [
        ("1", "cup", "unsalted butter, softened"), ("1", "cup", "granulated sugar"),
        ("4", "", "large eggs"), ("2", "cups", "all-purpose flour"),
        ("2", "tsp", "baking powder"), ("1/2", "cup", "strawberry jam"),
        ("1", "cup", "heavy cream, whipped"),
    ],
    "pecan pie": [
        ("1.5", "cups", "pecan halves"), ("3", "", "large eggs"),
        ("1", "cup", "dark corn syrup"), ("1/2", "cup", "brown sugar"),
        ("2", "tbsp", "unsalted butter, melted"), ("1", "tsp", "vanilla extract"),
        ("1", "", "9-inch pie crust"),
    ],
    "apple crumble": [
        ("4", "", "apples, peeled and sliced"), ("3/4", "cup", "all-purpose flour"),
        ("1/2", "cup", "rolled oats"), ("1/3", "cup", "brown sugar"),
        ("1/4", "cup", "unsalted butter"), ("1", "tsp", "ground cinnamon"),
        ("1", "pinch", "nutmeg"),
    ],
    "treacle tart": [
        ("1", "", "9-inch shortcrust pastry"), ("1", "cup", "golden syrup"),
        ("1", "cup", "fresh breadcrumbs"), ("1", "tbsp", "lemon juice"),
        ("1", "", "large egg"), ("1", "pinch", "ground ginger"),
    ],
    "bakewell tart": [
        ("1", "", "9-inch shortcrust pastry"), ("1/2", "cup", "raspberry jam"),
        ("1", "cup", "almond flour"), ("1/2", "cup", "unsalted butter"),
        ("1/2", "cup", "granulated sugar"), ("2", "", "large eggs"),
        ("1/2", "tsp", "almond extract"),
    ],
    "tarte tatin": [
        ("4", "", "apples, peeled and halved"), ("1", "sheet", "puff pastry"),
        ("1/3", "cup", "unsalted butter"), ("1/2", "cup", "granulated sugar"),
        ("1", "tsp", "vanilla extract"),
    ],
    "apfelstrudel": [
        ("4", "", "apples, peeled and sliced"), ("1/3", "cup", "raisins"),
        ("1/4", "cup", "granulated sugar"), ("1", "tsp", "ground cinnamon"),
        ("4", "sheets", "phyllo dough"), ("2", "tbsp", "unsalted butter, melted"),
        ("1/4", "cup", "breadcrumbs, toasted"),
    ],
    "egg tarts": [
        ("1", "sheet", "puff pastry"), ("3", "", "egg yolks"),
        ("1/3", "cup", "granulated sugar"), ("2/3", "cup", "whole milk"),
        ("1", "tsp", "vanilla extract"),
    ],
    "key lime pie": [
        ("1.5", "cups", "graham cracker crumbs"), ("1/3", "cup", "unsalted butter, melted"),
        ("3", "", "egg yolks"), ("1", "can", "condensed milk"),
        ("1/2", "cup", "key lime juice"), ("1", "cup", "whipped cream"),
    ],
    "taiyaki": [
        ("1", "cup", "all-purpose flour"), ("1", "tbsp", "granulated sugar"),
        ("1", "tsp", "baking powder"), ("1", "", "large egg"),
        ("3/4", "cup", "whole milk"), ("1/2", "cup", "sweet red bean paste"),
    ],
    "tangyuan": [
        ("1", "cup", "glutinous rice flour"), ("1/3", "cup", "warm water"),
        ("1/4", "cup", "black sesame paste"), ("2", "tbsp", "granulated sugar"),
        ("2", "slices", "fresh ginger"), ("1", "tbsp", "brown sugar for syrup"),
    ],
    "flourless chocolate torte": [
        ("200", "g", "dark chocolate"), ("1/2", "cup", "unsalted butter"),
        ("4", "", "large eggs, separated"), ("1/2", "cup", "granulated sugar"),
        ("1", "pinch", "salt"), ("1", "tsp", "vanilla extract"),
    ],

    # ── PANCAKES ──
    "buttermilk pancake": [
        ("1.5", "cups", "all-purpose flour"), ("1", "cup", "buttermilk"),
        ("1", "", "large egg"), ("2", "tbsp", "unsalted butter, melted"),
        ("2", "tbsp", "granulated sugar"), ("1.5", "tsp", "baking powder"),
        ("2", "tbsp", "maple syrup"),
    ],
    "banana walnut pancake": [
        ("1.5", "cups", "all-purpose flour"), ("1", "", "ripe banana, mashed"),
        ("1", "", "large egg"), ("1", "cup", "whole milk"),
        ("1/4", "cup", "walnuts, chopped"), ("2", "tbsp", "maple syrup"),
        ("1.5", "tsp", "baking powder"),
    ],
    "pumpkin spice pancake": [
        ("1.5", "cups", "all-purpose flour"), ("1/2", "cup", "pumpkin puree"),
        ("1", "", "large egg"), ("1", "cup", "whole milk"),
        ("1", "tsp", "pumpkin pie spice"), ("2", "tbsp", "maple syrup"),
        ("1.5", "tsp", "baking powder"),
    ],
    "ricotta lemon pancake": [
        ("1", "cup", "all-purpose flour"), ("3/4", "cup", "ricotta cheese"),
        ("2", "", "large eggs"), ("1/2", "cup", "whole milk"),
        ("1", "tbsp", "lemon zest"), ("2", "tbsp", "granulated sugar"),
        ("1", "tsp", "baking powder"),
    ],
    "matcha pancake": [
        ("1.5", "cups", "all-purpose flour"), ("1", "", "large egg"),
        ("1", "cup", "whole milk"), ("2", "tbsp", "granulated sugar"),
        ("2", "tsp", "matcha powder"), ("1.5", "tsp", "baking powder"),
        ("1", "tbsp", "unsalted butter"),
    ],
    "lemon poppy pancake": [
        ("1.5", "cups", "all-purpose flour"), ("1", "", "large egg"),
        ("1", "cup", "whole milk"), ("2", "tbsp", "granulated sugar"),
        ("1", "tbsp", "lemon zest"), ("1", "tbsp", "poppy seeds"),
        ("1.5", "tsp", "baking powder"),
    ],
    "souffle pancake": [
        ("2", "", "egg yolks"), ("3", "", "egg whites"),
        ("1/4", "cup", "all-purpose flour"), ("2", "tbsp", "whole milk"),
        ("2", "tbsp", "granulated sugar"), ("1/2", "tsp", "vanilla extract"),
        ("1/4", "tsp", "cream of tartar"),
    ],
    "cardamom pancake": [
        ("1.5", "cups", "all-purpose flour"), ("1", "", "large egg"),
        ("1", "cup", "whole milk"), ("2", "tbsp", "granulated sugar"),
        ("1", "tsp", "ground cardamom"), ("1.5", "tsp", "baking powder"),
        ("2", "tbsp", "unsalted butter"),
    ],

    # ── WAFFLES ──
    "chocolate chip waffle": [
        ("2", "cups", "all-purpose flour"), ("2", "", "large eggs"),
        ("1.5", "cups", "whole milk"), ("1/3", "cup", "unsalted butter, melted"),
        ("1/2", "cup", "chocolate chips"), ("2", "tbsp", "granulated sugar"),
        ("2", "tsp", "baking powder"),
    ],
    "red velvet waffle": [
        ("2", "cups", "all-purpose flour"), ("2", "", "large eggs"),
        ("1.5", "cups", "buttermilk"), ("1/3", "cup", "unsalted butter, melted"),
        ("2", "tbsp", "cocoa powder"), ("1", "tbsp", "red food coloring"),
        ("4", "oz", "cream cheese frosting"),
    ],
    "sweet potato waffle": [
        ("2", "cups", "all-purpose flour"), ("1", "cup", "sweet potato puree"),
        ("2", "", "large eggs"), ("1", "cup", "whole milk"),
        ("1/4", "cup", "unsalted butter, melted"), ("1", "tsp", "ground cinnamon"),
        ("2", "tsp", "baking powder"),
    ],
    "waffle breakfast sandwich": [
        ("2", "", "frozen waffles"), ("2", "", "large eggs, fried"),
        ("2", "slices", "cheddar cheese"), ("4", "slices", "bacon"),
        ("1", "tbsp", "maple syrup"),
    ],

    # ── OATMEAL / OVERNIGHT OATS / GRANOLA ──
    "apple cinnamon oatmeal": [
        ("1", "cup", "rolled oats"), ("1", "", "apple, diced"),
        ("1", "tsp", "ground cinnamon"), ("2", "cups", "water"),
        ("1", "tbsp", "brown sugar"), ("1", "tbsp", "unsalted butter"),
    ],
    "pecan sticky oatmeal": [
        ("1", "cup", "rolled oats"), ("2", "cups", "water"),
        ("1/4", "cup", "pecans, chopped"), ("2", "tbsp", "brown sugar"),
        ("1", "tbsp", "unsalted butter"), ("1", "pinch", "salt"),
    ],
    "steel-cut oats": [
        ("1", "cup", "steel-cut oats"), ("3", "cups", "water"),
        ("1/4", "cup", "medjool dates, chopped"), ("1", "tbsp", "honey"),
        ("1", "pinch", "salt"), ("1/2", "cup", "whole milk"),
    ],
    "savory miso oatmeal": [
        ("1", "cup", "rolled oats"), ("2", "cups", "water"),
        ("1", "tbsp", "white miso paste"), ("1", "", "soft-boiled egg"),
        ("1", "tbsp", "sesame oil"), ("1", "tbsp", "scallions, sliced"),
        ("1", "tsp", "soy sauce"),
    ],
    "tiramisu overnight oats": [
        ("1", "cup", "rolled oats"), ("1", "cup", "whole milk"),
        ("1", "shot", "espresso, cooled"), ("2", "tbsp", "mascarpone"),
        ("1", "tbsp", "cocoa powder"), ("1", "tbsp", "maple syrup"),
    ],
    "coconut mango overnight oats": [
        ("1", "cup", "rolled oats"), ("1", "cup", "coconut milk"),
        ("1", "", "mango, diced"), ("1", "tbsp", "chia seeds"),
        ("1", "tbsp", "honey"), ("2", "tbsp", "shredded coconut"),
    ],
    "chia pudding": [
        ("1/4", "cup", "chia seeds"), ("1", "cup", "almond milk"),
        ("1", "tbsp", "maple syrup"), ("1/2", "cup", "mixed berries"),
        ("2", "tbsp", "granola"), ("1", "tsp", "vanilla extract"),
    ],
    "granola yogurt parfait": [
        ("1", "cup", "Greek yogurt"), ("1/2", "cup", "granola"),
        ("1/2", "cup", "mixed berries"), ("1", "tbsp", "honey"),
        ("1", "tbsp", "chia seeds"),
    ],
    "greek yogurt and honey": [
        ("1", "cup", "Greek yogurt"), ("2", "tbsp", "honey"),
        ("1/4", "cup", "walnuts"), ("1/4", "cup", "fresh berries"),
        ("1", "tbsp", "sesame seeds"),
    ],
    "brown sugar granola": [
        ("3", "cups", "rolled oats"), ("1/3", "cup", "brown sugar"),
        ("1/4", "cup", "coconut oil"), ("1/4", "cup", "honey"),
        ("1/2", "cup", "mixed nuts"), ("1/2", "cup", "yogurt"),
    ],
    "honey pecan granola": [
        ("3", "cups", "rolled oats"), ("1", "cup", "pecans"),
        ("1/3", "cup", "honey"), ("2", "tbsp", "coconut oil"),
        ("1", "tsp", "vanilla extract"), ("1/2", "tsp", "ground cinnamon"),
    ],
    "chocolate cherry granola": [
        ("3", "cups", "rolled oats"), ("1/2", "cup", "cocoa powder"),
        ("1/2", "cup", "dried cherries"), ("1/3", "cup", "honey"),
        ("2", "tbsp", "coconut oil"), ("1/4", "cup", "dark chocolate chips"),
    ],
    "tropical granola": [
        ("3", "cups", "rolled oats"), ("1/2", "cup", "shredded coconut"),
        ("1/4", "cup", "macadamia nuts"), ("1/4", "cup", "dried pineapple"),
        ("1/3", "cup", "honey"), ("2", "tbsp", "coconut oil"),
    ],

    # ── SCRAMBLES / OMELETS / EGGS ──
    "mushroom scramble": [
        ("4", "", "large eggs"), ("1", "cup", "mushrooms, sliced"),
        ("1", "tbsp", "unsalted butter"), ("1", "tbsp", "chives, chopped"),
        ("1", "pinch", "salt and pepper"), ("1", "tbsp", "olive oil"),
    ],
    "spinach feta scramble": [
        ("4", "", "large eggs"), ("1", "cup", "fresh spinach"),
        ("1/4", "cup", "feta cheese, crumbled"), ("1", "tbsp", "unsalted butter"),
        ("1", "tbsp", "chives, chopped"), ("1", "pinch", "black pepper"),
    ],
    "denver scramble": [
        ("4", "", "large eggs"), ("1/2", "cup", "diced ham"),
        ("1/4", "cup", "green bell pepper, diced"), ("1/4", "cup", "onion, diced"),
        ("1/4", "cup", "cheddar cheese, shredded"), ("1", "tbsp", "unsalted butter"),
    ],
    "egg white veggie scramble": [
        ("6", "", "egg whites"), ("1", "cup", "mixed bell peppers, diced"),
        ("1/2", "cup", "spinach"), ("1/4", "cup", "cherry tomatoes, halved"),
        ("1", "tbsp", "olive oil"), ("1", "pinch", "salt and pepper"),
    ],
    "thai basil omelet": [
        ("3", "", "large eggs"), ("1/2", "cup", "ground pork"),
        ("1/4", "cup", "Thai basil leaves"), ("1", "tbsp", "fish sauce"),
        ("1", "tbsp", "soy sauce"), ("1", "", "Thai chili, sliced"),
        ("1", "tbsp", "vegetable oil"),
    ],
    "tamagoyaki": [
        ("4", "", "large eggs"), ("1", "tbsp", "dashi stock"),
        ("1", "tbsp", "soy sauce"), ("1", "tsp", "granulated sugar"),
        ("1", "tsp", "mirin"), ("1", "tsp", "vegetable oil"),
    ],
    "french omelette": [
        ("3", "", "large eggs"), ("1", "tbsp", "unsalted butter"),
        ("1", "tbsp", "fresh herbs, chopped"), ("1", "pinch", "salt"),
        ("1", "pinch", "white pepper"),
    ],
    "sriracha deviled eggs": [
        ("6", "", "large eggs, hard-boiled"), ("2", "tbsp", "mayonnaise"),
        ("1", "tbsp", "sriracha sauce"), ("1", "tsp", "dijon mustard"),
        ("1", "tbsp", "chives, chopped"), ("1", "pinch", "paprika"),
    ],

    # ── QUICHE ──
    "bacon cheddar quiche": [
        ("1", "", "9-inch pie crust"), ("6", "", "large eggs"),
        ("1", "cup", "heavy cream"), ("150", "g", "bacon, cooked and crumbled"),
        ("1", "cup", "cheddar cheese, shredded"), ("1", "pinch", "nutmeg"),
    ],
    "broccoli cheddar quiche": [
        ("1", "", "9-inch pie crust"), ("6", "", "large eggs"),
        ("1", "cup", "heavy cream"), ("1.5", "cups", "broccoli florets"),
        ("1", "cup", "cheddar cheese, shredded"), ("1", "pinch", "nutmeg"),
    ],
    "quiche florentine": [
        ("1", "", "9-inch pie crust"), ("6", "", "large eggs"),
        ("1", "cup", "heavy cream"), ("2", "cups", "spinach"),
        ("3/4", "cup", "gruyere cheese, shredded"), ("1", "pinch", "nutmeg"),
    ],
    "caramelized onion quiche": [
        ("1", "", "9-inch pie crust"), ("6", "", "large eggs"),
        ("1", "cup", "heavy cream"), ("2", "", "onions, caramelized"),
        ("3/4", "cup", "gruyere cheese, shredded"), ("1", "tbsp", "fresh thyme"),
    ],
    "leek and goat cheese quiche": [
        ("1", "", "9-inch pie crust"), ("6", "", "large eggs"),
        ("1", "cup", "heavy cream"), ("2", "", "leeks, sliced"),
        ("1/2", "cup", "goat cheese, crumbled"), ("1", "tbsp", "fresh thyme"),
    ],
    "mushroom thyme quiche": [
        ("1", "", "9-inch pie crust"), ("6", "", "large eggs"),
        ("1", "cup", "heavy cream"), ("2", "cups", "mushrooms"),
        ("3/4", "cup", "gruyere cheese, shredded"), ("1", "tbsp", "fresh thyme"),
    ],

    # ── STRATA ──
    "ham and swiss strata": [
        ("6", "cups", "cubed bread"), ("6", "", "large eggs"),
        ("2", "cups", "whole milk"), ("1.5", "cups", "Swiss cheese, shredded"),
        ("150", "g", "ham, diced"), ("1", "tbsp", "dijon mustard"),
    ],
    "spinach feta strata": [
        ("6", "cups", "cubed bread"), ("6", "", "large eggs"),
        ("2", "cups", "whole milk"), ("2", "cups", "spinach"),
        ("1", "cup", "feta cheese, crumbled"), ("1", "pinch", "nutmeg"),
    ],
    "italian sausage strata": [
        ("6", "cups", "cubed bread"), ("6", "", "large eggs"),
        ("2", "cups", "whole milk"), ("200", "g", "Italian sausage, cooked"),
        ("1", "cup", "mozzarella, shredded"), ("1/4", "cup", "parmesan, grated"),
    ],

    # ── FRITTATA ──
    "spinach cheddar frittata": [
        ("8", "", "large eggs"), ("2", "cups", "fresh spinach"),
        ("1", "cup", "cheddar cheese, shredded"), ("1", "tbsp", "olive oil"),
        ("1", "pinch", "salt and pepper"),
    ],
    "asparagus gruyere frittata": [
        ("8", "", "large eggs"), ("1", "bunch", "asparagus, trimmed and cut"),
        ("3/4", "cup", "gruyere cheese, shredded"), ("1", "tbsp", "olive oil"),
        ("1", "pinch", "salt and pepper"),
    ],
    "italian potato frittata": [
        ("8", "", "large eggs"), ("2", "", "potatoes, thinly sliced"),
        ("1/2", "cup", "parmesan, grated"), ("1", "tbsp", "olive oil"),
        ("1", "tbsp", "fresh rosemary"), ("1", "pinch", "salt and pepper"),
    ],
    "spanish tortilla frittata": [
        ("8", "", "large eggs"), ("3", "", "potatoes, thinly sliced"),
        ("1", "", "onion, thinly sliced"), ("1/4", "cup", "olive oil"),
        ("1", "pinch", "salt"),
    ],
    "mushroom leek frittata": [
        ("8", "", "large eggs"), ("2", "cups", "mushrooms, sliced"),
        ("1", "", "leek, sliced"), ("1/2", "cup", "gruyere, shredded"),
        ("1", "tbsp", "olive oil"), ("1", "pinch", "salt and pepper"),
    ],
    "zucchini feta frittata": [
        ("8", "", "large eggs"), ("2", "", "zucchini, sliced"),
        ("1/2", "cup", "feta cheese, crumbled"), ("1", "tbsp", "olive oil"),
        ("1", "tbsp", "fresh dill"), ("1", "pinch", "salt and pepper"),
    ],
    "tomato basil frittata": [
        ("8", "", "large eggs"), ("1", "cup", "cherry tomatoes, halved"),
        ("1/2", "cup", "fresh mozzarella, diced"), ("1", "tbsp", "olive oil"),
        ("6", "leaves", "fresh basil"), ("1", "pinch", "salt and pepper"),
    ],
    "pea and mint frittata": [
        ("8", "", "large eggs"), ("1", "cup", "fresh peas"),
        ("1/4", "cup", "fresh mint, chopped"), ("1/2", "cup", "feta, crumbled"),
        ("1", "tbsp", "olive oil"), ("1", "pinch", "salt and pepper"),
    ],
    "roasted pepper frittata": [
        ("8", "", "large eggs"), ("1", "cup", "roasted red peppers, sliced"),
        ("1/2", "cup", "goat cheese, crumbled"), ("1", "tbsp", "olive oil"),
        ("1", "tbsp", "fresh basil"), ("1", "pinch", "salt and pepper"),
    ],
    "veggie muffin frittata": [
        ("8", "", "large eggs"), ("1", "cup", "mixed vegetables, diced"),
        ("1/2", "cup", "cheddar cheese, shredded"), ("1/4", "cup", "whole milk"),
        ("1", "tbsp", "olive oil"), ("1", "pinch", "salt and pepper"),
    ],

    # ── BURRITOS ──
    "green goddess breakfast burrito": [
        ("2", "", "large flour tortillas"), ("4", "", "large eggs, scrambled"),
        ("1", "", "avocado, sliced"), ("1/2", "cup", "spinach"),
        ("1/4", "cup", "green salsa"), ("1/4", "cup", "feta cheese"),
    ],
    "kimchi breakfast burrito": [
        ("2", "", "large flour tortillas"), ("4", "", "large eggs, scrambled"),
        ("1/2", "cup", "kimchi"), ("1/4", "cup", "cheddar cheese, shredded"),
        ("2", "tbsp", "sriracha"), ("1", "tbsp", "sesame oil"),
    ],

    # ── CONGEE / PORRIDGE ──
    "century egg congee": [
        ("1", "cup", "jasmine rice"), ("6", "cups", "chicken stock"),
        ("2", "", "century eggs, diced"), ("100", "g", "pork mince"),
        ("1", "tbsp", "soy sauce"), ("1", "tbsp", "sesame oil"),
        ("2", "tbsp", "scallions, sliced"), ("1", "slice", "ginger"),
    ],
    "korean congee": [
        ("1", "cup", "short-grain rice"), ("5", "cups", "chicken stock"),
        ("2", "", "fresh abalone, sliced"), ("1", "tbsp", "sesame oil"),
        ("1", "tbsp", "soy sauce"), ("1", "slice", "ginger"),
    ],
    "peruvian breakfast congee": [
        ("1", "cup", "quinoa"), ("4", "cups", "chicken stock"),
        ("1", "", "soft-boiled egg"), ("1/4", "cup", "aji amarillo paste"),
        ("1", "tbsp", "olive oil"), ("2", "tbsp", "cilantro, chopped"),
    ],
    "chao ga": [
        ("1", "cup", "jasmine rice"), ("6", "cups", "chicken stock"),
        ("200", "g", "chicken thigh, shredded"), ("1", "tbsp", "fish sauce"),
        ("1", "slice", "ginger"), ("2", "tbsp", "scallions, sliced"),
        ("1", "tbsp", "fried shallots"),
    ],
    "khao tom": [
        ("1", "cup", "jasmine rice"), ("5", "cups", "chicken stock"),
        ("200", "g", "ground pork"), ("1", "tbsp", "fish sauce"),
        ("1", "", "large egg"), ("2", "tbsp", "cilantro, chopped"),
        ("1", "slice", "ginger"),
    ],

    # ── TOAST ──
    "avocado toast": [
        ("2", "slices", "sourdough bread, toasted"), ("1", "", "ripe avocado"),
        ("1/2", "tsp", "red chili flakes"), ("1", "tbsp", "olive oil"),
        ("1", "tbsp", "lemon juice"), ("1", "pinch", "flaky sea salt"),
    ],
    "peanut butter banana toast": [
        ("2", "slices", "whole wheat bread, toasted"), ("2", "tbsp", "peanut butter"),
        ("1", "", "banana, sliced"), ("1", "tbsp", "honey"),
        ("1", "pinch", "ground cinnamon"),
    ],
    "smashed pea toast": [
        ("2", "slices", "sourdough bread, toasted"), ("1", "cup", "peas, smashed"),
        ("1/4", "cup", "ricotta cheese"), ("1", "tbsp", "lemon zest"),
        ("1", "tbsp", "olive oil"), ("1", "pinch", "mint leaves"),
    ],
    "ricotta honey toast": [
        ("2", "slices", "rustic bread, toasted"), ("1/2", "cup", "ricotta cheese"),
        ("2", "tbsp", "honey"), ("1/4", "cup", "pistachios, chopped"),
        ("1", "pinch", "flaky sea salt"),
    ],
    "tomato burrata toast": [
        ("2", "slices", "ciabatta, toasted"), ("1", "", "burrata cheese"),
        ("1", "cup", "cherry tomatoes, halved"), ("1", "tbsp", "balsamic glaze"),
        ("6", "leaves", "fresh basil"), ("1", "tbsp", "olive oil"),
    ],
    "sweet potato toast": [
        ("1", "", "large sweet potato, sliced lengthwise"),
        ("1/4", "", "avocado, mashed"), ("2", "tbsp", "almond butter"),
        ("1", "tbsp", "honey"), ("1", "pinch", "cinnamon"),
    ],
    "molletes": [
        ("2", "", "bolillos or French rolls, halved"),
        ("1", "cup", "refried beans"), ("1", "cup", "Oaxaca cheese, shredded"),
        ("1/4", "cup", "pico de gallo"), ("1", "tbsp", "pickled jalapenos"),
    ],
    "mushroom bruschetta": [
        ("1", "", "baguette, sliced"), ("2", "cups", "mixed mushrooms"),
        ("2", "cloves", "garlic"), ("2", "tbsp", "olive oil"),
        ("1", "tbsp", "fresh thyme"), ("1", "pinch", "salt and pepper"),
    ],
    "white bean bruschetta": [
        ("1", "", "baguette, sliced"), ("1", "can", "white beans, drained"),
        ("2", "tbsp", "olive oil"), ("1", "clove", "garlic"),
        ("1", "tbsp", "lemon juice"), ("1", "tbsp", "fresh rosemary"),
    ],
    "caprese skewers": [
        ("8", "", "cherry tomatoes"), ("8", "", "mini mozzarella balls"),
        ("8", "leaves", "fresh basil"), ("2", "tbsp", "balsamic glaze"),
        ("1", "tbsp", "olive oil"), ("1", "pinch", "salt"),
    ],

    # ── SALADS ──
    "cobb salad": [
        ("4", "cups", "romaine lettuce, chopped"), ("2", "", "chicken breasts, grilled"),
        ("4", "slices", "bacon, cooked and crumbled"), ("2", "", "hard-boiled eggs"),
        ("1", "", "avocado, diced"), ("1/2", "cup", "cherry tomatoes"),
        ("1/4", "cup", "blue cheese, crumbled"), ("2", "tbsp", "red wine vinaigrette"),
    ],
    "nicoise salad": [
        ("4", "cups", "mixed greens"), ("1", "can", "tuna in olive oil"),
        ("4", "", "small potatoes, boiled and halved"), ("2", "", "hard-boiled eggs"),
        ("1/4", "cup", "nicoise olives"), ("1/4", "lb", "green beans, blanched"),
        ("2", "tbsp", "dijon vinaigrette"),
    ],
    "chicken caesar salad": [
        ("4", "cups", "romaine lettuce, chopped"), ("2", "", "chicken breasts, grilled"),
        ("1/2", "cup", "croutons"), ("1/4", "cup", "parmesan, shaved"),
        ("3", "tbsp", "Caesar dressing"), ("1", "tbsp", "lemon juice"),
    ],
    "greek salad with grilled chicken": [
        ("2", "", "chicken breasts, grilled"), ("4", "cups", "romaine lettuce"),
        ("1", "", "cucumber, diced"), ("1", "cup", "cherry tomatoes"),
        ("1/2", "cup", "feta cheese, crumbled"), ("1/4", "cup", "kalamata olives"),
        ("2", "tbsp", "Greek vinaigrette"),
    ],
    "thai larb": [
        ("300", "g", "ground chicken"), ("3", "tbsp", "lime juice"),
        ("2", "tbsp", "fish sauce"), ("1", "tbsp", "toasted rice powder"),
        ("4", "", "shallots, sliced"), ("1/4", "cup", "fresh mint"),
        ("1/4", "cup", "cilantro"), ("2", "", "Thai chilies, sliced"),
    ],
    "vietnamese chicken salad": [
        ("2", "", "chicken breasts, poached and shredded"),
        ("2", "cups", "cabbage, shredded"), ("1", "", "carrot, julienned"),
        ("1/4", "cup", "Vietnamese coriander"), ("2", "tbsp", "fish sauce"),
        ("2", "tbsp", "lime juice"), ("1", "tbsp", "granulated sugar"),
        ("1/4", "cup", "roasted peanuts"),
    ],
    "taco salad": [
        ("300", "g", "ground beef, seasoned"), ("4", "cups", "romaine, chopped"),
        ("1", "cup", "black beans"), ("1", "cup", "cherry tomatoes"),
        ("1/2", "cup", "cheddar cheese, shredded"), ("1", "", "avocado, diced"),
        ("2", "tbsp", "salsa"), ("1/4", "cup", "tortilla chips, crushed"),
    ],
    "chopped italian salad": [
        ("4", "cups", "romaine, chopped"), ("1/2", "cup", "salami, diced"),
        ("1/2", "cup", "fresh mozzarella, cubed"), ("1/4", "cup", "pepperoncini"),
        ("1/2", "cup", "cherry tomatoes"), ("1/4", "cup", "red onion, sliced"),
        ("3", "tbsp", "Italian dressing"),
    ],
    "caprese salad with grilled chicken": [
        ("2", "", "chicken breasts, grilled"), ("2", "", "large tomatoes, sliced"),
        ("200", "g", "fresh mozzarella, sliced"), ("1/4", "cup", "fresh basil"),
        ("2", "tbsp", "balsamic glaze"), ("2", "tbsp", "olive oil"),
    ],
    "asian chicken salad": [
        ("2", "", "chicken breasts, grilled and sliced"),
        ("4", "cups", "napa cabbage, shredded"), ("1", "", "carrot, julienned"),
        ("1/2", "cup", "edamame"), ("2", "tbsp", "soy sauce"),
        ("1", "tbsp", "sesame oil"), ("1", "tbsp", "rice vinegar"),
        ("1", "tbsp", "sesame seeds"),
    ],
    "buffalo chicken salad": [
        ("2", "", "chicken breasts, grilled"), ("4", "cups", "romaine, chopped"),
        ("1/4", "cup", "buffalo sauce"), ("1/4", "cup", "blue cheese, crumbled"),
        ("1/2", "cup", "celery, diced"), ("2", "tbsp", "ranch dressing"),
    ],
    "bbq chicken cobb": [
        ("2", "", "chicken breasts, grilled"), ("4", "cups", "romaine, chopped"),
        ("1/4", "cup", "BBQ sauce"), ("1/2", "cup", "corn kernels"),
        ("1/4", "cup", "cheddar cheese, shredded"), ("4", "slices", "bacon, crumbled"),
        ("1", "", "avocado, diced"), ("2", "tbsp", "ranch dressing"),
    ],
    "fattoush": [
        ("4", "cups", "romaine, chopped"), ("2", "", "pita bread, toasted and torn"),
        ("2", "", "chicken breasts, grilled"), ("1", "", "cucumber, diced"),
        ("1", "cup", "cherry tomatoes"), ("1/4", "cup", "sumac dressing"),
        ("1/4", "cup", "fresh parsley"),
    ],
    "turkish chicken salad": [
        ("2", "", "chicken breasts, poached"), ("4", "cups", "romaine, chopped"),
        ("1/2", "cup", "walnuts, chopped"), ("1/4", "cup", "pomegranate seeds"),
        ("2", "tbsp", "yogurt dressing"), ("1", "tbsp", "sumac"),
    ],
    "spanish chopped chorizo salad": [
        ("4", "cups", "romaine, chopped"), ("150", "g", "chorizo, sliced and fried"),
        ("1", "cup", "cherry tomatoes"), ("1/4", "cup", "manchego, shaved"),
        ("1/4", "cup", "roasted red peppers"), ("2", "tbsp", "sherry vinaigrette"),
    ],
    "indian chickpea salad": [
        ("1", "can", "chickpeas, drained"), ("4", "cups", "mixed greens"),
        ("1", "", "cucumber, diced"), ("1", "cup", "cherry tomatoes"),
        ("1/4", "cup", "red onion, sliced"), ("2", "tbsp", "cilantro-lime dressing"),
        ("1", "tsp", "chaat masala"),
    ],
    "ploughman's salad": [
        ("4", "cups", "mixed greens"), ("100", "g", "aged cheddar, cubed"),
        ("100", "g", "sliced ham"), ("2", "", "pickled onions"),
        ("1", "", "apple, sliced"), ("2", "tbsp", "Branston pickle"),
        ("2", "", "crusty bread rolls"),
    ],
    "smashed cucumber chicken": [
        ("2", "", "cucumbers, smashed and chopped"),
        ("2", "", "chicken breasts, poached and shredded"),
        ("2", "tbsp", "soy sauce"), ("1", "tbsp", "sesame oil"),
        ("1", "tbsp", "rice vinegar"), ("1", "clove", "garlic, minced"),
        ("1", "tsp", "chili oil"),
    ],
    "grilled halloumi salad": [
        ("200", "g", "halloumi, sliced and grilled"), ("4", "cups", "mixed greens"),
        ("1", "cup", "cherry tomatoes"), ("1/2", "", "cucumber, sliced"),
        ("2", "tbsp", "olive oil"), ("1", "tbsp", "lemon juice"),
        ("1/4", "cup", "fresh mint"),
    ],

    # ── BOWLS ──
    "southwest quinoa bowl": [
        ("1", "cup", "quinoa, cooked"), ("1", "cup", "black beans"),
        ("1", "cup", "corn kernels"), ("1", "", "avocado, sliced"),
        ("1/4", "cup", "cilantro-lime dressing"), ("1/4", "cup", "cotija cheese"),
    ],
    "mediterranean grain bowl": [
        ("1", "cup", "farro, cooked"), ("1/2", "cup", "chickpeas"),
        ("1", "", "cucumber, diced"), ("1/4", "cup", "kalamata olives"),
        ("1/4", "cup", "feta cheese, crumbled"), ("2", "tbsp", "tahini dressing"),
        ("1/4", "cup", "roasted red peppers"),
    ],
    "moroccan couscous bowl": [
        ("1", "cup", "couscous"), ("1/2", "cup", "chickpeas"),
        ("1", "", "carrot, roasted"), ("1/4", "cup", "dried apricots"),
        ("2", "tbsp", "harissa dressing"), ("2", "tbsp", "fresh mint"),
        ("1/4", "cup", "slivered almonds"),
    ],
    "bibimbap": [
        ("1", "cup", "short-grain rice, cooked"), ("150", "g", "beef bulgogi"),
        ("1", "", "carrot, julienned"), ("1", "cup", "spinach, blanched"),
        ("1", "", "zucchini, julienned"), ("1", "", "large egg, fried"),
        ("2", "tbsp", "gochujang"), ("1", "tbsp", "sesame oil"),
    ],
    "chirashi bowl": [
        ("1.5", "cups", "sushi rice, seasoned"), ("100", "g", "assorted sashimi"),
        ("1/4", "cup", "cucumber, sliced"), ("1", "tbsp", "pickled ginger"),
        ("1", "sheet", "nori, shredded"), ("2", "tbsp", "soy sauce"),
        ("1", "tsp", "wasabi"),
    ],
    "tahini chicken power bowl": [
        ("1.5", "cups", "quinoa, cooked"), ("2", "", "chicken breasts, grilled"),
        ("1", "cup", "roasted sweet potato"), ("1/2", "cup", "chickpeas"),
        ("2", "tbsp", "tahini dressing"), ("1/4", "cup", "fresh parsley"),
    ],
    "tabbouleh power bowl": [
        ("1", "cup", "bulgur wheat, cooked"), ("1", "cup", "fresh parsley, chopped"),
        ("1", "cup", "cherry tomatoes, halved"), ("1/2", "", "cucumber, diced"),
        ("2", "tbsp", "olive oil"), ("2", "tbsp", "lemon juice"),
        ("1/4", "cup", "chickpeas"),
    ],
    "farro roasted vegetable bowl": [
        ("1", "cup", "farro, cooked"), ("1", "cup", "roasted vegetables"),
        ("1/4", "cup", "goat cheese, crumbled"), ("2", "tbsp", "balsamic glaze"),
        ("1/4", "cup", "walnuts"), ("2", "cups", "arugula"),
    ],
    "peruvian quinoa salad": [
        ("1", "cup", "quinoa, cooked"), ("1", "cup", "corn kernels"),
        ("1", "", "avocado, diced"), ("1/4", "cup", "red onion, diced"),
        ("2", "tbsp", "aji amarillo dressing"), ("2", "tbsp", "lime juice"),
        ("1/4", "cup", "cilantro, chopped"),
    ],
    "brazilian black bean bowl": [
        ("1.5", "cups", "rice, cooked"), ("1", "cup", "black beans, stewed"),
        ("2", "", "fried plantains"), ("1", "cup", "collard greens"),
        ("2", "tbsp", "farofa"), ("1", "tbsp", "hot sauce"),
    ],
    "caribbean jerk chicken bowl": [
        ("1.5", "cups", "rice, cooked"), ("2", "", "chicken thighs, jerk-seasoned"),
        ("1/2", "cup", "black beans"), ("1", "", "fried plantain"),
        ("1/4", "cup", "mango salsa"), ("1", "tbsp", "jerk sauce"),
    ],
    "ethiopian lentil bowl": [
        ("1", "cup", "red lentils"), ("1.5", "cups", "rice, cooked"),
        ("1", "", "onion, diced"), ("2", "cloves", "garlic"),
        ("1", "tbsp", "berbere spice"), ("2", "tbsp", "niter kibbeh"),
        ("1/4", "cup", "collard greens"),
    ],
    "acai berry bowl": [
        ("2", "packs", "frozen acai puree"), ("1", "", "banana, frozen"),
        ("1/2", "cup", "mixed berries"), ("1/2", "cup", "almond milk"),
        ("1/4", "cup", "granola"), ("2", "tbsp", "honey"),
    ],

    # ── DIPS ──
    "creamy avocado yogurt dip": [
        ("2", "", "ripe avocados"), ("1/2", "cup", "Greek yogurt"),
        ("1", "tbsp", "lime juice"), ("1", "clove", "garlic"),
        ("2", "tbsp", "cilantro, chopped"), ("1", "pinch", "salt"),
    ],
    "whipped feta dip": [
        ("200", "g", "feta cheese"), ("1/4", "cup", "Greek yogurt"),
        ("2", "tbsp", "olive oil"), ("1", "tbsp", "lemon juice"),
        ("1/4", "cup", "roasted red peppers"), ("1", "pinch", "red pepper flakes"),
    ],
    "spinach artichoke dip": [
        ("1", "cup", "frozen spinach, thawed"), ("1", "can", "artichoke hearts, chopped"),
        ("8", "oz", "cream cheese"), ("1/2", "cup", "parmesan, grated"),
        ("1/2", "cup", "sour cream"), ("2", "cloves", "garlic, minced"),
    ],
    "seven layer dip": [
        ("1", "can", "refried beans"), ("1", "cup", "guacamole"),
        ("1", "cup", "sour cream"), ("1", "cup", "salsa"),
        ("1", "cup", "cheddar cheese, shredded"), ("1/4", "cup", "black olives"),
        ("1/4", "cup", "scallions, sliced"),
    ],
    "pimento cheese dip": [
        ("2", "cups", "sharp cheddar, shredded"), ("4", "oz", "cream cheese"),
        ("1/4", "cup", "mayonnaise"), ("1/4", "cup", "diced pimentos"),
        ("1", "tsp", "Worcestershire sauce"), ("1", "pinch", "cayenne pepper"),
    ],
    "gochujang dip": [
        ("2", "tbsp", "gochujang"), ("1/2", "cup", "Greek yogurt"),
        ("1", "tbsp", "sesame oil"), ("1", "tbsp", "rice vinegar"),
        ("1", "tsp", "honey"), ("1", "tbsp", "scallions, sliced"),
    ],
    "miso peanut dip": [
        ("2", "tbsp", "white miso paste"), ("1/4", "cup", "peanut butter"),
        ("1", "tbsp", "soy sauce"), ("1", "tbsp", "rice vinegar"),
        ("1", "tbsp", "sesame oil"), ("1", "tsp", "honey"),
        ("1", "tbsp", "warm water"),
    ],
    "french onion dip": [
        ("2", "", "onions, caramelized"), ("1", "cup", "sour cream"),
        ("4", "oz", "cream cheese"), ("1", "tbsp", "Worcestershire sauce"),
        ("1", "pinch", "garlic powder"), ("1", "tbsp", "chives"),
    ],

    # ── SOUPS ──
    "minestrone": [
        ("2", "", "carrots, diced"), ("2", "stalks", "celery, diced"),
        ("1", "", "onion, diced"), ("1", "can", "crushed tomatoes"),
        ("1", "can", "cannellini beans"), ("1", "cup", "small pasta"),
        ("4", "cups", "vegetable stock"), ("2", "tbsp", "olive oil"),
    ],
    "italian wedding soup": [
        ("200", "g", "ground pork and beef for meatballs"),
        ("4", "cups", "chicken stock"), ("2", "cups", "escarole, chopped"),
        ("1/2", "cup", "small pasta"), ("1/4", "cup", "parmesan, grated"),
        ("1", "", "carrot, diced"), ("2", "cloves", "garlic"),
    ],
    "pasta e fagioli": [
        ("1", "can", "cannellini beans"), ("1", "can", "crushed tomatoes"),
        ("1", "cup", "small pasta"), ("4", "cups", "chicken stock"),
        ("1", "", "onion, diced"), ("2", "", "carrots, diced"),
        ("2", "cloves", "garlic"), ("2", "tbsp", "olive oil"),
    ],
    "ribollita": [
        ("1", "can", "cannellini beans"), ("4", "cups", "vegetable stock"),
        ("4", "cups", "cavolo nero, chopped"), ("2", "slices", "stale bread"),
        ("1", "can", "crushed tomatoes"), ("1", "", "onion, diced"),
        ("2", "cloves", "garlic"), ("2", "tbsp", "olive oil"),
    ],
    "french onion soup": [
        ("4", "", "large onions, thinly sliced"), ("4", "cups", "beef stock"),
        ("1", "cup", "dry white wine"), ("4", "slices", "baguette, toasted"),
        ("1", "cup", "gruyere, shredded"), ("2", "tbsp", "unsalted butter"),
        ("1", "tbsp", "fresh thyme"),
    ],
    "borscht": [
        ("3", "", "beets, peeled and grated"), ("4", "cups", "beef stock"),
        ("1", "", "potato, diced"), ("1", "", "carrot, diced"),
        ("1", "", "onion, diced"), ("2", "tbsp", "red wine vinegar"),
        ("1/4", "cup", "sour cream"), ("2", "tbsp", "fresh dill"),
    ],
    "gazpacho": [
        ("4", "", "ripe tomatoes"), ("1", "", "cucumber"),
        ("1", "", "red bell pepper"), ("1", "clove", "garlic"),
        ("3", "tbsp", "olive oil"), ("2", "tbsp", "sherry vinegar"),
        ("1/4", "", "baguette, stale"), ("1", "pinch", "salt"),
    ],
    "caldo verde": [
        ("4", "", "potatoes, diced"), ("4", "cups", "chicken stock"),
        ("200", "g", "chorizo sausage, sliced"), ("4", "cups", "kale, shredded"),
        ("1", "", "onion, diced"), ("2", "tbsp", "olive oil"),
    ],
    "aguadito": [
        ("2", "", "chicken thighs"), ("4", "cups", "chicken stock"),
        ("1", "cup", "cilantro, blended"), ("1", "cup", "peas"),
        ("1/2", "cup", "rice"), ("1", "", "onion, diced"),
        ("2", "cloves", "garlic"), ("1", "tbsp", "aji amarillo paste"),
    ],
    "mercimek": [
        ("1.5", "cups", "red lentils"), ("4", "cups", "vegetable stock"),
        ("1", "", "onion, diced"), ("1", "", "carrot, diced"),
        ("1", "", "potato, diced"), ("1", "tbsp", "tomato paste"),
        ("1", "tsp", "cumin"), ("2", "tbsp", "olive oil"),
    ],

    # ── STEWS / CHILIS ──
    "kimchi jjigae": [
        ("2", "cups", "aged kimchi"), ("200", "g", "pork belly, sliced"),
        ("1", "block", "soft tofu"), ("2", "cups", "water"),
        ("1", "tbsp", "gochugaru"), ("1", "tbsp", "soy sauce"),
        ("1", "tbsp", "sesame oil"), ("2", "", "scallions"),
    ],
    "doenjang jjigae": [
        ("2", "tbsp", "doenjang paste"), ("1", "block", "firm tofu, cubed"),
        ("1", "", "zucchini, sliced"), ("1", "", "potato, diced"),
        ("2", "cups", "anchovy stock"), ("1", "", "onion, diced"),
        ("2", "", "green chilies"),
    ],
    "sundubu": [
        ("1", "pack", "silken tofu"), ("100", "g", "seafood mix"),
        ("1", "tbsp", "gochugaru"), ("2", "cups", "anchovy stock"),
        ("1", "", "large egg"), ("1", "tbsp", "sesame oil"),
        ("2", "", "scallions"),
    ],
    "bouillabaisse": [
        ("300", "g", "mixed fish fillets"), ("200", "g", "mussels"),
        ("200", "g", "shrimp"), ("1", "can", "crushed tomatoes"),
        ("1", "", "fennel bulb, sliced"), ("1/4", "tsp", "saffron"),
        ("2", "cups", "fish stock"), ("2", "tbsp", "olive oil"),
    ],
    "cioppino": [
        ("200", "g", "white fish fillets"), ("200", "g", "shrimp"),
        ("200", "g", "clams"), ("1", "can", "crushed tomatoes"),
        ("1", "cup", "dry white wine"), ("1", "", "fennel bulb, sliced"),
        ("2", "cups", "fish stock"), ("2", "tbsp", "olive oil"),
    ],
    "gumbo": [
        ("200", "g", "andouille sausage, sliced"), ("200", "g", "shrimp"),
        ("200", "g", "chicken thigh, diced"), ("2", "tbsp", "all-purpose flour"),
        ("2", "tbsp", "vegetable oil"), ("1", "cup", "okra"),
        ("4", "cups", "chicken stock"), ("1", "tsp", "Cajun seasoning"),
    ],
    "chili con carne": [
        ("500", "g", "ground beef"), ("1", "can", "kidney beans"),
        ("1", "can", "crushed tomatoes"), ("1", "", "onion, diced"),
        ("2", "cloves", "garlic"), ("2", "tbsp", "chili powder"),
        ("1", "tsp", "cumin"), ("1", "tbsp", "olive oil"),
    ],
    "three bean chili": [
        ("1", "can", "kidney beans"), ("1", "can", "black beans"),
        ("1", "can", "pinto beans"), ("1", "can", "crushed tomatoes"),
        ("1", "", "onion, diced"), ("2", "cloves", "garlic"),
        ("2", "tbsp", "chili powder"), ("1", "tsp", "cumin"),
    ],
    "goulash": [
        ("500", "g", "beef chuck, cubed"), ("3", "tbsp", "Hungarian paprika"),
        ("2", "", "onions, diced"), ("2", "", "red bell peppers"),
        ("1", "can", "crushed tomatoes"), ("2", "cups", "beef stock"),
        ("2", "tbsp", "vegetable oil"), ("1", "tbsp", "caraway seeds"),
    ],
    "pozole rojo": [
        ("500", "g", "pork shoulder, cubed"), ("1", "can", "hominy"),
        ("3", "", "dried guajillo chiles"), ("4", "cups", "pork stock"),
        ("1", "", "onion, diced"), ("3", "cloves", "garlic"),
        ("1", "tsp", "dried oregano"),
    ],
    "shiro": [
        ("1", "cup", "chickpea flour"), ("1", "", "onion, diced"),
        ("2", "cloves", "garlic"), ("1", "tbsp", "berbere spice"),
        ("2", "tbsp", "niter kibbeh"), ("2", "cups", "water"),
        ("1", "pinch", "salt"),
    ],
    "harira": [
        ("1", "cup", "chickpeas, soaked"), ("200", "g", "lamb, diced"),
        ("1", "can", "crushed tomatoes"), ("1/2", "cup", "lentils"),
        ("1", "", "onion, diced"), ("2", "tbsp", "cilantro, chopped"),
        ("1", "tsp", "ground ginger"), ("1", "tsp", "ground cinnamon"),
    ],
    "mulligatawny": [
        ("2", "", "chicken thighs"), ("1", "", "apple, diced"),
        ("1", "can", "coconut milk"), ("4", "cups", "chicken stock"),
        ("1", "tbsp", "curry powder"), ("1", "", "onion, diced"),
        ("2", "cloves", "garlic"), ("1/2", "cup", "rice"),
    ],

    # ── RAMEN / NOODLES ──
    "tonkotsu ramen": [
        ("200", "g", "ramen noodles"), ("4", "cups", "pork bone broth"),
        ("200", "g", "chashu pork, sliced"), ("2", "", "soft-boiled eggs"),
        ("2", "tbsp", "soy sauce"), ("1", "tbsp", "sesame oil"),
        ("1", "sheet", "nori"), ("2", "", "scallions, sliced"),
    ],
    "shoyu ramen": [
        ("200", "g", "ramen noodles"), ("4", "cups", "chicken-soy broth"),
        ("150", "g", "chashu pork, sliced"), ("2", "", "soft-boiled eggs"),
        ("2", "tbsp", "soy sauce"), ("1", "tbsp", "mirin"),
        ("1", "sheet", "nori"), ("2", "", "scallions, sliced"),
    ],
    "miso ramen": [
        ("200", "g", "ramen noodles"), ("4", "cups", "dashi stock"),
        ("2", "tbsp", "white miso paste"), ("150", "g", "ground pork"),
        ("1", "cup", "corn kernels"), ("2", "", "soft-boiled eggs"),
        ("1", "tbsp", "sesame oil"), ("2", "", "scallions, sliced"),
    ],
    "tantanmen": [
        ("200", "g", "ramen noodles"), ("4", "cups", "chicken stock"),
        ("200", "g", "ground pork"), ("2", "tbsp", "sesame paste"),
        ("1", "tbsp", "chili oil"), ("2", "tbsp", "soy sauce"),
        ("1", "tbsp", "rice vinegar"), ("2", "", "bok choy"),
    ],
    "chicken noodle soup": [
        ("200", "g", "egg noodles"), ("2", "", "chicken breasts"),
        ("4", "cups", "chicken stock"), ("2", "", "carrots, sliced"),
        ("2", "stalks", "celery, sliced"), ("1", "", "onion, diced"),
        ("2", "tbsp", "fresh parsley"),
    ],
    "pho ga": [
        ("200", "g", "rice noodles"), ("2", "", "chicken breasts"),
        ("6", "cups", "chicken stock"), ("1", "", "onion, charred"),
        ("2", "", "star anise"), ("1", "stick", "cinnamon"),
        ("2", "tbsp", "fish sauce"), ("1/4", "cup", "fresh herbs"),
    ],
    "bun bo hue": [
        ("200", "g", "round rice noodles"), ("300", "g", "beef shank"),
        ("100", "g", "pork hock"), ("6", "cups", "beef-pork stock"),
        ("2", "tbsp", "chili oil"), ("2", "tbsp", "shrimp paste"),
        ("1", "tbsp", "lemongrass, minced"), ("1/4", "cup", "fresh herbs"),
    ],
    "tom yum": [
        ("200", "g", "shrimp"), ("4", "cups", "chicken stock"),
        ("2", "stalks", "lemongrass, bruised"), ("3", "", "kaffir lime leaves"),
        ("3", "", "Thai chilies"), ("200", "g", "mushrooms"),
        ("2", "tbsp", "fish sauce"), ("2", "tbsp", "lime juice"),
    ],
    "tom kha gai": [
        ("300", "g", "chicken thigh, sliced"), ("2", "cups", "coconut milk"),
        ("2", "cups", "chicken stock"), ("2", "stalks", "lemongrass"),
        ("3", "slices", "galangal"), ("2", "tbsp", "fish sauce"),
        ("2", "tbsp", "lime juice"), ("1", "cup", "mushrooms"),
    ],
    "khao soi": [
        ("200", "g", "egg noodles"), ("300", "g", "chicken thighs"),
        ("1", "cup", "coconut milk"), ("2", "cups", "chicken stock"),
        ("2", "tbsp", "red curry paste"), ("1", "tbsp", "turmeric"),
        ("1", "tbsp", "fish sauce"), ("2", "tbsp", "crispy noodles"),
    ],
    "laksa": [
        ("200", "g", "rice noodles"), ("200", "g", "shrimp"),
        ("2", "cups", "coconut milk"), ("2", "cups", "chicken stock"),
        ("2", "tbsp", "laksa paste"), ("1", "tbsp", "fish sauce"),
        ("1", "cup", "bean sprouts"), ("2", "", "hard-boiled eggs"),
    ],
    "soto ayam": [
        ("2", "", "chicken thighs"), ("6", "cups", "chicken stock"),
        ("100", "g", "glass noodles"), ("2", "stalks", "lemongrass"),
        ("2", "tsp", "turmeric"), ("1", "", "hard-boiled egg"),
        ("1/4", "cup", "fried shallots"), ("2", "tbsp", "soy sauce"),
    ],

    # ── ONE POT ──
    "one pot sausage pasta": [
        ("300", "g", "penne pasta"), ("200", "g", "Italian sausage"),
        ("1", "can", "crushed tomatoes"), ("2", "cups", "chicken stock"),
        ("1", "cup", "fresh spinach"), ("1/4", "cup", "parmesan, grated"),
        ("2", "cloves", "garlic"),
    ],
    "one pot chicken alfredo": [
        ("300", "g", "fettuccine"), ("2", "", "chicken breasts, sliced"),
        ("1.5", "cups", "heavy cream"), ("1", "cup", "parmesan, grated"),
        ("2", "cups", "chicken stock"), ("2", "cloves", "garlic"),
        ("2", "tbsp", "unsalted butter"),
    ],
    "one pot cajun pasta": [
        ("300", "g", "penne"), ("200", "g", "andouille sausage, sliced"),
        ("200", "g", "shrimp"), ("1", "can", "crushed tomatoes"),
        ("2", "cups", "chicken stock"), ("2", "tsp", "Cajun seasoning"),
        ("1/4", "cup", "heavy cream"),
    ],
    "one pot taco pasta": [
        ("300", "g", "rotini"), ("300", "g", "ground beef"),
        ("1", "packet", "taco seasoning"), ("1", "can", "diced tomatoes"),
        ("2", "cups", "chicken stock"), ("1/2", "cup", "cheddar, shredded"),
        ("1/4", "cup", "sour cream"),
    ],
    "one pot lemon garlic pasta": [
        ("300", "g", "spaghetti"), ("4", "cloves", "garlic, minced"),
        ("2", "tbsp", "lemon juice"), ("1", "tbsp", "lemon zest"),
        ("3", "cups", "chicken stock"), ("1/4", "cup", "parmesan, grated"),
        ("2", "tbsp", "olive oil"), ("1/4", "cup", "fresh parsley"),
    ],
    "one pot mediterranean orzo": [
        ("1.5", "cups", "orzo"), ("1", "can", "diced tomatoes"),
        ("1/2", "cup", "kalamata olives"), ("1/2", "cup", "artichoke hearts"),
        ("3", "cups", "vegetable stock"), ("1/4", "cup", "feta, crumbled"),
        ("2", "tbsp", "olive oil"),
    ],
    "one pot thai peanut noodles": [
        ("200", "g", "rice noodles"), ("1/4", "cup", "peanut butter"),
        ("2", "tbsp", "soy sauce"), ("1", "tbsp", "sriracha"),
        ("1", "cup", "coconut milk"), ("1", "cup", "broccoli florets"),
        ("2", "tbsp", "lime juice"), ("1/4", "cup", "roasted peanuts"),
    ],
    "one pot mac and cheese": [
        ("300", "g", "elbow macaroni"), ("3", "cups", "whole milk"),
        ("2", "cups", "sharp cheddar, shredded"), ("1", "cup", "water"),
        ("2", "tbsp", "unsalted butter"), ("1", "tsp", "mustard powder"),
    ],
    "one pot spanish rice": [
        ("1.5", "cups", "long-grain rice"), ("1", "can", "crushed tomatoes"),
        ("200", "g", "chorizo, sliced"), ("1", "", "onion, diced"),
        ("1", "", "red bell pepper, diced"), ("2", "cups", "chicken stock"),
        ("1", "tsp", "smoked paprika"),
    ],
    "one pot jambalaya": [
        ("1.5", "cups", "long-grain rice"), ("200", "g", "andouille sausage"),
        ("200", "g", "shrimp"), ("1", "can", "diced tomatoes"),
        ("3", "cups", "chicken stock"), ("1", "tsp", "Cajun seasoning"),
        ("1", "", "green bell pepper, diced"), ("2", "stalks", "celery, diced"),
    ],
    "one pot turkish pilaf": [
        ("1.5", "cups", "long-grain rice"), ("1/4", "cup", "orzo pasta"),
        ("2", "tbsp", "unsalted butter"), ("3", "cups", "chicken stock"),
        ("1/4", "cup", "pine nuts, toasted"), ("1", "pinch", "salt"),
    ],

    # ── SHEET PAN ──
    "sheet pan fajitas": [
        ("2", "", "chicken breasts, sliced"), ("2", "", "bell peppers, sliced"),
        ("1", "", "onion, sliced"), ("2", "tbsp", "fajita seasoning"),
        ("2", "tbsp", "olive oil"), ("4", "", "flour tortillas"),
        ("1/4", "cup", "sour cream"),
    ],
    "sheet pan gnocchi": [
        ("1", "lb", "potato gnocchi"), ("2", "cups", "cherry tomatoes"),
        ("1", "cup", "fresh mozzarella, cubed"), ("2", "cups", "broccoli florets"),
        ("2", "tbsp", "olive oil"), ("2", "cloves", "garlic"),
        ("1/4", "cup", "fresh basil"),
    ],
    "sheet pan teriyaki chicken": [
        ("4", "", "chicken thighs"), ("2", "cups", "broccoli florets"),
        ("1", "", "carrot, sliced"), ("1/4", "cup", "soy sauce"),
        ("2", "tbsp", "honey"), ("1", "tbsp", "sesame oil"),
        ("1", "tbsp", "rice vinegar"), ("1", "tbsp", "sesame seeds"),
    ],
    "sheet pan greek chicken": [
        ("4", "", "chicken thighs"), ("3", "", "potatoes, quartered"),
        ("1", "cup", "cherry tomatoes"), ("1/2", "cup", "kalamata olives"),
        ("1/4", "cup", "feta, crumbled"), ("2", "tbsp", "olive oil"),
        ("1", "tbsp", "dried oregano"), ("1", "", "lemon, juiced"),
    ],
    "sheet pan harissa chicken": [
        ("4", "", "chicken thighs"), ("3", "", "carrots, cut into sticks"),
        ("1", "can", "chickpeas, drained"), ("2", "tbsp", "harissa paste"),
        ("2", "tbsp", "olive oil"), ("1/4", "cup", "fresh cilantro"),
    ],
    "sheet pan ratatouille": [
        ("1", "", "eggplant, cubed"), ("2", "", "zucchini, sliced"),
        ("1", "", "red bell pepper, chopped"), ("1", "", "yellow bell pepper"),
        ("2", "", "tomatoes, chopped"), ("3", "tbsp", "olive oil"),
        ("2", "cloves", "garlic"), ("1", "tbsp", "herbs de Provence"),
    ],
    "sheet pan chicken shawarma": [
        ("4", "", "chicken thighs"), ("1", "", "onion, sliced"),
        ("2", "tbsp", "shawarma spice blend"), ("2", "tbsp", "olive oil"),
        ("4", "", "pita breads"), ("1/4", "cup", "tahini sauce"),
        ("1/4", "cup", "pickled turnips"),
    ],
    "sheet pan jerk chicken": [
        ("4", "", "chicken thighs"), ("2", "", "sweet potatoes, cubed"),
        ("1", "", "red onion, quartered"), ("3", "tbsp", "jerk seasoning"),
        ("2", "tbsp", "olive oil"), ("1", "tbsp", "lime juice"),
    ],
    "sheet pan peruvian chicken": [
        ("4", "", "chicken thighs"), ("3", "", "potatoes, quartered"),
        ("2", "tbsp", "aji amarillo paste"), ("2", "tbsp", "olive oil"),
        ("1", "tbsp", "cumin"), ("1", "tbsp", "lime juice"),
        ("1/4", "cup", "cilantro, chopped"),
    ],

    # ── INSTANT POT ──
    "instant pot chicken and rice": [
        ("4", "", "chicken thighs"), ("1.5", "cups", "long-grain rice"),
        ("2", "cups", "chicken stock"), ("1", "", "onion, diced"),
        ("2", "cloves", "garlic"), ("1", "tbsp", "olive oil"),
        ("1", "tsp", "dried thyme"),
    ],
    "instant pot risotto": [
        ("1.5", "cups", "arborio rice"), ("4", "cups", "chicken stock"),
        ("1", "cup", "parmesan, grated"), ("1", "", "onion, diced"),
        ("2", "tbsp", "unsalted butter"), ("1/2", "cup", "white wine"),
    ],
    "instant pot butter chicken": [
        ("500", "g", "chicken thighs"), ("1", "cup", "tomato puree"),
        ("1/2", "cup", "heavy cream"), ("2", "tbsp", "unsalted butter"),
        ("1", "tbsp", "garam masala"), ("1", "", "onion, diced"),
        ("2", "cloves", "garlic"), ("1", "tbsp", "ginger, grated"),
    ],
    "instant pot chili": [
        ("500", "g", "ground beef"), ("1", "can", "kidney beans"),
        ("1", "can", "crushed tomatoes"), ("1", "", "onion, diced"),
        ("2", "tbsp", "chili powder"), ("1", "tsp", "cumin"),
        ("2", "cloves", "garlic"),
    ],
    "instant pot japanese curry": [
        ("400", "g", "chicken thigh, cubed"), ("3", "", "potatoes, cubed"),
        ("2", "", "carrots, sliced"), ("1", "", "onion, sliced"),
        ("4", "cubes", "Japanese curry roux"), ("2", "cups", "water"),
    ],
    "instant pot lentil dal": [
        ("1.5", "cups", "red lentils"), ("1", "can", "crushed tomatoes"),
        ("1", "", "onion, diced"), ("2", "cloves", "garlic"),
        ("1", "tbsp", "ginger, grated"), ("1", "tbsp", "garam masala"),
        ("1", "tsp", "turmeric"), ("2", "cups", "water"),
    ],
    "instant pot chicken pho": [
        ("200", "g", "rice noodles"), ("2", "", "chicken breasts"),
        ("6", "cups", "chicken stock"), ("2", "", "star anise"),
        ("1", "stick", "cinnamon"), ("2", "tbsp", "fish sauce"),
        ("1/4", "cup", "fresh herbs"),
    ],
    "instant pot osso buco": [
        ("4", "", "veal shanks"), ("1", "can", "crushed tomatoes"),
        ("1", "cup", "white wine"), ("2", "", "carrots, diced"),
        ("1", "", "onion, diced"), ("2", "cups", "beef stock"),
        ("2", "cloves", "garlic"), ("1", "tbsp", "olive oil"),
    ],
    "instant pot coq au vin": [
        ("4", "", "chicken thighs"), ("2", "cups", "red wine"),
        ("200", "g", "bacon lardons"), ("200", "g", "mushrooms"),
        ("1", "cup", "pearl onions"), ("2", "cups", "chicken stock"),
        ("2", "cloves", "garlic"), ("1", "tbsp", "tomato paste"),
    ],
    "instant pot doro wat": [
        ("4", "", "chicken drumsticks"), ("3", "", "onions, finely diced"),
        ("2", "tbsp", "berbere spice"), ("2", "tbsp", "niter kibbeh"),
        ("4", "", "hard-boiled eggs"), ("2", "cloves", "garlic"),
        ("1", "tbsp", "ginger, grated"),
    ],

    # ── SLOW COOKER ──
    "slow cooker beef stew": [
        ("700", "g", "beef chuck, cubed"), ("3", "", "potatoes, cubed"),
        ("2", "", "carrots, sliced"), ("1", "", "onion, diced"),
        ("3", "cups", "beef stock"), ("2", "tbsp", "tomato paste"),
        ("1", "tbsp", "Worcestershire sauce"), ("1", "tsp", "dried thyme"),
    ],
    "slow cooker pot roast": [
        ("1.5", "kg", "beef chuck roast"), ("3", "", "potatoes, quartered"),
        ("3", "", "carrots, chunked"), ("1", "", "onion, quartered"),
        ("2", "cups", "beef stock"), ("2", "tbsp", "tomato paste"),
        ("1", "tbsp", "Worcestershire sauce"),
    ],
    "slow cooker short ribs": [
        ("1", "kg", "beef short ribs"), ("2", "cups", "beef stock"),
        ("1", "cup", "red wine"), ("1", "", "onion, diced"),
        ("2", "", "carrots, diced"), ("2", "tbsp", "tomato paste"),
        ("2", "cloves", "garlic"), ("1", "sprig", "fresh thyme"),
    ],
    "slow cooker moroccan tagine": [
        ("500", "g", "lamb shoulder, cubed"), ("1", "can", "chickpeas"),
        ("1/2", "cup", "dried apricots"), ("1", "", "onion, diced"),
        ("1", "can", "crushed tomatoes"), ("2", "tsp", "ras el hanout"),
        ("2", "cups", "chicken stock"), ("2", "tbsp", "honey"),
    ],
    "slow cooker carnitas": [
        ("1.5", "kg", "pork shoulder"), ("1", "", "onion, quartered"),
        ("4", "cloves", "garlic"), ("1", "", "orange, juiced"),
        ("2", "tbsp", "cumin"), ("1", "tbsp", "dried oregano"),
        ("2", "tsp", "chili powder"), ("1", "tsp", "salt"),
    ],
    "slow cooker korean short ribs": [
        ("1", "kg", "beef short ribs"), ("1/4", "cup", "soy sauce"),
        ("2", "tbsp", "gochujang"), ("2", "tbsp", "brown sugar"),
        ("1", "tbsp", "sesame oil"), ("3", "cloves", "garlic"),
        ("1", "tbsp", "ginger, grated"), ("1", "", "Asian pear, grated"),
    ],
    "slow cooker beef bourguignon": [
        ("700", "g", "beef chuck, cubed"), ("2", "cups", "red wine"),
        ("200", "g", "bacon lardons"), ("200", "g", "mushrooms"),
        ("1", "cup", "pearl onions"), ("2", "cups", "beef stock"),
        ("2", "tbsp", "tomato paste"), ("1", "tbsp", "fresh thyme"),
    ],
    "slow cooker vietnamese beef": [
        ("500", "g", "beef chuck, cubed"), ("2", "stalks", "lemongrass"),
        ("2", "tbsp", "fish sauce"), ("1", "can", "coconut milk"),
        ("1", "tbsp", "curry powder"), ("2", "cloves", "garlic"),
        ("1", "", "onion, diced"), ("1/4", "cup", "fresh basil"),
    ],
    "slow cooker feijoada": [
        ("300", "g", "black beans, soaked"), ("200", "g", "pork shoulder"),
        ("200", "g", "smoked sausage"), ("100", "g", "dried beef"),
        ("1", "", "onion, diced"), ("3", "cloves", "garlic"),
        ("2", "", "bay leaves"), ("4", "cups", "water"),
    ],

    # ── COCKTAILS ──
    "margarita": [
        ("2", "oz", "tequila"), ("1", "oz", "lime juice"),
        ("1", "oz", "triple sec"), ("1", "tsp", "salt for rim"),
        ("1", "cup", "crushed ice"),
    ],
    "jalapeno margarita": [
        ("2", "oz", "tequila"), ("1", "oz", "lime juice"),
        ("1", "oz", "triple sec"), ("3", "slices", "fresh jalapeno"),
        ("1", "tsp", "agave nectar"), ("1", "cup", "crushed ice"),
    ],
    "paloma": [
        ("2", "oz", "tequila"), ("4", "oz", "grapefruit soda"),
        ("1/2", "oz", "lime juice"), ("1", "pinch", "salt"),
        ("1", "cup", "crushed ice"),
    ],
    "mojito": [
        ("2", "oz", "white rum"), ("1", "oz", "lime juice"),
        ("2", "tsp", "granulated sugar"), ("6", "leaves", "fresh mint"),
        ("4", "oz", "soda water"), ("1", "cup", "crushed ice"),
    ],
    "old fashioned": [
        ("2", "oz", "bourbon"), ("1", "tsp", "simple syrup"),
        ("2", "dashes", "Angostura bitters"), ("1", "strip", "orange peel"),
        ("1", "", "maraschino cherry"),
    ],
    "negroni": [
        ("1", "oz", "gin"), ("1", "oz", "Campari"),
        ("1", "oz", "sweet vermouth"), ("1", "strip", "orange peel"),
        ("1", "cup", "ice"),
    ],
    "aperol spritz": [
        ("3", "oz", "prosecco"), ("2", "oz", "Aperol"),
        ("1", "oz", "soda water"), ("1", "slice", "orange"),
        ("1", "cup", "ice"),
    ],
    "brunch aperol spritz": [
        ("3", "oz", "prosecco"), ("2", "oz", "Aperol"),
        ("1", "oz", "soda water"), ("1", "slice", "blood orange"),
        ("1", "cup", "ice"), ("1", "sprig", "fresh rosemary"),
    ],
    "pisco sour": [
        ("2", "oz", "pisco"), ("1", "oz", "lime juice"),
        ("3/4", "oz", "simple syrup"), ("1", "", "egg white"),
        ("2", "dashes", "Angostura bitters"), ("1", "cup", "ice"),
    ],
    "caipirinha": [
        ("2", "oz", "cachaca"), ("1", "", "lime, quartered"),
        ("2", "tsp", "granulated sugar"), ("1", "cup", "crushed ice"),
    ],
    "french 75": [
        ("1.5", "oz", "gin"), ("3/4", "oz", "lemon juice"),
        ("1/2", "oz", "simple syrup"), ("3", "oz", "champagne"),
        ("1", "strip", "lemon peel"),
    ],
    "bellini": [
        ("4", "oz", "prosecco"), ("2", "oz", "white peach puree"),
    ],
    "sangria": [
        ("1", "bottle", "red wine"), ("1/4", "cup", "brandy"),
        ("2", "tbsp", "granulated sugar"), ("1", "", "orange, sliced"),
        ("1", "", "lemon, sliced"), ("1", "", "apple, diced"),
        ("1", "cup", "soda water"),
    ],
    "bloody mary": [
        ("2", "oz", "vodka"), ("4", "oz", "tomato juice"),
        ("1/2", "oz", "lemon juice"), ("1", "tsp", "Worcestershire sauce"),
        ("1", "dash", "Tabasco"), ("1", "stalk", "celery"),
        ("1", "pinch", "salt and pepper"),
    ],

    # ── NON-ALCOHOLIC DRINKS ──
    "blueberry protein smoothie": [
        ("1", "cup", "blueberries"), ("1", "scoop", "vanilla protein powder"),
        ("1", "cup", "almond milk"), ("1/2", "", "banana"),
        ("1", "tbsp", "almond butter"), ("1/2", "cup", "ice"),
    ],
    "green spinach smoothie": [
        ("2", "cups", "fresh spinach"), ("1", "", "banana"),
        ("1/2", "cup", "pineapple chunks"), ("1", "cup", "almond milk"),
        ("1", "tbsp", "honey"), ("1/2", "cup", "ice"),
    ],
    "mango coconut smoothie": [
        ("1", "cup", "mango chunks"), ("1", "cup", "coconut milk"),
        ("1/2", "", "banana"), ("1", "tbsp", "lime juice"),
        ("1", "tbsp", "honey"), ("1/2", "cup", "ice"),
    ],
    "strawberry lemonade": [
        ("1", "cup", "fresh strawberries"), ("3/4", "cup", "fresh lemon juice"),
        ("1/2", "cup", "granulated sugar"), ("4", "cups", "cold water"),
        ("1", "cup", "ice"),
    ],
    "lavender lemonade": [
        ("3/4", "cup", "fresh lemon juice"), ("1/2", "cup", "lavender simple syrup"),
        ("4", "cups", "cold water"), ("1", "tbsp", "dried lavender"),
        ("1", "cup", "ice"),
    ],
    "cucumber mint cooler": [
        ("1", "", "cucumber, sliced"), ("6", "leaves", "fresh mint"),
        ("2", "tbsp", "lime juice"), ("1", "tbsp", "honey"),
        ("4", "cups", "sparkling water"), ("1", "cup", "ice"),
    ],
    "ginger fizz": [
        ("2", "tbsp", "fresh ginger juice"), ("1", "tbsp", "honey"),
        ("1", "tbsp", "lemon juice"), ("4", "cups", "sparkling water"),
        ("1", "cup", "ice"),
    ],
    "hibiscus iced tea": [
        ("2", "tbsp", "dried hibiscus flowers"), ("4", "cups", "boiling water"),
        ("3", "tbsp", "granulated sugar"), ("1", "tbsp", "lime juice"),
        ("1", "cup", "ice"),
    ],
    "pomegranate spritzer": [
        ("1", "cup", "pomegranate juice"), ("3", "cups", "sparkling water"),
        ("2", "tbsp", "honey"), ("1", "tbsp", "lime juice"),
        ("1/4", "cup", "pomegranate seeds"), ("1", "cup", "ice"),
    ],
    "pineapple tepache": [
        ("1", "", "pineapple peel and core"), ("1", "cup", "piloncillo or brown sugar"),
        ("6", "cups", "water"), ("1", "stick", "cinnamon"),
        ("3", "", "whole cloves"),
    ],
    "horchata": [
        ("1", "cup", "long-grain rice, soaked"), ("4", "cups", "water"),
        ("1/2", "cup", "granulated sugar"), ("1", "stick", "cinnamon"),
        ("1", "tsp", "vanilla extract"), ("1", "cup", "ice"),
    ],
    "chai latte": [
        ("2", "cups", "whole milk"), ("2", "", "black tea bags"),
        ("4", "", "cardamom pods"), ("2", "", "whole cloves"),
        ("1", "stick", "cinnamon"), ("2", "tbsp", "honey"),
        ("1", "slice", "ginger"),
    ],
    "matcha latte": [
        ("2", "tsp", "matcha powder"), ("1", "cup", "whole milk"),
        ("1/2", "cup", "hot water"), ("1", "tbsp", "honey"),
    ],
    "turmeric golden milk": [
        ("2", "cups", "whole milk"), ("1", "tsp", "turmeric powder"),
        ("1/2", "tsp", "ground cinnamon"), ("1", "tbsp", "honey"),
        ("1", "pinch", "black pepper"), ("1/2", "tsp", "ginger powder"),
    ],
    "thai iced tea": [
        ("2", "tbsp", "Thai tea mix"), ("2", "cups", "boiling water"),
        ("3", "tbsp", "condensed milk"), ("1", "cup", "ice"),
    ],
    "vietnamese iced coffee": [
        ("2", "tbsp", "Vietnamese ground coffee"), ("2", "tbsp", "condensed milk"),
        ("1", "cup", "hot water"), ("1", "cup", "ice"),
    ],
    "moroccan mint tea": [
        ("2", "tbsp", "Chinese gunpowder green tea"), ("4", "cups", "boiling water"),
        ("1/4", "cup", "fresh mint"), ("3", "tbsp", "granulated sugar"),
    ],
    "hot chocolate": [
        ("2", "cups", "whole milk"), ("3", "tbsp", "cocoa powder"),
        ("2", "tbsp", "granulated sugar"), ("1/4", "cup", "whipped cream"),
        ("1", "pinch", "salt"),
    ],
    "white hot chocolate": [
        ("2", "cups", "whole milk"), ("100", "g", "white chocolate, chopped"),
        ("1/4", "cup", "whipped cream"), ("1", "tsp", "vanilla extract"),
    ],
    "cioccolata calda": [
        ("2", "cups", "whole milk"), ("100", "g", "dark chocolate, chopped"),
        ("1", "tbsp", "cornstarch"), ("2", "tbsp", "granulated sugar"),
        ("1/4", "cup", "whipped cream"),
    ],
    "spicy mexican hot chocolate": [
        ("2", "cups", "whole milk"), ("90", "g", "Mexican chocolate"),
        ("1/4", "tsp", "cayenne pepper"), ("1/2", "tsp", "ground cinnamon"),
        ("1/4", "cup", "whipped cream"),
    ],
    "caramel macchiato": [
        ("2", "shots", "espresso"), ("1", "cup", "steamed milk"),
        ("2", "tbsp", "vanilla syrup"), ("2", "tbsp", "caramel sauce"),
    ],

    # ── SNACKS / KIDS ──
    "popcorn chicken": [
        ("500", "g", "chicken breast, cubed"), ("1", "cup", "all-purpose flour"),
        ("2", "", "large eggs, beaten"), ("1", "cup", "panko breadcrumbs"),
        ("1", "tsp", "garlic powder"), ("3", "cups", "vegetable oil for frying"),
    ],
    "parmesan chicken tenders": [
        ("500", "g", "chicken tenderloins"), ("1/2", "cup", "parmesan, grated"),
        ("1", "cup", "panko breadcrumbs"), ("2", "", "large eggs, beaten"),
        ("1/2", "cup", "all-purpose flour"), ("2", "tbsp", "olive oil"),
    ],
    "honey mustard chicken tenders": [
        ("500", "g", "chicken tenderloins"), ("1", "cup", "panko breadcrumbs"),
        ("2", "", "large eggs, beaten"), ("3", "tbsp", "honey"),
        ("2", "tbsp", "dijon mustard"), ("2", "tbsp", "olive oil"),
    ],
    "chicken drumstick lollipops": [
        ("8", "", "chicken drumsticks"), ("2", "tbsp", "soy sauce"),
        ("1", "tbsp", "honey"), ("1", "tbsp", "sesame oil"),
        ("1", "tsp", "garlic powder"), ("1", "tsp", "ground ginger"),
    ],
    "dino chicken nuggets": [
        ("500", "g", "chicken breast, ground"), ("1", "cup", "breadcrumbs"),
        ("1", "", "large egg"), ("1", "tsp", "garlic powder"),
        ("1", "tsp", "onion powder"), ("2", "tbsp", "olive oil"),
    ],
    "mini corn dogs": [
        ("8", "", "hot dogs, halved"), ("1", "cup", "cornmeal"),
        ("1", "cup", "all-purpose flour"), ("1", "", "large egg"),
        ("3/4", "cup", "buttermilk"), ("3", "cups", "vegetable oil for frying"),
    ],
    "bagel bite pizzas": [
        ("6", "", "mini bagels, halved"), ("1/2", "cup", "pizza sauce"),
        ("1", "cup", "mozzarella, shredded"), ("1/4", "cup", "pepperoni slices"),
    ],
    "pita pocket pizzas": [
        ("4", "", "pita breads"), ("1/2", "cup", "pizza sauce"),
        ("1", "cup", "mozzarella, shredded"), ("1/4", "cup", "diced vegetables"),
    ],
    "tortilla pizzas": [
        ("4", "", "flour tortillas"), ("1/2", "cup", "pizza sauce"),
        ("1", "cup", "mozzarella, shredded"), ("1/4", "cup", "toppings of choice"),
    ],
    "grilled cheese dippers": [
        ("4", "slices", "white bread"), ("4", "slices", "cheddar cheese"),
        ("2", "tbsp", "unsalted butter"), ("1/2", "cup", "tomato soup for dipping"),
    ],
    "mac and cheese cups": [
        ("200", "g", "elbow macaroni"), ("1", "cup", "cheddar, shredded"),
        ("1/2", "cup", "whole milk"), ("1", "", "large egg"),
        ("1", "tbsp", "unsalted butter"), ("1/4", "cup", "breadcrumbs"),
    ],
    "cheesy quesadillas": [
        ("4", "", "flour tortillas"), ("1.5", "cups", "Mexican cheese blend"),
        ("1/4", "cup", "black beans"), ("1/4", "cup", "corn kernels"),
        ("1", "tbsp", "vegetable oil"),
    ],
    "sloppy joe sliders": [
        ("300", "g", "ground beef"), ("1/2", "cup", "ketchup"),
        ("1", "tbsp", "Worcestershire sauce"), ("1", "", "onion, diced"),
        ("6", "", "slider buns"), ("1", "tbsp", "brown sugar"),
    ],
    "alphabet soup": [
        ("1", "cup", "alphabet pasta"), ("4", "cups", "chicken stock"),
        ("1", "", "carrot, diced"), ("1", "stalk", "celery, diced"),
        ("1", "cup", "crushed tomatoes"), ("1", "tbsp", "olive oil"),
    ],
    "tater tot casserole": [
        ("1", "lb", "tater tots"), ("300", "g", "ground beef, cooked"),
        ("1", "can", "cream of mushroom soup"), ("1", "cup", "cheddar, shredded"),
        ("1/2", "cup", "sour cream"),
    ],
    "cheesy rice bake": [
        ("2", "cups", "cooked rice"), ("1", "cup", "broccoli florets"),
        ("1.5", "cups", "cheddar, shredded"), ("1/2", "cup", "whole milk"),
        ("1", "", "large egg"), ("1", "pinch", "salt"),
    ],
    "fruit pizza": [
        ("1", "tube", "sugar cookie dough"), ("8", "oz", "cream cheese"),
        ("1/4", "cup", "powdered sugar"), ("2", "cups", "mixed fresh fruit"),
        ("2", "tbsp", "apricot jam for glaze"),
    ],
    "apple nachos": [
        ("2", "", "large apples, sliced"), ("2", "tbsp", "peanut butter, drizzled"),
        ("1", "tbsp", "honey"), ("2", "tbsp", "mini chocolate chips"),
        ("2", "tbsp", "granola"),
    ],
    "apple peanut butter wraps": [
        ("2", "", "flour tortillas"), ("2", "tbsp", "peanut butter"),
        ("1", "", "apple, sliced"), ("1", "tbsp", "honey"),
        ("1", "pinch", "ground cinnamon"),
    ],
    "pb and j pinwheels": [
        ("2", "", "flour tortillas"), ("2", "tbsp", "peanut butter"),
        ("2", "tbsp", "strawberry jam"), ("1", "", "banana, sliced"),
    ],
    "nut butter banana boats": [
        ("2", "", "bananas"), ("2", "tbsp", "almond butter"),
        ("1", "tbsp", "mini chocolate chips"), ("1", "tbsp", "granola"),
        ("1", "tbsp", "honey"),
    ],

    # ── SNACKS / POPCORN / ENERGY BALLS ──
    "kettle corn": [
        ("1/3", "cup", "popcorn kernels"), ("2", "tbsp", "vegetable oil"),
        ("2", "tbsp", "granulated sugar"), ("1", "pinch", "salt"),
    ],
    "chili lime popcorn": [
        ("1/3", "cup", "popcorn kernels"), ("2", "tbsp", "unsalted butter, melted"),
        ("1", "tbsp", "chili powder"), ("1", "tbsp", "lime juice"),
        ("1", "pinch", "salt"),
    ],
    "furikake popcorn": [
        ("1/3", "cup", "popcorn kernels"), ("2", "tbsp", "unsalted butter, melted"),
        ("2", "tbsp", "furikake seasoning"), ("1", "tsp", "soy sauce"),
    ],
    "parmesan herb popcorn": [
        ("1/3", "cup", "popcorn kernels"), ("2", "tbsp", "unsalted butter, melted"),
        ("2", "tbsp", "parmesan, grated"), ("1", "tsp", "Italian herbs"),
    ],
    "roasted spiced chickpeas": [
        ("1", "can", "chickpeas, drained"), ("2", "tbsp", "olive oil"),
        ("1", "tsp", "cumin"), ("1", "tsp", "smoked paprika"),
        ("1", "pinch", "salt"),
    ],
    "cinnamon sugar tortilla chips": [
        ("4", "", "flour tortillas"), ("2", "tbsp", "unsalted butter, melted"),
        ("2", "tbsp", "granulated sugar"), ("1", "tsp", "ground cinnamon"),
    ],
    "chocolate almond trail mix": [
        ("1", "cup", "almonds"), ("1/2", "cup", "dark chocolate chips"),
        ("1/2", "cup", "dried cranberries"), ("1/4", "cup", "coconut flakes"),
    ],
    "tropical trail mix": [
        ("1", "cup", "macadamia nuts"), ("1/2", "cup", "dried mango"),
        ("1/2", "cup", "coconut chips"), ("1/4", "cup", "dried pineapple"),
    ],
    "cashew cardamom energy balls": [
        ("1", "cup", "cashews"), ("1/2", "cup", "medjool dates"),
        ("2", "tbsp", "coconut flakes"), ("1/2", "tsp", "ground cardamom"),
        ("1", "pinch", "salt"),
    ],
    "coconut date energy balls": [
        ("1", "cup", "medjool dates"), ("1/2", "cup", "shredded coconut"),
        ("1/4", "cup", "oats"), ("1", "tbsp", "coconut oil"),
        ("1", "pinch", "salt"),
    ],
    "peanut butter chocolate energy balls": [
        ("1", "cup", "oats"), ("1/2", "cup", "peanut butter"),
        ("1/4", "cup", "honey"), ("2", "tbsp", "cocoa powder"),
        ("1/4", "cup", "dark chocolate chips"),
    ],

    # ── PASTA ──
    "cheesy bowtie pasta": [
        ("300", "g", "farfalle pasta"), ("1.5", "cups", "cheddar, shredded"),
        ("1", "cup", "whole milk"), ("2", "tbsp", "unsalted butter"),
        ("1/2", "cup", "peas"), ("1", "pinch", "salt"),
    ],
    "pizza pasta bake": [
        ("300", "g", "penne"), ("1.5", "cups", "marinara sauce"),
        ("1", "cup", "mozzarella, shredded"), ("1/4", "cup", "pepperoni"),
        ("1/4", "cup", "parmesan, grated"), ("1", "tsp", "Italian seasoning"),
    ],
    "three cheese baked ziti": [
        ("400", "g", "ziti pasta"), ("2", "cups", "marinara sauce"),
        ("1", "cup", "ricotta cheese"), ("1", "cup", "mozzarella, shredded"),
        ("1/2", "cup", "parmesan, grated"), ("1", "", "large egg"),
        ("1/4", "cup", "fresh basil"),
    ],
    "broccoli cheddar mac": [
        ("300", "g", "elbow macaroni"), ("2", "cups", "cheddar, shredded"),
        ("2", "cups", "broccoli florets"), ("1.5", "cups", "whole milk"),
        ("2", "tbsp", "unsalted butter"), ("2", "tbsp", "all-purpose flour"),
    ],

    # ── MISCELLANEOUS ──
    "italian party meatballs": [
        ("500", "g", "ground beef and pork"), ("1/2", "cup", "breadcrumbs"),
        ("1", "", "large egg"), ("1/4", "cup", "parmesan, grated"),
        ("2", "cups", "marinara sauce"), ("2", "cloves", "garlic"),
        ("1", "tbsp", "Italian seasoning"),
    ],
    "korean bbq meatballs": [
        ("500", "g", "ground beef"), ("2", "tbsp", "soy sauce"),
        ("1", "tbsp", "gochujang"), ("1", "tbsp", "sesame oil"),
        ("1/4", "cup", "breadcrumbs"), ("2", "", "scallions, sliced"),
        ("1", "tbsp", "sesame seeds"),
    ],
    "pork gyoza": [
        ("200", "g", "ground pork"), ("1", "cup", "napa cabbage, minced"),
        ("2", "tbsp", "soy sauce"), ("1", "tbsp", "sesame oil"),
        ("1", "tbsp", "ginger, grated"), ("30", "", "gyoza wrappers"),
        ("2", "tbsp", "vegetable oil"),
    ],
    "korean mandu": [
        ("200", "g", "ground pork"), ("1", "cup", "tofu, crumbled"),
        ("1", "cup", "kimchi, chopped"), ("2", "tbsp", "soy sauce"),
        ("1", "tbsp", "sesame oil"), ("30", "", "dumpling wrappers"),
    ],
    "steamed pork bao": [
        ("200", "g", "pork belly, braised and chopped"), ("2", "cups", "all-purpose flour"),
        ("1", "tsp", "active dry yeast"), ("1/2", "cup", "warm water"),
        ("2", "tbsp", "hoisin sauce"), ("1", "tbsp", "soy sauce"),
        ("2", "tbsp", "granulated sugar"),
    ],
    "banh bao": [
        ("200", "g", "ground pork"), ("2", "", "hard-boiled eggs, halved"),
        ("2", "cups", "all-purpose flour"), ("1", "tsp", "active dry yeast"),
        ("1/2", "cup", "warm water"), ("1", "tbsp", "soy sauce"),
        ("1", "tbsp", "fish sauce"),
    ],
    "chorizo empanadas": [
        ("200", "g", "chorizo, crumbled"), ("1", "cup", "potatoes, diced and cooked"),
        ("2", "cups", "all-purpose flour"), ("1/3", "cup", "unsalted butter"),
        ("1", "", "large egg"), ("1/4", "cup", "cold water"),
        ("1", "pinch", "smoked paprika"),
    ],
    "air fryer tandoori chicken": [
        ("4", "", "chicken thighs"), ("1/2", "cup", "yogurt"),
        ("2", "tbsp", "tandoori paste"), ("1", "tbsp", "lemon juice"),
        ("1", "tsp", "garam masala"), ("1", "pinch", "salt"),
    ],
    "air fryer lemon pepper chicken": [
        ("4", "", "chicken thighs"), ("2", "tbsp", "olive oil"),
        ("1", "tbsp", "lemon pepper seasoning"), ("1", "tbsp", "lemon juice"),
        ("1", "tsp", "garlic powder"), ("1", "pinch", "salt"),
    ],
    "air fryer korean wings": [
        ("1", "kg", "chicken wings"), ("2", "tbsp", "gochujang"),
        ("1", "tbsp", "soy sauce"), ("1", "tbsp", "honey"),
        ("1", "tbsp", "sesame oil"), ("1", "tbsp", "sesame seeds"),
    ],
    "sausage gravy biscuits": [
        ("200", "g", "pork sausage"), ("2", "tbsp", "all-purpose flour"),
        ("2", "cups", "whole milk"), ("4", "", "biscuits"),
        ("1", "pinch", "salt and pepper"),
    ],
    "ham and gruyere puffs": [
        ("1", "sheet", "puff pastry"), ("100", "g", "ham, diced"),
        ("3/4", "cup", "gruyere, shredded"), ("1", "", "large egg, beaten"),
        ("1", "tsp", "dijon mustard"),
    ],
    "spinach feta phyllo triangles": [
        ("200", "g", "spinach, chopped"), ("150", "g", "feta, crumbled"),
        ("8", "sheets", "phyllo dough"), ("2", "tbsp", "olive oil"),
        ("1", "", "large egg"), ("1/4", "tsp", "nutmeg"),
    ],
    "prosciutto parmesan tart": [
        ("1", "sheet", "puff pastry"), ("6", "slices", "prosciutto"),
        ("1/2", "cup", "parmesan, grated"), ("1", "", "large egg, beaten"),
        ("2", "tbsp", "dijon mustard"), ("1", "tbsp", "fresh rosemary"),
    ],
    "tomato tart": [
        ("1", "sheet", "puff pastry"), ("4", "", "heirloom tomatoes, sliced"),
        ("1/2", "cup", "ricotta cheese"), ("2", "tbsp", "olive oil"),
        ("1", "tbsp", "dijon mustard"), ("6", "leaves", "fresh basil"),
    ],
    "mushroom puff pastry tart": [
        ("1", "sheet", "puff pastry"), ("300", "g", "mixed mushrooms, sliced"),
        ("1/2", "cup", "gruyere, shredded"), ("1", "", "large egg, beaten"),
        ("2", "cloves", "garlic"), ("1", "tbsp", "fresh thyme"),
        ("1", "tbsp", "unsalted butter"),
    ],
    "savory galette": [
        ("1", "sheet", "pie dough"), ("2", "cups", "assorted vegetables"),
        ("1/2", "cup", "goat cheese"), ("1", "", "large egg, beaten"),
        ("2", "tbsp", "olive oil"), ("1", "tbsp", "fresh herbs"),
    ],
    "chickpea shakshuka": [
        ("1", "can", "chickpeas, drained"), ("1", "can", "crushed tomatoes"),
        ("4", "", "large eggs"), ("1", "", "onion, diced"),
        ("2", "cloves", "garlic"), ("1", "tsp", "cumin"),
        ("1", "tsp", "smoked paprika"), ("2", "tbsp", "olive oil"),
    ],
    "green shakshuka": [
        ("4", "", "large eggs"), ("2", "cups", "spinach"),
        ("1", "cup", "green salsa verde"), ("1/2", "cup", "feta, crumbled"),
        ("1", "", "leek, sliced"), ("2", "tbsp", "olive oil"),
        ("1/4", "cup", "fresh herbs"),
    ],
    "menemen": [
        ("4", "", "large eggs"), ("2", "", "tomatoes, diced"),
        ("2", "", "green peppers, diced"), ("1", "", "onion, diced"),
        ("1", "tbsp", "unsalted butter"), ("1", "tsp", "red pepper flakes"),
        ("1", "pinch", "salt"),
    ],
    "mediterranean baked eggs": [
        ("4", "", "large eggs"), ("1", "can", "crushed tomatoes"),
        ("1/2", "cup", "feta, crumbled"), ("1/4", "cup", "kalamata olives"),
        ("1", "", "red onion, sliced"), ("2", "tbsp", "olive oil"),
        ("1", "tsp", "dried oregano"),
    ],
    "french baked eggs en cocotte": [
        ("4", "", "large eggs"), ("1/4", "cup", "heavy cream"),
        ("2", "tbsp", "gruyere, shredded"), ("1", "tbsp", "chives, chopped"),
        ("1", "tbsp", "unsalted butter"), ("1", "pinch", "nutmeg"),
    ],
    "california eggs benedict": [
        ("2", "", "English muffins, halved"), ("4", "", "large eggs"),
        ("1", "", "avocado, sliced"), ("4", "slices", "smoked salmon"),
        ("3", "tbsp", "unsalted butter"), ("2", "", "egg yolks"),
        ("1", "tbsp", "lemon juice"),
    ],
    "japanese cotton cheesecake": [
        ("250", "g", "cream cheese"), ("6", "", "large eggs, separated"),
        ("80", "g", "granulated sugar"), ("60", "g", "unsalted butter"),
        ("1/4", "cup", "whole milk"), ("1/3", "cup", "cornstarch"),
        ("1", "tsp", "vanilla extract"),
    ],
    "migas": [
        ("4", "", "large eggs, scrambled"), ("4", "", "corn tortillas, torn"),
        ("1/2", "cup", "salsa"), ("1/4", "cup", "cheddar, shredded"),
        ("1", "tbsp", "vegetable oil"), ("1/4", "cup", "cilantro"),
    ],
    # ── Special-character name matches ──
    "asparagus gruyère frittata": [
        ("8", "", "large eggs"), ("1", "bunch", "asparagus, trimmed and cut"),
        ("3/4", "cup", "gruyère cheese, shredded"), ("1", "tbsp", "olive oil"),
        ("1", "pinch", "salt and pepper"),
    ],
    "bánh bao": [
        ("200", "g", "ground pork"), ("2", "", "hard-boiled eggs, halved"),
        ("2", "cups", "all-purpose flour"), ("1", "tsp", "active dry yeast"),
        ("1/2", "cup", "warm water"), ("1", "tbsp", "soy sauce"),
        ("1", "tbsp", "fish sauce"),
    ],
    "canelés de bordeaux": [
        ("1", "cup", "whole milk"), ("2", "", "egg yolks"), ("1", "", "egg white"),
        ("1/2", "cup", "granulated sugar"), ("1/2", "cup", "all-purpose flour"),
        ("1", "tbsp", "rum"), ("1", "tbsp", "vanilla extract"),
        ("1", "tbsp", "unsalted butter"),
    ],
    "crème brûlée": [
        ("2", "cups", "heavy cream"), ("5", "", "egg yolks"),
        ("1/3", "cup", "granulated sugar"), ("1", "tsp", "vanilla extract"),
        ("2", "tbsp", "sugar for topping"),
    ],
    "gougères": [
        ("1/2", "cup", "water"), ("4", "tbsp", "unsalted butter"),
        ("1/2", "cup", "all-purpose flour"), ("2", "", "large eggs"),
        ("3/4", "cup", "gruyère cheese, shredded"), ("1", "pinch", "salt"),
    ],
    "doro wat": [
        ("4", "", "chicken drumsticks"), ("3", "", "onions, finely diced"),
        ("2", "tbsp", "berbere spice"), ("2", "tbsp", "niter kibbeh"),
        ("4", "", "hard-boiled eggs"), ("2", "cloves", "garlic"),
        ("1", "tbsp", "ginger, grated"),
    ],
    "soufflé pancake": [
        ("2", "", "egg yolks"), ("3", "", "egg whites"),
        ("1/4", "cup", "all-purpose flour"), ("2", "tbsp", "whole milk"),
        ("2", "tbsp", "granulated sugar"), ("1/2", "tsp", "vanilla extract"),
        ("1/4", "tsp", "cream of tartar"),
    ],
    "künefe": [
        ("200", "g", "kataifi pastry"), ("200", "g", "mozzarella, shredded"),
        ("1/2", "cup", "unsalted butter, melted"), ("1/2", "cup", "simple syrup"),
        ("1", "tbsp", "rose water"), ("2", "tbsp", "crushed pistachios"),
    ],
    "niçoise salad": [
        ("4", "cups", "mixed greens"), ("1", "can", "tuna in olive oil"),
        ("4", "", "small potatoes, boiled and halved"), ("2", "", "hard-boiled eggs"),
        ("1/4", "cup", "niçoise olives"), ("1/4", "lb", "green beans, blanched"),
        ("2", "tbsp", "dijon vinaigrette"),
    ],
    "feijoada": [
        ("300", "g", "black beans, soaked"), ("200", "g", "pork shoulder"),
        ("200", "g", "smoked sausage"), ("100", "g", "dried beef"),
        ("1", "", "onion, diced"), ("3", "cloves", "garlic"),
        ("2", "", "bay leaves"), ("4", "cups", "water"),
    ],
    "bánh flan": [
        ("1", "can", "condensed milk"), ("4", "", "large eggs"),
        ("1.5", "cups", "whole milk"), ("1", "tsp", "vanilla extract"),
        ("1/3", "cup", "granulated sugar for caramel"),
        ("1", "tbsp", "strong brewed coffee"),
    ],
}

# ─────────────────────────────────────────────────────────────────────
#  NUTRITION TEMPLATES by dish category
# ─────────────────────────────────────────────────────────────────────
NUTRITION_TEMPLATES = {
    "salad": {"calories": 320, "protein": 28, "carbs": 15, "fat": 18},
    "bowl": {"calories": 480, "protein": 25, "carbs": 55, "fat": 16},
    "pasta": {"calories": 550, "protein": 22, "carbs": 65, "fat": 20},
    "soup": {"calories": 300, "protein": 18, "carbs": 28, "fat": 10},
    "stew": {"calories": 420, "protein": 32, "carbs": 25, "fat": 18},
    "ramen": {"calories": 520, "protein": 28, "carbs": 55, "fat": 20},
    "noodle": {"calories": 480, "protein": 22, "carbs": 52, "fat": 18},
    "cake": {"calories": 380, "protein": 5, "carbs": 52, "fat": 18},
    "pie": {"calories": 400, "protein": 6, "carbs": 48, "fat": 22},
    "cookie": {"calories": 320, "protein": 4, "carbs": 42, "fat": 16},
    "tart": {"calories": 360, "protein": 5, "carbs": 44, "fat": 18},
    "pudding": {"calories": 340, "protein": 6, "carbs": 50, "fat": 12},
    "custard": {"calories": 300, "protein": 8, "carbs": 38, "fat": 14},
    "gelato": {"calories": 280, "protein": 6, "carbs": 34, "fat": 14},
    "ice cream": {"calories": 280, "protein": 5, "carbs": 32, "fat": 16},
    "pancake": {"calories": 420, "protein": 12, "carbs": 52, "fat": 18},
    "waffle": {"calories": 440, "protein": 14, "carbs": 50, "fat": 20},
    "french toast": {"calories": 400, "protein": 14, "carbs": 44, "fat": 18},
    "dutch baby": {"calories": 360, "protein": 12, "carbs": 36, "fat": 18},
    "oatmeal": {"calories": 320, "protein": 10, "carbs": 48, "fat": 10},
    "overnight oats": {"calories": 340, "protein": 12, "carbs": 50, "fat": 10},
    "granola": {"calories": 380, "protein": 8, "carbs": 52, "fat": 16},
    "scramble": {"calories": 280, "protein": 20, "carbs": 4, "fat": 20},
    "omelet": {"calories": 300, "protein": 22, "carbs": 3, "fat": 22},
    "frittata": {"calories": 320, "protein": 24, "carbs": 6, "fat": 22},
    "quiche": {"calories": 380, "protein": 18, "carbs": 22, "fat": 26},
    "strata": {"calories": 400, "protein": 22, "carbs": 28, "fat": 22},
    "eggs benedict": {"calories": 420, "protein": 22, "carbs": 28, "fat": 26},
    "burrito": {"calories": 520, "protein": 28, "carbs": 48, "fat": 24},
    "dip": {"calories": 200, "protein": 6, "carbs": 8, "fat": 16},
    "toast": {"calories": 280, "protein": 8, "carbs": 28, "fat": 16},
    "bruschetta": {"calories": 220, "protein": 6, "carbs": 24, "fat": 12},
    "smoothie": {"calories": 250, "protein": 10, "carbs": 40, "fat": 5},
    "cocktail": {"calories": 180, "protein": 0, "carbs": 14, "fat": 0},
    "lemonade": {"calories": 120, "protein": 0, "carbs": 32, "fat": 0},
    "tea": {"calories": 100, "protein": 1, "carbs": 24, "fat": 0},
    "coffee": {"calories": 120, "protein": 3, "carbs": 16, "fat": 4},
    "latte": {"calories": 160, "protein": 6, "carbs": 20, "fat": 6},
    "hot chocolate": {"calories": 280, "protein": 8, "carbs": 36, "fat": 12},
    "spritz": {"calories": 160, "protein": 0, "carbs": 12, "fat": 0},
    "sheet pan": {"calories": 450, "protein": 35, "carbs": 25, "fat": 22},
    "instant pot": {"calories": 480, "protein": 32, "carbs": 35, "fat": 18},
    "slow cooker": {"calories": 500, "protein": 38, "carbs": 28, "fat": 22},
    "one pot": {"calories": 520, "protein": 24, "carbs": 58, "fat": 18},
    "meatball": {"calories": 380, "protein": 22, "carbs": 18, "fat": 24},
    "dumpling": {"calories": 350, "protein": 16, "carbs": 38, "fat": 14},
    "bao": {"calories": 340, "protein": 14, "carbs": 40, "fat": 12},
    "empanada": {"calories": 380, "protein": 14, "carbs": 34, "fat": 20},
    "gyoza": {"calories": 320, "protein": 14, "carbs": 34, "fat": 14},
    "air fryer": {"calories": 380, "protein": 32, "carbs": 8, "fat": 24},
    "fried": {"calories": 380, "protein": 8, "carbs": 42, "fat": 20},
    "energy ball": {"calories": 180, "protein": 5, "carbs": 22, "fat": 10},
    "trail mix": {"calories": 280, "protein": 6, "carbs": 28, "fat": 18},
    "popcorn": {"calories": 160, "protein": 3, "carbs": 20, "fat": 8},
    "snack": {"calories": 200, "protein": 4, "carbs": 24, "fat": 10},
    "candy": {"calories": 220, "protein": 2, "carbs": 36, "fat": 8},
    "congee": {"calories": 280, "protein": 16, "carbs": 36, "fat": 8},
    "porridge": {"calories": 280, "protein": 8, "carbs": 42, "fat": 8},
    "default": {"calories": 400, "protein": 18, "carbs": 35, "fat": 16},
}


def get_nutrition(recipe_name: str) -> dict:
    """Pick nutrition values based on recipe name keywords."""
    name_lower = recipe_name.lower()
    for key in [
        "eggs benedict", "french toast", "dutch baby", "overnight oats",
        "hot chocolate", "ice cream", "energy ball", "trail mix",
        "sheet pan", "instant pot", "slow cooker", "one pot", "air fryer",
        "salad", "bowl", "pasta", "soup", "stew", "ramen", "noodle",
        "cake", "pie", "cookie", "tart", "pudding", "custard", "gelato",
        "pancake", "waffle", "oatmeal", "granola", "scramble", "omelet",
        "frittata", "quiche", "strata", "burrito", "dip", "toast",
        "bruschetta", "smoothie", "cocktail", "lemonade", "tea", "coffee",
        "latte", "spritz", "meatball", "dumpling", "bao", "empanada",
        "gyoza", "fried", "popcorn", "candy", "congee", "porridge", "snack",
    ]:
        if key in name_lower:
            return dict(NUTRITION_TEMPLATES[key])
    return dict(NUTRITION_TEMPLATES["default"])


def find_template(recipe_name: str, cuisine: str) -> list[tuple] | None:
    """Find the best matching ingredient template for a recipe name."""
    name_lower = recipe_name.lower()
    sorted_keys = sorted(INGREDIENT_TEMPLATES.keys(), key=len, reverse=True)
    for key in sorted_keys:
        if key in name_lower:
            return INGREDIENT_TEMPLATES[key]
    return None


def make_ingredients(template: list[tuple]) -> list[dict]:
    """Convert (amount, unit, name) tuples to ingredient dicts."""
    return [{"amount": a, "unit": u, "name": n} for a, u, n in template]


def main():
    print(f"Loading {RECIPES_PATH}")
    with open(RECIPES_PATH) as f:
        recipes = json.load(f)

    # 1. Find duplicate ingredient groups
    ing_groups = defaultdict(list)
    for i, r in enumerate(recipes):
        key = tuple(sorted(ig["name"].lower().strip() for ig in r["ingredients"]))
        ing_groups[key].append(i)

    # 2. Collect indices needing fix (all but first in each dupe group)
    fix_indices = set()
    for key, indices in ing_groups.items():
        if len(indices) > 1:
            for idx in indices[1:]:
                fix_indices.add(idx)

    print(f"Total recipes: {len(recipes)}")
    print(f"Duplicate ingredient groups: {sum(1 for v in ing_groups.values() if len(v) > 1)}")
    print(f"Recipes needing fix: {len(fix_indices)}")

    # 3. Fix each recipe
    fixed = 0
    no_match = []
    for idx in sorted(fix_indices):
        r = recipes[idx]
        template = find_template(r["name"], r["cuisine"])
        if template is None:
            no_match.append(r["name"])
            continue

        r["ingredients"] = make_ingredients(template)

        nutrition = get_nutrition(r["name"])
        r["nutrition"] = nutrition
        r["calories"] = nutrition["calories"]

        r["computedAllergens"] = compute_allergens(r["ingredients"])

        old_tags = set(r.get("dietaryTags", []))
        new_tags = compute_dietary_tags(r["computedAllergens"])
        if "low-carb" in old_tags:
            new_tags.append("low-carb")
            new_tags = sorted(set(new_tags))
        r["dietaryTags"] = new_tags

        r.pop("computedCanonicalIDs", None)
        r.pop("allergenCoverage", None)

        fixed += 1

    print(f"\nFixed: {fixed}")
    if no_match:
        print(f"No template match ({len(no_match)}):")
        for name in sorted(no_match):
            print(f"  - {name}")

    # 4. Validation
    print("\n=== VALIDATION ===")
    issues = []
    for r in recipes:
        allergens = set(r.get("computedAllergens", []))
        tags = set(r.get("dietaryTags", []))
        name = r["name"]
        if "vegan" in tags and "animal_product" in allergens:
            issues.append(f"VEGAN+ANIMAL: {name}")
        if "vegetarian" in tags and allergens & {"meat", "fish", "shellfish"}:
            issues.append(f"VEG+MEAT: {name}")
        if "gluten-free" in tags and "gluten" in allergens:
            issues.append(f"GF+GLUTEN: {name}")
        if "dairy-free" in tags and "dairy" in allergens:
            issues.append(f"DF+DAIRY: {name}")
    print(f"Contradictions: {len(issues)}")
    for i in issues[:10]:
        print(f"  {i}")

    # 5. Samples
    print("\n=== SAMPLE FIXED RECIPES ===")
    samples = ["Tonkotsu Ramen", "Fluffy Buttermilk Pancakes",
               "Sheet Pan Fajitas", "Classic Margarita", "Classic Hummus",
               "Banana Bread", "Slow Cooker Carnitas", "Brazilian Brigadeiros",
               "Matcha Latte", "Spinach Cheddar Frittata"]
    for name in samples:
        for r in recipes:
            if r["name"] == name:
                ings = ", ".join(i["name"].split(",")[0] for i in r["ingredients"][:5])
                print(f"  {name}: {ings}...")
                print(f"    nutrition: {r['nutrition']}")
                print(f"    allergens: {r.get('computedAllergens', [])}")
                break

    # 6. Save
    with open(RECIPES_PATH, "w") as f:
        json.dump(recipes, f, indent=2, ensure_ascii=False)
    print(f"\nWrote {len(recipes)} recipes to {RECIPES_PATH}")


if __name__ == "__main__":
    main()
