import Foundation
import SwiftUI
import os

private let log = Logger(subsystem: "com.pandyclaw.MealSwipe", category: "store")

@Observable
final class RecipeStore {
    @ObservationIgnored var preferenceEngine = PreferenceEngine()
    var allRecipes: [Recipe] = []
    /// Lightweight index for browsing/filtering. Populated from cache or server.
    var allRecipeIndexes: [RecipeIndex] = []
    /// True while the initial catalog sync is in progress.
    var isSyncing: Bool = false
    /// In-memory cache of fully loaded recipe details.
    @ObservationIgnored private var detailCache: [String: Recipe] = [:]

    /// True when recipe data is available from any source (bundled or server).
    var hasRecipes: Bool {
        !allRecipes.isEmpty || !allRecipeIndexes.isEmpty
    }

    /// Recipe count from whichever source is populated.
    var recipeCount: Int {
        allRecipeIndexes.isEmpty ? allRecipes.count : allRecipeIndexes.count
    }
    var savedRecipeIDs: Set<String> = []
    var selectedMood: MoodCategory?
    var selectedCuisine: String? = nil
    // Advanced Discover filters (Plus tier)
    var maxCookTime: Int? = nil          // nil = no limit
    var filterDifficulty: Int? = nil     // 1, 2, or 3; nil = any
    var maxCalories: Int? = nil          // nil = no limit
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

    /// IDs of recipes the user swiped left on, with timestamp.
    /// Recipes won't reappear for 7 days after a left swipe.
    @ObservationIgnored private var skippedRecipes: [String: Date] = [:]
    private let skipCooldownDays = 7
    private let skippedKey = "skippedRecipeIDs"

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

