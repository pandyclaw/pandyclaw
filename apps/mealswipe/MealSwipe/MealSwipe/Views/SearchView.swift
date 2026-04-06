import SwiftUI

struct SearchView: View {
    @Environment(RecipeStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    @State private var selectedRecipe: Recipe?
    @FocusState private var isSearchFocused: Bool

    private var filteredRecipes: [Recipe] {
        guard !searchText.isEmpty else { return [] }
        let query = searchText.lowercased()
        return store.allRecipes.filter { recipe in
            recipe.name.lowercased().contains(query) ||
            recipe.cuisine.lowercased().contains(query) ||
            recipe.tags.contains(where: { $0.lowercased().contains(query) }) ||
            recipe.ingredients.contains(where: { $0.name.lowercased().contains(query) })
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: 0x0F0F0F).ignoresSafeArea()

                if searchText.isEmpty {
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
                                UnsplashImageView(
                                    query: recipe.unsplashQuery,
                                    height: 56,
                                    fallbackGradient: recipe.gradientForImage
                                )
                                .frame(width: 56, height: 56)
                                .clipShape(RoundedRectangle(cornerRadius: 10))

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
