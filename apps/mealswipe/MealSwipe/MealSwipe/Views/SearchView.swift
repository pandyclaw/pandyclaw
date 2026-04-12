import SwiftUI

struct SearchView: View {
    @Environment(RecipeStore.self) private var store
    @Environment(SubscriptionManager.self) private var subscriptions
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var selectedRecipe: Recipe?
    @State private var byIngredient: Bool = false
    @State private var excludedAllergens: Set<String> = []
    @State private var selectedMealTypes: Set<MealType> = []
    @FocusState private var isSearchFocused: Bool

    /// Dietary filters the user can tap to exclude. Each entry maps a
    /// user-facing label to one or more canonical allergen tag strings
    /// baked into each recipe. Filtering uses `Recipe.isSafe(avoiding:)`
    /// which fails safe — recipes with incomplete allergen resolution
    /// don't get shown under a "safe" filter.
    private let dietaryFilters: [(label: String, icon: String, tags: Set<String>)] = [
        ("Gluten-Free", "allergens",       ["gluten", "wheat"]),
        ("Dairy-Free",  "drop.circle",     ["dairy"]),
        ("Vegetarian",  "leaf.fill",       ["meat"]),
        ("Vegan",       "leaf.circle.fill",["animal_product"]),
        ("Nut-Free",    "nosign",          ["peanut", "tree_nut"]),
        ("Egg-Free",    "oval",            ["egg"]),
        ("Shellfish-Free","fish",          ["shellfish"]),
        ("Fish-Free",   "fish.circle",     ["fish"]),
        ("Soy-Free",    "leaf",            ["soy"]),
        ("Pork-Free",   "xmark.circle",    ["pork"]),
        ("Beef-Free",   "xmark.circle",    ["beef"]),
        ("Sesame-Free", "circle.dotted",   ["sesame"]),
        ("Alcohol-Free","wineglass",       ["alcohol"]),
    ]

    private var filteredRecipes: [Recipe] {
        var pool = store.allRecipes

        // 1. MealType filter — inclusive OR across the set. User can
        //    pick "Breakfast" + "Brunch" to see both.
        if !selectedMealTypes.isEmpty {
            pool = pool.filter { selectedMealTypes.contains($0.effectiveMealType) }
        }

        // 2. Allergen exclusion — fail-safe. Recipe must have complete
        //    allergen resolution AND must not contain any excluded tag.
        if !excludedAllergens.isEmpty {
            pool = pool.filter { $0.isSafe(avoiding: excludedAllergens) }
        }

        // 3. Text search — ranked by relevance (name > cuisine > tag > ingredient)
        if searchText.isEmpty {
            return (excludedAllergens.isEmpty && selectedMealTypes.isEmpty) ? [] : pool
        }
        let query = searchText.lowercased()
        if byIngredient {
            return pool.filter { recipe in
                recipe.ingredients.contains(where: { $0.name.lowercased().contains(query) })
            }
        }

        // Score each recipe: name match (3), cuisine (2), tag (1), ingredient (1)
        let scored = pool.compactMap { recipe -> (Recipe, Int)? in
            var score = 0
            let name = recipe.name.lowercased()
            if name.contains(query) {
                score += name.hasPrefix(query) ? 4 : 3  // exact prefix > contains
            }
            if recipe.cuisine.lowercased().contains(query) { score += 2 }
            if recipe.tags.contains(where: { $0.lowercased().contains(query) }) { score += 1 }
            if recipe.ingredients.contains(where: { $0.name.lowercased().contains(query) }) { score += 1 }
            if recipe.description.lowercased().contains(query) { score += 1 }
            return score > 0 ? (recipe, score) : nil
        }
        return scored.sorted { $0.1 > $1.1 }.map(\.0)
    }

