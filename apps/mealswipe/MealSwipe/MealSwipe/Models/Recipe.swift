import Foundation
import SwiftUI

enum MoodCategory: String, Codable, CaseIterable, Identifiable {
    case healthy = "Healthy"
    case adventurous = "Adventurous"
    case comforting = "Comforting"
    case quick = "Quick"

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .healthy: return "🥗"
        case .adventurous: return "🌍"
        case .comforting: return "🍜"
        case .quick: return "⚡"
        }
    }

    var subtitle: String {
        switch self {
        case .healthy: return "Light, nutritious, fresh"
        case .adventurous: return "Global, exotic, bold flavors"
        case .comforting: return "Cozy, hearty, nostalgic"
        case .quick: return "Under 30 min, minimal prep"
        }
    }

    var color: Color {
        switch self {
        case .healthy: return Color(red: 0.298, green: 0.686, blue: 0.314)
        case .adventurous: return Color(red: 1.0, green: 0.420, blue: 0.208)
        case .comforting: return Color(red: 0.545, green: 0.271, blue: 0.075)
        case .quick: return Color(red: 0.129, green: 0.588, blue: 0.953)
        }
    }

    var icon: String {
        switch self {
        case .healthy: return "leaf.fill"
        case .adventurous: return "globe.americas.fill"
        case .comforting: return "flame.fill"
        case .quick: return "bolt.fill"
        }
    }

    var gradientColors: [Color] {
        switch self {
        case .healthy: return [Color(red: 0.298, green: 0.686, blue: 0.314), Color(red: 0.180, green: 0.490, blue: 0.196)]
        case .adventurous: return [Color(red: 1.0, green: 0.420, blue: 0.208), Color(red: 0.839, green: 0.184, blue: 0.098)]
        case .comforting: return [Color(red: 0.698, green: 0.412, blue: 0.188), Color(red: 0.545, green: 0.271, blue: 0.075)]
        case .quick: return [Color(red: 0.259, green: 0.647, blue: 0.961), Color(red: 0.129, green: 0.588, blue: 0.953)]
        }
    }
}

/// Orthogonal to MoodCategory. Mood describes the vibe (quick,
/// healthy, comforting, adventurous); MealType describes the time of
/// day or occasion the recipe belongs to. A "quick breakfast" is a
/// valid combination of the two axes.
///
/// Added as part of the category expansion — pre-existing recipes get
/// inferred mealType via a classifier script; new recipes always set
/// it explicitly. Decoded as optional so older recipes without the
/// field still load.
enum MealType: String, Codable, CaseIterable, Identifiable, Hashable {
    case breakfast
    case brunch
    case lunch
    case dinner
    case dessert
    case snack
    case appetizer
    case drink
    case side

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .breakfast: return "Breakfast"
        case .brunch: return "Brunch"
        case .lunch: return "Lunch"
        case .dinner: return "Dinner"
        case .dessert: return "Dessert"
        case .snack: return "Snack"
        case .appetizer: return "Appetizer"
        case .drink: return "Drink"
        case .side: return "Side"
        }
    }

    var emoji: String {
        switch self {
        case .breakfast: return "🍳"
        case .brunch: return "🥐"
        case .lunch: return "🥗"
        case .dinner: return "🍽️"
        case .dessert: return "🍰"
        case .snack: return "🥨"
        case .appetizer: return "🥟"
        case .drink: return "🍹"
        case .side: return "🥦"
        }
    }

    var icon: String {
        switch self {
        case .breakfast: return "sun.and.horizon"
        case .brunch: return "sun.max"
        case .lunch: return "takeoutbag.and.cup.and.straw"
        case .dinner: return "fork.knife"
        case .dessert: return "birthday.cake"
        case .snack: return "popcorn"
        case .appetizer: return "party.popper"
        case .drink: return "wineglass"
        case .side: return "leaf"
        }
    }

    /// Display order for the filter bar — meal progression through
    /// a typical day, ending with desserts and sides.
    var displayOrder: Int {
        switch self {
        case .breakfast: return 0
        case .brunch: return 1
        case .lunch: return 2
        case .snack: return 3
        case .appetizer: return 4
        case .dinner: return 5
        case .side: return 6
        case .dessert: return 7
        case .drink: return 8
        }
    }
}

