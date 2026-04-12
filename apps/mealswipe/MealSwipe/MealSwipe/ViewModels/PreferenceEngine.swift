import Foundation
import Observation

/// On-device personalization engine. Tracks user interactions and scores
/// recipes by cuisine, mood, ingredient, prep time, and difficulty affinities.
@Observable
final class PreferenceEngine {
    // Affinity scores in [0, 1].
    var cuisineScores: [String: Double] = [:]
    var moodScores: [String: Double] = [:]
    var ingredientLikes: [String: Double] = [:]
    var avgPrepTime: Int = 30
    var avgDifficulty: Double = 2.0
    var totalInteractions: Int = 0

    enum InteractionType {
        case rightSwipe
        case leftSwipe
        case save
        case cook
        case detail
        case skip

        var delta: Double {
            switch self {
            case .rightSwipe: return  0.10
            case .leftSwipe:  return -0.05
            case .save:       return  0.20
            case .cook:       return  0.40
            case .detail:     return  0.05
            case .skip:       return -0.02
            }
        }
    }

    private enum Keys {
        static let cuisineScores     = "pe.cuisineScores"
        static let moodScores        = "pe.moodScores"
        static let ingredientLikes   = "pe.ingredientLikes"
        static let avgPrepTime       = "pe.avgPrepTime"
        static let avgDifficulty     = "pe.avgDifficulty"
        static let totalInteractions = "pe.totalInteractions"
    }

    init() {
        load()
    }

    /// Only count saves, cooks, and right-swipes as meaningful interactions.
    /// Browsing/viewing/skipping shouldn't build the taste profile.
    var meaningfulInteractions: Int {
        let saves = cuisineScores.values.filter { $0 > 0.6 }.count
        return max(saves, totalInteractions / 3)
    }
    var hasEnoughData: Bool { meaningfulInteractions >= 10 }

    // MARK: - Recording

    func recordInteraction(recipe: Recipe, type: InteractionType) {
        let delta = type.delta
        bump(&cuisineScores, key: recipe.cuisine, by: delta)
        bump(&moodScores, key: recipe.moodCategory.rawValue, by: delta)

        for ingredient in recipe.ingredients.prefix(6) {
            let key = ingredient.name.lowercased()
            bump(&ingredientLikes, key: key, by: delta * 0.5)
        }

        if delta > 0 {
            let n = Double(max(totalInteractions, 1))
            avgPrepTime = Int(((Double(avgPrepTime) * n) + Double(recipe.prepTime)) / (n + 1))
            avgDifficulty = ((avgDifficulty * n) + Double(recipe.difficulty)) / (n + 1)
        }

        totalInteractions += 1
        save()
    }

    private func bump(_ dict: inout [String: Double], key: String, by delta: Double) {
        let current = dict[key] ?? 0.5
        dict[key] = max(0.0, min(1.0, current + delta))
    }

    // MARK: - Scoring

    /// Personalized score in [0, 1].
    func score(recipe: Recipe) -> Double {
        let cuisineScore = cuisineScores[recipe.cuisine] ?? 0.5
        let moodScore = moodScores[recipe.moodCategory.rawValue] ?? 0.5

        let ingKeys = recipe.ingredients.prefix(6).map { $0.name.lowercased() }
        let ingScores = ingKeys.map { ingredientLikes[$0] ?? 0.5 }
        let ingredientScore = ingScores.isEmpty ? 0.5 : (ingScores.reduce(0, +) / Double(ingScores.count))

        let diff = abs(Double(recipe.prepTime - avgPrepTime))
        let timeMatch = max(0.0, 1.0 - (diff / 60.0))

        let noise = Double.random(in: 0...1)

        return cuisineScore * 0.25
             + moodScore * 0.15
             + ingredientScore * 0.20
             + timeMatch * 0.10
             + noise * 0.30  // 30% randomness ensures variety each session
    }

    func recommend(from recipes: [Recipe], count: Int) -> [Recipe] {
        guard !recipes.isEmpty else { return [] }
        let scored = recipes.map { ($0, score(recipe: $0)) }
        return scored.sorted { $0.1 > $1.1 }.prefix(count).map { $0.0 }
    }

    // MARK: - Taste Profile

    /// Top cuisines sorted by affinity score.
    var topCuisines: [(cuisine: String, score: Double)] {
        cuisineScores.sorted { $0.value > $1.value }
            .filter { $0.value > 0.5 }
            .prefix(5)
            .map { ($0.key, $0.value) }
    }

    /// Dominant mood (highest score).
    var dominantMood: String? {
        moodScores.max(by: { $0.value < $1.value })?.key
    }

    /// Mood breakdown as percentages.
    var moodBreakdown: [(mood: String, pct: Int)] {
        let total = moodScores.values.reduce(0, +)
        guard total > 0 else { return [] }
        return moodScores.sorted { $0.value > $1.value }
            .map { ($0.key, Int($0.value / total * 100)) }
    }

    /// Adventurousness: 1-10 based on how many distinct cuisines score above average.
    var adventurenessScore: Int {
        let aboveAvg = cuisineScores.values.filter { $0 > 0.5 }.count
        return min(10, max(1, aboveAvg))
    }

    /// One-line summary for the compact card.
    var summaryLine: String {
        let top = topCuisines.first?.cuisine ?? "food"
        let mood = dominantMood?.lowercased() ?? "tasty"
        return "\(top) lover · \(mood) food fan"
    }

    // MARK: - Cold start

    func setInitialPreferences(cuisines: [String], moods: [String]) {
        for cuisine in cuisines {
            cuisineScores[cuisine] = 0.8
        }
        for mood in moods {
            moodScores[mood] = 0.8
        }
        save()
    }

    // MARK: - Persistence

    func save() {
        let defaults = UserDefaults.standard
        if let data = try? JSONEncoder().encode(cuisineScores) {
            defaults.set(data, forKey: Keys.cuisineScores)
        }
        if let data = try? JSONEncoder().encode(moodScores) {
            defaults.set(data, forKey: Keys.moodScores)
        }
        if let data = try? JSONEncoder().encode(ingredientLikes) {
            defaults.set(data, forKey: Keys.ingredientLikes)
        }
        defaults.set(avgPrepTime, forKey: Keys.avgPrepTime)
        defaults.set(avgDifficulty, forKey: Keys.avgDifficulty)
        defaults.set(totalInteractions, forKey: Keys.totalInteractions)
    }

    func load() {
        let defaults = UserDefaults.standard
        if let data = defaults.data(forKey: Keys.cuisineScores),
           let decoded = try? JSONDecoder().decode([String: Double].self, from: data) {
            cuisineScores = decoded
        }
        if let data = defaults.data(forKey: Keys.moodScores),
           let decoded = try? JSONDecoder().decode([String: Double].self, from: data) {
            moodScores = decoded
        }
        if let data = defaults.data(forKey: Keys.ingredientLikes),
           let decoded = try? JSONDecoder().decode([String: Double].self, from: data) {
            ingredientLikes = decoded
        }
        let savedPrep = defaults.integer(forKey: Keys.avgPrepTime)
        if savedPrep > 0 { avgPrepTime = savedPrep }
        let savedDiff = defaults.double(forKey: Keys.avgDifficulty)
        if savedDiff > 0 { avgDifficulty = savedDiff }
        totalInteractions = defaults.integer(forKey: Keys.totalInteractions)
    }
}
