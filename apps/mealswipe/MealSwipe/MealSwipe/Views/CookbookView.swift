import SwiftUI

struct CookbookView: View {
    @Environment(RecipeStore.self) private var store
    @State private var selectedMoodFilter: MoodCategory?
    @State private var selectedRecipe: Recipe?
    @State private var showDetail = false
    @State private var switchToHomeTab: (() -> Void)?

    private var filteredRecipes: [Recipe] {
        if let mood = selectedMoodFilter {
            return store.savedRecipes(for: mood)
        }
        return store.savedRecipes
    }

    var body: some View {
        ZStack {
            Color(red: 0.04, green: 0.04, blue: 0.04)
                .ignoresSafeArea()

            if store.savedRecipes.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "heart.circle")
                        .font(.system(size: 64))
                        .foregroundStyle(Color(hex: 0xFF6B35).opacity(0.6))

                    Text("Your cookbook is empty")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)

                    Text("Start discovering recipes to save\nyour favorites")
                        .font(.subheadline)
                        .foregroundStyle(.gray)
                        .multilineTextAlignment(.center)

                    Button {
                        NotificationCenter.default.post(name: .switchToHomeTab, object: nil)
                    } label: {
                        HStack {
                            Image(systemName: "magnifyingglass")
                            Text("Browse Recipes")
                        }
                        .font(.headline)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(Color(hex: 0xFF6B35)))
                    }
                    .padding(.top, 8)
                }
            } else {
                ScrollView {
                    VStack(spacing: 16) {
                        // Mood filter chips
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 10) {
                                FilterChip(
                                    label: "All",
                                    isSelected: selectedMoodFilter == nil,
                                    color: .white
                                ) {
                                    withAnimation { selectedMoodFilter = nil }
                                }

                                ForEach(MoodCategory.allCases) { mood in
                                    let count = store.savedRecipes(for: mood).count
                                    if count > 0 {
                                        FilterChip(
                                            label: "\(mood.emoji) \(mood.rawValue) (\(count))",
                                            isSelected: selectedMoodFilter == mood,
                                            color: mood.color
                                        ) {
                                            withAnimation {
                                                selectedMoodFilter = selectedMoodFilter == mood ? nil : mood
                                            }
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }

                        // Recipe grid
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                            ForEach(filteredRecipes) { recipe in
                                CookbookCard(recipe: recipe)
                                    .onTapGesture {
                                        selectedRecipe = recipe
                                        showDetail = true
                                    }
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.top, 8)
                }
            }
        }
        .navigationTitle("My Cookbook")
        .navigationBarTitleDisplayMode(.large)
        .fullScreenCover(isPresented: $showDetail) {
            if let recipe = selectedRecipe {
                RecipeDetailView(recipe: recipe)
            }
        }
    }
}

struct FilterChip: View {
    let label: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundStyle(isSelected ? .black : .white.opacity(0.7))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(isSelected ? color : .white.opacity(0.1))
                )
        }
    }
}

struct CookbookCard: View {
    let recipe: Recipe
    @Environment(RecipeStore.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topTrailing) {
                GeometryReader { geo in
                    UnsplashImageView(
                        query: recipe.unsplashQuery,
                        height: 140,
                        width: geo.size.width,
                        fallbackGradient: recipe.gradientForImage
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .frame(height: 140)

                Button {
                    withAnimation {
                        store.unsaveRecipe(recipe)
                    }
                } label: {
                    Image(systemName: "heart.fill")
                        .font(.caption)
                        .foregroundStyle(.red)
                        .padding(8)
                        .background(Circle().fill(.ultraThinMaterial))
                }
                .padding(8)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(recipe.name)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .frame(height: 36, alignment: .topLeading)

                HStack(spacing: 6) {
                    Image(systemName: "clock")
                        .font(.caption2)
                    Text("\(recipe.totalTime)m")
                        .font(.caption2)
                    Text("·")
                        .font(.caption2)
                    Text(recipe.difficultyText)
                        .font(.caption2)
                }
                .foregroundStyle(.gray)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 10)
            .frame(height: 70, alignment: .topLeading)
        }
        .frame(height: 218)  // 140 image + 70 text + 8 gap = 218pt — ALL cards same height
        .background(Color(red: 0.1, green: 0.1, blue: 0.1))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