/// Meal prep mode — determines how the weekly plan generator picks
/// recipes. Each mode changes the constraints and optimization
/// target: batch cooking minimizes unique recipes, healthy targets
/// macros, budget minimizes unique ingredients, etc.
enum MealPrepMode: String, CaseIterable, Identifiable, Hashable {
    case balanced = "Balanced"
    case smart = "Smart"
    case batchCook = "Batch Cook"
    case healthy = "Healthy"
    case budget = "Budget"
    case quickWeeknight = "Quick Weeknight"
    case variety = "Max Variety"

    var id: String { rawValue }

    var displayName: String { rawValue }

    var isPro: Bool { self == .smart }

    var description: String {
        switch self {
        case .balanced: return "A mix of cuisines and moods across the week"
        case .smart: return "Personalized picks based on your taste profile"
        case .batchCook: return "Cook 2-3 big recipes, portion for the whole week"
        case .healthy: return "Under 500 cal per meal, high protein, lots of veg"
        case .budget: return "Minimize unique ingredients — fewer items to buy"
        case .quickWeeknight: return "Every dinner under 30 min on weekdays"
        case .variety: return "No repeated cuisines, maximum diversity"
        }
    }

    var icon: String {
        switch self {
        case .balanced: return "scale.3d"
        case .smart: return "brain.head.profile"
        case .batchCook: return "square.stack.3d.up"
        case .healthy: return "heart.circle"
        case .budget: return "dollarsign.circle"
        case .quickWeeknight: return "bolt.circle"
        case .variety: return "globe"
        }
    }

    var emoji: String {
        switch self {
        case .balanced: return "⚖️"
        case .smart: return "🧠"
        case .batchCook: return "🍱"
        case .healthy: return "💪"
        case .budget: return "💰"
        case .quickWeeknight: return "⚡"
        case .variety: return "🌍"
        }
    }
}

enum GroceryCategory: String, CaseIterable, Identifiable {
    case proteins = "Proteins"
    case produce = "Produce"
    case dairy = "Dairy"
    case pantryAndGrains = "Pantry & Grains"
    case condimentsAndSpices = "Condiments & Spices"

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .proteins: return "🥩"
        case .produce: return "🥦"
        case .dairy: return "🧀"
        case .pantryAndGrains: return "🍞"
        case .condimentsAndSpices: return "🫙"
        }
    }
}

struct Nutrition: Codable, Equatable {
    let calories: Int
    let protein: Int
    let carbs: Int
    let fat: Int
}

struct Ingredient: Codable, Identifiable {
    var id: String { "\(amount)\(unit)\(name)" }
    let amount: String
    let unit: String
    let name: String
    /// Optional note for alternatives (e.g., "store-bought, or make fresh with...").
    /// Not scanned by the allergen system — only `name` is used for allergen detection.
    let note: String?

    var groceryCategory: GroceryCategory {
        let lower = name.lowercased()
        let proteins = ["chicken", "salmon", "beef", "pork", "shrimp", "tofu", "egg", "tuna", "lamb", "turkey", "bacon", "sausage", "fish", "prawn", "duck", "steak", "ground meat", "meatball", "crab", "lobster", "scallop", "anchov"]
        let dairy = ["cheese", "milk", "cream", "butter", "yogurt", "mozzarella", "parmesan", "feta", "cheddar", "ricotta", "sour cream", "whipping", "mascarpone", "ghee"]
        let condiments = ["sauce", "oil", "vinegar", "salt", "pepper", "spice", "seasoning", "cumin", "paprika", "oregano", "thyme", "basil", "cinnamon", "turmeric", "chili", "garlic powder", "onion powder", "mustard", "ketchup", "mayo", "sriracha", "soy sauce", "fish sauce", "honey", "sugar", "maple", "vanilla", "curry", "ginger powder", "nutmeg", "cayenne", "coriander", "dressing", "paste", "miso", "sesame oil", "mirin", "sake", "worcestershire"]
        let pantry = ["rice", "pasta", "noodle", "bread", "flour", "tortilla", "wrap", "quinoa", "oat", "cereal", "cracker", "chip", "lentil", "bean", "chickpea", "couscous", "pita", "bun", "panko", "breadcrumb", "stock", "broth", "coconut milk", "can", "peanut", "almond", "walnut", "cashew", "seed", "ramen"]

        if proteins.contains(where: { lower.contains($0) }) { return .proteins }
        if dairy.contains(where: { lower.contains($0) }) { return .dairy }
        if condiments.contains(where: { lower.contains($0) }) { return .condimentsAndSpices }
        if pantry.contains(where: { lower.contains($0) }) { return .pantryAndGrains }
        return .produce
    }
}

