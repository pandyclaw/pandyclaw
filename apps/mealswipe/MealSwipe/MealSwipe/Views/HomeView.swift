import SwiftUI

/// Home tab — Uber Eats-inspired layout with a time-aware greeting, a
/// featured hero card, and multiple horizontal discovery rails instead of
/// one large 2-column grid. Rails reduce cognitive load and let the user
/// browse breadth at a glance rather than scrolling through a long grid.
struct HomeView: View {
    @Environment(RecipeStore.self) private var store
    @Environment(SubscriptionManager.self) private var subscriptions
    @State private var selectedCuisine: String = "All"
    @State private var selectedRecipe: Recipe?
    @State private var showSettings = false
    @State private var showTasteProfile = false
    @State private var showSearch = false
    @State private var shuffledRecipes: [Recipe] = []

    private let cuisines: [(label: String, value: String)] = [
        ("✨ For You", "All"),
        ("🇮🇹 Italian", "Italian"),
        ("🇲🇽 Mexican", "Mexican"),
        ("🇯🇵 Japanese", "Japanese"),
        ("🇮🇳 Indian", "Indian"),
        ("🇹🇭 Thai", "Thai"),
        ("🇨🇳 Chinese", "Chinese"),
        ("🇰🇷 Korean", "Korean"),
        ("🇫🇷 French", "French"),
        ("🇺🇸 American", "American"),
        ("🏺 Mediterranean", "Mediterranean"),
    ]

    var body: some View {
        let filtered = applyFilters(shuffledRecipes)
        let featured = Array(filtered.filter { $0.trending || $0.isNew }.prefix(8))
        let tracker = RailDedup(initial: featured)

        ScrollView(.vertical) {
            VStack(alignment: .leading, spacing: 24) {
                header
                cuisineStrip

                // Loading state while recipes decode on background thread
                if store.allRecipes.isEmpty {
                    VStack(spacing: 20) {
                        ForEach(0..<3, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(hex: 0x1A1A1A))
                                .frame(height: 200)
                                .overlay(
                                    ProgressView()
                                        .tint(Color(hex: 0xFF6B35))
                                )
                        }
                    }
                    .padding(.horizontal, 16)
                }

                // Taste profile card
                TasteProfileCard { showTasteProfile = true }
                    .environment(store)

                // Featured carousel — trending & new recipes
                if !featured.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        LazyHStack(spacing: 12) {
                            ForEach(featured) { recipe in
                                FeaturedHeroCard(recipe: recipe) {
                                    selectedRecipe = recipe
                                }
                                .containerRelativeFrame(.horizontal)
                            }
                        }
                        .scrollTargetLayout()
                    }
                    .scrollTargetBehavior(.viewAligned)
                    .contentMargins(.horizontal, 16)
                }

                // Time-contextual meal rail — breakfast/lunch/dinner
                timeContextualRail(filtered, tracker: tracker)

                // Pantry picks — highest-intent rail, what you can actually make
                pantryRail

