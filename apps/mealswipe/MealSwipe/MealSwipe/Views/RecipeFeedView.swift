import SwiftUI

struct RecipeFeedView: View {
    @Environment(RecipeStore.self) private var store
    @Environment(SubscriptionManager.self) private var subscriptions
    @State private var selectedRecipe: Recipe?
    @State private var showPaywall = false
    @State private var showTonight = false
    @State private var showFilters = false
    @State private var showMoodPicker = true  // Show on first enter

    /// True when any filter other than the defaults is applied — drives the
    /// "active" dot on the filter button, Bumble-style.
    private var hasActiveFilters: Bool {
        store.selectedMood != nil || store.selectedCuisine != nil
    }

    var body: some View {
        ZStack {
            Color(red: 0.04, green: 0.04, blue: 0.04)
                .ignoresSafeArea()

            VStack(spacing: 12) {
                // Compact Bumble-style header: title + filter icon + swipes.
                // All filter chips are hidden behind the filter sheet so the
                // card gets ~90pt more vertical space than before.
                HStack(spacing: 10) {
                    Text("Discover")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(.white)
                    Spacer()
                    Button {
                        Haptics.medium()
                        showTonight = true
                    } label: {
                        HStack(spacing: 4) {
                            Text("🍽️").font(.system(size: 12))
                            Text("Tonight")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(Color(hex: 0xFF6B35))
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(Capsule().fill(Color(hex: 0xFF6B35).opacity(0.15)))
                    }
                    if !subscriptions.hasUnlimitedSwipes {
                        Text("\(subscriptions.remainingSwipes)")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color(hex: 0xFF6B35))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 7)
                            .background(Capsule().fill(Color(hex: 0xFF6B35).opacity(0.15)))
                    }
                    Button {
                        Haptics.light()
                        showFilters = true
                    } label: {
                        ZStack(alignment: .topTrailing) {
                            Image(systemName: "slider.horizontal.3")
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(width: 38, height: 38)
                                .background(Circle().fill(Color(hex: 0x2A2A2A)))
                            if hasActiveFilters {
                                Circle()
                                    .fill(Color(hex: 0xFF6B35))
                                    .frame(width: 10, height: 10)
                                    .overlay(Circle().strokeBorder(Color(red: 0.04, green: 0.04, blue: 0.04), lineWidth: 2))
                                    .offset(x: 2, y: -2)
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .frame(maxWidth: .infinity)

                // Quick mood picker — shows when entering Discover
                if showMoodPicker {
                    VStack(spacing: 16) {
                        Text("What are you craving?")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(.white)

                        // Time-of-day suggestion
                        Text(Self.suggestedMealLabel + " time — or pick your mood:")
                            .font(.system(size: 13))
                            .foregroundStyle(.gray)

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            quickMoodButton("🍽️ Everything", mood: nil, cuisine: nil)
                            quickMoodButton("🥗 Healthy", mood: .healthy, cuisine: nil)
                            quickMoodButton("⚡ Quick (<30 min)", mood: .quick, cuisine: nil)
                            quickMoodButton("🍜 Comfort Food", mood: .comforting, cuisine: nil)
                            quickMoodButton("🌍 Adventurous", mood: .adventurous, cuisine: nil)
                            quickMoodButton("🍰 Desserts", mood: nil, cuisine: nil, mealType: "dessert")
                            quickMoodButton("🍹 Drinks", mood: nil, cuisine: nil, mealType: "drink")
                            quickMoodButton("🎲 Surprise Me", mood: nil, cuisine: nil, shuffle: true)
                        }
                        .padding(.horizontal, 20)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(red: 0.04, green: 0.04, blue: 0.04))
                }

                if !showMoodPicker && store.hasMoreCards {
                    // Card stack fills all remaining vertical space. No
                    // GeometryReader — flex layout via maxHeight: .infinity
                    // avoids the invalid-frame precondition crash we hit
                    // when the GeometryReader briefly reported size = 0
                    // during layout resolution.
                    CardStackView(
                        onTapCard: { recipe in
                            selectedRecipe = recipe
                        },
                        onSwipe: {
                            Haptics.medium()
                            subscriptions.recordSwipe()
                            if !subscriptions.canSwipe {
                                showPaywall = true
                            }
                        },
                        onSaveBlocked: {
                            showPaywall = true
                        }
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.horizontal, 16)

                    HStack(spacing: 48) {
                        CircleButton(icon: "xmark", color: .red) {
                            Haptics.medium()
                            store.advanceCard(saved: false)
                            subscriptions.recordSwipe()
                            if !subscriptions.canSwipe {
                                showPaywall = true
                            }
                        }
                        CircleButton(icon: "heart.fill", color: .green) {
                            Haptics.medium()
                            if !store.canSaveRecipe {
                                showPaywall = true
                                return
                            }
                            store.advanceCard(saved: true)
                            subscriptions.recordSwipe()
                            if !subscriptions.canSwipe {
                                showPaywall = true
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 6)
                    .padding(.bottom, 10)
                } else {
                    Spacer()
                    VStack(spacing: 16) {
                        Image(systemName: "sparkles")
                            .font(.system(size: 56))
                            .foregroundStyle(Color(hex: 0xFF6B35))

                        Text("You've seen everything!")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)

                        Text("Try a different mood or reset\nto discover more recipes")
                            .font(.subheadline)
                            .foregroundStyle(.gray)
                            .multilineTextAlignment(.center)

                        HStack(spacing: 12) {
                            if store.selectedMood != nil {
                                Button {
                                    withAnimation {
                                        store.selectMood(nil)
                                    }
                                } label: {
                                    Text("Show All")
                                        .font(.headline)
                                        .foregroundStyle(Color(hex: 0xFF6B35))
                                        .padding(.horizontal, 24)
                                        .padding(.vertical, 12)
                                        .background(
                                            Capsule()
                                                .strokeBorder(Color(hex: 0xFF6B35), lineWidth: 1)
                                        )
                                }
                            }

                            Button {
                                withAnimation {
                                    store.loadFeedRecipes()
                                }
                            } label: {
                                Text("Shuffle")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 24)
                                    .padding(.vertical, 12)
                                    .background(Capsule().fill(Color(hex: 0xFF6B35)))
                            }
                        }
                        .padding(.top, 8)
                    }
                    Spacer()
                }
            }
            .padding(.top, 4)
        }
        .navigationBarHidden(true)
        .onAppear {
            store.ensureCardsLoaded()
            store.isPremium = subscriptions.currentTier >= .plus
        }
        .onChange(of: subscriptions.currentTier) { _, newTier in
            store.isPremium = newTier >= .plus
        }
        .fullScreenCover(isPresented: $showTonight) {
            TonightView()
                .environment(store)
                .environment(subscriptions)
        }
        .fullScreenCover(item: $selectedRecipe) { recipe in
            RecipeDetailView(recipe: recipe)
                .environment(store)
                .environment(subscriptions)
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
                .environment(subscriptions)
        }
        .sheet(isPresented: $showFilters) {
            DiscoverFilterSheet(
                isPremium: subscriptions.currentTier >= .plus,
                onRequestPaywall: {
                    showFilters = false
                    showPaywall = true
                }
            )
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
    }

    private func moodChip(label: String, emoji: String?, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 4) {
                if let emoji {
                    Text(emoji)
                        .font(.system(size: 14))
                }
                Text(label)
                    .font(.system(size: 14, weight: .medium))
                    .lineLimit(1)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(isSelected ? Color(hex: 0xFF6B35) : Color(hex: 0x2A2A2A))
            .foregroundStyle(isSelected ? .white : Color(hex: 0x888888))
            .clipShape(Capsule())
            .scaleEffect(isSelected ? 1.05 : 1.0)
        }
    }
}

struct CircleButton: View {
    let icon: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundStyle(color)
                .frame(width: 64, height: 64)
                .background(
                    Circle()
                        .fill(color.opacity(0.15))
                        .overlay(Circle().strokeBorder(color.opacity(0.3), lineWidth: 1))
                )
        }
    }
}