struct Recipe: Codable, Identifiable {
    let id: String
    let name: String
    let cuisine: String
    let moodCategory: MoodCategory
    /// Time-of-day / occasion axis. Orthogonal to moodCategory — a
    /// recipe has both a vibe (mood) and a when (mealType). Optional
    /// for backwards compat with recipes predating the field; callers
    /// should use `effectiveMealType` which falls back to `.dinner`.
    let mealType: MealType?
    let prepTime: Int
    let cookTime: Int
    let difficulty: Int
    let calories: Int
    let servings: Int
    let ingredients: [Ingredient]
    let steps: [String]
    let tags: [String]
    let imageName: String
    let unsplashQuery: String
    let resolvedImageURL: String?
    let nutrition: Nutrition
    var trending: Bool
    var isNew: Bool
    let description: String
    let rating: Double
    let ratingCount: Int
    let dietaryTags: [String]
    let photographerName: String?
    let photographerURL: String?
    let unsplashDownloadLocation: String?

    /// Canonical allergens computed by `bake_recipe_allergens.py` from
    /// the canonical ingredient dictionary. This is ground truth —
    /// callers should prefer this over `dietaryTags` for any
    /// safety-critical display or filtering. Empty array means "no
    /// known allergens" AFTER resolution; check `allergenCoverage`
    /// to know whether resolution was complete.
    let computedAllergens: [String]

    /// Resolved canonical ingredient IDs for every ingredient in the
    /// recipe. Duplicates across ingredients are de-duped. Used by
    /// pantry matching and canonical-based search.
    let computedCanonicalIDs: [String]

    /// Quality indicator for the baked allergen data. If `unresolved`
    /// is non-empty the app should NOT claim this recipe is safe for
    /// any allergen the user asked about — some ingredient didn't
    /// resolve and could secretly contain it.
    let allergenCoverage: AllergenCoverage?

    struct AllergenCoverage: Codable, Hashable {
        let total: Int
        let resolved: Int
        let unresolved: [String]

        var isComplete: Bool { unresolved.isEmpty }
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, cuisine, moodCategory, mealType, prepTime, cookTime, difficulty, calories, servings,
             ingredients, steps, tags, imageName, unsplashQuery, resolvedImageURL, nutrition, trending, isNew,
             description, rating, ratingCount, dietaryTags,
             photographerName, photographerURL, unsplashDownloadLocation,
             computedAllergens, computedCanonicalIDs, allergenCoverage
    }

    /// Supabase returns snake_case keys. This enum is only used for decoding.
    private enum SnakeCaseKeys: String, CodingKey {
        case id, name, cuisine, difficulty, calories, servings, ingredients, steps, tags, nutrition, trending, isNew, description, rating
        case moodCategory = "mood_category"
        case mealType = "meal_type"
        case prepTime = "prep_time"
        case cookTime = "cook_time"
        case ratingCount = "rating_count"
        case resolvedImageURL = "image_url"
        case dietaryTags = "dietary_tags"
        case computedAllergens = "computed_allergens"
        case computedCanonicalIDs = "computed_canonical_ids"
        case allergenCoverage = "allergen_coverage"
    }

