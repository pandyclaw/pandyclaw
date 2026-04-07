import SwiftUI

struct SearchView: View {
    @Environment(RecipeStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var selectedRecipe: Recipe?
    @State private var selectedDietaryTag: String? = nil
    @State private var byIngredient: Bool = false
    @FocusState private var isSearchFocused: Bool

    private let dietaryTags = ["vegan","vegetarian","gluten-free","dairy-free","nut-free","egg-free","halal","low-carb"]

    private var filteredRecipes: [Recipe] {
        var pool = store.allRecipes
        if let tag = selectedDietaryTag {
            pool = pool.filter { $0.dietaryTags.contains(tag) }
        }
        if searchText.isEmpty {
            return selectedDietaryTag == nil ? [] : pool
        }
        let query = searchText.lowercased()
        if byIngredient {
            return pool.filter { recipe in
                recipe.ingredients.contains(where: { $0.name.lowercased().contains(query) })
            }
        }
        return pool.filter { recipe in
            recipe.name.lowercased().contains(query) ||
            recipe.cuisine.lowercased().contains(query) ||
            recipe.tags.contains(where: { $0.lowercased().contains(query) }) ||
            recipe.ingredients.contains(where: { $0.name.lowercased().contains(query) })
        }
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

    private var dietaryFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(dietaryTags, id: \.self) { tag in
                    let isSelected = selectedDietaryTag == tag
                    Button {
                        Haptics.light()
                        withAnimation(.spring(response: 0.3)) {
                            selectedDietaryTag = isSelected ? nil : tag
                        }
                    } label: {
                        Text(tag)
                            .font(.system(size: 12, weight: .semibold))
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
                    dietaryFilterBar
                    ingredientToggleBar
                if searchText.isEmpty && selectedDietaryTag == nil {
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
                                    if !recipe.tags.isEmpty {
                                        HStack(spacing: 4) {
                                            ForEach(recipe.tags.prefix(3), id: \.self) { tag in
                                                Text(tag)
                                                    .font(.system(size: 10, weight: .medium))
                                                    .padding(.horizontal, 6)
                                                    .padding(.vertical, 2)
                                                    .background(Color(hex: 0x2A2A2A))
                                                    .foregroundStyle(Color(hex: 0xAAAAAA))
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
            }
        }
    }
}
