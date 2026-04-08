import Foundation

/// A recipe created and submitted by a MealSwipe user, stored in the
/// user_recipes table. Distinct from the catalog Recipe type, which is
/// a bundled JSON row curated by us. Both can be attached to a
/// community post — see CommunityPost.recipeID vs userRecipeID.
struct UserRecipe: Identifiable, Codable, Equatable {
    let id: String
    let userID: String
    var name: String
    var cuisine: String?
    var mood: String?
    var prepTime: Int
    var cookTime: Int
    var servings: Int
    var difficulty: Int
    var ingredients: [UserIngredient]
    var steps: [String]
    var allergens: [String]
    var photoURL: String?
    var createdAt: Date

    var totalTime: Int { prepTime + cookTime }
}

struct UserIngredient: Codable, Equatable, Identifiable {
    var id: UUID = UUID()
    var amount: String
    var unit: String
    var name: String

    enum CodingKeys: String, CodingKey { case amount, unit, name }
}

/// The canonical allergen tokens displayed and stored by the app. The
/// community-guidelines.html doc lists these verbatim (Rule 4) and the
/// terms-of-service.html Section 8 references them under UGC
/// warranties. Do not change without updating both legal docs.
enum Allergen: String, CaseIterable, Identifiable {
    case nuts, dairy, gluten, shellfish, eggs, soy, sesame, fish

    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .nuts:      return "Nuts"
        case .dairy:     return "Dairy"
        case .gluten:    return "Gluten / Wheat"
        case .shellfish: return "Shellfish"
        case .eggs:      return "Eggs"
        case .soy:       return "Soy"
        case .sesame:    return "Sesame"
        case .fish:      return "Fish"
        }
    }
}
