import Foundation
import SwiftUI

@Observable
final class RecipeStore {
    @ObservationIgnored var preferenceEngine = PreferenceEngine()
    var allRecipes: [Recipe] = []
    var savedRecipeIDs: Set<String> = []
    var selectedMood: MoodCategory?
    var selectedCuisine: String? = nil
    // Dietary preferences (persisted in UserDefaults)
    var prefVegetarian: Bool = UserDefaults.standard.bool(forKey: "pref_vegetarian") {
        didSet { UserDefaults.standard.set(prefVegetarian, forKey: "pref_vegetarian"); scheduleReload() }
    }
    var prefVegan: Bool = UserDefaults.standard.bool(forKey: "pref_vegan") {
        didSet { UserDefaults.standard.set(prefVegan, forKey: "pref_vegan"); scheduleReload() }
    }
    var prefGlutenFree: Bool = UserDefaults.standard.bool(forKey: "pref_glutenFree") {
        didSet { UserDefaults.standard.set(prefGlutenFree, forKey: "pref_glutenFree"); scheduleReload() }
    }
    var prefDairyFree: Bool = UserDefaults.standard.bool(forKey: "pref_dairyFree") {
        didSet { UserDefaults.standard.set(prefDairyFree, forKey: "pref_dairyFree"); scheduleReload() }
    }
    var prefNutFree: Bool = UserDefaults.standard.bool(forKey: "pref_nutFree") {
        didSet { UserDefaults.standard.set(prefNutFree, forKey: "pref_nutFree"); scheduleReload() }
    }

    @ObservationIgnored private var reloadWorkItem: DispatchWorkItem?