    private var ingredientToggleBar: some View {
        HStack {
            Button {
                Haptics.light()
                withAnimation(.spring(response: 0.3)) { byIngredient.toggle() }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: byIngredient ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 12, weight: .bold))
                    Text("By Ingredient")
                        .font(.system(size: 12, weight: .semibold))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Capsule().fill(byIngredient ? Color(hex: 0xFF6B35) : Color(hex: 0x2A2A2A)))
                .foregroundStyle(byIngredient ? .white : Color(hex: 0xAAAAAA))
            }
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.top, 4)
    }

    /// Horizontal chip bar for the meal-type axis. Orthogonal to the
    /// dietary bar below — user can combine "Breakfast" with
    /// "Gluten-Free" for example. Multi-select (inclusive OR): picking
    /// Breakfast + Brunch shows both.
    private var mealTypeFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(MealType.allCases.sorted { $0.displayOrder < $1.displayOrder }, id: \.self) { mt in
                    let isSelected = selectedMealTypes.contains(mt)
                    Button {
                        Haptics.light()
                        withAnimation(.spring(response: 0.3)) {
                            if isSelected {
                                selectedMealTypes.remove(mt)
                            } else {
                                selectedMealTypes.insert(mt)
                            }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Text(mt.emoji).font(.system(size: 12))
                            Text(mt.displayName)
                                .font(.system(size: 12, weight: .semibold))
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(isSelected ? Color(hex: 0xFF6B35) : Color(hex: 0x2A2A2A)))
                        .foregroundStyle(isSelected ? .white : Color(hex: 0xAAAAAA))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
        }
    }

    /// Horizontal chip bar for dietary exclusions. Each chip is a
    /// toggle — tapping adds or removes the allergen tags from the
    /// excluded set. Multi-select (user can combine e.g. Gluten-Free
    /// + Dairy-Free). Each chip is backed by `computedAllergens`,
    /// which is the ground-truth ingredient analysis, not the
    /// hand-labeled `dietaryTags` field (which has known lies).
    private var dietaryFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(dietaryFilters, id: \.label) { filter in
                    let isSelected = !excludedAllergens.isDisjoint(with: filter.tags)
                    Button {
                        Haptics.light()
                        withAnimation(.spring(response: 0.3)) {
                            if isSelected {
                                excludedAllergens.subtract(filter.tags)
                            } else {
                                excludedAllergens.formUnion(filter.tags)
                            }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: filter.icon)
                                .font(.system(size: 10, weight: .bold))
                            Text(filter.label)
                                .font(.system(size: 12, weight: .semibold))
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(isSelected ? Color(hex: 0xFF6B35) : Color(hex: 0x2A2A2A)))
                        .foregroundStyle(isSelected ? .white : Color(hex: 0xAAAAAA))
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: 0x0F0F0F).ignoresSafeArea()

                VStack(spacing: 0) {
                    mealTypeFilterBar
                    dietaryFilterBar
                    ingredientToggleBar
                if searchText.isEmpty && excludedAllergens.isEmpty && selectedMealTypes.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 48))
                            .foregroundStyle(Color(hex: 0x444444))
                        Text("Search recipes, cuisines, ingredients...")
                            .font(.subheadline)
                            .foregroundStyle(Color(hex: 0x888888))
                    }
                } else if filteredRecipes.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "fork.knife.circle")
                            .font(.system(size: 48))
                            .foregroundStyle(Color(hex: 0x444444))
                        Text("No results")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                        Text("Try a different search term")
                            .font(.subheadline)
                            .foregroundStyle(Color(hex: 0x888888))
                    }
                } else {
                    List(filteredRecipes) { recipe in
                        Button {
                            selectedRecipe = recipe
                        } label: {
                            HStack(spacing: 12) {
                                RecipeImageView(recipe: recipe, height: 56, width: 56, cornerRadius: 10)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(recipe.name)
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundStyle(.white)
                                        .lineLimit(1)
                                    HStack(spacing: 8) {
                                        Text(recipe.cuisine)
                                        Text("·")
                                        Text("\(recipe.totalTime) min")
                                        Text("·")
                                        Text("\(recipe.calories) cal")
                                    }
                                    .font(.system(size: 12))
                                    .foregroundStyle(Color(hex: 0x888888))
                                    .lineLimit(1)

                                    if byIngredient {
                                        Text("ingredient match")
                                            .font(.system(size: 9, weight: .bold))
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Capsule().fill(Color(hex: 0xFF6B35).opacity(0.2)))
                                            .foregroundStyle(Color(hex: 0xFF6B35))
                                    }
                                    if !recipe.computedAllergens.isEmpty {
                                        HStack(spacing: 4) {
                                            ForEach(recipe.computedAllergens.prefix(4), id: \.self) { allergen in
                                                Text(allergen)
                                                    .font(.system(size: 9, weight: .bold))
                                                    .padding(.horizontal, 5)
                                                    .padding(.vertical, 2)
                                                    .background(Color(hex: 0x3A1A1A))
                                                    .foregroundStyle(Color(hex: 0xFFB4A0))
                                                    .clipShape(Capsule())
                                            }
                                        }
                                    }
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundStyle(Color(hex: 0x444444))
                            }
                        }
                        .listRowBackground(Color(hex: 0x1A1A1A))
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
                }
            }
            .searchable(text: $searchText, prompt: "Search recipes, cuisines, ingredients...")
            .navigationTitle("Search")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .fullScreenCover(item: $selectedRecipe) { recipe in
                RecipeDetailView(recipe: recipe)
                    .environment(store)
                    .environment(subscriptions)
            }
        }
    }
}
