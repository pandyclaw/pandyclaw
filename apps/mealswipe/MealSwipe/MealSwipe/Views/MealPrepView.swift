import SwiftUI

struct MealPrepView: View {
    @Environment(RecipeStore.self) private var store
    @Environment(SubscriptionManager.self) private var subscriptions
    @State private var showPaywall = false
    @State private var selectedDay: Int = {
        let weekday = Calendar.current.component(.weekday, from: Date())
        return (weekday + 5) % 7 // Convert to Mon=0 index
    }()
    @State private var showRecipePicker = false
    @State private var pickingSlot: MealSlot = .breakfast
    @State private var showGroceryList = false
    @State private var selectedRecipeDetail: Recipe?

    private let days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                header
                if !store.hasMealsPlanned {
                    mealPrepEmptyState
                }
                weekSelector
                mealSlots
                weeklySummary
                generateButtons
                Color.clear.frame(height: 20)
            }
        }
        .background(Color(hex: 0x0F0F0F))
        .sheet(isPresented: $showRecipePicker) {
            RecipePickerSheet(slot: pickingSlot, dayIndex: selectedDay)
        }
        .sheet(isPresented: $showGroceryList) {
            GroceryListView()
        }
        .fullScreenCover(item: $selectedRecipeDetail) { recipe in
            RecipeDetailView(recipe: recipe)
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("📅 Meal Prep")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(.white)
            Text("Plan your week, eat with purpose")
                .font(.system(size: 14))
                .foregroundStyle(Color(hex: 0x888888))
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    // MARK: - Empty State

    private var mealPrepEmptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "calendar.badge.plus")
                .font(.system(size: 40))
                .foregroundStyle(Color(hex: 0xFF6B35).opacity(0.6))
            Text("Plan your week")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.white)
            Text("Add recipes to your meal plan\nfor the week ahead")
                .font(.system(size: 14))
                .foregroundStyle(Color(hex: 0x888888))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(Color(hex: 0x1A1A1A))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .padding(.horizontal, 16)
    }

    // MARK: - Week Selector

    private var weekSelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(0..<7, id: \.self) { index in
                    Button {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                            selectedDay = index
                        }
                    } label: {
                        VStack(spacing: 4) {
                            Text(days[index])
                                .font(.system(size: 13, weight: .medium))
                                .minimumScaleFactor(0.8)
                            let plan = store.weekPlan[index]
                            let count = plan.allRecipeIDs.count
                            Text("\(count)/3")
                                .font(.system(size: 11))
                                .foregroundStyle(selectedDay == index ? .white.opacity(0.8) : Color(hex: 0x666666))
                        }
                        .frame(width: 52, height: 56)
                        .background(selectedDay == index ? Color(hex: 0xFF6B35) : Color(hex: 0x1A1A1A))
                        .foregroundStyle(selectedDay == index ? .white : Color(hex: 0x888888))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .scaleEffect(selectedDay == index ? 1.05 : 1.0)
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }

    // MARK: - Meal Slots

    private var mealSlots: some View {
        VStack(spacing: 12) {
            ForEach(MealSlot.allCases) { slot in
                mealSlotCard(slot: slot)
            }
        }
        .padding(.horizontal, 16)
    }

    private func mealSlotCard(slot: MealSlot) -> some View {
        let plan = store.weekPlan[selectedDay]
        let recipeID = plan.recipeID(for: slot)
        let recipe = recipeID.flatMap { id in store.allRecipes.first { $0.id == id } }

        return VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("\(slot.emoji) \(slot.rawValue)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color(hex: 0x888888))
                Spacer()
                if recipe != nil {
                    Button {
                        store.removeFromMealPlan(day: selectedDay, slot: slot)
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(Color(hex: 0x666666))
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 12)

            if let recipe {
                Button {
                    selectedRecipeDetail = recipe
                } label: {
                    HStack(spacing: 12) {
                        RecipeImageView(recipe: recipe, height: 60, width: 60, cornerRadius: 10)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(recipe.name)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(.white)
                                .lineLimit(2)
                                .minimumScaleFactor(0.8)
                            HStack(spacing: 8) {
                                Label("\(recipe.totalTime)min", systemImage: "clock")
                                Label("\(recipe.nutrition.calories) cal", systemImage: "flame")
                            }
                            .font(.system(size: 12))
                            .foregroundStyle(Color(hex: 0xAAAAAA))
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                }
                .buttonStyle(.plain)
            } else {
                Button {
                    pickingSlot = slot
                    showRecipePicker = true
                } label: {
                    HStack {
                        Image(systemName: "plus.circle.dashed")
                            .font(.system(size: 20))
                        Text("Add recipe")
                            .font(.system(size: 14))
                    }
                    .foregroundStyle(Color(hex: 0x666666))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                }
            }
        }
        .background(Color(hex: 0x1A1A1A))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - Weekly Summary

    private var weeklySummary: some View {
        let stats = store.weeklyStats
        return VStack(alignment: .leading, spacing: 12) {
            Text("Weekly Summary")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.white)

            HStack(spacing: 0) {
                statBlock(value: "\(stats.totalCalories)", label: "Calories", icon: "flame")
                Divider().frame(height: 40).overlay(Color(hex: 0x333333))
                statBlock(value: "\(stats.totalPrepTime)m", label: "Prep Time", icon: "clock")
                Divider().frame(height: 40).overlay(Color(hex: 0x333333))
                statBlock(value: "\(stats.uniqueIngredients)", label: "Ingredients", icon: "leaf")
                Divider().frame(height: 40).overlay(Color(hex: 0x333333))
                statBlock(value: "\(stats.mealsPlanned)", label: "Meals", icon: "fork.knife")
            }
            .padding(.vertical, 14)
            .background(Color(hex: 0x1A1A1A))
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .padding(.horizontal, 16)
    }

    private func statBlock(value: String, label: String, icon: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundStyle(Color(hex: 0xFF6B35))
            Text(value)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(Color(hex: 0x888888))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Buttons

    private var generateButtons: some View {
        VStack(spacing: 12) {
            Button {
                if subscriptions.canAccessMealPrep {
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                        store.generateWeeklyPlan()
                    }
                } else {
                    showPaywall = true
                }
            } label: {
                HStack {
                    Image(systemName: "sparkles")
                    Text("Generate Plan")
                        .fontWeight(.semibold)
                    if !subscriptions.canAccessMealPrep {
                        Text("PRO")
                            .font(.system(size: 10, weight: .bold))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.white.opacity(0.2))
                            .clipShape(Capsule())
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color(hex: 0xFF6B35))
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }

            Button {
                if subscriptions.canAccessMealPrep {
                    showGroceryList = true
                } else {
                    showPaywall = true
                }
            } label: {
                HStack {
                    Image(systemName: "cart")
                    Text("Generate Grocery List")
                        .fontWeight(.semibold)
                    if !subscriptions.canAccessMealPrep {
                        Text("PRO")
                            .font(.system(size: 10, weight: .bold))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color(hex: 0xFF6B35).opacity(0.2))
                            .foregroundStyle(Color(hex: 0xFF6B35))
                            .clipShape(Capsule())
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color(hex: 0x1A1A1A))
                .foregroundStyle(Color(hex: 0xFF6B35))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Color(hex: 0xFF6B35).opacity(0.3), lineWidth: 1)
                )
            }
        }
        .padding(.horizontal, 16)
    }
}