                rail(
                    title: "Quick tonight",
                    subtitle: "Ready in 30 min or less",
                    icon: "bolt.fill",
                    recipes: tracker.dedup(filtered.filter { $0.totalTime <= 30 })
                )
                rail(
                    title: "Top rated",
                    subtitle: "Community favorites",
                    icon: "star.fill",
                    recipes: tracker.dedup(filtered.filter { $0.rating >= 4.5 })
                )
                rail(
                    title: "New this week",
                    subtitle: "Fresh additions",
                    icon: "sparkles",
                    recipes: tracker.dedup(filtered.filter { $0.isNew })
                )
                rail(
                    title: "Something lighter",
                    subtitle: "Desserts, snacks & drinks",
                    icon: "leaf",
                    recipes: tracker.dedup(filtered.filter {
                        $0.effectiveMealType == .dessert ||
                        $0.effectiveMealType == .snack ||
                        $0.effectiveMealType == .appetizer ||
                        $0.effectiveMealType == .drink
                    })
                )
                Color.clear.frame(height: 80)
            }
            .padding(.top, 8)
        }
        .scrollIndicators(.hidden)
        .background(Color(hex: 0x0F0F0F))
        .fullScreenCover(item: $selectedRecipe) { recipe in
            RecipeDetailView(recipe: recipe)
                .environment(store)
                .environment(subscriptions)
        }
        .sheet(isPresented: $showSearch) {
            SearchView()
                .environment(store)
                .environment(subscriptions)
        }
        .sheet(isPresented: $showTasteProfile) {
            TasteProfileView()
                .environment(store)
                .environment(subscriptions)
        }
        .sheet(isPresented: $showSettings, onDismiss: {
            syncDietaryFromDefaults()
        }) {
            SettingsView()
                .environment(store)
                .environment(subscriptions)
        }
        .onAppear {
            syncDietaryFromDefaults()
            populateIfNeeded()
        }
        .onChange(of: store.allRecipes.count) { _, _ in
            populateIfNeeded()
        }
    }

    /// Re-read dietary prefs from UserDefaults into the store. This
    /// catches changes made in SettingsView (which writes to AppStorage)
    /// so the Home feed filters update immediately when Settings dismisses.
    private func syncDietaryFromDefaults() {
        store.prefVegetarian = UserDefaults.standard.bool(forKey: "pref_vegetarian")
        store.prefVegan = UserDefaults.standard.bool(forKey: "pref_vegan")
        store.prefGlutenFree = UserDefaults.standard.bool(forKey: "pref_glutenFree")
        store.prefDairyFree = UserDefaults.standard.bool(forKey: "pref_dairyFree")
        store.prefNutFree = UserDefaults.standard.bool(forKey: "pref_nutFree")
    }

    private func populateIfNeeded() {
        guard !store.allRecipes.isEmpty else { return }
        shuffledRecipes = store.allRecipes.shuffled()
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text(greeting)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white.opacity(0.55))
                Text(SupabaseManager.shared.currentUser?.username ?? "MealSwipe")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundStyle(.white)
            }
            Spacer()
            Button {
                showSearch = true
            } label: {
                Circle()
                    .fill(Color(hex: 0x2A2A2A))
                    .frame(width: 40, height: 40)
                    .overlay(
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(.gray)
                    )
            }
            .buttonStyle(.plain)
            Button {
                showSettings = true
            } label: {
                Circle()
                    .fill(Color(hex: 0x2A2A2A))
                    .frame(width: 40, height: 40)
                    .overlay(
                        Image(systemName: "gearshape.fill")
                            .foregroundStyle(.gray)
                    )
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 16)
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12:  return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<22: return "Good evening"
        default:      return "Late night cravings"
        }
    }

    // MARK: - Cuisine strip

    private var cuisineStrip: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 10) {
                ForEach(cuisines, id: \.value) { cuisine in
                    let isSelected = selectedCuisine == cuisine.value
                    Button {
                        Haptics.light()
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                            selectedCuisine = cuisine.value
                        }
                    } label: {
                        Text(cuisine.label)
                            .font(.system(size: 14, weight: isSelected ? .semibold : .medium))
                            .lineLimit(1)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(
                                Capsule()
                                    .fill(isSelected ? Color(hex: 0xFF6B35) : Color(hex: 0x2A2A2A))
                            )
                            .foregroundStyle(isSelected ? .white : Color(hex: 0xAAAAAA))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 2)
        }
        .scrollIndicators(.hidden)
    }

    /// Single-pass dietary + cuisine filter applied to all rails.
    /// Computed once per body evaluation via the `let filtered = ...` in body.
    private func applyFilters(_ recipes: [Recipe]) -> [Recipe] {
        var pool = recipes
        if store.prefVegan { pool = pool.filter { $0.isSafe(avoiding: Set(["animal_product"])) || $0.dietaryTags.contains("vegan") } }
        else if store.prefVegetarian { pool = pool.filter { $0.isSafe(avoiding: Set(["meat"])) || $0.dietaryTags.contains("vegetarian") || $0.dietaryTags.contains("vegan") } }
        if store.prefGlutenFree { pool = pool.filter { $0.isSafe(avoiding: Set(["gluten"])) || $0.dietaryTags.contains("gluten-free") } }
        if store.prefDairyFree { pool = pool.filter { $0.isSafe(avoiding: Set(["dairy"])) || $0.dietaryTags.contains("dairy-free") } }
        if store.prefNutFree { pool = pool.filter { $0.isSafe(avoiding: Set(["peanut", "tree_nut"])) || $0.dietaryTags.contains("nut-free") } }
        if selectedCuisine != "All" { pool = pool.filter { $0.cuisine == selectedCuisine } }
        return pool
    }

    // MARK: - Time-contextual meal rail

    /// Surfaces the right meal type for the time of day. Morning shows
    /// breakfast, midday shows lunch, evening shows dinner. This is the
    /// primary way the new MealType axis becomes discoverable without
    /// the user needing to open Search and tap a filter.
    @ViewBuilder
    private func timeContextualRail(_ filtered: [Recipe], tracker: RailDedup) -> some View {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<11:
            rail(
                title: "\(MealType.breakfast.emoji) Breakfast ideas",
                subtitle: "Start your day right",
                icon: "sun.and.horizon",
                recipes: tracker.dedup(filtered.filter { $0.effectiveMealType == .breakfast || $0.effectiveMealType == .brunch })
            )
        case 11..<14:
            rail(
                title: "\(MealType.lunch.emoji) Lunch picks",
                subtitle: "Midday meals and salads",
                icon: "takeoutbag.and.cup.and.straw",
                recipes: tracker.dedup(filtered.filter { $0.effectiveMealType == .lunch })
            )
        case 14..<17:
            rail(
                title: "\(MealType.brunch.emoji) Afternoon snack",
                subtitle: "Something to tide you over",
                icon: "popcorn",
                recipes: tracker.dedup(filtered.filter { $0.effectiveMealType == .snack || $0.effectiveMealType == .appetizer })
            )
        default:
            rail(
                title: "\(MealType.dinner.emoji) Dinner tonight",
                subtitle: "What's cooking?",
                icon: "fork.knife",
                recipes: tracker.dedup(filtered.filter { $0.effectiveMealType == .dinner })
            )
        }
    }

    // MARK: - Pantry rail

    /// Shows recipes the user can cook with their current pantry, if
    /// the pantry is non-empty and there are good matches. Surfaces
    /// the "cook with what you have" feature without requiring the
    /// user to navigate to the pantry screen.
    @ViewBuilder
    private var pantryRail: some View {
        if !store.pantryIsEmpty {
            let matches = store.recipesByPantryCoverage(minCoverage: 0.6, limit: 12)
            if !matches.isEmpty {
                rail(
                    title: "From your pantry",
                    subtitle: "Recipes you can make right now",
                    icon: "basket.fill",
                    recipes: matches.map(\.recipe)
                )
            }
        }
    }

    // MARK: - Rail

    @ViewBuilder
    private func rail(title: String, subtitle: String, icon: String = "sparkles", recipes: [Recipe]) -> some View {
        if recipes.count >= 3 {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(.system(size: 18, weight: .bold))
                            .foregroundStyle(.white)
                        Text(subtitle)
                            .font(.system(size: 12))
                            .foregroundStyle(.white.opacity(0.5))
                    }
                    Spacer()
                }
                .padding(.horizontal, 16)

                ScrollView(.horizontal) {
                    LazyHStack(alignment: .top, spacing: 14) {
                        ForEach(recipes.prefix(12)) { recipe in
                            HomeRailCard(recipe: recipe) {
                                selectedRecipe = recipe
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .scrollIndicators(.hidden)
            }
        }
    }
}

