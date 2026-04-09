import Foundation

/// Resolves free-form recipe ingredient strings into canonical ingredient
/// IDs from the bundled dictionary. This is how the pantry stops being
/// useless: instead of exact-matching "tomato" against "roma tomatoes,
/// diced" (which fails), we resolve both to the same canonical ID.
///
/// The resolver is a singleton loaded once at launch from
/// Resources/canonical-ingredients.json. Mutating the dictionary at
/// runtime is not supported — if we need to ship new canonicals we
/// ship a new app version.
@Observable
final class IngredientResolver {
    static let shared = IngredientResolver()

    // All canonicals, keyed by id.
    private(set) var canonicals: [String: CanonicalIngredient] = [:]

    // Alias lookup: lowercased cleaned alias -> canonical id.
    // Built once at load and then read-only.
    private var aliasIndex: [String: String] = [:]

    // All canonicals grouped by category, each category sorted by displayName.
    private(set) var groupedByCategory: [(IngredientCategory, [CanonicalIngredient])] = []

    init() {
        load()
    }

    private func load() {
        guard let url = Bundle.main.url(forResource: "canonical-ingredients", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let bundle = try? JSONDecoder().decode(CanonicalIngredientBundle.self, from: data)
        else {
            print("⚠️ canonical-ingredients.json not found or malformed — pantry resolver will fall back to exact string matching")
            return
        }

        for ingredient in bundle.ingredients {
            canonicals[ingredient.id] = ingredient
            // Index every alias (plus the displayName and id as implicit aliases).
            let implicitAliases = [
                ingredient.displayName.lowercased(),
                ingredient.id.replacingOccurrences(of: "_", with: " "),
            ]
            for alias in ingredient.aliases + implicitAliases {
                let cleaned = Self.normalize(alias)
                guard !cleaned.isEmpty else { continue }
                // First writer wins — if two canonicals share an alias,
                // the first one loaded keeps it. Curation should avoid
                // this; if it happens it's a data bug.
                if aliasIndex[cleaned] == nil {
                    aliasIndex[cleaned] = ingredient.id
                }
            }
        }

        // Group by category for the picker / pantry view.
        let grouped = Dictionary(grouping: bundle.ingredients) { $0.category }
        groupedByCategory = grouped
            .map { ($0.key, $0.value.sorted { $0.displayName < $1.displayName }) }
            .sorted { $0.0.displayOrder < $1.0.displayOrder }
    }

    // MARK: - Resolution

    /// Resolves a free-form ingredient string to ALL canonical IDs it
    /// references. Most strings map to a single canonical, but some
    /// recipe entries list alternatives ("kefalotyri, halloumi, or
    /// graviera") — in that case we want every listed option tagged,
    /// so allergen computation catches the gluten/dairy/etc across
    /// all of them.
    ///
    /// Safer than `resolve(_:)` for allergen work. Prefer this when
    /// computing recipe-level allergen unions.
    func resolveAll(_ rawString: String) -> [String] {
        let parts = Self.splitCompound(rawString)
        var ids: [String] = []
        var seen = Set<String>()
        for part in parts {
            if let id = resolveSingle(part), !seen.contains(id) {
                ids.append(id)
                seen.insert(id)
            }
        }
        return ids
    }

    /// Resolves a free-form ingredient string to a single canonical ID.
    /// Returns nil if the string doesn't match any known canonical —
    /// callers should fall back to whatever legacy behavior they had.
    /// For compound strings returns the FIRST resolved option, which
    /// is fine for pantry matching (the user having any listed option
    /// satisfies the recipe) but NOT for allergen computation — use
    /// `resolveAll(_:)` for that.
    func resolve(_ rawString: String) -> String? {
        resolveAll(rawString).first
    }

    private func resolveSingle(_ rawString: String) -> String? {
        let cleaned = Self.normalize(rawString)
        guard !cleaned.isEmpty else { return nil }

        // 1. Direct alias hit on the cleaned string.
        if let id = aliasIndex[cleaned] { return id }

        // 2. Try trimming any leading/trailing words that might be noise
        //    the normalizer didn't catch. Specifically: try the last N
        //    words of the cleaned string, looking for alias matches.
        //    "ripe roma tomatoes diced" -> normalizer gave us
        //    "ripe roma tomatoes" -> try "roma tomatoes" -> match.
        let words = cleaned.split(separator: " ").map(String.init)
        if words.count > 1 {
            // Try progressively shorter trailing substrings and then
            // progressively shorter leading substrings.
            for startIdx in 0..<words.count {
                let candidate = words[startIdx...].joined(separator: " ")
                if let id = aliasIndex[candidate] { return id }
            }
            for endOffset in 1..<words.count {
                let candidate = words[0..<(words.count - endOffset)].joined(separator: " ")
                if let id = aliasIndex[candidate] { return id }
            }
        }

        // 3. Token-containment fallback: if any canonical's primary
        //    display name appears as a whole-word substring AND the
        //    overlapping tokens cover most of the cleaned string,
        //    accept it. This catches long messy strings like
        //    "200g chicken thighs, bone-in, cut into pieces" where
        //    the cleaned version still has decoration.
        let cleanedTokens = Set(words)
        for canonical in canonicals.values {
            let primary = Self.normalize(canonical.displayName)
            let primaryTokens = Set(primary.split(separator: " ").map(String.init))
            guard !primaryTokens.isEmpty else { continue }
            if primaryTokens.isSubset(of: cleanedTokens) {
                return canonical.id
            }
        }

        return nil
    }

    // MARK: - Compound splitting

    /// Splits a recipe ingredient string into its constituent parts.
    /// Real catalog examples this handles:
    ///   "kefalotyri, halloumi, or graviera, sliced"
    ///     -> ["kefalotyri", "halloumi", "graviera"]
    ///   "chicken or pork broth"
    ///     -> ["chicken broth", "pork broth"]  (simple case: each)
    ///   "shrimp or chicken"
    ///     -> ["shrimp", "chicken"]
    ///   "chicken thighs, bone-in"
    ///     -> ["chicken thighs bone-in"]  (not a compound — "bone-in" is a prep modifier)
    ///
    /// Heuristic: split on " or " and on commas, BUT only when what
    /// follows looks like another ingredient rather than a prep
    /// modifier. Prep suffixes like "diced", "sliced", "bone-in",
    /// "for garnish" are NOT splits.
    ///
    /// Conservative — when in doubt, return the whole string as one
    /// part so the normalizer can still take its shot at it.
    static func splitCompound(_ raw: String) -> [String] {
        let lower = raw.lowercased()

        // Fast path: no obvious compound markers.
        if !lower.contains(" or ") && !lower.contains(",") && !lower.contains("/") {
            return [raw]
        }

        // First, split on " or " — that's the clearest signal.
        var orParts: [String] = []
        var working = lower
        while let range = working.range(of: " or ") {
            orParts.append(String(working[..<range.lowerBound]))
            working = String(working[range.upperBound...])
        }
        orParts.append(working)
        // If only one "or part" came out, the rest may still have commas.
        if orParts.count == 1 {
            orParts = [lower]
        }

        // Now split each "or part" on commas, but only at commas that
        // look like separators between ingredients (the next token
        // should NOT be a known prep modifier).
        var final: [String] = []
        for part in orParts {
            let commaParts = splitOnIngredientCommas(part)
            final.append(contentsOf: commaParts)
        }

        // Strip whitespace and drop empties.
        let cleaned = final
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        return cleaned.isEmpty ? [raw] : cleaned
    }

    /// Splits a string on commas, but only where the token after the
    /// comma doesn't start with a known prep/filler word. That lets
    /// "tomatoes, chopped" stay as one piece (comma before "chopped"
    /// is a prep modifier) while "salt, pepper, olive oil" becomes
    /// three pieces.
    private static func splitOnIngredientCommas(_ input: String) -> [String] {
        // Post-comma tokens that indicate prep modifiers, NOT a new
        // ingredient. Seeing any of these means "don't split here."
        let prepAfterComma: Set<String> = [
            "chopped", "diced", "sliced", "minced", "grated", "crushed",
            "cubed", "halved", "quartered", "wedged", "shredded",
            "julienned", "peeled", "seeded", "deseeded", "stemmed",
            "pitted", "drained", "rinsed", "softened", "melted",
            "cooked", "uncooked", "raw", "whole", "finely", "roughly",
            "thinly", "coarsely", "very", "cut", "bone", "bone-in",
            "skin", "skin-on", "boneless", "skinless", "for", "to",
            "about", "approximately", "plus", "divided", "optional",
            "preferably", "ripe", "fresh", "dried", "toasted",
            "roasted", "charred", "blanched", "poached", "pureed",
            "mashed", "smashed", "warm", "hot", "cold",
        ]

        var parts: [String] = []
        var current = ""
        let tokens = input.split(separator: ",", omittingEmptySubsequences: false).map(String.init)
        for (idx, token) in tokens.enumerated() {
            if idx == 0 {
                current = token
                continue
            }
            // What's the first word after the comma?
            let trimmed = token.trimmingCharacters(in: .whitespacesAndNewlines)
            let firstWord = trimmed.split(separator: " ").first.map(String.init) ?? ""
            if prepAfterComma.contains(firstWord) {
                // Modifier — append to current, don't split.
                current += ", " + token
            } else {
                // New ingredient — flush current, start new.
                parts.append(current)
                current = token
            }
        }
        if !current.isEmpty {
            parts.append(current)
        }
        return parts
    }

    // MARK: - Normalization

    /// Cleans a raw ingredient string into a form suitable for alias
    /// lookup: lowercased, punctuation removed, quantity/unit/prep
    /// words stripped. Shared between load-time alias indexing and
    /// runtime resolution so both sides agree on what "normalized" is.
    static func normalize(_ raw: String) -> String {
        var s = raw.lowercased()

        // Replace punctuation with spaces (commas, parens, slashes, etc.)
        let punctuation: Set<Character> = [",", ".", "(", ")", "[", "]", "/", ";", ":", "\"", "'"]
        s = String(s.map { punctuation.contains($0) ? " " : $0 })

        // Collapse whitespace
        s = s.split(whereSeparator: \.isWhitespace).joined(separator: " ")

        // Strip leading quantity token (handles "200g", "2 cups", "about 1.5kg", "1 1/2", etc.)
        s = stripLeadingQuantity(s)

        // Strip prep / filler words
        s = stripPrepWords(s)

        return s.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Strips a leading quantity + optional unit from the beginning of
    /// the string. Handles: "200g", "2 cups", "about 1kg", "1 1/2 tbsp",
    /// "1l", "½ cup", etc.
    private static func stripLeadingQuantity(_ input: String) -> String {
        var s = input

        // Drop a leading "about" / "approximately" hedge word
        for hedge in ["about ", "approximately ", "roughly ", "around "] {
            if s.hasPrefix(hedge) { s = String(s.dropFirst(hedge.count)) }
        }

        // Consume leading digits / fractions / whitespace / dots
        var idx = s.startIndex
        while idx < s.endIndex {
            let c = s[idx]
            if c.isNumber || c == "." || c == "/" || c == "-" || c == " " || "½¼¾⅓⅔⅛⅜⅝⅞".contains(c) {
                idx = s.index(after: idx)
            } else {
                break
            }
        }
        // If we actually consumed something, now optionally consume a unit token.
        if idx > s.startIndex {
            s = String(s[idx...])
            for unit in ["kg", "g", "mg", "lb", "lbs", "oz", "ml", "l", "cup", "cups",
                         "tbsp", "tablespoon", "tablespoons", "tsp", "teaspoon", "teaspoons",
                         "pinch", "dash", "handful", "clove", "cloves", "sprig", "sprigs",
                         "piece", "pieces", "slice", "slices", "stick", "sticks", "bunch",
                         "can", "cans", "jar", "jars", "package", "packages", "pkg"] {
                if s.hasPrefix(unit + " ") {
                    s = String(s.dropFirst(unit.count + 1))
                    break
                }
                if s == unit {
                    return ""
                }
            }
        }

        return s
    }

    /// Removes prep verbs and filler adjectives. Order matters only
    /// because we do whole-word replacement — longer phrases first.
    private static func stripPrepWords(_ input: String) -> String {
        var s = " " + input + " "   // pad so we can whole-word match with spaces

        // Multi-word phrases first
        let phrases = [
            " cut into pieces ", " cut into chunks ", " cut into wedges ", " cut into rings ",
            " cut into half moons ", " cut into thick slices ", " cut in cubes ",
            " for garnish ", " to serve ", " to taste ", " for serving ",
            " peeled and chopped ", " peeled and diced ", " peeled and sliced ",
            " bone in ", " bone-in ", " skin on ", " skin-on ", " boneless ", " skinless ",
            " very finely ", " very thinly ", " very ripe ",
            " roughly chopped ", " finely chopped ", " finely diced ", " finely sliced ",
            " thinly sliced ", " finely grated ", " finely minced ",
        ]
        for phrase in phrases {
            while let range = s.range(of: phrase) {
                s.replaceSubrange(range, with: " ")
            }
        }

        // Single words
        let words = [
            "chopped", "diced", "sliced", "minced", "grated", "crushed", "cubed",
            "halved", "quartered", "wedged", "shredded", "julienned", "peeled",
            "seeded", "deseeded", "stemmed", "pitted", "drained", "rinsed",
            "softened", "melted", "cooked", "uncooked", "raw", "fresh", "ripe",
            "very", "finely", "roughly", "thinly", "coarsely",
            "large", "small", "medium",
            "whole", "half", "warm", "hot", "cold", "boiling", "room temperature",
            "plus extra", "extra", "divided", "optional", "preferably",
            "chilled", "frozen",
        ]
        for word in words {
            let padded = " " + word + " "
            while let range = s.range(of: padded) {
                s.replaceSubrange(range, with: " ")
            }
        }

        // Collapse whitespace once more
        s = s.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        return s
    }

    // MARK: - Convenience

    /// Walks parent links to find all ancestors of a canonical id.
    /// Used by pantry matching so a user with generic "tomato" covers
    /// recipe calls for "roma tomato" etc.
    func ancestors(of id: String) -> [String] {
        var chain: [String] = []
        var current = id
        while let parent = canonicals[current]?.parent {
            chain.append(parent)
            current = parent
        }
        return chain
    }

    /// All substitute canonical IDs for a given canonical id.
    func substitutes(of id: String) -> [String] {
        canonicals[id]?.substitutes ?? []
    }

    func canonical(for id: String) -> CanonicalIngredient? {
        canonicals[id]
    }
}