    private static var recipeCacheURL: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("recipes.plist")
    }

    init() {
        loadRecipes()
        loadSavedIDs()
        loadMealPlan()
        loadPantryInventory()
        loadSkippedRecipes()
        loadFeedRecipes()
    }

    private func loadRecipes() {
        // Decode on background thread. First launch decodes the full
        // 3.4MB JSON (~2-5s). Subsequent launches use NSKeyedArchiver
        // cache (~0.3s). Cache invalidates when bundle changes.
        DispatchQueue.global(qos: .userInitiated).async { [self] in
            let cacheURL = Self.recipeCacheURL
            let bundleURL = Bundle.main.url(forResource: "recipes", withExtension: "json")

            // Check if cache exists and matches the bundle file (by size).
            // Date comparison alone isn't reliable in simulators since the
            // bundle modification date doesn't always update between builds.
            if let cacheData = try? Data(contentsOf: cacheURL),
               let bundleData = try? Data(contentsOf: bundleURL!),
               cacheData.count == bundleData.count {
                // Cache matches bundle — decode from cached copy (faster I/O)
                if var decoded = try? JSONDecoder().decode([Recipe].self, from: cacheData) {
                    let week = Calendar.current.component(.weekOfYear, from: Date())
                    for i in decoded.indices {
                        let h = abs(decoded[i].id.hashValue)
                        decoded[i].isNew = (h &+ week) % 30 == 0
                        let rBoost = decoded[i].rating >= 4.5 ? 10 : (decoded[i].rating >= 4.0 ? 5 : 0)
                        decoded[i].trending = (h &+ week &* 7) % max(1, 25 - rBoost) == 0
                    }
                    DispatchQueue.main.async {
                        self.allRecipes = decoded
                        print("✅ Loaded \(decoded.count) recipes from cache")
                    }
                    return
                }
            }

            // First launch or cache stale — decode from bundle
            guard let url = bundleURL,
                  let data = try? Data(contentsOf: url) else {
                print("⚠️ recipes.json not found in bundle")
                return
            }
            do {
                let start = CFAbsoluteTimeGetCurrent()
                var decoded = try JSONDecoder().decode([Recipe].self, from: data)
                // Rotate "New" and "Trending" flags based on current week.
                // ~50 recipes are "New" each week, rotating through all 1500
                // every ~30 weeks. "Trending" favors higher-rated recipes.
                let week = Calendar.current.component(.weekOfYear, from: Date())
                for i in decoded.indices {
                    let h = abs(decoded[i].id.hashValue)
                    decoded[i].isNew = (h &+ week) % 30 == 0
                    let rBoost = decoded[i].rating >= 4.5 ? 10 : (decoded[i].rating >= 4.0 ? 5 : 0)
                    decoded[i].trending = (h &+ week &* 7) % max(1, 25 - rBoost) == 0
                }
                let elapsed = CFAbsoluteTimeGetCurrent() - start
                DispatchQueue.main.async {
                    self.allRecipes = decoded
                    self.loadFeedRecipes()
                    print("✅ Loaded \(decoded.count) recipes in \(String(format: "%.2f", elapsed))s")
                }
                // Cache for next launch
                try? data.write(to: cacheURL)
            } catch {
                print("❌ Recipe decode FAILED: \(error)")
            }
        }
    }

    // MARK: - Server Sync

    /// Sync the recipe catalog from Supabase. Called at app launch — runs
    /// in parallel with onboarding so users never see a loading screen.
    ///
    /// Flow:
    /// 1. Load cached index from disk (instant)
    /// 2. Check server catalog version
    /// 3. If server is newer, download full index and cache it
    /// 4. If no cache and no server, fall back to bundled JSON
    @MainActor
    func syncCatalog() async {
        let cache = RecipeCacheManager.shared

        // 1. Load from disk cache (instant — no network needed)
        if allRecipeIndexes.isEmpty, let cached = cache.loadIndex() {
            allRecipeIndexes = applyWeeklyRotation(cached)
            log.info("Loaded \(cached.count) recipes from disk cache")
        }

        // 2. Check server catalog version
        // Guard against task cancellation — the sync should complete
        // even if the SwiftUI view re-renders.
        guard !Task.isCancelled else {
            log.info("Catalog sync skipped — task cancelled")
            return
        }
        isSyncing = true
        defer { isSyncing = false }

        let client = SupabaseManager.shared.client
        let localVersion = cache.loadCatalogVersion()?.version ?? 0

        do {
            struct VersionRow: Decodable { let version: Int }
            let row: VersionRow = try await client
                .from("recipe_catalog_version")
                .select("version")
                .single()
                .execute()
                .value

            if row.version > localVersion || allRecipeIndexes.isEmpty {
                // 3. Download full index (lightweight columns only)
                log.info("Catalog v\(row.version) > local v\(localVersion) — syncing...")
                let indexes: [RecipeIndex] = try await client
                    .from("recipes")
                    .select("id,name,cuisine,mood_category,meal_type,prep_time,cook_time,difficulty,calories,servings,description,rating,rating_count,image_url,tags,dietary_tags,computed_allergens,computed_canonical_ids,allergen_coverage")
                    .eq("is_active", value: true)
                    .execute()
                    .value

                allRecipeIndexes = applyWeeklyRotation(indexes)
                cache.saveIndex(indexes)
                cache.saveCatalogVersion(row.version)
                log.info("Synced \(indexes.count) recipes (catalog v\(row.version))")
            } else {
                log.info("Catalog up to date (v\(localVersion))")
            }
        } catch {
            log.error("Catalog sync failed: \(error.localizedDescription, privacy: .private)")
            // 4. If we still have nothing, fall back to bundled JSON
            if allRecipeIndexes.isEmpty {
                log.info("Falling back to bundled recipes.json")
                loadRecipes()
                // Build indexes from the bundled recipes
                allRecipeIndexes = allRecipes.map { RecipeIndex(from: $0) }
            }
        }

        // Pre-cache details for saved recipes so they work offline
        await ensureSavedDetailsAreCached()
    }

    /// Fetch the full recipe detail (ingredients, steps, nutrition).
    /// Checks in-memory cache → disk cache → server, in that order.
    @MainActor
    func fetchRecipeDetail(id: String) async -> Recipe? {
        // 1. In-memory cache
        if let cached = detailCache[id] { return cached }

        // 2. Disk cache
        if let disk = RecipeCacheManager.shared.loadDetail(id: id) {
            detailCache[id] = disk
            return disk
        }

        // 3. Check if it's in the bundled allRecipes (migration / fallback)
        if let bundled = allRecipes.first(where: { $0.id == id }) {
            detailCache[id] = bundled
            RecipeCacheManager.shared.saveDetail(bundled)
            return bundled
        }

        // 4. Fetch from Supabase
        do {
            let recipe: Recipe = try await SupabaseManager.shared.client
                .from("recipes")
                .select()
                .eq("id", value: id)
                .single()
                .execute()
                .value
            detailCache[id] = recipe
            RecipeCacheManager.shared.saveDetail(recipe)
            return recipe
        } catch {
            log.error("fetchRecipeDetail failed for \(id): \(error.localizedDescription, privacy: .private)")
            return nil
        }
    }

    /// Pre-fetch full details for saved recipes so they're available offline.
    private func ensureSavedDetailsAreCached() async {
        for id in savedRecipeIDs {
            if detailCache[id] != nil || RecipeCacheManager.shared.hasDetail(id: id) { continue }
            _ = await fetchRecipeDetail(id: id)
        }
    }

    /// Apply weekly rotation of isNew/trending flags to a set of indexes.
    private func applyWeeklyRotation(_ indexes: [RecipeIndex]) -> [RecipeIndex] {
        let week = Calendar.current.component(.weekOfYear, from: Date())
        var result = indexes
        for i in result.indices {
            let h = abs(result[i].id.hashValue)
            result[i].isNew = (h &+ week) % 30 == 0
            let rBoost = result[i].rating >= 4.5 ? 10 : (result[i].rating >= 4.0 ? 5 : 0)
            result[i].trending = (h &+ week &* 7) % max(1, 25 - rBoost) == 0
        }
        return result
    }

    private func loadSkippedRecipes() {
        guard let data = UserDefaults.standard.data(forKey: skippedKey),
              let decoded = try? JSONDecoder().decode([String: Date].self, from: data)
        else { return }
        // Purge expired entries (older than cooldown)
        let now = Date()
        let cooldown = TimeInterval(skipCooldownDays * 86400)
        skippedRecipes = decoded.filter { now.timeIntervalSince($0.value) <= cooldown }
    }

    private func persistSkippedRecipes() {
        if let data = try? JSONEncoder().encode(skippedRecipes) {
            UserDefaults.standard.set(data, forKey: skippedKey)
        }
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
        guard !allRecipes.isEmpty else { return }
        // Filter out recently skipped recipes (cooldown period)
        let now = Date()
        let cooldown = TimeInterval(skipCooldownDays * 86400)
        var pool = allRecipes.filter { recipe in
            guard let skipDate = skippedRecipes[recipe.id] else { return true }
            return now.timeIntervalSince(skipDate) > cooldown
        }
        if let mood = selectedMood { pool = pool.filter { $0.moodCategory == mood } }
        if let cuisine = selectedCuisine { pool = pool.filter { $0.cuisine == cuisine } }
        // Apply dietary filters
        if prefVegan { pool = pool.filter { $0.dietaryTags.contains("vegan") } }
        else if prefVegetarian { pool = pool.filter { $0.dietaryTags.contains("vegetarian") || $0.dietaryTags.contains("vegan") } }
        if prefGlutenFree { pool = pool.filter { $0.isSafe(avoiding: Set(["gluten"])) || $0.dietaryTags.contains("gluten-free") } }
        if prefDairyFree { pool = pool.filter { $0.isSafe(avoiding: Set(["dairy"])) || $0.dietaryTags.contains("dairy-free") } }
        if prefNutFree { pool = pool.filter { $0.isSafe(avoiding: Set(["peanut", "tree_nut"])) || $0.dietaryTags.contains("nut-free") } }
        // Advanced filters (Plus)
        if let max = maxCookTime { pool = pool.filter { $0.totalTime <= max } }
        if let diff = filterDifficulty { pool = pool.filter { $0.difficulty == diff } }
        if let max = maxCalories { pool = pool.filter { $0.calories <= max } }
        // No fallback — if filters leave empty pool, show empty state
        // rather than silently showing restricted recipes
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
                // Record skip — recipe won't reappear for 7 days
                skippedRecipes[recipe.id] = Date()
                persistSkippedRecipes()
            }
        }
        currentIndex += 1
    }

    var hasMoreCards: Bool {
        // Auto-reshuffle when deck is exhausted — user always has cards
        if currentIndex >= currentFeedRecipes.count && !currentFeedRecipes.isEmpty {
            loadFeedRecipes()  // reshuffle with new random order
            return !currentFeedRecipes.isEmpty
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
    func generateWeeklyPlan(weekStart: Date, slots: Set<MealSlot> = [.dinner], mode: MealPrepMode = .balanced, cuisine: String? = nil, mood: MoodCategory? = nil) {
        let today = Calendar(identifier: .gregorian).startOfDay(for: Date())
        let dates = Self.datesInWeek(containing: weekStart).filter { $0 >= today }
        guard !dates.isEmpty else { return }

        // Collect IDs already used in recent meal plans (avoid repeats across weeks)
        var usedIDs = Set<String>()
        let recentWeeks = [-1, 0, 1] // last week, this week, next week
        for offset in recentWeeks {
            if let ws = Calendar.current.date(byAdding: .weekOfYear, value: offset, to: weekStart) {
                for date in Self.datesInWeek(containing: ws) {
                    let plan = self.plan(for: date)
                    usedIDs.formUnion(plan.allRecipeIDs)
                }
            }
        }
        var usedCuisines = Set<String>()

        func pick(from pool: [Recipe]) -> Recipe? {
            pool.first { !usedIDs.contains($0.id) }
        }

        func slotFiltered(_ pool: [Recipe], for slot: MealSlot) -> [Recipe] {
            let validTypes: Set<MealType>
            switch slot {
            case .breakfast: validTypes = [.breakfast, .brunch]
            case .lunch: validTypes = [.lunch, .appetizer, .side]
            case .dinner: validTypes = [.dinner, .appetizer]
            }
            let filtered = pool.filter { validTypes.contains($0.effectiveMealType) }
            return filtered.isEmpty ? pool : filtered
        }

        // Filter out skipped recipes + apply cuisine/mood filters
        let now = Date()
        let cooldown = TimeInterval(skipCooldownDays * 86400)
        var basePool = allRecipes.filter { recipe in
            guard let skipDate = skippedRecipes[recipe.id] else { return true }
            return now.timeIntervalSince(skipDate) > cooldown
        }
        if let cuisine { basePool = basePool.filter { $0.cuisine == cuisine } }
        if let mood { basePool = basePool.filter { $0.moodCategory == mood } }

        // Apply dietary filters
        if prefVegan { basePool = basePool.filter { $0.isSafe(avoiding: Set(["animal_product"])) || $0.dietaryTags.contains("vegan") } }
        else if prefVegetarian { basePool = basePool.filter { $0.isSafe(avoiding: Set(["meat"])) || $0.dietaryTags.contains("vegetarian") } }
        if prefGlutenFree { basePool = basePool.filter { $0.isSafe(avoiding: Set(["gluten"])) || $0.dietaryTags.contains("gluten-free") } }
        if prefDairyFree { basePool = basePool.filter { $0.isSafe(avoiding: Set(["dairy"])) || $0.dietaryTags.contains("dairy-free") } }
        if prefNutFree { basePool = basePool.filter { $0.isSafe(avoiding: Set(["peanut", "tree_nut"])) || $0.dietaryTags.contains("nut-free") } }
        guard !basePool.isEmpty else { return }

        // Build mode-specific recipe pools from the dietary-filtered base
        let pool: [Recipe]
        switch mode {
        case .balanced:
            pool = basePool.shuffled()
        case .smart:
            // Rank by taste profile score — top-scoring recipes first,
            // with slight randomness so plans aren't identical each week
            pool = basePool
                .map { ($0, preferenceEngine.score(recipe: $0) + Double.random(in: 0...0.15)) }
                .sorted { $0.1 > $1.1 }
                .map { $0.0 }
        case .batchCook:
            pool = basePool
                .filter { $0.servings >= 4 }
                .sorted { $0.servings > $1.servings }
        case .healthy:
            pool = basePool
                .filter { $0.calories <= 500 }
                .sorted { $0.calories < $1.calories }
                .shuffled()
        case .budget:
            pool = basePool
                .sorted { $0.ingredients.count < $1.ingredients.count }
        case .quickWeeknight:
            pool = basePool
                .filter { $0.totalTime <= 30 }
                .shuffled()
        case .variety:
            pool = basePool.shuffled()
        }

        // Batch cook: pick 2-3 recipes per slot type, repeat across the week
        if mode == .batchCook {
            var batchIdx = 0
            for date in dates {
                let key = Self.dayKey(for: date)
                var plan = mealPlans[key] ?? DayPlan(id: key)
                for slot in slots {
                    let slotPool = slotFiltered(pool, for: slot)
                    let batchRecipes = Array(slotPool.prefix(3))
                    guard !batchRecipes.isEmpty else { continue }
                    let recipe = batchRecipes[batchIdx % batchRecipes.count]
                    plan.setRecipe(recipe.id, for: slot)
                    batchIdx += 1
                }
                mealPlans[key] = plan
            }
            persistMealPlan()
            return
        }

        // All other modes: pick unique recipes per slot per day
        for (dayIndex, date) in dates.enumerated() {
            let key = Self.dayKey(for: date)
            var plan = mealPlans[key] ?? DayPlan(id: key)

            for slot in slots.sorted(by: { $0.rawValue < $1.rawValue }) {
                // Filter pool to recipes appropriate for this meal slot
                let slotPool = slotFiltered(pool, for: slot)
                let candidate: Recipe?

                switch mode {
                case .variety:
                    candidate = slotPool.first { !usedIDs.contains($0.id) && !usedCuisines.contains($0.cuisine) }
                        ?? pick(from: slotPool)
                case .quickWeeknight:
                    let isWeekday = dayIndex < 5
                    if isWeekday {
                        candidate = pick(from: slotPool)
                    } else {
                        candidate = pick(from: slotFiltered(allRecipes.shuffled(), for: slot))
                    }
                default:
                    candidate = pick(from: slotPool)
                }

                if let recipe = candidate {
                    usedIDs.insert(recipe.id)
                    usedCuisines.insert(recipe.cuisine)
                    plan.setRecipe(recipe.id, for: slot)
                }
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
    // Two separate stores:
    //   1. `pantryCanonicals` — Set<String> of canonical ingredient IDs
    //      (e.g. "tomato", "chicken_breast"). This is the primary form.
    //   2. `pantryCustoms` — Set<String> of lowercased freeform strings
    //      the user entered that didn't resolve to any canonical. These
    //      are the "escape hatch" entries — never participate in
    //      parent/substitute matching, only direct substring lookups.
    //
    // Matching a recipe ingredient:
    //   - Resolve the recipe string to canonical ID(s) via the resolver
    //   - If any resolved ID is in pantryCanonicals → exact match
    //   - If the resolved ID's parent chain overlaps pantryCanonicals →
    //     parent match (user has generic, recipe wants specific)
    //   - If any substitute of the resolved ID is in pantryCanonicals →
    //     substitute match
    //   - Otherwise check static staples and custom string overlap
    //
    // On load, any legacy freeform entries from the old pantryInventory
    // key are migrated: resolved entries go to canonicals, unresolved
    // go to customs.

    var pantryCanonicals: Set<String> = []
    var pantryCustoms: Set<String> = []

    private let pantryCanonicalsKey = "pantryCanonicals"
    private let pantryCustomsKey = "pantryCustoms"
    private let legacyPantryKey = "pantryInventory"

    enum PantryMatchQuality: Int {
        case none = 0          // not in pantry
        case staple = 1        // hardcoded staple (salt, oil, water)
        case custom = 2        // user-entered freeform string, substring hit
        case substitute = 3    // recipe wants X, user has a canonical substitute
        case parent = 4        // recipe wants roma tomato, user has generic tomato
        case exact = 5         // recipe resolves to a canonical the user has
    }

    /// True if the user has the ingredient in any form (canonical,
    /// custom, or staple). Convenience wrapper around `matchQuality`.
    func hasOnHand(_ ingredientName: String) -> Bool {
        matchQuality(for: ingredientName) != .none
    }

    /// Returns the best match quality for a given raw recipe ingredient
    /// string. Callers that only need a bool should use `hasOnHand`.
    func matchQuality(for ingredientName: String) -> PantryMatchQuality {
        // 1. Static staples win early — salt, pepper, water, etc.
        if Self.isPantryStaple(ingredientName) { return .staple }

        // 2. Resolve via the canonical dictionary. For a compound
        //    string ("halloumi, feta, or mozzarella"), any resolved
        //    canonical in the pantry counts as a match since the recipe
        //    accepts alternatives.
        let resolvedIDs = IngredientResolver.shared.resolveAll(ingredientName)
        if !resolvedIDs.isEmpty {
            // 2a. Exact canonical match
            for id in resolvedIDs where pantryCanonicals.contains(id) {
                return .exact
            }
            // 2b. Parent match — user has a generic, recipe wants specific
            for id in resolvedIDs {
                for ancestor in IngredientResolver.shared.ancestors(of: id) {
                    if pantryCanonicals.contains(ancestor) {
                        return .parent
                    }
                }
            }
            // 2c. Substitute match
            for id in resolvedIDs {
                for sub in IngredientResolver.shared.substitutes(of: id) {
                    if pantryCanonicals.contains(sub) {
                        return .substitute
                    }
                }
            }
        }

        // 3. Custom freeform substring fallback — only used for entries
        //    that didn't resolve to any canonical.
        let lowered = ingredientName.lowercased()
        for custom in pantryCustoms {
            if lowered.contains(custom) || custom.contains(lowered) {
                return .custom
            }
        }

        return .none
    }

    /// Adds an item to the pantry. Tries to resolve to a canonical ID
    /// first; falls back to storing as a custom freeform entry.
    /// Returns the canonical ID if one was found, otherwise nil.
    @discardableResult
    func addToPantry(rawName: String) -> String? {
        let trimmed = rawName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        if let canonical = IngredientResolver.shared.resolve(trimmed) {
            pantryCanonicals.insert(canonical)
            persistPantry()
            return canonical
        }
        pantryCustoms.insert(trimmed.lowercased())
        persistPantry()
        return nil
    }

    /// Adds a canonical ingredient directly by its ID. Use this from
    /// the picker where the user has selected a specific canonical.
    func addCanonical(_ id: String) {
        pantryCanonicals.insert(id)
        persistPantry()
    }

    /// Removes a canonical ingredient by ID.
    func removeCanonical(_ id: String) {
        pantryCanonicals.remove(id)
        persistPantry()
    }

    /// Removes a custom freeform entry.
    func removeCustom(_ custom: String) {
        pantryCustoms.remove(custom.lowercased())
        persistPantry()
    }

    /// Convenience for the old API — tries to remove whatever the
    /// string resolves to, either canonical or custom.
    func removeFromPantry(_ rawName: String) {
        if let canonical = IngredientResolver.shared.resolve(rawName),
           pantryCanonicals.contains(canonical) {
            pantryCanonicals.remove(canonical)
        } else {
            pantryCustoms.remove(rawName.lowercased())
        }
        persistPantry()
    }

    func clearPantry() {
        pantryCanonicals.removeAll()
        pantryCustoms.removeAll()
        persistPantry()
    }

    var pantryItemCount: Int {
        pantryCanonicals.count + pantryCustoms.count
    }

    var pantryIsEmpty: Bool {
        pantryCanonicals.isEmpty && pantryCustoms.isEmpty
    }

    /// Returns the user's pantry grouped by canonical category for the
    /// categorized pantry view. Custom freeform entries are returned in
    /// a separate bucket so the UI can show them under a "Custom"
    /// section.
    func pantryGroupedByCategory() -> [(IngredientCategory, [CanonicalIngredient])] {
        var grouped: [IngredientCategory: [CanonicalIngredient]] = [:]
        for id in pantryCanonicals {
            guard let canonical = IngredientResolver.shared.canonical(for: id) else { continue }
            grouped[canonical.category, default: []].append(canonical)
        }
        return grouped
            .map { ($0.key, $0.value.sorted { $0.displayName < $1.displayName }) }
            .sorted { $0.0.displayOrder < $1.0.displayOrder }
    }

    var pantryCustomsSorted: [String] {
        pantryCustoms.sorted()
    }

    private func persistPantry() {
        UserDefaults.standard.set(Array(pantryCanonicals), forKey: pantryCanonicalsKey)
        UserDefaults.standard.set(Array(pantryCustoms), forKey: pantryCustomsKey)
    }

    private func loadPantryInventory() {
        if let arr = UserDefaults.standard.stringArray(forKey: pantryCanonicalsKey) {
            pantryCanonicals = Set(arr)
        }
        if let arr = UserDefaults.standard.stringArray(forKey: pantryCustomsKey) {
            pantryCustoms = Set(arr)
        }

        // Legacy migration: if the old freeform pantry key still has
        // data and the new keys are empty, run each entry through the
        // resolver. Resolved entries become canonicals; unresolved go
        // to customs. Then clear the legacy key so we don't migrate
        // twice. First-launch of this version does this silently.
        if pantryCanonicals.isEmpty && pantryCustoms.isEmpty,
           let legacy = UserDefaults.standard.stringArray(forKey: legacyPantryKey),
           !legacy.isEmpty {
            for raw in legacy {
                if let canonical = IngredientResolver.shared.resolve(raw) {
                    pantryCanonicals.insert(canonical)
                } else {
                    pantryCustoms.insert(raw.lowercased())
                }
            }
            persistPantry()
            UserDefaults.standard.removeObject(forKey: legacyPantryKey)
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
    /// list the user already has. Uses the canonical resolver so a
    /// user with "tomato" in their pantry matches recipes asking for
    /// "roma tomatoes, diced". Parent and substitute matches count as
    /// a have; exact matches win ties.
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
        var combined: [String: (amount: String, unit: String, category: GroceryCategory, displayName: String, homemadeNote: String?)] = [:]

        for date in Self.datesInWeek(containing: weekStart) {
            let plan = self.plan(for: date)
            for recipeID in plan.allRecipeIDs {
                guard let recipe = allRecipes.first(where: { $0.id == recipeID }) else { continue }
                for ingredient in recipe.ingredients {
                    if hasOnHand(ingredient.name) { continue }
                    let key = Self.normalizeGroceryName(ingredient.name)
                    let display = key.capitalized
                    // Capture homemade note if ingredient has "optionally" in its note
                    let note = ingredient.note
                    let homemade = note?.contains("optionally") == true ? note : nil
                    if combined[key] == nil {
                        combined[key] = (ingredient.amount, ingredient.unit, ingredient.groceryCategory, display, homemade)
                    } else {
                        let existing = combined[key]!
                        if let existingNum = Double(existing.amount), let newNum = Double(ingredient.amount),
                           existing.unit == ingredient.unit {
                            combined[key] = ("\(Int(existingNum + newNum))", existing.unit, existing.category, display, existing.homemadeNote ?? homemade)
                        }
                    }
                }
            }
        }

        return combined.map { _, value in
            GroceryItem(name: value.displayName, amount: value.amount, unit: value.unit, category: value.category, homemadeNote: value.homemadeNote)
        }
        .sorted { $0.name < $1.name }
    }

    /// Normalize ingredient names for grocery list grouping ONLY.
    /// Does NOT modify recipe instructions — only used for the
    /// grocery list deduplication.
    ///
    /// Rules:
    /// - Strip prep methods AFTER commas ("mozzarella, shredded" → "mozzarella")
    /// - Strip prep adjectives before the item ("diced tomatoes" → "tomatoes")
    /// - KEEP meaningful qualifiers that change what you buy:
    ///   salted/unsalted, whole/skim, extra virgin, boneless/skinless,
    ///   dried vs fresh (dried oregano ≠ fresh oregano)
    /// - Merge "fresh mozzarella" + "mozzarella" (same product at the store)
    static func normalizeGroceryName(_ name: String) -> String {
        var s = name.lowercased()
            .trimmingCharacters(in: .whitespacesAndNewlines)

        // Strip parenthetical notes: "chickpeas (or 2 cans, drained)" → "chickpeas"
        s = s.replacingOccurrences(
            of: #"\s*\([^)]*\)"#,
            with: "",
            options: .regularExpression
        )

        // Handle "X or Y" — take the first option
        // "chicken breast or veal" → "chicken breast"
        if let orRange = s.range(of: " or ", options: .literal) {
            s = String(s[s.startIndex..<orRange.lowerBound])
        }

        // Handle "X and Y" compounds only when both are ingredients
        // "flour and butter" → keep as-is (user needs both)
        // "salt and pepper" → handled by pantry staples

        // Remove everything after a comma (prep instructions only)
        // "chicken breast, diced" → "chicken breast"
        // "parmesan, grated" → "parmesan"
        if let commaIdx = s.firstIndex(of: ",") {
            s = String(s[s.startIndex..<commaIdx])
                .trimmingCharacters(in: .whitespaces)
        }

        // Strip trailing "for X" instructions
        // "jamon serrano, diced, for garnish" → already handled by comma
        // "apple cider vinegar for spritzing" → "apple cider vinegar"
        if let forRange = s.range(of: " for ", options: .literal) {
            s = String(s[s.startIndex..<forRange.lowerBound])
        }

        // Strip "plus extra for X"
        if let plusRange = s.range(of: ", plus extra", options: .literal) {
            s = String(s[s.startIndex..<plusRange.lowerBound])
        }
        if let plusRange = s.range(of: " plus extra", options: .literal) {
            s = String(s[s.startIndex..<plusRange.lowerBound])
        }

        // Strip PREP method words (how you cut/prepare it — doesn't
        // change what you buy at the store)
        let prepOnly = [
            "diced", "sliced", "chopped", "minced", "grated", "shredded",
            "cubed", "crushed", "melted", "softened", "toasted",
            "peeled", "deseeded", "julienned", "halved", "quartered",
            "torn", "crumbled", "mashed", "pureed", "zested",
            "roughly", "finely", "thinly", "freshly",
        ]
        let words = s.components(separatedBy: .whitespaces)
        let filtered = words.filter { word in
            !prepOnly.contains(word)
        }
        s = filtered.joined(separator: " ")

        // Strip "fresh" ONLY for items where fresh is the default
        // (fresh mozzarella = mozzarella, fresh basil = basil)
        // But KEEP "dried" because dried oregano ≠ fresh oregano
        let freshDefault = [
            "fresh mozzarella", "fresh basil", "fresh parsley",
            "fresh cilantro", "fresh mint", "fresh thyme",
            "fresh rosemary", "fresh sage", "fresh dill",
            "fresh ginger", "fresh chives",
        ]
        for term in freshDefault {
            let stripped = term.replacingOccurrences(of: "fresh ", with: "")
            if s == stripped || s == term {
                s = stripped
            }
        }

        // Map derived products to the whole ingredient you actually buy
        // Map derived products → the whole item you buy at the store.
        // ONLY for citrus juice/zest (you squeeze lemons) and egg parts.
        // NOT: tomato juice (buy carton), pomegranate juice (buy bottle),
        // ginger juice (niche product), coconut milk/cream (buy can).
        let wholeItemMap: [String: String] = [
            "lemon juice": "lemons",
            "lemon zest": "lemons",
            "lime juice": "limes",
            "lime zest": "limes",
            "orange juice": "oranges",
            "orange zest": "oranges",
            "key lime juice": "limes",
            "garlic cloves": "garlic",
            "garlic clove": "garlic",
            "egg yolks": "eggs",
            "egg yolk": "eggs",
            "egg whites": "eggs",
            "egg white": "eggs",
            "large egg": "eggs",
            "large eggs": "eggs",
            "hard-boiled egg": "eggs",
            "hard-boiled eggs": "eggs",
            "soft-boiled egg": "eggs",
            "soft-boiled eggs": "eggs",
            "fried egg": "eggs",
            "fried eggs": "eggs",
        ]

        // Clean up whitespace
        s = s.components(separatedBy: .whitespaces)
            .filter { !$0.isEmpty }
            .joined(separator: " ")

        // Apply whole-item mapping
        if let mapped = wholeItemMap[s] {
            s = mapped
        }

        // Merge "X cheese" → "X" (cheddar cheese = cheddar)
        if s.hasSuffix(" cheese") {
            let base = String(s.dropLast(7))
            let cheeses = ["cheddar", "feta", "mozzarella", "gruyere", "ricotta",
                           "parmesan", "gouda", "brie", "manchego", "pecorino"]
            if cheeses.contains(base) { s = base }
        }

        // Merge "ground X" → "X" for spices (ground cumin = cumin, same jar)
        let groundSpices = ["cumin", "cinnamon", "coriander", "cardamom",
                            "turmeric", "ginger", "nutmeg", "clove",
                            "allspice", "fennel", "pepper"]
        for spice in groundSpices {
            if s == "ground \(spice)" { s = spice; break }
        }

        // Merge "X thread/seed" → "X" for spices
        if s.hasSuffix(" thread") { // saffron thread → saffron
            let base = String(s.dropLast(7))
            if ["saffron"].contains(base) { s = base }
        }
        if s.hasSuffix(" seed") { // cumin seed → cumin
            let base = String(s.dropLast(5))
            if groundSpices.contains(base) { s = base }
        }
        if s.hasSuffix(" powder") { // turmeric powder → turmeric, garlic powder stays
            let base = String(s.dropLast(7))
            if ["turmeric", "cinnamon", "ginger", "cumin", "coriander"].contains(base) { s = base }
        }

        // "ripe X" → "X" (ripe avocado = avocado)
        if s.hasPrefix("ripe ") { s = String(s.dropFirst(5)) }

        // "cold X" / "warm X" → "X"
        if s.hasPrefix("cold ") { s = String(s.dropFirst(5)) }
        if s.hasPrefix("warm ") { s = String(s.dropFirst(5)) }

        // Strip form suffixes — same item at the store
        let formMap: [String: String] = [
            "thyme sprig": "thyme", "rosemary sprig": "rosemary",
            "cinnamon stick": "cinnamon", "vanilla pod": "vanilla",
            "cardamom pod": "cardamom", "lemon wedge": "lemons",
            "lime wedge": "limes", "orange peel": "oranges",
            "lemon peel": "lemons", "walnut halve": "walnut",
            "bay leaf": "bay leaf", "bay leave": "bay leaf",
            "penne pasta": "penne", "orzo pasta": "orzo",
            "plain yogurt": "yogurt", "yogurt plain": "yogurt",
            "berbere spice blend": "berbere spice",
            "saffron thread": "saffron",
        ]
        if let mapped = formMap[s] { s = mapped }

        // Normalize singular/plural — simple English rules
        // "carrots" → "carrot", "tomatoes" → "tomato", "potatoes" → "potato"
        // Skip short words and words that don't end in s
        if s.count > 4 && s.hasSuffix("s") && !s.hasSuffix("ss") {
            // Don't depluralize words that are naturally plural or end in s
            let keepPlural: Set<String> = [
                "hummus", "couscous", "grits", "oats", "lentils", "greens",
                "noodles", "sprouts", "herbs", "spices", "capers", "olives",
                "chives", "lemons", "limes", "oranges", "eggs", "crumbs",
            ]
            if !keepPlural.contains(s) {
                if s.hasSuffix("oes") {
                    s = String(s.dropLast(2))  // tomatoes → tomato
                } else if s.hasSuffix("ies") {
                    s = String(s.dropLast(3)) + "y"  // berries → berry
                } else {
                    s = String(s.dropLast())  // carrots → carrot
                }
            }
        }

        return s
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
        // Filter out skipped recipes
        let now = Date()
        let cooldown = TimeInterval(skipCooldownDays * 86400)
        var pool = allRecipes.filter { recipe in
            guard let skipDate = skippedRecipes[recipe.id] else { return true }
            return now.timeIntervalSince(skipDate) > cooldown
        }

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
