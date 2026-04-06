import SwiftUI

struct HomeView: View {
    @Environment(RecipeStore.self) private var store
    @State private var selectedCategory: HomeCategory = .all
    @State private var heroIndex = 0
    @State private var selectedRecipe: Recipe?
    @State private var showSearch = false
    @State private var showSettings = false

    var body: some View {
        ScrollView(.vertical) {
            VStack(alignment: .leading, spacing: 24) {
                headerSection
                searchBar
                categoryChips
                heroBanner
                recipeSection(title: "Trending This Week", icon: "🔥", recipes: store.trendingRecipes)
                recipeSection(title: "Ready in 30 min", icon: "⚡", recipes: store.quickRecipes)
                recipeSection(title: "World Cuisine", icon: "🌍", recipes: store.adventurousRecipes)
                recipeSection(title: "Comfort Food", icon: "🍜", recipes: store.comfortingRecipes)
                Color.clear.frame(height: 20)
            }
        }
        .scrollIndicators(.hidden)
        .background(Color(hex: 0x0F0F0F))
        .fullScreenCover(item: $selectedRecipe) { recipe in
            RecipeDetailView(recipe: recipe)
        }
        .sheet(isPresented: $showSearch) {
            SearchView()
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(greetingText)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            Spacer()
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
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    private var greetingText: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good morning 👋" }
        if hour < 17 { return "Good afternoon 👋" }
        return "Good evening 👋"
    }

    // MARK: - Search

    private var searchBar: some View {
        Button {
            showSearch = true
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Color(hex: 0x888888))
                Text("Search recipes, cuisines...")
                    .foregroundStyle(Color(hex: 0x888888))
                    .lineLimit(1)
                Spacer()
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(Color(hex: 0x1A1A1A))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .padding(.horizontal, 16)
        }
    }

    // MARK: - Category Chips

