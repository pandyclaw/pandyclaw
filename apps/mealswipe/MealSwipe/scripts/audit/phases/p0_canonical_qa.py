"""Phase 0: Audit the canonical-ingredients.json dictionary itself."""


def run(store):
    """Returns list of {id, issue, severity} dicts."""
    issues = []

    for c in store.all_items():
        cid = c["id"]
        cat = c["category"]
        allergens = set(c.get("allergens", []))

        # Produce items should NOT have meat/dairy/egg/fish allergens
        if cat == "produce":
            bad = allergens & {"meat", "dairy", "egg", "fish", "shellfish", "gluten", "wheat"}
            if bad:
                issues.append({
                    "id": cid, "severity": "CRITICAL",
                    "issue": f"produce item has {bad} allergens"
                })

        # Meat/seafood items MUST have animal_product
        if cat == "meat_seafood" and "animal_product" not in allergens:
            issues.append({
                "id": cid, "severity": "WARNING",
                "issue": "meat_seafood item missing animal_product allergen"
            })

        # Dairy/eggs items should have dairy or egg
        if cat == "dairy_eggs" and not allergens & {"dairy", "egg", "animal_product"}:
            # Skip vegan alternatives like almond_milk
            if "vegan" not in cid and "plant" not in cid and "oat" not in cid:
                issues.append({
                    "id": cid, "severity": "INFO",
                    "issue": "dairy_eggs item missing dairy/egg/animal_product"
                })

        # Alcoholic beverages should have alcohol
        if cat == "beverages_alcohol":
            alcohol_words = ["wine", "beer", "ale", "sake", "rum", "vodka",
                           "whiskey", "brandy", "gin", "tequila", "liqueur",
                           "cider", "champagne", "prosecco", "mirin", "bourbon"]
            if any(w in cid for w in alcohol_words) and "alcohol" not in allergens:
                issues.append({
                    "id": cid, "severity": "WARNING",
                    "issue": "alcoholic beverage missing alcohol allergen"
                })

    return issues