    init(from decoder: Decoder) throws {
        // Try camelCase first (bundled JSON), fall back to snake_case (Supabase)
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let sc = try decoder.container(keyedBy: SnakeCaseKeys.self)

        id = try c.decode(String.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        cuisine = try c.decode(String.self, forKey: .cuisine)

        if let mood = try? c.decode(MoodCategory.self, forKey: .moodCategory) {
            moodCategory = mood
        } else if let mood = try? sc.decode(MoodCategory.self, forKey: .moodCategory) {
            moodCategory = mood
        } else {
            let raw = (try? c.decode(String.self, forKey: .moodCategory))
                ?? (try? sc.decode(String.self, forKey: .moodCategory)) ?? "Comforting"
            moodCategory = MoodCategory(rawValue: raw) ?? .comforting
        }
        mealType = (try? c.decodeIfPresent(MealType.self, forKey: .mealType))
            ?? (try? sc.decodeIfPresent(MealType.self, forKey: .mealType))
        prepTime = (try? c.decode(Int.self, forKey: .prepTime))
            ?? (try? sc.decode(Int.self, forKey: .prepTime)) ?? 0
        cookTime = (try? c.decode(Int.self, forKey: .cookTime))
            ?? (try? sc.decode(Int.self, forKey: .cookTime)) ?? 0
        difficulty = try c.decode(Int.self, forKey: .difficulty)
        calories = try c.decode(Int.self, forKey: .calories)
        servings = try c.decode(Int.self, forKey: .servings)
        ingredients = try c.decode([Ingredient].self, forKey: .ingredients)
        steps = try c.decode([String].self, forKey: .steps)
        tags = (try? c.decode([String].self, forKey: .tags)) ?? []
        imageName = (try? c.decode(String.self, forKey: .imageName)) ?? ""
        unsplashQuery = (try? c.decode(String.self, forKey: .unsplashQuery)) ?? ""
        resolvedImageURL = (try? c.decodeIfPresent(String.self, forKey: .resolvedImageURL))
            ?? (try? sc.decodeIfPresent(String.self, forKey: .resolvedImageURL))
        nutrition = try c.decode(Nutrition.self, forKey: .nutrition)
        trending = (try? c.decode(Bool.self, forKey: .trending)) ?? false
        isNew = (try? c.decode(Bool.self, forKey: .isNew)) ?? false
        description = try c.decode(String.self, forKey: .description)
        rating = try c.decode(Double.self, forKey: .rating)
        ratingCount = (try? c.decode(Int.self, forKey: .ratingCount))
            ?? (try? sc.decode(Int.self, forKey: .ratingCount)) ?? 0
        dietaryTags = (try? c.decode([String].self, forKey: .dietaryTags))
            ?? (try? sc.decode([String].self, forKey: .dietaryTags)) ?? []
        photographerName = try c.decodeIfPresent(String.self, forKey: .photographerName)
        photographerURL = try c.decodeIfPresent(String.self, forKey: .photographerURL)
        unsplashDownloadLocation = try c.decodeIfPresent(String.self, forKey: .unsplashDownloadLocation)
        computedAllergens = (try? c.decode([String].self, forKey: .computedAllergens))
            ?? (try? sc.decode([String].self, forKey: .computedAllergens)) ?? []
        computedCanonicalIDs = (try? c.decode([String].self, forKey: .computedCanonicalIDs))
            ?? (try? sc.decode([String].self, forKey: .computedCanonicalIDs)) ?? []
        allergenCoverage = (try? c.decode(AllergenCoverage.self, forKey: .allergenCoverage))
            ?? (try? sc.decode(AllergenCoverage.self, forKey: .allergenCoverage))
    }

    // MARK: - Display convenience

    var isLongCook: Bool { totalTime > 120 }
    var isLargeBatch: Bool { servings > 6 }

    var formattedTotalTime: String {
        guard totalTime >= 60 else { return "\(totalTime) min" }
        let hours = totalTime / 60
        let mins = totalTime % 60
        return mins > 0 ? "\(hours)h \(mins)m" : "\(hours)h"
    }

    var hasIncompleteAllergenCoverage: Bool {
        guard let coverage = allergenCoverage else { return false }
        return !coverage.isComplete
    }

    /// Daily value percentages for nutrition bars (based on 2000 cal diet).
    var nutritionDV: (proteinPct: Int, carbsPct: Int, fatPct: Int) {
        (
            proteinPct: min(Int(Double(nutrition.protein) / 50.0 * 100), 999),
            carbsPct: min(Int(Double(nutrition.carbs) / 275.0 * 100), 999),
            fatPct: min(Int(Double(nutrition.fat) / 78.0 * 100), 999)
        )
    }

    /// Non-optional mealType — falls back to `.dinner` for legacy
    /// recipes that predate the field. Most UI code should use this
    /// rather than the raw optional so filter logic doesn't have to
    /// handle nils everywhere.
    var effectiveMealType: MealType {
        mealType ?? .dinner
    }

    // MARK: - Allergen convenience

    /// True if the recipe definitively contains the given allergen tag.
    func contains(allergen: String) -> Bool {
        computedAllergens.contains(allergen)
    }

    /// True if the recipe is safe to eat for someone avoiding the given
    /// allergen. **Fails safe** — if the allergen resolution wasn't
    /// complete for this recipe (some ingredients didn't resolve),
    /// returns false because we can't make a safety claim.
    func isSafe(avoiding allergen: String) -> Bool {
        guard let coverage = allergenCoverage, coverage.isComplete else { return false }
        return !computedAllergens.contains(allergen)
    }

    /// True if safe for all of the given allergens. Fail-safe.
    func isSafe(avoiding allergens: Set<String>) -> Bool {
        guard let coverage = allergenCoverage, coverage.isComplete else { return false }
        return computedAllergens.allSatisfy { !allergens.contains($0) }
    }

    var totalTime: Int { prepTime + cookTime }

    var difficultyText: String {
        switch difficulty {
        case 1: return "Easy"
        case 2: return "Medium"
        case 3: return "Hard"
        default: return "Easy"
        }
    }

    var foodSymbol: String {
        switch moodCategory {
        case .healthy: return ["leaf.fill", "carrot.fill", "fish.fill", "cup.and.saucer.fill"].randomElement()!
        case .adventurous: return ["flame.fill", "globe.americas.fill", "star.fill", "sparkles"].randomElement()!
        case .comforting: return ["heart.fill", "house.fill", "mug.fill", "flame.fill"].randomElement()!
        case .quick: return ["bolt.fill", "clock.fill", "timer", "zap"].randomElement()!
        }
    }

    var gradientForImage: [Color] {
        let base = moodCategory.color
        return [base.opacity(0.8), base.opacity(0.4), Color(red: 0.04, green: 0.04, blue: 0.04)]
    }
}

enum MealSlot: String, CaseIterable, Identifiable {
    case breakfast = "Breakfast"
    case lunch = "Lunch"
    case dinner = "Dinner"

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .breakfast: return "🌅"
        case .lunch: return "☀️"
        case .dinner: return "🌙"
        }
    }
}