// MARK: - Recipe Picker Sheet

enum RecipePickerFilter: String, CaseIterable, Identifiable {
    case all = "All"
    case cuisine = "Cuisine"
    case mood = "Mood"
    case dietary = "Dietary"
    case saved = "My Saved"
    var id: String { rawValue }
}

struct RecipePickerSheet: View {
    @Environment(RecipeStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let slot: MealSlot
    let dayIndex: Int
    @State private var search = ""
    @State private var filterMode: RecipePickerFilter = .all
    @State private var selectedCuisine: String? = nil
    @State private var selectedMood: MoodCategory? = nil
    @State private var selectedDietary: String? = nil

    private var allCuisines: [String] {
        Array(Set(store.allRecipes.map { $0.cuisine })).sorted()
    }

    private var allDietaryTags: [String] {
        let tags = store.allRecipes.flatMap { $0.dietaryTags }
        return Array(Set(tags)).sorted()
    }

    private var basePool: [Recipe] {
        switch filterMode {
        case .saved: return store.savedRecipes
        default: return store.allRecipes
        }
    }

    private var filteredRecipes: [Recipe] {
        var pool = basePool
        if let c = selectedCuisine, filterMode == .cuisine {
            pool = pool.filter { $0.cuisine == c }
        }
        if let m = selectedMood, filterMode == .mood {
            pool = pool.filter { $0.moodCategory == m }
        }
        if let d = selectedDietary, filterMode == .dietary {
            pool = pool.filter { $0.dietaryTags.contains(d) }
        }
        if !search.isEmpty {
            pool = pool.filter {
                $0.name.localizedCaseInsensitiveContains(search) ||
                $0.cuisine.localizedCaseInsensitiveContains(search)
            }
        }
        return pool
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Always-visible search field. The .searchable modifier
                // also exists below as a fallback for keyboard users, but
                // iOS's pull-to-reveal pattern is non-obvious so we keep
                // the explicit field at the top of the sheet.
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(Color(hex: 0x888888))
                    TextField(
                        "",
                        text: $search,
                        prompt: Text("Search by name or cuisine...")
                            .foregroundStyle(Color(hex: 0x666666))
                    )
                    .foregroundStyle(.white)
                    .autocorrectionDisabled(true)
                    .textInputAutocapitalization(.never)
                    if !search.isEmpty {
                        Button {
                            search = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(Color(hex: 0x666666))
                        }
                    }
                }
                .padding(12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(hex: 0x1A1A1A))
                )
                .padding(.horizontal, 16)
                .padding(.top, 12)

