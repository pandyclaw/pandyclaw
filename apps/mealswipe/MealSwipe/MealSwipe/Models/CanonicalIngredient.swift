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
struct CanonicalIngredientBundle: Codable {
    let version: Int
    let ingredients: [CanonicalIngredient]
}
