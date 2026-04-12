import Foundation

/// A canonical ingredient — one entry in the master dictionary that
/// every free-form recipe ingredient string gets resolved to. Users
/// add canonicals to their pantry (not free-form strings) so matching
/// is deterministic and unambiguous.
///
/// Loaded from Resources/canonical-ingredients.json at launch.
struct CanonicalIngredient: Codable, Identifiable, Hashable {
    let id: String                  // snake_case slug, e.g. "roma_tomato"
    let displayName: String         // "Roma Tomato"
    let category: IngredientCategory
    let emoji: String?
    let aliases: [String]           // lowercased match strings, catalog-grounded
    let parent: String?             // optional parent canonical id (roma -> tomato)
    let substitutes: [String]       // optional list of canonical ids that can stand in
    let allergens: [String]         // allergen tag strings: gluten, dairy, egg, etc.

    // The JSON uses `name` not `displayName`, and lacks some fields.
    // Map them here so the in-memory model has stable names while we
    // stay compatible with the catalog-generated file.
    enum CodingKeys: String, CodingKey {
        case id
        case displayName = "name"
        case category
        case emoji
        case aliases
        case parent
        case substitutes
        case allergens
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        displayName = try c.decode(String.self, forKey: .displayName)
        category = try c.decode(IngredientCategory.self, forKey: .category)
        emoji = try c.decodeIfPresent(String.self, forKey: .emoji)
        aliases = try c.decodeIfPresent([String].self, forKey: .aliases) ?? []
        parent = try c.decodeIfPresent(String.self, forKey: .parent)
        substitutes = try c.decodeIfPresent([String].self, forKey: .substitutes) ?? []
        allergens = try c.decodeIfPresent([String].self, forKey: .allergens) ?? []
    }
}

enum IngredientCategory: String, Codable, CaseIterable, Hashable {
    case produce
    case proteins
    case dairy
    case grains
    case pantry
    case condiments
    case spices
    case frozen
    case baking

    // The canonical-ingredients.json uses different category names than
    // the Swift enum. Map them here so the JSON decodes correctly.
    init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        switch raw {
        case "produce":            self = .produce
        case "meat_seafood":       self = .proteins
        case "dairy_eggs":         self = .dairy
        case "pantry_grains":      self = .grains
        case "condiments_sauces":  self = .condiments
        case "spices_herbs":       self = .spices
        case "beverages_alcohol":  self = .pantry
        case "prepared_other":     self = .pantry
        case "baking":             self = .baking
        default:
            // Try raw value as fallback
            if let cat = IngredientCategory(rawValue: raw) {
                self = cat
            } else {
                self = .pantry
            }
        }
    }

    /// Order used for grouped display in the pantry view and picker.
    /// Rough "supermarket aisle" order: fresh stuff first, shelf-stable
    /// after, baking last (since people browse less often there).
    var displayOrder: Int {
        switch self {
        case .produce: return 0
        case .proteins: return 1
        case .dairy: return 2
        case .grains: return 3
        case .frozen: return 4
        case .pantry: return 5
        case .condiments: return 6
        case .spices: return 7
        case .baking: return 8
        }
    }

    var displayName: String {
        switch self {
        case .produce: return "Produce"
        case .proteins: return "Proteins"
        case .dairy: return "Dairy & Eggs"
        case .grains: return "Grains & Starches"
        case .frozen: return "Frozen"
        case .pantry: return "Pantry"
        case .condiments: return "Condiments & Sauces"
        case .spices: return "Spices & Dry"
        case .baking: return "Baking"
        }
    }

    var icon: String {
        switch self {
        case .produce: return "leaf"
        case .proteins: return "fish"
        case .dairy: return "drop"
        case .grains: return "square.stack.3d.up"
        case .frozen: return "snowflake"
        case .pantry: return "archivebox"
        case .condiments: return "takeoutbag.and.cup.and.straw"
        case .spices: return "sparkle"
        case .baking: return "birthday.cake"
        }
    }
}

/// Top-level JSON envelope for the bundled canonical dictionary.
/// The JSON file uses `canonicals` as the key name; we map it to
/// `ingredients` for the in-memory model.
struct CanonicalIngredientBundle: Codable {
    let version: Int
    let ingredients: [CanonicalIngredient]

    enum CodingKeys: String, CodingKey {
        case version
        case ingredients = "canonicals"
    }
}