struct DayPlan: Identifiable, Codable {
    let id: String
    var breakfastID: String?
    var lunchID: String?
    var dinnerID: String?

    func recipeID(for slot: MealSlot) -> String? {
        switch slot {
        case .breakfast: return breakfastID
        case .lunch: return lunchID
        case .dinner: return dinnerID
        }
    }

    mutating func setRecipe(_ recipeID: String?, for slot: MealSlot) {
        switch slot {
        case .breakfast: breakfastID = recipeID
        case .lunch: lunchID = recipeID
        case .dinner: dinnerID = recipeID
        }
    }

    var allRecipeIDs: [String] {
        [breakfastID, lunchID, dinnerID].compactMap { $0 }
    }
}

struct GroceryItem: Identifiable {
    let id: String
    let name: String
    let amount: String
    let unit: String
    let category: GroceryCategory
    var isBought: Bool = false
    /// If this ingredient has a homemade alternative, this note describes it.
    /// Items with this set appear in the "Optional Homemade" section.
    var homemadeNote: String? = nil

    init(name: String, amount: String, unit: String, category: GroceryCategory, homemadeNote: String? = nil) {
        self.id = name.lowercased()
        self.name = name
        self.amount = amount
        self.unit = unit
        self.category = category
        self.homemadeNote = homemadeNote
    }
}