                // Filter mode bar
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(RecipePickerFilter.allCases) { mode in
                            Button {
                                withAnimation(.spring(response: 0.3)) {
                                    filterMode = mode
                                    selectedCuisine = nil
                                    selectedMood = nil
                                    selectedDietary = nil
                                }
                            } label: {
                                Text(mode.rawValue)
                                    .font(.system(size: 13, weight: .semibold))
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 7)
                                    .background(
                                        Capsule().fill(filterMode == mode ? Color(hex: 0xFF6B35) : Color(hex: 0x2A2A2A))
                                    )
                                    .foregroundStyle(filterMode == mode ? .white : Color(hex: 0xAAAAAA))
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }

                // Sub-filter chip row
                if filterMode == .cuisine {
                    subFilterChips(items: allCuisines, selection: $selectedCuisine)
                } else if filterMode == .mood {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(MoodCategory.allCases) { mood in
                                chip(label: "\(mood.emoji) \(mood.rawValue)",
                                     isSelected: selectedMood == mood) {
                                    withAnimation(.spring(response: 0.3)) {
                                        selectedMood = (selectedMood == mood) ? nil : mood
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 10)
                    }
                } else if filterMode == .dietary {
                    subFilterChips(items: allDietaryTags, selection: $selectedDietary)
                }

                List(filteredRecipes) { recipe in
                    Button {
                        store.addToMealPlan(recipeID: recipe.id, day: dayIndex, slot: slot)
                        dismiss()
                    } label: {
                        HStack(spacing: 12) {
                            RecipeImageView(recipe: recipe, height: 50, width: 50, cornerRadius: 8)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(recipe.name)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(.white)
                                HStack(spacing: 8) {
                                    Text(recipe.cuisine)
                                    Text("·")
                                    Text("\(recipe.totalTime) min")
                                    Text("·")
                                    Text("\(recipe.calories) cal")
                                }
                                .font(.system(size: 12))
                                .foregroundStyle(.gray)
                            }
                            Spacer()
                        }
                    }
                    .listRowBackground(Color(hex: 0x1A1A1A))
                }
                .listStyle(.plain)
            }
            .navigationTitle("Add \(slot.rawValue)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
        .presentationDetents([.large])
    }

    @ViewBuilder
    private func subFilterChips(items: [String], selection: Binding<String?>) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(items, id: \.self) { item in
                    chip(label: item, isSelected: selection.wrappedValue == item) {
                        withAnimation(.spring(response: 0.3)) {
                            selection.wrappedValue = (selection.wrappedValue == item) ? nil : item
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 10)
        }
    }

    private func chip(label: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Capsule().fill(isSelected ? Color(hex: 0xFF6B35) : Color(hex: 0x1F1F1F)))
                .foregroundStyle(isSelected ? .white : Color(hex: 0xAAAAAA))
        }
    }
}