    private func scheduleReload() {
        reloadWorkItem?.cancel()
        let item = DispatchWorkItem { [weak self] in self?.loadFeedRecipes() }
        reloadWorkItem = item
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15, execute: item)
    }
    var currentFeedRecipes: [Recipe] = []
    var currentIndex: Int = 0
    var weekPlan: [DayPlan] = (0..<7).map { DayPlan(id: "day\($0)") }

    // Save cap — free tier gets 30 saved recipes
    static let savedRecipeCap = 30
    // Mirror of subscription premium state; views sync this in .onAppear
    var isPremium: Bool = false
    var savedCount: Int { savedRecipeIDs.count }
    var canSaveRecipe: Bool { isPremium || savedCount < Self.savedRecipeCap }

    private let savedKey = "savedRecipeIDs"
    private let mealPlanKey = "weekMealPlan"

    init() {
        loadRecipes()
        loadSavedIDs()
        loadMealPlan()
        loadFeedRecipes()
    }

    private func loadRecipes() {
        guard let url = Bundle.main.url(forResource: "recipes", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return }
        allRecipes = (try? JSONDecoder().decode([Recipe].self, from: data)) ?? []
    }

    private func loadSavedIDs() {
        if let arr = UserDefaults.standard.stringArray(forKey: savedKey) {
            savedRecipeIDs = Set(arr)
        }
    }

    private func persistSavedIDs() {
        UserDefaults.standard.set(Array(savedRecipeIDs), forKey: savedKey)
    }

    func loadFeedRecipes() {
        var pool = allRecipes
        if let mood = selectedMood { pool = pool.filter { $0.moodCategory == mood } }
        if let cuisine = selectedCuisine { pool = pool.filter { $0.cuisine == cuisine } }
        // Apply dietary filters
        if prefVegan { pool = pool.filter { $0.dietaryTags.contains("vegan") } }
        else if prefVegetarian { pool = pool.filter { $0.dietaryTags.contains("vegetarian") || $0.dietaryTags.contains("vegan") } }
        if prefGlutenFree { pool = pool.filter { $0.dietaryTags.contains("gluten-free") } }
        if prefDairyFree { pool = pool.filter { $0.dietaryTags.contains("dairy-free") || $0.dietaryTags.contains("vegan") } }
        // Fallback: if filters too narrow, use all recipes
        if pool.isEmpty { pool = allRecipes }
        var shuffled: [Recipe]
        if preferenceEngine.hasEnoughData {
            // Sort by personalized preference score.
            shuffled = pool.sorted { preferenceEngine.score(recipe: $0) > preferenceEngine.score(recipe: $1) }
        } else {
            shuffled = pool.shuffled()
        }
        // Soft-prioritize recipes matching onboarding "dietaryPreferences"
        let prefs = UserDefaults.standard.stringArray(forKey: "dietaryPreferences") ?? []
        if !prefs.isEmpty {
            let prefSet = Set(prefs)
            let matching = shuffled.filter { !prefSet.isDisjoint(with: $0.dietaryTags) }
            let rest = shuffled.filter { prefSet.isDisjoint(with: $0.dietaryTags) }
            shuffled = matching + rest
        }
        currentFeedRecipes = shuffled
        currentIndex = 0
    }

    func selectCuisine(_ cuisine: String?) {
        selectedCuisine = cuisine
        loadFeedRecipes()
    }

    func selectMood(_ mood: MoodCategory?) {
        selectedMood = mood
        loadFeedRecipes()
    }

    @discardableResult
    func saveRecipe(_ recipe: Recipe) -> Bool {
        guard canSaveRecipe || savedRecipeIDs.contains(recipe.id) else { return false }
        let wasAlreadySaved = savedRecipeIDs.contains(recipe.id)
        savedRecipeIDs.insert(recipe.id)
        persistSavedIDs()
        if !wasAlreadySaved {
            preferenceEngine.recordInteraction(recipe: recipe, type: .save)
        }
        return true
    }

    func unsaveRecipe(_ recipe: Recipe) {
        savedRecipeIDs.remove(recipe.id)
        persistSavedIDs()
    }

    func isSaved(_ recipe: Recipe) -> Bool {
        savedRecipeIDs.contains(recipe.id)
    }

    func toggleSaved(_ recipe: Recipe) {
        if isSaved(recipe) {
            unsaveRecipe(recipe)
        } else {
            saveRecipe(recipe)
        }
    }

    var savedRecipes: [Recipe] {
        allRecipes.filter { savedRecipeIDs.contains($0.id) }
    }

    func savedRecipes(for mood: MoodCategory) -> [Recipe] {
        savedRecipes.filter { $0.moodCategory == mood }
    }

    var remainingCards: [Recipe] {
        guard currentIndex < currentFeedRecipes.count else { return [] }
        return Array(currentFeedRecipes[currentIndex...])
    }

    func advanceCard(saved: Bool) {
        if currentIndex < currentFeedRecipes.count {
            let recipe = currentFeedRecipes[currentIndex]
            if saved {
                saveRecipe(recipe)
                preferenceEngine.recordInteraction(recipe: recipe, type: .rightSwipe)
            } else {
                preferenceEngine.recordInteraction(recipe: recipe, type: .leftSwipe)
            }
        }
        currentIndex += 1
    }

    var hasMoreCards: Bool {
        // If we've exhausted the deck, auto-reshuffle so user always has cards
        if currentIndex >= currentFeedRecipes.count && !currentFeedRecipes.isEmpty {
            return false  // Show "seen everything" briefly, Shuffle button resets
        }
        return currentIndex < currentFeedRecipes.count && !currentFeedRecipes.isEmpty
    }

    // Auto-reload when needed (call from view on appear)
    func ensureCardsLoaded() {
        if currentFeedRecipes.isEmpty && !allRecipes.isEmpty {
            loadFeedRecipes()
        }
    }

    var topCard: Recipe? {
        guard currentIndex < currentFeedRecipes.count else { return nil }
        return currentFeedRecipes[currentIndex]
    }

    // MARK: - Home Feed Sections

    var trendingRecipes: [Recipe] {
        allRecipes.filter { $0.trending }
    }

    var quickRecipes: [Recipe] {
        allRecipes.filter { $0.totalTime <= 30 }
    }

    var adventurousRecipes: [Recipe] {
        allRecipes.filter { $0.moodCategory == .adventurous }
    }

    var comfortingRecipes: [Recipe] {
        allRecipes.filter { $0.moodCategory == .comforting }
    }

    var featuredRecipes: [Recipe] {
        Array(allRecipes.filter { $0.trending || $0.isNew }.prefix(5))
    }

    // MARK: - Meal Prep

    func addToMealPlan(recipeID: String, day: Int, slot: MealSlot) {
        guard day >= 0, day < 7 else { return }
        weekPlan[day].setRecipe(recipeID, for: slot)
        persistMealPlan()
    }

    func removeFromMealPlan(day: Int, slot: MealSlot) {
        guard day >= 0, day < 7 else { return }
        weekPlan[day].setRecipe(nil, for: slot)
        persistMealPlan()
    }

    func generateWeeklyPlan() {
        let healthy = allRecipes.filter { $0.moodCategory == .healthy }.shuffled()
        let quick = allRecipes.filter { $0.moodCategory == .quick }.shuffled()
        let comforting = allRecipes.filter { $0.moodCategory == .comforting }.shuffled()
        let adventurous = allRecipes.filter { $0.moodCategory == .adventurous }.shuffled()

        var usedIDs = Set<String>()

        func pick(from pool: [Recipe]) -> Recipe? {
            pool.first { !usedIDs.contains($0.id) }
        }

        for day in 0..<7 {
            // Breakfast → quick recipes
            let breakfast = pick(from: quick) ?? quick.first
            if let b = breakfast { usedIDs.insert(b.id) }

            // Lunch → healthy recipes
            let lunch = pick(from: healthy) ?? healthy.first
            if let l = lunch { usedIDs.insert(l.id) }

            // Dinner → alternate comforting / adventurous
            let dinnerPool = day % 2 == 0 ? comforting : adventurous
            let dinner = pick(from: dinnerPool) ?? comforting.first ?? adventurous.first
            if let d = dinner { usedIDs.insert(d.id) }

            weekPlan[day].setRecipe(breakfast?.id, for: .breakfast)
            weekPlan[day].setRecipe(lunch?.id, for: .lunch)
            weekPlan[day].setRecipe(dinner?.id, for: .dinner)
        }
        persistMealPlan()
    }

    var weeklyStats: (totalCalories: Int, totalPrepTime: Int, uniqueIngredients: Int, mealsPlanned: Int) {
        var calories = 0
        var prepTime = 0
        var ingredients: Set<String> = []
        var meals = 0

        for plan in weekPlan {
            for recipeID in plan.allRecipeIDs {
                if let recipe = allRecipes.first(where: { $0.id == recipeID }) {
                    calories += recipe.nutrition.calories
                    prepTime += recipe.totalTime
                    for ing in recipe.ingredients {
                        ingredients.insert(ing.name.lowercased())
                    }
                    meals += 1
                }
            }
        }
        return (calories, prepTime, ingredients.count, meals)
    }

    func generateGroceryList() -> [GroceryItem] {
        var combined: [String: (amount: String, unit: String, category: GroceryCategory)] = [:]

        for plan in weekPlan {
            for recipeID in plan.allRecipeIDs {
                guard let recipe = allRecipes.first(where: { $0.id == recipeID }) else { continue }
                for ingredient in recipe.ingredients {
                    let key = ingredient.name.lowercased()
                    if combined[key] == nil {
                        combined[key] = (ingredient.amount, ingredient.unit, ingredient.groceryCategory)
                    } else {
                        let existing = combined[key]!
                        if let existingNum = Double(existing.amount), let newNum = Double(ingredient.amount),
                           existing.unit == ingredient.unit {
                            combined[key] = ("\(Int(existingNum + newNum))", existing.unit, existing.category)
                        }
                    }
                }
            }
        }

        return combined.map { key, value in
            GroceryItem(name: key, amount: value.amount, unit: value.unit, category: value.category)
        }
        .sorted { $0.name < $1.name }
    }

    private func persistMealPlan() {
        if let data = try? JSONEncoder().encode(weekPlan) {
            UserDefaults.standard.set(data, forKey: mealPlanKey)
        }
    }

    private func loadMealPlan() {
        guard let data = UserDefaults.standard.data(forKey: mealPlanKey),
              let plan = try? JSONDecoder().decode([DayPlan].self, from: data),
              plan.count == 7 else { return }
        weekPlan = plan
    }

    func resetSavedRecipes() {
        savedRecipeIDs.removeAll()
        persistSavedIDs()
    }

    func resetMealPlans() {
        weekPlan = (0..<7).map { DayPlan(id: "day\($0)") }
        persistMealPlan()
    }

    var hasMealsPlanned: Bool {
        weekPlan.contains { !$0.allRecipeIDs.isEmpty }
    }

    // MARK: - Tonight Mode

    func tonightSuggestions(hunger: String, time: Int) -> [Recipe] {
        var pool = allRecipes

        // Dietary filters (respect user prefs)
        if prefVegan { pool = pool.filter { $0.dietaryTags.contains("vegan") } }
        else if prefVegetarian { pool = pool.filter { $0.dietaryTags.contains("vegetarian") || $0.dietaryTags.contains("vegan") } }
        if prefGlutenFree { pool = pool.filter { $0.dietaryTags.contains("gluten-free") } }
        if prefDairyFree { pool = pool.filter { $0.dietaryTags.contains("dairy-free") || $0.dietaryTags.contains("vegan") } }

        // Hunger → mood bias
        let biased: [Recipe]
        switch hunger {
        case "Light bite":
            biased = pool.filter { $0.moodCategory == .healthy }
        case "Very hungry":
            biased = pool.filter { $0.moodCategory == .comforting }
        default:
            biased = pool
        }
        var working = biased.isEmpty ? pool : biased

        // Time filter
        let timeLimit: Int?
        switch time {
        case 15: timeLimit = 20
        case 30: timeLimit = 35
        case 45: timeLimit = 50
        default: timeLimit = nil
        }
        if let limit = timeLimit {
            let filtered = working.filter { $0.totalTime <= limit }
            if !filtered.isEmpty { working = filtered }
        }

        if working.isEmpty { working = pool }
        if preferenceEngine.hasEnoughData {
            return preferenceEngine.recommend(from: working, count: 10)
        }
        return Array(working.shuffled().prefix(10))
    }
}
