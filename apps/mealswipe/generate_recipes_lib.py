"""Shared allergen/dietary computation for recipe generation scripts."""

ALLERGEN_MAP = {
    "flour": ["gluten", "wheat"], "bread": ["gluten", "wheat"], "pasta": ["gluten", "wheat"],
    "spaghetti": ["gluten", "wheat"], "noodle": ["gluten", "wheat"], "tortilla": ["gluten", "wheat"],
    "pita": ["gluten", "wheat"], "couscous": ["gluten", "wheat"], "panko": ["gluten", "wheat"],
    "soy sauce": ["gluten", "wheat", "soy"], "teriyaki": ["gluten", "wheat", "soy"],
    "barley": ["gluten"], "rye": ["gluten"], "semolina": ["gluten", "wheat"],
    "milk": ["dairy", "animal_product"], "cream": ["dairy", "animal_product"],
    "cheese": ["dairy", "animal_product"], "butter": ["dairy", "animal_product"],
    "yogurt": ["dairy", "animal_product"], "ghee": ["dairy", "animal_product"],
    "parmesan": ["dairy", "animal_product"], "mozzarella": ["dairy", "animal_product"],
    "feta": ["dairy", "animal_product"], "ricotta": ["dairy", "animal_product"],
    "sour cream": ["dairy", "animal_product"], "heavy cream": ["dairy", "animal_product"],
    "egg": ["egg", "animal_product"], "eggs": ["egg", "animal_product"],
    "mayonnaise": ["egg", "animal_product"],
    "almond": ["tree_nut"], "walnut": ["tree_nut"], "pecan": ["tree_nut"],
    "cashew": ["tree_nut"], "pistachio": ["tree_nut"], "hazelnut": ["tree_nut"],
    "pine nut": ["tree_nut"], "almond flour": ["tree_nut"],
    "peanut": ["peanut"], "peanut butter": ["peanut"],
    "tofu": ["soy"], "tempeh": ["soy"], "miso": ["soy"], "edamame": ["soy"],
    "sesame": ["sesame"], "tahini": ["sesame"], "sesame oil": ["sesame"],
    "salmon": ["fish", "animal_product", "meat"], "tuna": ["fish", "animal_product", "meat"],
    "cod": ["fish", "animal_product", "meat"], "fish": ["fish", "animal_product", "meat"],
    "fish sauce": ["fish", "animal_product"], "anchovy": ["fish", "animal_product", "meat"],
    "shrimp": ["shellfish", "animal_product", "meat"], "prawn": ["shellfish", "animal_product", "meat"],
    "crab": ["shellfish", "animal_product", "meat"], "lobster": ["shellfish", "animal_product", "meat"],
    "mussel": ["shellfish", "animal_product", "meat"], "clam": ["shellfish", "animal_product", "meat"],
    "squid": ["shellfish", "animal_product", "meat"], "scallop": ["shellfish", "animal_product", "meat"],
    "chicken": ["meat", "animal_product"], "beef": ["meat", "animal_product", "beef"],
    "pork": ["meat", "animal_product", "pork"], "lamb": ["meat", "animal_product"],
    "turkey": ["meat", "animal_product"], "duck": ["meat", "animal_product"],
    "bacon": ["meat", "animal_product", "pork"], "ham": ["meat", "animal_product", "pork"],
    "sausage": ["meat", "animal_product", "pork"], "prosciutto": ["meat", "animal_product", "pork"],
    "steak": ["meat", "animal_product", "beef"], "ground beef": ["meat", "animal_product", "beef"],
    "wine": ["alcohol", "sulfite"], "beer": ["alcohol", "gluten"],
    "vodka": ["alcohol"], "rum": ["alcohol"], "whiskey": ["alcohol"],
    "tequila": ["alcohol"], "gin": ["alcohol"], "sake": ["alcohol"],
    "mirin": ["alcohol"], "bourbon": ["alcohol"],
    "honey": ["animal_product"],
}


def compute_allergens(ingredients):
    allergens = set()
    for ing in ingredients:
        name_lower = ing["name"].lower()
        for keyword, allergy_list in ALLERGEN_MAP.items():
            if keyword in name_lower:
                allergens.update(allergy_list)
    return sorted(allergens)


def compute_dietary_tags(allergens, ingredients):
    tags = []
    has_meat = any(a in allergens for a in ["meat", "fish", "shellfish"])
    has_animal = "animal_product" in allergens
    has_dairy = "dairy" in allergens
    has_egg = "egg" in allergens
    has_gluten = "gluten" in allergens
    has_nut = "tree_nut" in allergens or "peanut" in allergens
    has_pork = "pork" in allergens
    has_alcohol = "alcohol" in allergens

    if not has_animal:
        tags.append("vegan")
        tags.append("vegetarian")
    elif not has_meat:
        tags.append("vegetarian")
    if not has_dairy: tags.append("dairy-free")
    if not has_egg: tags.append("egg-free")
    if not has_gluten: tags.append("gluten-free")
    if not has_nut: tags.append("nut-free")
    if not has_pork and not has_alcohol: tags.append("halal")
    return sorted(tags)
