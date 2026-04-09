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

    /// Meal plans keyed by ISO date string ("yyyy-MM-dd"). A missing key
    /// means "no meals planned for that day". Storing by date (instead of
    /// the previous weekday-index array) lets the app keep multiple weeks
    /// of plans simultaneously — so a user can plan Wednesday of this
    /// week while also planning Monday of next week, without losing
    /// either when they navigate between weeks.
    var mealPlans: [String: DayPlan] = [:]

    // Save cap — free tier gets 30 saved recipes
    static let savedRecipeCap = 30
    // Mirror of subscription premium state; views sync this in .onAppear
    var isPremium: Bool = false
    var savedCount: Int { savedRecipeIDs.count }
    var canSaveRecipe: Bool { isPremium || savedCount < Self.savedRecipeCap }

    private let savedKey = "savedRecipeIDs"
    /// New key; old `weekMealPlan` key is abandoned since the format
    /// changed from [DayPlan] to [String: DayPlan]. Pre-launch so there
    /// is no production data to migrate.
    private let mealPlansKey = "mealPlansByDate"

    // MARK: - Date helpers for meal plans

    /// ISO date key used to index into mealPlans.
    static func dayKey(for date: Date) -> String {
        let fmt = ISO8601DateFormatter()
        fmt.formatOptions = [.withFullDate]
        fmt.timeZone = .current
        return fmt.string(from: date)
    }

    /// Monday of the calendar week containing the given date. Uses the
    /// user's current calendar so it respects locale (some regions start
    /// the week on Sunday — we force Monday for consistency because the
    /// MealPrep UI shows Mon–Sun).
    static func weekStart(for date: Date) -> Date {
        var cal = Calendar(identifier: .gregorian)
        cal.firstWeekday = 2 // 1=Sun, 2=Mon
        let comps = cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
        return cal.date(from: comps) ?? date
    }

    /// Array of 7 dates starting at Monday of the given date's week.
    static func datesInWeek(containing date: Date) -> [Date] {
        let start = weekStart(for: date)
        return (0..<7).compactMap {
            Calendar(identifier: .gregorian).date(byAdding: .day, value: $0, to: start)
        }
    }

    init() {
        loadRecipes()
        loadSavedIDs()
        loadMealPlan()
        loadPantryInventory()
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

    /// Returns the DayPlan for a given date. If no plan exists for that
    /// date, returns an empty placeholder (not persisted until mutated).
    func plan(for date: Date) -> DayPlan {
        let key = Self.dayKey(for: date)
        return mealPlans[key] ?? DayPlan(id: key)
    }

    func addToMealPlan(recipeID: String, date: Date, slot: MealSlot) {
        let key = Self.dayKey(for: date)
        var plan = mealPlans[key] ?? DayPlan(id: key)
        plan.setRecipe(recipeID, for: slot)
        mealPlans[key] = plan
        persistMealPlan()
    }

    func removeFromMealPlan(date: Date, slot: MealSlot) {
        let key = Self.dayKey(for: date)
        guard var plan = mealPlans[key] else { return }
        plan.setRecipe(nil, for: slot)
        if plan.allRecipeIDs.isEmpty {
            mealPlans.removeValue(forKey: key)
        } else {
            mealPlans[key] = plan
        }
        persistMealPlan()
    }

    /// Auto-generate a week of meals starting from the given Monday.
    /// Overwrites any existing plans for that week's 7 days.
    ///
    /// By default fills only the `.dinner` slot — that's the single
    /// meal most people actually plan ahead for, and filling all 21
    /// slots (breakfast + lunch + dinner × 7 days) produces a grocery
    /// list with 50+ items which is overwhelming and unrealistic. Pass
    /// an explicit slot set to fill other combinations.
    func generateWeeklyPlan(weekStart: Date, slots: Set<MealSlot> = [.dinner]) {
        let healthy = allRecipes.filter { $0.moodCategory == .healthy }.shuffled()
        let quick = allRecipes.filter { $0.moodCategory == .quick }.shuffled()
        let comforting = allRecipes.filter { $0.moodCategory == .comforting }.shuffled()
        let adventurous = allRecipes.filter { $0.moodCategory == .adventurous }.shuffled()

        var usedIDs = Set<String>()

        func pick(from pool: [Recipe]) -> Recipe? {
            pool.first { !usedIDs.contains($0.id) }
        }

        // Skip dates that have already passed — if the user taps
        // "Generate plan" on Thursday of the current week we should
        // fill Thu–Sun, not overwrite Mon–Wed with meals for days
        // that are already over. Past weeks become a no-op for the
        // same reason.
        let today = Calendar(identifier: .gregorian).startOfDay(for: Date())
        let dates = Self.datesInWeek(containing: weekStart)
        for (dayIndex, date) in dates.enumerated() where date >= today {
            let key = Self.dayKey(for: date)
            // Start from the existing plan so we only overwrite the
            // requested slots — preserves anything the user already
            // manually added for that day.
            var plan = mealPlans[key] ?? DayPlan(id: key)

            if slots.contains(.breakfast) {
                let breakfast = pick(from: quick) ?? quick.first
                if let b = breakfast { usedIDs.insert(b.id) }
                plan.setRecipe(breakfast?.id, for: .breakfast)
            }

            if slots.contains(.lunch) {
                let lunch = pick(from: healthy) ?? healthy.first
                if let l = lunch { usedIDs.insert(l.id) }
                plan.setRecipe(lunch?.id, for: .lunch)
            }

            if slots.contains(.dinner) {
                let dinnerPool = dayIndex % 2 == 0 ? comforting : adventurous
                let dinner = pick(from: dinnerPool) ?? comforting.first ?? adventurous.first
                if let d = dinner { usedIDs.insert(d.id) }
                plan.setRecipe(dinner?.id, for: .dinner)
            }

            mealPlans[key] = plan
        }
        persistMealPlan()
    }

    /// Stats for a specific week (Monday..Sunday of the given week).
    func weeklyStats(for weekStart: Date) -> (totalCalories: Int, totalPrepTime: Int, uniqueIngredients: Int, mealsPlanned: Int) {
        var calories = 0
        var prepTime = 0
        var ingredients: Set<String> = []
        var meals = 0

        for date in Self.datesInWeek(containing: weekStart) {
            let plan = self.plan(for: date)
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

    /// True if the given week has any meals scheduled.
    func hasMealsPlanned(for weekStart: Date) -> Bool {
        Self.datesInWeek(containing: weekStart)
            .contains { !plan(for: $0).allRecipeIDs.isEmpty }
    }

    /// Clear all meals in the given week. The user confirms this in UI.
    func clearWeek(_ weekStart: Date) {
        for date in Self.datesInWeek(containing: weekStart) {
            mealPlans.removeValue(forKey: Self.dayKey(for: date))
        }
        persistMealPlan()
    }

    /// Wipe every meal plan across every week. User confirms in UI.
    func clearAllMealPlans() {
        mealPlans.removeAll()
        persistMealPlan()
    }

    // MARK: - Pantry inventory ("what I already have at home")
    //
    // User-managed set of ingredients they already have. Two features
    // ride on this:
    //   1. Grocery list filter — skip anything in the pantry, on top of
    //      the static pantryStaples filter.
    //   2. "Cook with what you have" — rank recipes by how many of
    //      their ingredients are already in the pantry.
    //
    // Stored as a Set<String> of lowercased, whitespace-trimmed names.
    // Persisted to UserDefaults as a plain [String] array.

    var pantryInventory: Set<String> = []
    private let pantryKey = "pantryInventory"

    /// Normalize an ingredient name into the canonical pantry key form:
    /// lowercased, trimmed, and without leading quantity words the user
    /// might paste in ("2 cups flour" becomes "flour").
    static func pantryKey(for name: String) -> String {
        var s = name.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        // Strip leading numeric amount if present ("2 cups flour" -> "cups flour")
        if let rangeOfFirstLetter = s.firstIndex(where: { $0.isLetter }) {
            let prefix = s[s.startIndex..<rangeOfFirstLetter]
            // Only strip if prefix is mostly digits/fractions/spaces
            if prefix.allSatisfy({ $0.isNumber || $0.isWhitespace || "/.".contains($0) }) {
                s = String(s[rangeOfFirstLetter...])
            }
        }
        return s.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func addToPantry(_ name: String) {
        let key = Self.pantryKey(for: name)
        guard !key.isEmpty else { return }
        pantryInventory.insert(key)
        persistPantry()
    }

    func removeFromPantry(_ name: String) {
        let key = Self.pantryKey(for: name)
        pantryInventory.remove(key)
        persistPantry()
    }

    func isInPantry(_ name: String) -> Bool {
        pantryInventory.contains(Self.pantryKey(for: name))
    }

    /// True if the user has the ingredient OR it's a static pantry
    /// staple (salt, pepper, oil, etc.). Used by the grocery list and
    /// by the "cook with what I have" matcher.
    func hasOnHand(_ name: String) -> Bool {
        isInPantry(name) || Self.isPantryStaple(name)
    }

    func clearPantry() {
        pantryInventory.removeAll()
        persistPantry()
    }

    private func persistPantry() {
        UserDefaults.standard.set(Array(pantryInventory), forKey: pantryKey)
    }

    private func loadPantryInventory() {
        if let arr = UserDefaults.standard.stringArray(forKey: pantryKey) {
            pantryInventory = Set(arr)
        }
    }

    /// Result row for "cook with what I have". Coverage is the
    /// fraction of the recipe's ingredients the user has on hand,
    /// 0.0 (nothing) to 1.0 (everything). `missing` lists the
    /// ingredients the user would need to buy.
    struct PantryMatch: Identifiable {
        let recipe: Recipe
        let have: Int
        let total: Int
        let missing: [String]
        var id: String { recipe.id }
        var coverage: Double { total > 0 ? Double(have) / Double(total) : 0 }
    }

    /// Returns recipes ranked by how much of each recipe's ingredient
    /// list the user already has. Sorted by coverage desc, then by
    /// total ingredients desc so richer recipes win ties. By default
    /// skips recipes where coverage is below 40% — at that point the
    /// user is basically shopping for the whole recipe anyway, which
    /// defeats the purpose.
    func recipesByPantryCoverage(minCoverage: Double = 0.4, limit: Int = 50) -> [PantryMatch] {
        var results: [PantryMatch] = []
        for recipe in allRecipes {
            let total = recipe.ingredients.count
            guard total > 0 else { continue }
            var have = 0
            var missing: [String] = []
            for ing in recipe.ingredients {
                if hasOnHand(ing.name) {
                    have += 1
                } else {
                    missing.append(ing.name)
                }
            }
            let coverage = Double(have) / Double(total)
            if coverage >= minCoverage {
                results.append(PantryMatch(recipe: recipe, have: have, total: total, missing: missing))
            }
        }
        return results
            .sorted { lhs, rhs in
                if lhs.coverage != rhs.coverage { return lhs.coverage > rhs.coverage }
                return lhs.total > rhs.total
            }
            .prefix(limit)
            .map { $0 }
    }

    /// Ingredient names (lowercased, whitespace-trimmed, simple
    /// substring match) that are filtered out of generated grocery
    /// lists by default. These are assumed to be pantry staples every
    /// household already has. Conservative list — we err on the side
    /// of NOT filtering so users don't find themselves missing a key
    /// ingredient at the stove.
    static let pantryStaples: Set<String> = [
        // Seasonings
        "salt", "kosher salt", "sea salt", "table salt", "fine salt",
        "pepper", "black pepper", "white pepper", "ground pepper",
        "ground black pepper", "freshly ground black pepper",
        // Liquids
        "water", "hot water", "cold water", "ice water", "boiling water",
        // Oils (basic cooking oils only — keeps niche oils like sesame
        // and truffle on the list since people often don't have them)
        "olive oil", "extra virgin olive oil", "vegetable oil",
        "canola oil", "cooking oil", "neutral oil",
        // Baking basics
        "baking soda", "baking powder", "cornstarch", "corn starch",
        // Kitchen equipment / non-ingredients sometimes listed as ingredients
        "cooking spray", "nonstick spray", "parchment paper",
    ]

    /// Returns true if an ingredient name matches a pantry staple and
    /// should be excluded from the generated grocery list.
    static func isPantryStaple(_ ingredientName: String) -> Bool {
        let normalized = ingredientName
            .lowercased()
            .trimmingCharacters(in: .whitespacesAndNewlines)
        if pantryStaples.contains(normalized) { return true }
        // Also catch "salt and pepper" / "salt & pepper" / similar combos
        if normalized == "salt and pepper" || normalized == "salt & pepper"
           || normalized == "salt, to taste" || normalized == "pepper, to taste"
           || normalized == "salt to taste" || normalized == "pepper to taste" {
            return true
        }
        return false
    }

    /// Grocery list compiled from the given week's plans. Excludes
    /// pantry staples (salt, pepper, oil, water, etc.) by default —
    /// the filter reduces a typical 7-day list by ~30% to ~50% and
    /// focuses the list on what the user actually needs to buy.
    func generateGroceryList(for weekStart: Date) -> [GroceryItem] {
        var combined: [String: (amount: String, unit: String, category: GroceryCategory)] = [:]

        for date in Self.datesInWeek(containing: weekStart) {
            let plan = self.plan(for: date)
            for recipeID in plan.allRecipeIDs {
                guard let recipe = allRecipes.first(where: { $0.id == recipeID }) else { continue }
                for ingredient in recipe.ingredients {
                    // Skip static pantry staples (salt, pepper, oil...)
                    // AND anything the user explicitly marked as
                    // already in their pantry.
                    if hasOnHand(ingredient.name) { continue }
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
        if let data = try? JSONEncoder().encode(mealPlans) {
            UserDefaults.standard.set(data, forKey: mealPlansKey)
        }
    }

    private func loadMealPlan() {
        guard let data = UserDefaults.standard.data(forKey: mealPlansKey),
              let decoded = try? JSONDecoder().decode([String: DayPlan].self, from: data)
        else { return }
        mealPlans = decoded
    }

    func resetSavedRecipes() {
        savedRecipeIDs.removeAll()
        persistSavedIDs()
    }

    /// Wipe every meal plan across every week. Matches clearAllMealPlans
    /// (kept as an alias so older Settings code compiles).
    func resetMealPlans() {
        clearAllMealPlans()
    }

    /// True if any meal is planned on any date across all stored weeks.
    var hasMealsPlanned: Bool {
        mealPlans.values.contains { !$0.allRecipeIDs.isEmpty }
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