// MARK: - Featured Hero Card

struct FeaturedHeroCard: View {
    let recipe: Recipe
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            ZStack(alignment: .bottomLeading) {
                RecipeImageView(recipe: recipe, height: 200)
                    .frame(maxWidth: .infinity)

                LinearGradient(
                    colors: [.clear, .black.opacity(0.85)],
                    startPoint: .center,
                    endPoint: .bottom
                )

                VStack(alignment: .leading, spacing: 6) {
                    if recipe.isNew {
                        Text("NEW")
                            .font(.system(size: 10, weight: .bold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color(hex: 0xFF6B35))
                            .foregroundStyle(.white)
                            .clipShape(Capsule())
                    } else if recipe.trending {
                        Text("TRENDING")
                            .font(.system(size: 10, weight: .bold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color(hex: 0xFF6B35))
                            .foregroundStyle(.white)
                            .clipShape(Capsule())
                    }
                    Text(recipe.name)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    HStack(spacing: 12) {
                        Label("\(recipe.totalTime) min", systemImage: "clock")
                        Label(recipe.cuisine, systemImage: "globe")
                    }
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.85))
                    .lineLimit(1)
                }
                .padding(16)
            }
            .frame(height: 200)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Home Rail Card
//
// Fixed-width horizontal rail card, Uber Eats style. Image is fixed height
// on top; the text area reserves a 2-line name slot so every card in a rail
// has matching overall height regardless of whether the specific name wraps.
// This prevents the "image shifts upward when name is long" misalignment
// that plagued the previous 2-col grid layout.

struct HomeRailCard: View {
    let recipe: Recipe
    var onTap: () -> Void