// MARK: - Discover Filter Sheet

/// Bumble-style filter sheet. Mood + cuisine are free. Time, difficulty and
/// dietary filters are gated behind Plus — tapping a locked filter dismisses
/// the sheet and opens the paywall. This gives free users a real filter
/// experience while creating a clear upgrade lever for power users.
// MARK: - Quick Mood Picker helpers

extension RecipeFeedView {
    func quickMoodButton(_ label: String, mood: MoodCategory?, cuisine: String?, mealType: String? = nil, shuffle: Bool = false) -> some View {
        Button {
            Haptics.medium()
            store.selectMood(mood)
            store.selectCuisine(cuisine)
            store.loadFeedRecipes()
            withAnimation(.spring(response: 0.3)) {
                showMoodPicker = false
            }
        } label: {
            Text(label)
                .font(.system(size: 14, weight: .semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(hex: 0x1A1A1A)))
                .foregroundStyle(.white)
        }
        .buttonStyle(.plain)
    }

    /// Suggested meal type based on time of day
    static var suggestedMealLabel: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<11:  return "🌅 Breakfast"
        case 11..<14: return "☀️ Lunch"
        case 14..<17: return "🍪 Snack"
        default:      return "🌙 Dinner"
        }
    }
}

struct DiscoverFilterSheet: View {
    @Environment(RecipeStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let isPremium: Bool
    let onRequestPaywall: () -> Void

    private let cuisines = [
        "Italian", "Japanese", "Mexican", "Chinese", "Indian",
        "American", "Thai", "Mediterranean", "Korean", "French",
        "Vietnamese", "Greek", "Spanish", "Middle Eastern", "Moroccan"
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: 0x0A0A0A).ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        moodSection
                        cuisineSection
                        premiumSection
                        Color.clear.frame(height: 40)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                }
                .scrollIndicators(.hidden)
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Reset") {
                        Haptics.light()
                        store.selectMood(nil)
                        store.selectCuisine(nil)
                        store.maxCookTime = nil
                        store.filterDifficulty = nil
                        store.maxCalories = nil
                        store.loadFeedRecipes()
                    }
                    .foregroundStyle(Color(hex: 0xFF6B35))
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        Haptics.medium()
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(Color(hex: 0xFF6B35))
                }
            }
            .toolbarBackground(Color(hex: 0x0A0A0A), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
    }

    // MARK: Mood

    private var moodSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Mood", subtitle: "What are you in the mood for?")
            LazyVGrid(
                columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)],
                alignment: .leading,
                spacing: 10
            ) {
                moodTile(mood: nil, title: "Any", emoji: "🎲")
                ForEach(MoodCategory.allCases) { mood in
                    moodTile(mood: mood, title: mood.rawValue, emoji: mood.emoji)
                }
            }
        }
    }

    private func moodTile(mood: MoodCategory?, title: String, emoji: String) -> some View {
        let selected = store.selectedMood == mood
        return Button {
            Haptics.light()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                store.selectMood(mood)
            }
        } label: {
            HStack(spacing: 10) {
                Text(emoji).font(.system(size: 22))
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                Spacer()
                if selected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color(hex: 0xFF6B35))
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(selected ? Color(hex: 0xFF6B35).opacity(0.18) : Color(hex: 0x1A1A1A))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(selected ? Color(hex: 0xFF6B35) : Color.white.opacity(0.05), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: Cuisine

    private var cuisineSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Cuisine", subtitle: "Filter by origin")
            FlowLayout(spacing: 8) {
                cuisineChip(nil, label: "Any")
                ForEach(cuisines, id: \.self) { c in
                    cuisineChip(c, label: c)
                }
            }
        }
    }

    private func cuisineChip(_ cuisine: String?, label: String) -> some View {
        let selected = store.selectedCuisine == cuisine
        return Button {
            Haptics.light()
            withAnimation(.spring(response: 0.3, dampingFraction: 0.75)) {
                store.selectCuisine(cuisine)
            }
        } label: {
            Text(label)
                .font(.system(size: 14, weight: .semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .background(
                    Capsule()
                        .fill(selected ? Color(hex: 0xFF6B35) : Color(hex: 0x1A1A1A))
                        .overlay(
                            Capsule()
                                .strokeBorder(selected ? Color.clear : Color.white.opacity(0.08), lineWidth: 1)
                        )
                )
                .foregroundStyle(.white)
        }
        .buttonStyle(.plain)
    }

    // MARK: Premium — Advanced Filters

    private var premiumSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 6) {
                sectionHeader("Advanced", subtitle: "Fine-tune your feed")
                Spacer()
                if !isPremium {
                    Label("PLUS", systemImage: "lock.fill")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.black)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(Color(hex: 0xFFB347)))
                }
            }

            if isPremium {
                // Max cook time
                cookTimeFilter
                // Difficulty
                difficultyFilter
                // Dietary (mirrors Settings prefs)
                dietaryFilter
                // Calorie range
                calorieFilter
            } else {
                lockedFilterRow(icon: "clock", title: "Max cook time", detail: "Find meals that fit your schedule")
                lockedFilterRow(icon: "chart.bar.fill", title: "Difficulty level", detail: "Easy, medium, or challenging")
                lockedFilterRow(icon: "leaf.fill", title: "Dietary preferences", detail: "Vegan, gluten-free, keto, and more")
                lockedFilterRow(icon: "flame.fill", title: "Calorie range", detail: "Match your nutrition goals")
            }
        }
    }

    // Cook time picker
    private var cookTimeFilter: some View {
        VStack(alignment: .leading, spacing: 8) {
            filterLabel(icon: "clock", title: "Max cook time",
                        value: store.maxCookTime.map { "\($0) min" } ?? "Any")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    timeChip(nil, label: "Any")
                    timeChip(15, label: "15 min")
                    timeChip(30, label: "30 min")
                    timeChip(45, label: "45 min")
                    timeChip(60, label: "1 hr")
                    timeChip(90, label: "1.5 hr")
                }
            }
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color(hex: 0x141414)))
    }

    private func timeChip(_ value: Int?, label: String) -> some View {
        let selected = store.maxCookTime == value
        return Button {
            Haptics.light()
            store.maxCookTime = value
            store.loadFeedRecipes()
        } label: {
            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Capsule().fill(selected ? Color(hex: 0xFF6B35) : Color(hex: 0x2A2A2A)))
                .foregroundStyle(selected ? .white : Color(hex: 0xAAAAAA))
        }
        .buttonStyle(.plain)
    }

    // Difficulty picker
    private var difficultyFilter: some View {
        VStack(alignment: .leading, spacing: 8) {
            filterLabel(icon: "chart.bar.fill", title: "Difficulty",
                        value: store.filterDifficulty.map { ["", "Easy", "Medium", "Hard"][$0] } ?? "Any")
            HStack(spacing: 8) {
                difficultyChip(nil, label: "Any")
                difficultyChip(1, label: "Easy")
                difficultyChip(2, label: "Medium")
                difficultyChip(3, label: "Hard")
            }
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color(hex: 0x141414)))
    }

    private func difficultyChip(_ value: Int?, label: String) -> some View {
        let selected = store.filterDifficulty == value
        return Button {
            Haptics.light()
            store.filterDifficulty = value
            store.loadFeedRecipes()
        } label: {
            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Capsule().fill(selected ? Color(hex: 0xFF6B35) : Color(hex: 0x2A2A2A)))
                .foregroundStyle(selected ? .white : Color(hex: 0xAAAAAA))
        }
        .buttonStyle(.plain)
    }

    // Dietary toggles
    private var dietaryFilter: some View {
        VStack(alignment: .leading, spacing: 10) {
            filterLabel(icon: "leaf.fill", title: "Dietary preferences", value: "")
            VStack(spacing: 0) {
                dietaryToggle("Vegetarian", isOn: Binding(
                    get: { store.prefVegetarian },
                    set: { store.prefVegetarian = $0 }
                ))
                dietaryToggle("Vegan", isOn: Binding(
                    get: { store.prefVegan },
                    set: { store.prefVegan = $0 }
                ))
                dietaryToggle("Gluten-Free", isOn: Binding(
                    get: { store.prefGlutenFree },
                    set: { store.prefGlutenFree = $0 }
                ))
                dietaryToggle("Dairy-Free", isOn: Binding(
                    get: { store.prefDairyFree },
                    set: { store.prefDairyFree = $0 }
                ))
                dietaryToggle("Nut-Free", isOn: Binding(
                    get: { store.prefNutFree },
                    set: { store.prefNutFree = $0 }
                ))
            }
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color(hex: 0x141414)))
    }

    private func dietaryToggle(_ label: String, isOn: Binding<Bool>) -> some View {
        Toggle(isOn: isOn) {
            Text(label)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.white)
        }
        .tint(Color(hex: 0xFF6B35))
        .padding(.vertical, 6)
    }

    // Calorie range
    private var calorieFilter: some View {
        VStack(alignment: .leading, spacing: 8) {
            filterLabel(icon: "flame.fill", title: "Max calories",
                        value: store.maxCalories.map { "\($0) cal" } ?? "Any")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    calorieChip(nil, label: "Any")
                    calorieChip(300, label: "300")
                    calorieChip(500, label: "500")
                    calorieChip(700, label: "700")
                    calorieChip(1000, label: "1000")
                }
            }
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color(hex: 0x141414)))
    }

    private func calorieChip(_ value: Int?, label: String) -> some View {
        let selected = store.maxCalories == value
        return Button {
            Haptics.light()
            store.maxCalories = value
            store.loadFeedRecipes()
        } label: {
            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Capsule().fill(selected ? Color(hex: 0xFF6B35) : Color(hex: 0x2A2A2A)))
                .foregroundStyle(selected ? .white : Color(hex: 0xAAAAAA))
        }
        .buttonStyle(.plain)
    }

    // Shared helpers
    private func filterLabel(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundStyle(Color(hex: 0xFF6B35))
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
            Spacer()
            if !value.isEmpty {
                Text(value)
                    .font(.system(size: 13))
                    .foregroundStyle(Color(hex: 0xFF6B35))
            }
        }
    }

    private func lockedFilterRow(icon: String, title: String, detail: String) -> some View {
        Button {
            Haptics.medium()
            onRequestPaywall()
        } label: {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 16))
                    .foregroundStyle(Color(hex: 0x888888))
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(Color(hex: 0x1A1A1A)))

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                    Text(detail)
                        .font(.system(size: 12))
                        .foregroundStyle(.white.opacity(0.55))
                }

                Spacer()

                Image(systemName: "lock.fill")
                    .font(.system(size: 13))
                    .foregroundStyle(Color(hex: 0xFFB347))
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color(hex: 0x141414))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(Color.white.opacity(0.05), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Section header

    private func sectionHeader(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.white)
            Text(subtitle)
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.5))
        }
    }
}
