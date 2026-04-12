import Foundation
import SwiftUI

/// Lightweight recipe metadata used for browsing, filtering, and card display.
/// ~200 bytes per recipe vs ~2-3 KB for full Recipe. At 10K recipes this is
/// ~2 MB in memory — small enough to hold the entire catalog locally.
///
/// The full `Recipe` (with ingredients, steps, nutrition) is loaded on demand
/// when the user taps a card to view the detail screen.
struct RecipeIndex: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let cuisine: String
    let moodCategory: MoodCategory
    let mealType: MealType?
    let prepTime: Int
    let cookTime: Int
    let difficulty: Int
    let calories: Int
    let servings: Int
    let description: String
    let rating: Double
    let ratingCount: Int
    let imageURL: String?
    let tags: [String]
    let dietaryTags: [String]
    let computedAllergens: [String]
    let computedCanonicalIDs: [String]
    let allergenCoverage: Recipe.AllergenCoverage?
    var trending: Bool
    var isNew: Bool

    // MARK: - Supabase snake_case decoding

    enum CodingKeys: String, CodingKey {
        case id, name, cuisine, description, tags, rating, difficulty, calories, servings
        case moodCategory = "mood_category"
        case mealType = "meal_type"
        case prepTime = "prep_time"
        case cookTime = "cook_time"
        case ratingCount = "rating_count"
        case imageURL = "image_url"
        case dietaryTags = "dietary_tags"
        case computedAllergens = "computed_allergens"
        case computedCanonicalIDs = "computed_canonical_ids"
        case allergenCoverage = "allergen_coverage"
        case trending, isNew
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        cuisine = try c.decode(String.self, forKey: .cuisine)
        // Support both camelCase (local cache) and snake_case (Supabase)
        if let mood = try? c.decode(MoodCategory.self, forKey: .moodCategory) {
            moodCategory = mood
        } else {
            let raw = try c.decode(String.self, forKey: .moodCategory)
            moodCategory = MoodCategory(rawValue: raw) ?? .comforting
        }
        mealType = try? c.decodeIfPresent(MealType.self, forKey: .mealType)
        prepTime = try c.decode(Int.self, forKey: .prepTime)
        cookTime = try c.decode(Int.self, forKey: .cookTime)
        difficulty = try c.decode(Int.self, forKey: .difficulty)
        calories = try c.decode(Int.self, forKey: .calories)
        servings = try c.decode(Int.self, forKey: .servings)
        description = (try? c.decode(String.self, forKey: .description)) ?? ""
        rating = try c.decode(Double.self, forKey: .rating)
        ratingCount = (try? c.decode(Int.self, forKey: .ratingCount)) ?? 0
        imageURL = try c.decodeIfPresent(String.self, forKey: .imageURL)
        tags = (try? c.decode([String].self, forKey: .tags)) ?? []
        dietaryTags = (try? c.decode([String].self, forKey: .dietaryTags)) ?? []
        computedAllergens = (try? c.decode([String].self, forKey: .computedAllergens)) ?? []
        computedCanonicalIDs = (try? c.decode([String].self, forKey: .computedCanonicalIDs)) ?? []
        allergenCoverage = try? c.decode(Recipe.AllergenCoverage.self, forKey: .allergenCoverage)
        trending = (try? c.decode(Bool.self, forKey: .trending)) ?? false
        isNew = (try? c.decode(Bool.self, forKey: .isNew)) ?? false
    }

    /// Create a RecipeIndex from a full Recipe (for migration / fallback).
    init(from recipe: Recipe) {
        id = recipe.id
        name = recipe.name
        cuisine = recipe.cuisine
        moodCategory = recipe.moodCategory
        mealType = recipe.mealType
        prepTime = recipe.prepTime
        cookTime = recipe.cookTime
        difficulty = recipe.difficulty
        calories = recipe.calories
        servings = recipe.servings
        description = recipe.description
        rating = recipe.rating
        ratingCount = recipe.ratingCount
        imageURL = recipe.resolvedImageURL
        tags = recipe.tags
        dietaryTags = recipe.dietaryTags
        computedAllergens = recipe.computedAllergens
        computedCanonicalIDs = recipe.computedCanonicalIDs
        allergenCoverage = recipe.allergenCoverage
        trending = recipe.trending
        isNew = recipe.isNew
    }

    // MARK: - Computed properties (same as Recipe)

    var totalTime: Int { prepTime + cookTime }

    var effectiveMealType: MealType { mealType ?? .dinner }

    var hasIncompleteAllergenCoverage: Bool {
        guard let coverage = allergenCoverage else { return false }
        return !coverage.isComplete
    }

    func contains(allergen: String) -> Bool {
        computedAllergens.contains(allergen)
    }

    func isSafe(avoiding allergen: String) -> Bool {
        guard let coverage = allergenCoverage, coverage.isComplete else { return false }
        return !computedAllergens.contains(allergen)
    }

    func isSafe(avoiding allergens: Set<String>) -> Bool {
        guard let coverage = allergenCoverage, coverage.isComplete else { return false }
        return computedAllergens.allSatisfy { !allergens.contains($0) }
    }

    var difficultyText: String {
        switch difficulty {
        case 1: return "Easy"
        case 2: return "Medium"
        case 3: return "Hard"
        default: return "Easy"
        }
    }

    var formattedTotalTime: String {
        guard totalTime >= 60 else { return "\(totalTime) min" }
        let hours = totalTime / 60
        let mins = totalTime % 60
        return mins > 0 ? "\(hours)h \(mins)m" : "\(hours)h"
    }

    // MARK: - Hashable

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    static func == (lhs: RecipeIndex, rhs: RecipeIndex) -> Bool {
        lhs.id == rhs.id
    }
}
