"""Phase 3: Nutrition validation.
Cross-checks calories vs macros and flags extreme values."""


def run(recipes):
    """Returns list of nutrition issues."""
    issues = []

    for r in recipes:
        n = r.get("nutrition", {})
        cal = n.get("calories", 0)
        protein = n.get("protein", 0)
        carbs = n.get("carbs", 0)
        fat = n.get("fat", 0)
        name = r["name"]

        # Calorie vs macro cross-check
        expected = protein * 4 + carbs * 4 + fat * 9
        if expected > 0:
            ratio = cal / expected
            if ratio < 0.5 or ratio > 2.0:
                issues.append({
                    "recipe": name,
                    "issue": "calorie_macro_mismatch",
                    "reported_cal": cal,
                    "computed_cal": expected,
                    "ratio": round(ratio, 2),
                    "nutrition": n,
                })

        # Top-level calories should match nutrition.calories
        if r.get("calories", 0) != cal:
            issues.append({
                "recipe": name,
                "issue": "calorie_field_mismatch",
                "top_level": r.get("calories"),
                "nutrition": cal,
            })

        # Extreme values
        if cal > 1500:
            issues.append({
                "recipe": name, "issue": "extreme_high_calories",
                "calories": cal,
            })
        if cal < 30 and cal > 0:
            issues.append({
                "recipe": name, "issue": "extreme_low_calories",
                "calories": cal,
            })

    return issues