    private var categoryChips: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 10) {
                ForEach(HomeCategory.allCases) { category in
                    Button {
                        Haptics.light()
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                            selectedCategory = category
                        }
                    } label: {
                        Text(category.label)
                            .font(.system(size: 14, weight: .medium))
                            .lineLimit(1)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(selectedCategory == category ? Color(hex: 0xFF6B35) : Color(hex: 0x2A2A2A))
                            .foregroundStyle(selectedCategory == category ? .white : Color(hex: 0x888888))
                            .clipShape(Capsule())
                            .scaleEffect(selectedCategory == category ? 1.05 : 1.0)
                    }
                }
            }
            .padding(.horizontal, 16)
        }
        .scrollIndicators(.hidden)
        .contentMargins(.trailing, 16, for: .scrollContent)
    }

    // MARK: - Hero Banner

    private var heroBanner: some View {
        let featured = store.featuredRecipes
        return VStack(spacing: 10) {
            TabView(selection: $heroIndex) {
                ForEach(Array(featured.enumerated()), id: \.element.id) { index, recipe in
                    HeroCardView(recipe: recipe) {
                        selectedRecipe = recipe
                    }
                    .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 220)

            // Custom dot indicator
            HStack(spacing: 6) {
                ForEach(0..<featured.count, id: \.self) { index in
                    Circle()
                        .fill(index == heroIndex ? Color(hex: 0xFF6B35) : Color(hex: 0x555555))
                        .frame(width: 6, height: 6)
                }
            }
        }
        .onAppear {
            startAutoScroll(count: featured.count)
        }
    }

    private func startAutoScroll(count: Int) {
        guard count > 1 else { return }
        Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { _ in
            withAnimation(.easeInOut(duration: 0.5)) {
                heroIndex = (heroIndex + 1) % count
            }
        }
    }

    // MARK: - Recipe Section

    private func recipeSection(title: String, icon: String, recipes: [Recipe]) -> some View {
        let filtered = filteredRecipes(from: recipes)
        return Group {
            if !filtered.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("\(icon) \(title)")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                        Spacer()
                        Text("See all")
                            .font(.system(size: 14))
                            .foregroundStyle(Color(hex: 0xFF6B35))
                    }
                    .padding(.horizontal, 16)

                    ScrollView(.horizontal) {
                        HStack(spacing: 14) {
                            ForEach(filtered) { recipe in
                                HomeFeedCardView(recipe: recipe) {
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

    private func filteredRecipes(from recipes: [Recipe]) -> [Recipe] {
        switch selectedCategory {
        case .all: return recipes
        case .trending: return recipes.filter { $0.trending }
        case .quick: return recipes.filter { $0.totalTime <= 30 }
        case .healthy: return recipes.filter { $0.moodCategory == .healthy }
        case .adventurous: return recipes.filter { $0.moodCategory == .adventurous }
        case .comforting: return recipes.filter { $0.moodCategory == .comforting }
        case .vegan: return recipes.filter { $0.tags.contains("vegan") || $0.tags.contains("vegetarian") }
        case .highProtein: return recipes.filter { $0.nutrition.protein >= 25 }
        }
    }
}

// MARK: - Home Category

enum HomeCategory: String, CaseIterable, Identifiable {
    case all, trending, quick, healthy, adventurous, comforting, vegan, highProtein

    var id: String { rawValue }

    var label: String {
        switch self {
        case .all: return "All"
        case .trending: return "🔥 Trending"
        case .quick: return "⚡ Quick"
        case .healthy: return "🥗 Healthy"
        case .adventurous: return "🌍 Adventurous"
        case .comforting: return "🍜 Comforting"
        case .vegan: return "🌱 Vegan"
        case .highProtein: return "💪 High Protein"
        }
    }
}

// MARK: - Hero Card View

struct HeroCardView: View {
    let recipe: Recipe
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            ZStack(alignment: .bottomLeading) {
                UnsplashImageView(
                    query: recipe.unsplashQuery,
                    height: 220,
                    fallbackGradient: recipe.gradientForImage
                )

                LinearGradient(
                    colors: [.clear, .black.opacity(0.8)],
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
                    }
                    Text(recipe.name)
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .minimumScaleFactor(0.75)
                    HStack(spacing: 12) {
                        Label("\(recipe.totalTime) min", systemImage: "clock")
                        Label("\(recipe.servings) servings", systemImage: "person.2")
                        Label("\(recipe.calories) cal", systemImage: "flame")
                        HStack(spacing: 2) {
                            Image(systemName: "star.fill")
                                .foregroundStyle(.yellow)
                            Text(String(format: "%.1f", recipe.rating))
                        }
                    }
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.8))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                }
                .padding(16)
            }
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal, 16)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Home Feed Card View

struct HomeFeedCardView: View {
    let recipe: Recipe
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 0) {
                // Image area
                ZStack(alignment: .topLeading) {
                    UnsplashImageView(
                        query: recipe.unsplashQuery,
                        height: 130,
                        fallbackGradient: recipe.gradientForImage
                    )

                    // Category color dot
                    Circle()
                        .fill(recipe.moodCategory.color)
                        .frame(width: 10, height: 10)
                        .padding(10)
                }
                .frame(height: 130)
                .clipped()

                // Text area — 3 rows
                VStack(alignment: .leading, spacing: 4) {
                    // Row 1: Recipe name
                    Text(recipe.name)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .topLeading)

                    // Row 2: Cuisine + time
                    Text("\(recipe.cuisine) · \(recipe.totalTime) min")
                        .font(.system(size: 11))
                        .foregroundStyle(Color(hex: 0x888888))
                        .lineLimit(1)

                    // Row 3: Calories
                    Text("\(recipe.calories) cal")
                        .font(.system(size: 11))
                        .foregroundStyle(Color(hex: 0x888888))
                        .lineLimit(1)
                }
                .padding(12)
            }
            .frame(width: 220, height: 240)
            .background(Color(hex: 0x1A1A1A))
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .clipped()
        }
        .buttonStyle(.plain)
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
