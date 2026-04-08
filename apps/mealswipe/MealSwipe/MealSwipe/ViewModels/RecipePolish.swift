import Foundation

/// Deterministic local formatter that cleans up user-submitted recipe
/// text so it matches the typographic conventions of the catalog
/// recipes (title-cased names, sentence-cased instructions ending in
/// periods, standardized measurement abbreviations, etc.).
///
/// This is NOT an LLM and does not call any external service. It is
/// a rule-based text cleanup that applies a small set of deterministic
/// transformations. If you want true AI-assisted rewriting in the
/// future, wire a Supabase Edge Function that forwards the draft to
/// an LLM provider and returns the rewritten text; the UI affordance
/// in CustomRecipeForm is already labeled "Polish" and can call that
/// edge function instead of polishLocal() with minimal changes.
///
/// Keeping this rule-based for launch avoids:
/// - Cost (each LLM call has a real per-token price)
/// - Latency (300ms+ for every polish tap)
/// - API key management (the secret has to live somewhere)
/// - Content-safety risk (LLMs can generate harmful suggestions)
/// - Supabase edge function deployment as a launch blocker
enum RecipePolish {

    /// Polish every user-editable text field in a UserRecipe in place.
    /// Returns a new struct — caller decides whether to assign it back.
    static func polish(_ recipe: UserRecipe) -> UserRecipe {
        var out = recipe
        out.name = polishTitle(recipe.name)
        out.ingredients = recipe.ingredients.map { ing in
            var i = ing
            i.amount = cleanAmount(ing.amount)
            i.unit = cleanUnit(ing.unit)
            i.name = polishIngredientName(ing.name)
            return i
        }
        out.steps = recipe.steps.map { polishStep($0) }
        return out
    }

    // MARK: - Title / name

    /// Title-case the recipe name. Small words (articles, short
    /// prepositions, conjunctions) stay lowercase unless they are the
    /// first word. Matches how the catalog recipes are cased.
    static func polishTitle(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return trimmed }

        let smallWords: Set<String> = [
            "a", "an", "and", "as", "at", "but", "by", "for", "from",
            "in", "of", "on", "or", "per", "the", "to", "via", "vs", "with"
        ]
        let words = trimmed.split(separator: " ", omittingEmptySubsequences: true)
        let titled: [String] = words.enumerated().map { idx, w in
            let lower = w.lowercased()
            if idx != 0 && smallWords.contains(lower) { return lower }
            return lower.prefix(1).uppercased() + lower.dropFirst()
        }
        return titled.joined(separator: " ")
    }

    static func polishIngredientName(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return trimmed }
        // Ingredient names stay lowercase to match catalog style
        // ("olive oil", not "Olive Oil"), except proper nouns which we
        // can't detect reliably — skip and leave as-entered for those.
        return trimmed.lowercased()
    }

    // MARK: - Amounts and units

    /// Standardizes amount formatting: converts "1 1/2" to "1.5",
    /// strips stray whitespace, keeps fractional Unicode glyphs as-is.
    static func cleanAmount(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        // Convert mixed fractions like "1 1/2" -> "1.5"
        if let match = trimmed.range(of: #"^(\d+)\s+(\d+)/(\d+)$"#, options: .regularExpression) {
            let parts = String(trimmed[match])
                .replacingOccurrences(of: "/", with: " ")
                .split(separator: " ")
                .compactMap { Double($0) }
            if parts.count == 3, parts[2] != 0 {
                let value = parts[0] + (parts[1] / parts[2])
                return formatDouble(value)
            }
        }
        // Convert bare fractions like "1/2" -> "0.5"
        if trimmed.range(of: #"^\d+/\d+$"#, options: .regularExpression) != nil {
            let parts = trimmed.split(separator: "/").compactMap { Double($0) }
            if parts.count == 2, parts[1] != 0 {
                return formatDouble(parts[0] / parts[1])
            }
        }
        return trimmed
    }

    private static func formatDouble(_ value: Double) -> String {
        if value == value.rounded() {
            return String(Int(value))
        }
        return String(format: "%.2f", value).trimmingCharacters(in: CharacterSet(charactersIn: "0")).trimmingCharacters(in: CharacterSet(charactersIn: "."))
    }

    /// Canonicalize common unit abbreviations to the catalog's style.
    static func cleanUnit(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let map: [String: String] = [
            "tablespoons": "tbsp", "tablespoon": "tbsp", "tbsp.": "tbsp", "tbs": "tbsp", "tb": "tbsp",
            "teaspoons":   "tsp",  "teaspoon": "tsp",  "tsp.": "tsp",  "ts": "tsp",
            "cups":        "cup",  "c":        "cup",
            "ounces":      "oz",   "ounce":    "oz",   "oz.": "oz",
            "pounds":      "lb",   "pound":    "lb",   "lbs": "lb",    "lbs.": "lb",
            "grams":       "g",    "gram":     "g",    "gm":  "g",
            "kilograms":   "kg",   "kilogram": "kg",   "kgs": "kg",
            "milliliters": "ml",   "milliliter": "ml", "mls": "ml",
            "liters":      "l",    "liter":    "l",    "ltr": "l",
            "pinches":     "pinch","dashes":   "dash",
            "cloves":      "clove",
            "":            "",
        ]
        return map[trimmed] ?? trimmed
    }

    // MARK: - Steps

    /// Clean up a single instruction step: trim, ensure sentence case,
    /// ensure terminal punctuation, collapse runs of whitespace.
    static func polishStep(_ raw: String) -> String {
        var s = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !s.isEmpty else { return s }
        // Collapse multiple spaces / tabs / newlines
        s = s.replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
        // Capitalize the first character
        s = s.prefix(1).uppercased() + s.dropFirst()
        // Ensure it ends with sentence-terminal punctuation
        if let last = s.last, !".!?".contains(last) {
            s += "."
        }
        return s
    }
}
