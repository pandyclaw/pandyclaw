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
    let trending: Bool
    let isNew: Bool
    let description: String
    let rating: Double
    let ratingCount: Int
    let dietaryTags: [String]
    let photographerName: String?
    let photographerURL: String?
    let unsplashDownloadLocation: String?

    private enum CodingKeys: String, CodingKey {
        case id, name, cuisine, moodCategory, prepTime, cookTime, difficulty, calories, servings,
             ingredients, steps, tags, imageName, unsplashQuery, resolvedImageURL, nutrition, trending, isNew,
             description, rating, ratingCount, dietaryTags,
             photographerName, photographerURL, unsplashDownloadLocation
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        cuisine = try c.decode(String.self, forKey: .cuisine)
        moodCategory = try c.decode(MoodCategory.self, forKey: .moodCategory)
        prepTime = try c.decode(Int.self, forKey: .prepTime)
        cookTime = try c.decode(Int.self, forKey: .cookTime)
        difficulty = try c.decode(Int.self, forKey: .difficulty)
        calories = try c.decode(Int.self, forKey: .calories)
        servings = try c.decode(Int.self, forKey: .servings)
        ingredients = try c.decode([Ingredient].self, forKey: .ingredients)
        steps = try c.decode([String].self, forKey: .steps)
        tags = try c.decode([String].self, forKey: .tags)
        imageName = try c.decode(String.self, forKey: .imageName)
        unsplashQuery = try c.decode(String.self, forKey: .unsplashQuery)
        resolvedImageURL = try c.decodeIfPresent(String.self, forKey: .resolvedImageURL)
        nutrition = try c.decode(Nutrition.self, forKey: .nutrition)
        trending = try c.decode(Bool.self, forKey: .trending)
        isNew = try c.decode(Bool.self, forKey: .isNew)
        description = try c.decode(String.self, forKey: .description)
        rating = try c.decode(Double.self, forKey: .rating)
        ratingCount = (try? c.decode(Int.self, forKey: .ratingCount)) ?? 0
        dietaryTags = (try? c.decode([String].self, forKey: .dietaryTags)) ?? []
        photographerName = try c.decodeIfPresent(String.self, forKey: .photographerName)
        photographerURL = try c.decodeIfPresent(String.self, forKey: .photographerURL)
        unsplashDownloadLocation = try c.decodeIfPresent(String.self, forKey: .unsplashDownloadLocation)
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
    let id = UUID()
    let name: String
    let amount: String
    let unit: String
    let category: GroceryCategory
    var isBought: Bool = false
}
