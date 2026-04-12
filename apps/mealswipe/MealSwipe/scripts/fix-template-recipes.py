#!/usr/bin/env python3
"""Fix recipes that have template/copy-pasted ingredients not matching the dish name."""
import json
from pathlib import Path

RECIPES_PATH = Path(__file__).parent.parent / "MealSwipe" / "Resources" / "recipes.json"

def ing(amount, unit, name):
    return {"amount": amount, "unit": unit, "name": name}

FIXES = {
    "Corned Beef Hash": {
        "ingredients": [
            ing("400", "g", "corned beef, diced"),
            ing("3", "", "potatoes, diced"),
            ing("1", "", "yellow onion, diced"),
            ing("1", "", "bell pepper, diced"),
            ing("2", "tbsp", "unsalted butter"),
            ing("1", "tsp", "paprika"),
            ing("2", "", "large eggs"),
            ing("1", "pinch", "salt and black pepper"),
        ],
        "nutrition": {"calories": 480, "protein": 28, "carbs": 34, "fat": 24},
        "calories": 480,
    },
    "Crab and Gruyere Quiche": {
        "ingredients": [
            ing("1", "sheet", "puff pastry"),
            ing("200", "g", "lump crab meat"),
            ing("4", "", "large eggs"),
            ing("1", "cup", "heavy cream"),
            ing("100", "g", "gruyere cheese, shredded"),
            ing("1", "", "shallot, diced"),
            ing("1", "tbsp", "fresh chives"),
            ing("1", "pinch", "salt and nutmeg"),
        ],
        "nutrition": {"calories": 420, "protein": 22, "carbs": 18, "fat": 30},
        "calories": 420,
    },
    "Smoked Salmon Bagel Strata": {
        "ingredients": [
            ing("4", "", "bagels, cubed"),
            ing("150", "g", "smoked salmon, chopped"),
            ing("6", "", "large eggs"),
            ing("2", "cups", "whole milk"),
            ing("200", "g", "cream cheese, cubed"),
            ing("2", "tbsp", "capers"),
            ing("2", "tbsp", "fresh dill"),
            ing("1", "", "red onion, thinly sliced"),
        ],
        "nutrition": {"calories": 520, "protein": 28, "carbs": 42, "fat": 26},
        "calories": 520,
    },
    "Eggs Royale with Smoked Salmon": {
        "ingredients": [
            ing("2", "", "english muffins, split"),
            ing("100", "g", "smoked salmon"),
            ing("4", "", "large eggs"),
            ing("3", "", "egg yolks"),
            ing("100", "g", "unsalted butter, melted"),
            ing("1", "tbsp", "lemon juice"),
            ing("1", "pinch", "cayenne pepper"),
            ing("1", "pinch", "salt"),
        ],
        "nutrition": {"calories": 560, "protein": 30, "carbs": 26, "fat": 38},
        "calories": 560,
    },
    "Crab Cake Benedict": {
        "ingredients": [
            ing("2", "", "english muffins, split"),
            ing("200", "g", "lump crab meat"),
            ing("4", "", "large eggs"),
            ing("3", "", "egg yolks"),
            ing("100", "g", "unsalted butter, melted"),
            ing("1", "tbsp", "old bay seasoning"),
            ing("2", "tbsp", "mayonnaise"),
            ing("1", "tbsp", "lemon juice"),
        ],
        "nutrition": {"calories": 540, "protein": 28, "carbs": 26, "fat": 36},
        "calories": 540,
    },
    "Smoked Salmon Benedict": {
        "ingredients": [
            ing("2", "", "english muffins, split"),
            ing("100", "g", "smoked salmon"),
            ing("4", "", "large eggs"),
            ing("3", "", "egg yolks"),
            ing("100", "g", "unsalted butter, melted"),
            ing("1", "tbsp", "lemon juice"),
            ing("1", "tbsp", "fresh chives"),
            ing("1", "pinch", "cayenne pepper"),
        ],
        "nutrition": {"calories": 550, "protein": 28, "carbs": 26, "fat": 38},
        "calories": 550,
    },
    "Bacon and Leek Strata": {
        "ingredients": [
            ing("6", "slices", "bread, cubed"),
            ing("200", "g", "bacon, diced"),
            ing("2", "", "leeks, sliced"),
            ing("6", "", "large eggs"),
            ing("2", "cups", "whole milk"),
            ing("1", "cup", "gruyere cheese, shredded"),
            ing("1", "tbsp", "dijon mustard"),
            ing("1", "pinch", "salt and black pepper"),
        ],
        "nutrition": {"calories": 480, "protein": 26, "carbs": 28, "fat": 30},
        "calories": 480,
    },
    "Moroccan Lamb Meatballs": {
        "ingredients": [
            ing("500", "g", "ground lamb"),
            ing("1", "", "large egg"),
            ing("1/2", "cup", "breadcrumbs"),
            ing("2", "tsp", "cumin"),
            ing("1", "tsp", "cinnamon"),
            ing("2", "cloves", "garlic, minced"),
            ing("1/4", "cup", "fresh cilantro, chopped"),
            ing("1", "cup", "crushed tomatoes"),
        ],
        "nutrition": {"calories": 460, "protein": 32, "carbs": 16, "fat": 30},
        "calories": 460,
    },
    "Pulled Pork Sliders": {
        "ingredients": [
            ing("1", "kg", "pork shoulder"),
            ing("8", "", "slider buns"),
            ing("1", "cup", "bbq sauce"),
            ing("1", "", "yellow onion, sliced"),
            ing("2", "tbsp", "brown sugar"),
            ing("1", "tbsp", "smoked paprika"),
            ing("1", "tbsp", "apple cider vinegar"),
            ing("1", "pinch", "salt"),
        ],
        "nutrition": {"calories": 420, "protein": 28, "carbs": 38, "fat": 18},
        "calories": 420,
    },
    "Chicken Bahn Mi Sliders": {
        "ingredients": [
            ing("500", "g", "chicken thigh, boneless"),
            ing("8", "", "slider buns"),
            ing("1", "cup", "pickled daikon and carrot"),
            ing("1", "", "jalapeno, sliced"),
            ing("1/4", "cup", "fresh cilantro"),
            ing("2", "tbsp", "soy sauce"),
            ing("2", "tbsp", "fish sauce"),
            ing("1", "tbsp", "sriracha"),
        ],
        "nutrition": {"calories": 380, "protein": 26, "carbs": 36, "fat": 14},
        "calories": 380,
    },
    "Shrimp Shumai": {
        "ingredients": [
            ing("300", "g", "shrimp, peeled and deveined"),
            ing("100", "g", "ground pork"),
            ing("24", "", "dumpling wrappers"),
            ing("2", "", "scallions, minced"),
            ing("1", "tbsp", "ginger, grated"),
            ing("1", "tbsp", "soy sauce"),
            ing("1", "tsp", "sesame oil"),
        ],
        "nutrition": {"calories": 320, "protein": 24, "carbs": 30, "fat": 10},
        "calories": 320,
    },
    "Korean Fried Chicken Wings": {
        "ingredients": [
            ing("1", "kg", "chicken wings"),
            ing("1", "cup", "potato starch"),
            ing("3", "tbsp", "gochujang"),
            ing("2", "tbsp", "soy sauce"),
            ing("2", "tbsp", "honey"),
            ing("2", "cloves", "garlic, minced"),
            ing("1", "tbsp", "sesame seeds"),
            ing("", "", "vegetable oil, for frying"),
        ],
        "nutrition": {"calories": 520, "protein": 32, "carbs": 28, "fat": 30},
        "calories": 520,
    },
    "Chicken Satay Skewers": {
        "ingredients": [
            ing("500", "g", "chicken breast, cubed"),
            ing("1/4", "cup", "peanut butter"),
            ing("2", "tbsp", "soy sauce"),
            ing("1", "tbsp", "lime juice"),
            ing("1", "tbsp", "fish sauce"),
            ing("1", "tbsp", "brown sugar"),
            ing("1", "tsp", "turmeric"),
            ing("1/2", "cup", "coconut milk"),
        ],
        "nutrition": {"calories": 380, "protein": 34, "carbs": 12, "fat": 22},
        "calories": 380,
    },
    "Sheet Pan Sausage and Peppers": {
        "ingredients": [
            ing("500", "g", "Italian sausage links"),
            ing("2", "", "bell peppers, sliced"),
            ing("1", "", "yellow onion, sliced"),
            ing("3", "", "potatoes, cubed"),
            ing("3", "cloves", "garlic, minced"),
            ing("2", "tbsp", "olive oil"),
            ing("1", "tsp", "dried oregano"),
            ing("1", "pinch", "salt and black pepper"),
        ],
        "nutrition": {"calories": 520, "protein": 24, "carbs": 32, "fat": 32},
        "calories": 520,
    },
    "Sheet Pan Lemon Herb Salmon": {
        "ingredients": [
            ing("4", "fillets", "salmon"),
            ing("500", "g", "asparagus, trimmed"),
            ing("2", "", "lemons, sliced"),
            ing("3", "tbsp", "olive oil"),
            ing("2", "cloves", "garlic, minced"),
            ing("1", "tbsp", "fresh dill"),
            ing("1", "tbsp", "fresh parsley"),
            ing("1", "pinch", "salt and black pepper"),
        ],
        "nutrition": {"calories": 420, "protein": 36, "carbs": 8, "fat": 28},
        "calories": 420,
    },
    "Sheet Pan Shrimp Boil": {
        "ingredients": [
            ing("500", "g", "large shrimp, shell-on"),
            ing("4", "", "ears corn, halved"),
            ing("500", "g", "baby potatoes"),
            ing("200", "g", "andouille sausage, sliced"),
            ing("4", "tbsp", "unsalted butter, melted"),
            ing("2", "tbsp", "old bay seasoning"),
            ing("4", "cloves", "garlic, minced"),
            ing("1", "", "lemon, quartered"),
        ],
        "nutrition": {"calories": 480, "protein": 32, "carbs": 40, "fat": 22},
        "calories": 480,
    },
    "Sheet Pan Miso Salmon": {
        "ingredients": [
            ing("4", "fillets", "salmon"),
            ing("3", "tbsp", "white miso paste"),
            ing("2", "tbsp", "mirin"),
            ing("1", "tbsp", "soy sauce"),
            ing("1", "tbsp", "rice vinegar"),
            ing("500", "g", "broccolini"),
            ing("1", "tbsp", "sesame oil"),
            ing("1", "tbsp", "sesame seeds"),
        ],
        "nutrition": {"calories": 440, "protein": 38, "carbs": 12, "fat": 26},
        "calories": 440,
    },
    "Sheet Pan Pork Tenderloin": {
        "ingredients": [
            ing("600", "g", "pork tenderloin"),
            ing("500", "g", "brussels sprouts, halved"),
            ing("2", "", "sweet potatoes, cubed"),
            ing("3", "tbsp", "olive oil"),
            ing("2", "tbsp", "maple syrup"),
            ing("1", "tbsp", "dijon mustard"),
            ing("1", "tsp", "dried rosemary"),
            ing("1", "pinch", "salt and black pepper"),
        ],
        "nutrition": {"calories": 460, "protein": 36, "carbs": 36, "fat": 18},
        "calories": 460,
    },
    "One Pot Beef Stroganoff": {
        "ingredients": [
            ing("500", "g", "beef sirloin, sliced"),
            ing("250", "g", "egg noodles"),
            ing("200", "g", "mushrooms, sliced"),
            ing("1", "", "yellow onion, diced"),
            ing("2", "cloves", "garlic, minced"),
            ing("1", "cup", "beef stock"),
            ing("1/2", "cup", "sour cream"),
            ing("2", "tbsp", "unsalted butter"),
        ],
        "nutrition": {"calories": 560, "protein": 36, "carbs": 42, "fat": 26},
        "calories": 560,
    },
    "Slow Cooker Pulled Pork": {
        "ingredients": [
            ing("1.5", "kg", "pork shoulder"),
            ing("1", "cup", "bbq sauce"),
            ing("1", "", "yellow onion, quartered"),
            ing("4", "cloves", "garlic"),
            ing("1", "cup", "apple cider"),
            ing("2", "tbsp", "brown sugar"),
            ing("1", "tbsp", "smoked paprika"),
            ing("1", "tbsp", "cumin"),
        ],
        "nutrition": {"calories": 480, "protein": 38, "carbs": 22, "fat": 26},
        "calories": 480,
    },
    "Slow Cooker Chicken Tikka Masala": {
        "ingredients": [
            ing("800", "g", "chicken thigh, boneless"),
            ing("1", "can", "crushed tomatoes"),
            ing("1", "cup", "coconut cream"),
            ing("1", "", "yellow onion, diced"),
            ing("3", "cloves", "garlic, minced"),
            ing("2", "tbsp", "garam masala"),
            ing("1", "tbsp", "turmeric"),
            ing("1", "tbsp", "ginger, grated"),
        ],
        "nutrition": {"calories": 440, "protein": 36, "carbs": 14, "fat": 26},
        "calories": 440,
    },
    "Slow Cooker Lamb Shoulder": {
        "ingredients": [
            ing("1.5", "kg", "lamb shoulder, bone-in"),
            ing("4", "cloves", "garlic"),
            ing("2", "sprigs", "fresh rosemary"),
            ing("1", "", "yellow onion, quartered"),
            ing("2", "", "carrots, chunked"),
            ing("1", "cup", "red wine"),
            ing("1", "cup", "beef stock"),
            ing("2", "tbsp", "olive oil"),
        ],
        "nutrition": {"calories": 520, "protein": 42, "carbs": 8, "fat": 34},
        "calories": 520,
    },
    "Slow Cooker Chicken Tortilla Stew": {
        "ingredients": [
            ing("600", "g", "chicken breast"),
            ing("1", "can", "black beans, drained"),
            ing("1", "can", "crushed tomatoes"),
            ing("1", "cup", "corn kernels"),
            ing("1", "", "yellow onion, diced"),
            ing("2", "cloves", "garlic, minced"),
            ing("2", "tbsp", "chili powder"),
            ing("1", "tsp", "cumin"),
        ],
        "nutrition": {"calories": 380, "protein": 32, "carbs": 36, "fat": 10},
        "calories": 380,
    },
    "Instant Pot Beef Barbacoa": {
        "ingredients": [
            ing("1", "kg", "beef chuck, cubed"),
            ing("3", "", "chipotle peppers in adobo"),
            ing("1/4", "cup", "apple cider vinegar"),
            ing("4", "cloves", "garlic"),
            ing("1", "tbsp", "cumin"),
            ing("1", "tbsp", "dried oregano"),
            ing("1", "cup", "beef stock"),
            ing("2", "", "bay leaves"),
        ],
        "nutrition": {"calories": 420, "protein": 38, "carbs": 6, "fat": 26},
        "calories": 420,
    },
    "Instant Pot Chinese Braised Pork": {
        "ingredients": [
            ing("800", "g", "pork belly, cubed"),
            ing("3", "tbsp", "soy sauce"),
            ing("2", "tbsp", "shaoxing wine"),
            ing("2", "tbsp", "rock sugar"),
            ing("3", "slices", "ginger"),
            ing("2", "", "star anise"),
            ing("1", "stick", "cinnamon"),
            ing("2", "", "scallions"),
        ],
        "nutrition": {"calories": 580, "protein": 28, "carbs": 12, "fat": 46},
        "calories": 580,
    },
    "Air Fryer Salmon": {
        "ingredients": [
            ing("4", "fillets", "salmon"),
            ing("2", "tbsp", "olive oil"),
            ing("1", "tbsp", "lemon juice"),
            ing("1", "tsp", "garlic powder"),
            ing("1", "tsp", "paprika"),
            ing("1", "tsp", "dried dill"),
            ing("1", "pinch", "salt and black pepper"),
        ],
        "nutrition": {"calories": 380, "protein": 34, "carbs": 2, "fat": 26},
        "calories": 380,
    },
    "Air Fryer Fish and Chips": {
        "ingredients": [
            ing("4", "fillets", "cod or haddock"),
            ing("1", "cup", "panko breadcrumbs"),
            ing("2", "", "large eggs"),
            ing("1/2", "cup", "all-purpose flour"),
            ing("3", "", "potatoes, cut into fries"),
            ing("2", "tbsp", "olive oil"),
            ing("1", "tsp", "garlic powder"),
            ing("1", "pinch", "salt and black pepper"),
        ],
        "nutrition": {"calories": 460, "protein": 30, "carbs": 48, "fat": 16},
        "calories": 460,
    },
    "Air Fryer Pork Chops": {
        "ingredients": [
            ing("4", "", "bone-in pork chops"),
            ing("2", "tbsp", "olive oil"),
            ing("1", "tsp", "garlic powder"),
            ing("1", "tsp", "smoked paprika"),
            ing("1", "tsp", "dried thyme"),
            ing("1", "tsp", "onion powder"),
            ing("1", "pinch", "salt and black pepper"),
        ],
        "nutrition": {"calories": 340, "protein": 32, "carbs": 2, "fat": 22},
        "calories": 340,
    },
    "Air Fryer Shrimp": {
        "ingredients": [
            ing("500", "g", "large shrimp, peeled and deveined"),
            ing("2", "tbsp", "olive oil"),
            ing("1", "tsp", "garlic powder"),
            ing("1", "tsp", "paprika"),
            ing("1/2", "tsp", "cayenne pepper"),
            ing("1", "tbsp", "lemon juice"),
            ing("1", "pinch", "salt"),
        ],
        "nutrition": {"calories": 220, "protein": 30, "carbs": 2, "fat": 10},
        "calories": 220,
    },
    "Pho Bo Beef Noodle Soup": {
        "ingredients": [
            ing("500", "g", "beef brisket"),
            ing("1", "kg", "beef bones"),
            ing("400", "g", "rice noodles"),
            ing("1", "", "yellow onion, halved and charred"),
            ing("3", "inches", "ginger, charred"),
            ing("3", "", "star anise"),
            ing("1", "stick", "cinnamon"),
            ing("2", "tbsp", "fish sauce"),
        ],
        "nutrition": {"calories": 480, "protein": 32, "carbs": 54, "fat": 14},
        "calories": 480,
    },
    "Boston New England Clam Chowder": {
        "ingredients": [
            ing("2", "cans", "chopped clams with juice"),
            ing("4", "", "potatoes, diced"),
            ing("4", "slices", "bacon, diced"),
            ing("1", "", "yellow onion, diced"),
            ing("2", "stalks", "celery, diced"),
            ing("2", "cups", "heavy cream"),
            ing("2", "tbsp", "all-purpose flour"),
            ing("2", "tbsp", "unsalted butter"),
        ],
        "nutrition": {"calories": 420, "protein": 18, "carbs": 30, "fat": 26},
        "calories": 420,
    },
    "Turkey Chili": {
        "ingredients": [
            ing("500", "g", "ground turkey"),
            ing("1", "can", "kidney beans, drained"),
            ing("1", "can", "crushed tomatoes"),
            ing("1", "", "yellow onion, diced"),
            ing("2", "cloves", "garlic, minced"),
            ing("2", "tbsp", "chili powder"),
            ing("1", "tsp", "cumin"),
            ing("1", "cup", "chicken stock"),
        ],
        "nutrition": {"calories": 380, "protein": 32, "carbs": 30, "fat": 14},
        "calories": 380,
    },
    "White Chicken Chili": {
        "ingredients": [
            ing("500", "g", "chicken breast, cubed"),
            ing("2", "cans", "white beans, drained"),
            ing("1", "can", "diced green chiles"),
            ing("1", "", "yellow onion, diced"),
            ing("2", "cloves", "garlic, minced"),
            ing("2", "cups", "chicken stock"),
            ing("1", "tsp", "cumin"),
            ing("1/2", "cup", "sour cream"),
        ],
        "nutrition": {"calories": 400, "protein": 34, "carbs": 32, "fat": 14},
        "calories": 400,
    },
    "Thai Beef Salad": {
        "ingredients": [
            ing("400", "g", "flank steak"),
            ing("4", "cups", "mixed greens"),
            ing("1", "", "cucumber, sliced"),
            ing("1", "cup", "cherry tomatoes, halved"),
            ing("1/2", "", "red onion, thinly sliced"),
            ing("1/4", "cup", "fresh mint"),
            ing("2", "tbsp", "fish sauce"),
            ing("2", "tbsp", "lime juice"),
            ing("1", "tbsp", "brown sugar"),
        ],
        "nutrition": {"calories": 360, "protein": 32, "carbs": 14, "fat": 20},
        "calories": 360,
    },
    "Hawaiian Tuna Poke Bowl": {
        "ingredients": [
            ing("400", "g", "sushi-grade tuna, cubed"),
            ing("2", "cups", "sushi rice, cooked"),
            ing("1", "", "avocado, sliced"),
            ing("1", "", "cucumber, diced"),
            ing("2", "tbsp", "soy sauce"),
            ing("1", "tbsp", "sesame oil"),
            ing("1", "tsp", "rice vinegar"),
            ing("1", "tbsp", "sesame seeds"),
        ],
        "nutrition": {"calories": 480, "protein": 36, "carbs": 46, "fat": 16},
        "calories": 480,
    },
    "Salmon Buddha Bowl": {
        "ingredients": [
            ing("2", "fillets", "salmon"),
            ing("1", "cup", "quinoa, cooked"),
            ing("1", "cup", "edamame"),
            ing("1", "", "avocado, sliced"),
            ing("1", "cup", "shredded purple cabbage"),
            ing("1", "", "carrot, julienned"),
            ing("2", "tbsp", "soy sauce"),
            ing("1", "tbsp", "sesame oil"),
        ],
        "nutrition": {"calories": 520, "protein": 38, "carbs": 36, "fat": 24},
        "calories": 520,
    },
    "Steak Arugula Salad": {
        "ingredients": [
            ing("400", "g", "ribeye steak"),
            ing("4", "cups", "arugula"),
            ing("100", "g", "parmesan, shaved"),
            ing("1", "cup", "cherry tomatoes, halved"),
            ing("2", "tbsp", "balsamic vinegar"),
            ing("3", "tbsp", "extra virgin olive oil"),
            ing("1", "tbsp", "lemon juice"),
            ing("1", "pinch", "salt and black pepper"),
        ],
        "nutrition": {"calories": 480, "protein": 36, "carbs": 8, "fat": 34},
        "calories": 480,
    },
    "Sesame Ginger Tuna Salad": {
        "ingredients": [
            ing("300", "g", "sushi-grade tuna, seared and sliced"),
            ing("4", "cups", "mixed greens"),
            ing("1", "", "avocado, sliced"),
            ing("1", "", "cucumber, sliced"),
            ing("1", "", "carrot, julienned"),
            ing("2", "tbsp", "soy sauce"),
            ing("1", "tbsp", "sesame oil"),
            ing("1", "tbsp", "ginger, grated"),
        ],
        "nutrition": {"calories": 380, "protein": 34, "carbs": 12, "fat": 22},
        "calories": 380,
    },
    "Shrimp Avocado Salad": {
        "ingredients": [
            ing("400", "g", "large shrimp, cooked and peeled"),
            ing("2", "", "avocados, cubed"),
            ing("4", "cups", "mixed greens"),
            ing("1", "cup", "cherry tomatoes, halved"),
            ing("1/2", "", "red onion, thinly sliced"),
            ing("2", "tbsp", "olive oil"),
            ing("2", "tbsp", "lime juice"),
            ing("1/4", "cup", "fresh cilantro"),
        ],
        "nutrition": {"calories": 360, "protein": 28, "carbs": 14, "fat": 22},
        "calories": 360,
    },
    "Wild Rice Salmon Bowl": {
        "ingredients": [
            ing("2", "fillets", "salmon"),
            ing("1", "cup", "wild rice, cooked"),
            ing("1", "cup", "roasted sweet potato, cubed"),
            ing("2", "cups", "kale, massaged"),
            ing("1/4", "cup", "dried cranberries"),
            ing("2", "tbsp", "olive oil"),
            ing("1", "tbsp", "lemon juice"),
            ing("2", "tbsp", "pecans, chopped"),
        ],
        "nutrition": {"calories": 520, "protein": 34, "carbs": 42, "fat": 24},
        "calories": 520,
    },
    "German Potato Salad with Sausage": {
        "ingredients": [
            ing("500", "g", "baby potatoes"),
            ing("300", "g", "bratwurst sausage, sliced"),
            ing("4", "slices", "bacon, diced"),
            ing("1", "", "yellow onion, diced"),
            ing("3", "tbsp", "apple cider vinegar"),
            ing("1", "tbsp", "whole grain mustard"),
            ing("2", "tbsp", "fresh parsley"),
            ing("1", "pinch", "salt and black pepper"),
        ],
        "nutrition": {"calories": 480, "protein": 22, "carbs": 32, "fat": 30},
        "calories": 480,
    },
    "Avocado Shrimp Ceviche Salad": {
        "ingredients": [
            ing("400", "g", "large shrimp, cooked and chopped"),
            ing("2", "", "avocados, diced"),
            ing("1", "", "mango, diced"),
            ing("1/2", "", "red onion, finely diced"),
            ing("1", "", "jalapeno, minced"),
            ing("1/4", "cup", "fresh cilantro"),
            ing("3", "tbsp", "lime juice"),
            ing("1", "pinch", "salt"),
        ],
        "nutrition": {"calories": 320, "protein": 26, "carbs": 20, "fat": 16},
        "calories": 320,
    },
    "Turkey Meatball Subs": {
        "ingredients": [
            ing("500", "g", "ground turkey"),
            ing("1", "", "large egg"),
            ing("1/2", "cup", "breadcrumbs"),
            ing("4", "", "sub rolls"),
            ing("1", "cup", "marinara sauce"),
            ing("1", "cup", "mozzarella, shredded"),
            ing("2", "cloves", "garlic, minced"),
            ing("2", "tbsp", "fresh parsley"),
        ],
        "nutrition": {"calories": 520, "protein": 36, "carbs": 44, "fat": 22},
        "calories": 520,
    },
}

def main():
    with open(RECIPES_PATH) as f:
        recipes = json.load(f)

    fixed = 0
    not_found = []
    for name, fix in FIXES.items():
        found = False
        for r in recipes:
            if r["name"] == name:
                r["ingredients"] = fix["ingredients"]
                r["nutrition"] = fix["nutrition"]
                r["calories"] = fix["calories"]
                fixed += 1
                found = True
                break
        if not found:
            # Try with accented characters
            for r in recipes:
                if name.lower() in r["name"].lower() or r["name"].lower() in name.lower():
                    r["ingredients"] = fix["ingredients"]
                    r["nutrition"] = fix["nutrition"]
                    r["calories"] = fix["calories"]
                    fixed += 1
                    found = True
                    print(f"Fuzzy match: '{name}' -> '{r['name']}'")
                    break
            if not found:
                not_found.append(name)

    if not_found:
        print(f"Not found: {not_found}")
    print(f"Fixed: {fixed} recipes")

    with open(RECIPES_PATH, "w") as f:
        json.dump(recipes, f, indent=2, ensure_ascii=False)

if __name__ == "__main__":
    main()