    private let cardWidth: CGFloat = 170
    private let imageHeight: CGFloat = 120

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 8) {
                ZStack(alignment: .topTrailing) {
                    RecipeImageView(recipe: recipe, height: imageHeight)
                        .frame(width: cardWidth, height: imageHeight)
                        .clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 12))

                    if recipe.hasIncompleteAllergenCoverage {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(Color(hex: 0xFFB347))
                            .padding(6)
                    }
                }

                VStack(alignment: .leading, spacing: 3) {
                    // Meal type + dietary tag badges
                    HStack(spacing: 4) {
                        Text("\(recipe.effectiveMealType.emoji) \(recipe.effectiveMealType.displayName)")
                            .font(.system(size: 9, weight: .semibold))
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(Color(hex: 0xFF6B35).opacity(0.2)))
                            .foregroundStyle(Color(hex: 0xFF6B35))
                            .layoutPriority(1)

                        if let tag = recipe.dietaryTags.first {
                            Text(tag)
                                .font(.system(size: 9, weight: .medium))
                                .lineLimit(1)
                                .padding(.horizontal, 5)
                                .padding(.vertical, 2)
                                .background(Capsule().fill(Color.green.opacity(0.15)))
                                .foregroundStyle(Color.green.opacity(0.9))
                        }
                    }

                    Text(recipe.name)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                        // Reserve 2 lines of height so short and long names
                        // produce cards of identical total height.
                        .frame(height: 34, alignment: .topLeading)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    HStack(spacing: 6) {
                        Image(systemName: "clock")
                            .font(.system(size: 10))
                        Text("\(recipe.totalTime) min")
                            .font(.system(size: 11))
                        Text("·")
                            .font(.system(size: 11))
                        Text(recipe.cuisine)
                            .font(.system(size: 11))
                            .lineLimit(1)
                    }
                    .foregroundStyle(Color(hex: 0x888888))
                }
                .padding(.horizontal, 2)
            }
            .frame(width: cardWidth)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Color Hex Extension

// MARK: - Rail Dedup Tracker

/// Tracks which recipe IDs have already been shown in a higher rail
/// so the same recipe doesn't appear multiple times on the home feed.
private class RailDedup {
    var usedIDs: Set<String>

    init(initial: [Recipe]) {
        usedIDs = Set(initial.map(\.id))
    }

    func dedup(_ recipes: [Recipe]) -> [Recipe] {
        let result = recipes.filter { !usedIDs.contains($0.id) }
        usedIDs.formUnion(result.prefix(12).map(\.id))
        return result
    }
}

// MARK: - Color Hex Extension

extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255.0,
            green: Double((hex >> 8) & 0xFF) / 255.0,
            blue: Double(hex & 0xFF) / 255.0,
            opacity: alpha
        )
    }
}
