import SwiftUI

struct MealPrepView: View {
    @Environment(RecipeStore.self) private var store
    @Environment(SubscriptionManager.self) private var subscriptions
    @State private var showPaywall = false

    /// The currently selected date. Defaults to today, but if today is
    /// the last day of the week (Sunday), auto-advance to next Monday
    /// so the user lands on a plannable week.
    @State private var selectedDate: Date = {
        let today = Date()
        let weekday = Calendar.current.component(.weekday, from: today)
        // If Sunday (weekday=1), advance to tomorrow (Monday)
        if weekday == 1, let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today) {
            return tomorrow
        }
        return today
    }()

    @State private var showRecipePicker = false
    @State private var pickingSlot: MealSlot = .breakfast
    @State private var showGroceryList = false
    @State private var selectedRecipeDetail: Recipe?

    /// Confirmation alerts for destructive actions.
    @State private var showClearWeekAlert = false
    @State private var showClearAllAlert = false
    @State private var showPantrySheet = false
    @State private var showNutritionGoals = false
    @State private var selectedPrepMode: MealPrepMode = .balanced

    /// Monday of the week containing selectedDate.
    private var visibleWeekStart: Date {
        RecipeStore.weekStart(for: selectedDate)
    }

    /// The 7 real Date objects for Mon..Sun of the visible week.
    private var visibleWeekDates: [Date] {
        RecipeStore.datesInWeek(containing: selectedDate)
    }

    /// Localized short weekday labels ("Mon", "Tue", ...).
    private let weekdaySymbols = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

    /// "This week", "Next week", "Last week", or an explicit date range
    /// for weeks further out. Used as the header text above the day pills.
    private var weekLabel: String {
        let cal = Calendar.current
        let thisWeekStart = RecipeStore.weekStart(for: Date())
        let diff = cal.dateComponents([.weekOfYear], from: thisWeekStart, to: visibleWeekStart).weekOfYear ?? 0
        switch diff {
        case 0:  return "This week"
        case 1:  return "Next week"
        case -1: return "Last week"
        case 2...: return "In \(diff) weeks"
        default: return "\(-diff) weeks ago"
        }
    }

    private var weekRangeText: String {
        let fmt = DateFormatter()
        fmt.dateFormat = "MMM d"
        let start = visibleWeekDates.first ?? Date()
        let end = visibleWeekDates.last ?? Date()
        return "\(fmt.string(from: start)) – \(fmt.string(from: end))"
    }

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                header
                weekNavigator
                if !store.hasMealsPlanned(for: visibleWeekStart) {
                    mealPrepEmptyState
                }
                weekSelector
                mealSlots
                weeklySummary

                // Nutrition Goals button (Pro)
                if subscriptions.canTrackNutrition {
                    Button {
                        showNutritionGoals = true
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "target")
                                .font(.system(size: 18))
                                .foregroundStyle(Color(hex: 0xFF6B35))
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Nutrition Goals")
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(.white)
                                Text("Track calories & macros against your targets")
                                    .font(.system(size: 12))
                                    .foregroundStyle(.gray)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 13))
                                .foregroundStyle(.white.opacity(0.3))
                        }
                        .padding(16)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Color(hex: 0x1A1A1A)))
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 16)
                }
                if !isVisibleWeekPast {
                    generateButtons
                    clearButtons
                }
                Color.clear.frame(height: 40)
            }
        }
        .background(Color(hex: 0x0F0F0F))
        .sheet(isPresented: $showRecipePicker) {
            RecipePickerSheet(slot: pickingSlot, date: selectedDate)
                .environment(store)
                .environment(subscriptions)
        }
        .sheet(isPresented: $showGroceryList) {
            GroceryListView(weekStart: visibleWeekStart)
                .environment(store)
                .environment(subscriptions)
        }
        .sheet(isPresented: $showPantrySheet) {
            PantryView()
                .environment(store)
                .environment(subscriptions)
        }
        .sheet(isPresented: $showNutritionGoals) {
            NutritionGoalsView()
                .environment(store)
        }
        .fullScreenCover(item: $selectedRecipeDetail) { recipe in
            RecipeDetailView(recipe: recipe)
                .environment(store)
                .environment(subscriptions)
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
                .environment(store)
                .environment(subscriptions)
        }
        .alert("Clear this week?", isPresented: $showClearWeekAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Clear Week", role: .destructive) {
                withAnimation {
                    store.clearWeek(visibleWeekStart)
                }
            }
        } message: {
            Text("This will remove every meal planned for \(weekRangeText). You can't undo this.")
        }
        .alert("Clear all meal plans?", isPresented: $showClearAllAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Clear Everything", role: .destructive) {
                withAnimation {
                    store.clearAllMealPlans()
                }
            }
        } message: {
            Text("This wipes every meal planned across every week — past, present, and future. You can't undo this.")
        }
    }

    // MARK: - Week navigator (prev / this week / next)

    /// True if the selected date is before today (read-only, no editing).
    private var isSelectedDayPast: Bool {
        Calendar.current.startOfDay(for: selectedDate) < Calendar.current.startOfDay(for: Date())
    }

    /// True if the visible week is entirely in the past.
    private var isVisibleWeekPast: Bool {
        guard let lastDay = visibleWeekDates.last else { return false }
        return Calendar.current.startOfDay(for: lastDay) < Calendar.current.startOfDay(for: Date())
    }

    /// How far back/forward the user can navigate from this week.
    private let maxWeeksBack = 1
    private let maxWeeksForward = 2

    private var canGoBack: Bool {
        let cal = Calendar.current
        let thisWeekStart = RecipeStore.weekStart(for: Date())
        let diff = cal.dateComponents([.weekOfYear], from: thisWeekStart, to: visibleWeekStart).weekOfYear ?? 0
        return diff > -maxWeeksBack
    }

    private var canGoForward: Bool {
        let cal = Calendar.current
        let thisWeekStart = RecipeStore.weekStart(for: Date())
        let diff = cal.dateComponents([.weekOfYear], from: thisWeekStart, to: visibleWeekStart).weekOfYear ?? 0
        return diff < maxWeeksForward
    }

    private var weekNavigator: some View {
        HStack(spacing: 12) {
            Button {
                Haptics.light()
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                    // Jump to Monday of the previous week
                    let prevWeekStart = RecipeStore.weekStart(for: Calendar.current.date(byAdding: .weekOfYear, value: -1, to: visibleWeekStart) ?? selectedDate)
                    selectedDate = prevWeekStart
                }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(canGoBack ? .white : .white.opacity(0.2))
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(Color(hex: 0x1A1A1A)))
            }
            .disabled(!canGoBack)

            VStack(spacing: 2) {
                Text(weekLabel)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                Text(weekRangeText)
                    .font(.system(size: 12))
                    .foregroundStyle(Color(hex: 0x888888))
            }
            .frame(maxWidth: .infinity)

            Button {
                Haptics.light()
                withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                    // Jump to Monday of the next week
                    let nextWeekStart = RecipeStore.weekStart(for: Calendar.current.date(byAdding: .weekOfYear, value: 1, to: visibleWeekStart) ?? selectedDate)
                    selectedDate = nextWeekStart
                }
            } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(canGoForward ? .white : .white.opacity(0.2))
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(Color(hex: 0x1A1A1A)))
            }
            .disabled(!canGoForward)
        }
        .padding(.horizontal, 16)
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

    // MARK: - Day selector — one pill per day with real date

    private var weekSelector: some View {
        HStack(spacing: 6) {
            ForEach(Array(visibleWeekDates.enumerated()), id: \.offset) { idx, date in
                dayPill(date: date, weekdayLabel: weekdaySymbols[idx])
            }
        }
        .padding(.horizontal, 16)
        .gesture(
            DragGesture(minimumDistance: 50)
                .onEnded { value in
                    if value.translation.width < -50 && canGoForward {
                        // Swipe left → next week
                        Haptics.light()
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                            let nextWeekStart = RecipeStore.weekStart(for: Calendar.current.date(byAdding: .weekOfYear, value: 1, to: visibleWeekStart) ?? selectedDate)
                            selectedDate = nextWeekStart
                        }
                    } else if value.translation.width > 50 && canGoBack {
                        // Swipe right → previous week
                        Haptics.light()
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                            let prevWeekStart = RecipeStore.weekStart(for: Calendar.current.date(byAdding: .weekOfYear, value: -1, to: visibleWeekStart) ?? selectedDate)
                            selectedDate = prevWeekStart
                        }
                    }
                }
        )
    }

    private func dayPill(date: Date, weekdayLabel: String) -> some View {
        let isSelected = Calendar.current.isDate(date, inSameDayAs: selectedDate)
        let isToday = Calendar.current.isDateInToday(date)
        let isPast = Calendar.current.startOfDay(for: date) < Calendar.current.startOfDay(for: Date())
        let plan = store.plan(for: date)
        let count = plan.allRecipeIDs.count
        let dayNumber = Calendar.current.component(.day, from: date)

        return Button {
            Haptics.light()
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                selectedDate = date
            }
        } label: {
            VStack(spacing: 2) {
                Text(weekdayLabel)
                    .font(.system(size: 11, weight: .semibold))
                    .minimumScaleFactor(0.8)
                Text("\(dayNumber)")
                    .font(.system(size: 18, weight: .bold))
                Text("\(count)/3")
                    .font(.system(size: 10))
                    .foregroundStyle(isSelected ? .white.opacity(0.85) : Color(hex: 0x666666))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 68)
            .background(
                ZStack {
                    (isSelected ? Color(hex: 0xFF6B35) : Color(hex: 0x1A1A1A))
                    if isToday && !isSelected {
                        // Subtle ring around today when it's not selected
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(Color(hex: 0xFF6B35).opacity(0.5), lineWidth: 1.5)
                    }
                }
            )
            .foregroundStyle(isSelected ? .white : (isPast ? Color(hex: 0x666666) : Color(hex: 0xAAAAAA)))
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .scaleEffect(isSelected ? 1.05 : 1.0)
            .opacity(isPast && !isSelected ? 0.7 : 1.0)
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
        let plan = store.plan(for: selectedDate)
        let recipeID = plan.recipeID(for: slot)
        let recipe = recipeID.flatMap { id in store.allRecipes.first { $0.id == id } }

        return VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("\(slot.emoji) \(slot.rawValue)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color(hex: 0x888888))
                Spacer()
                if recipe != nil && !isSelectedDayPast {
                    Button {
                        store.removeFromMealPlan(date: selectedDate, slot: slot)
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
            } else if !isSelectedDayPast {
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
            } else {
                // Past date, no recipe — show empty state
                Text("No meal planned")
                    .font(.system(size: 13))
                    .foregroundStyle(Color(hex: 0x444444))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
            }
        }
        .background(Color(hex: 0x1A1A1A))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - Weekly Summary

    private var weeklySummary: some View {
        let stats = store.weeklyStats(for: visibleWeekStart)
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

    @State private var planBreakfast = false
    @State private var planLunch = false
    @State private var planDinner = true
    @State private var planCuisine: String? = nil
    @State private var planMood: MoodCategory? = nil

    private var selectedSlots: Set<MealSlot> {
        var s = Set<MealSlot>()
        if planBreakfast { s.insert(.breakfast) }
        if planLunch { s.insert(.lunch) }
        if planDinner { s.insert(.dinner) }
        return s
    }

    private var generateButtons: some View {
        VStack(spacing: 16) {
            // All options in one card
            VStack(alignment: .leading, spacing: 14) {
                // Meals row
                VStack(alignment: .leading, spacing: 6) {
                    Text("Meals")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.gray)
                    HStack(spacing: 8) {
                        mealToggle("🌅 Breakfast", isOn: $planBreakfast)
                        mealToggle("☀️ Lunch", isOn: $planLunch)
                        mealToggle("🌙 Dinner", isOn: $planDinner)
                    }
                }

                Divider().overlay(Color(hex: 0x2A2A2A))

                // Cuisine row — horizontal scroll
                VStack(alignment: .leading, spacing: 6) {
                    Text("Cuisine")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.gray)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            cuisineChip(nil, label: "Any")
                            ForEach(["Italian","Mexican","Japanese","Indian","Thai","Chinese","Korean","French","Mediterranean","American"], id: \.self) { c in
                                cuisineChip(c, label: c)
                            }
                        }
                    }
                }

                Divider().overlay(Color(hex: 0x2A2A2A))

                // Mood row — horizontal scroll
                VStack(alignment: .leading, spacing: 6) {
                    Text("Mood")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.gray)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            moodChip(nil, label: "Any", emoji: "🎲")
                            ForEach(MoodCategory.allCases) { mood in
                                moodChip(mood, label: mood.rawValue, emoji: mood.emoji)
                            }
                        }
                    }
                }

                Divider().overlay(Color(hex: 0x2A2A2A))

                // Mode row — horizontal scroll
                VStack(alignment: .leading, spacing: 6) {
                    Text("Style")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.gray)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(MealPrepMode.allCases) { mode in
                                Button {
                                    Haptics.light()
                                    if mode.isPro && !subscriptions.canUseSmartPlans {
                                        showPaywall = true
                                        return
                                    }
                                    withAnimation(.spring(response: 0.3)) {
                                        selectedPrepMode = mode
                                    }
                                } label: {
                                    HStack(spacing: 4) {
                                        Text(mode.emoji).font(.system(size: 11))
                                        Text(mode.displayName)
                                            .font(.system(size: 11, weight: .semibold))
                                        if mode.isPro {
                                            Text("PRO")
                                                .font(.system(size: 7, weight: .bold))
                                                .foregroundStyle(.black)
                                                .padding(.horizontal, 3)
                                                .padding(.vertical, 1)
                                                .background(Capsule().fill(Color(hex: 0xFFB347)))
                                        }
                                    }
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(
                                        Capsule().fill(selectedPrepMode == mode ? Color(hex: 0xFF6B35) : Color(hex: 0x2A2A2A))
                                    )
                                    .foregroundStyle(selectedPrepMode == mode ? .white : Color(hex: 0xAAAAAA))
                                }
                            }
                        }
                    }
                    Text(selectedPrepMode.description)
                        .font(.system(size: 11))
                        .foregroundStyle(Color(hex: 0x666666))
                }
            }
            .padding(16)
            .background(RoundedRectangle(cornerRadius: 14).fill(Color(hex: 0x141414)))
            .padding(.horizontal, 16)

            // Generate button
            Button {
                if subscriptions.canAccessMealPrep {
                    guard !selectedSlots.isEmpty else { return }
                    Haptics.medium()
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                        store.generateWeeklyPlan(weekStart: visibleWeekStart, slots: selectedSlots, mode: selectedPrepMode, cuisine: planCuisine, mood: planMood)
                    }
                } else {
                    showPaywall = true
                }
            } label: {
                HStack {
                    Image(systemName: "sparkles")
                    let count = selectedSlots.count * 7
                    Text("Generate \(count) Meals")
                        .fontWeight(.semibold)
                    if !subscriptions.canAccessMealPrep {
                        Text("PLUS")
                            .font(.system(size: 10, weight: .bold))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.white.opacity(0.2))
                            .clipShape(Capsule())
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(selectedSlots.isEmpty ? Color(hex: 0x2A2A2A) : Color(hex: 0xFF6B35))
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .disabled(selectedSlots.isEmpty)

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

    // MARK: - Clear buttons (this week / all) + Pantry entry point

    private func cuisineChip(_ value: String?, label: String) -> some View {
        let selected = planCuisine == value
        return Button {
            Haptics.light()
            planCuisine = value
        } label: {
            Text(label)
                .font(.system(size: 12, weight: .semibold))
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Capsule().fill(selected ? Color(hex: 0xFF6B35) : Color(hex: 0x2A2A2A)))
                .foregroundStyle(selected ? .white : Color(hex: 0xAAAAAA))
        }
        .buttonStyle(.plain)
    }

    private func moodChip(_ value: MoodCategory?, label: String, emoji: String) -> some View {
        let selected = planMood == value
        return Button {
            Haptics.light()
            planMood = value
        } label: {
            HStack(spacing: 3) {
                Text(emoji).font(.system(size: 12))
                Text(label).font(.system(size: 12, weight: .semibold))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(Capsule().fill(selected ? Color(hex: 0xFF6B35) : Color(hex: 0x2A2A2A)))
            .foregroundStyle(selected ? .white : Color(hex: 0xAAAAAA))
        }
        .buttonStyle(.plain)
    }

    private func mealToggle(_ label: String, isOn: Binding<Bool>) -> some View {
        Button {
            Haptics.light()
            isOn.wrappedValue.toggle()
        } label: {
            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(isOn.wrappedValue ? Color(hex: 0xFF6B35).opacity(0.2) : Color(hex: 0x1A1A1A))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .strokeBorder(isOn.wrappedValue ? Color(hex: 0xFF6B35) : Color.white.opacity(0.08), lineWidth: 1)
                        )
                )
                .foregroundStyle(isOn.wrappedValue ? Color(hex: 0xFF6B35) : Color(hex: 0x888888))
        }
        .buttonStyle(.plain)
    }

    private var clearButtons: some View {
        VStack(spacing: 10) {
            // My Pantry button — always visible. Persistent inventory
            // of ingredients the user already has, used to shrink
            // the grocery list and power "cook with what you have".
            Button {
                Haptics.light()
                showPantrySheet = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "basket")
                    Text("My Pantry")
                        .fontWeight(.semibold)
                    if !store.pantryIsEmpty {
                        Text("\(store.pantryItemCount)")
                            .font(.system(size: 11, weight: .bold))
                            .padding(.horizontal, 7)
                            .padding(.vertical, 2)
                            .background(Capsule().fill(Color(hex: 0xFF6B35).opacity(0.25)))
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundStyle(Color(hex: 0x555555))
                }
                .foregroundStyle(Color(hex: 0xFF6B35))
                .padding(.horizontal, 14)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(hex: 0x141414))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(Color(hex: 0xFF6B35).opacity(0.3), lineWidth: 1)
                        )
                )
            }

            HStack(spacing: 10) {
                if !Calendar.current.isDate(selectedDate, inSameDayAs: Date()) {
                    Button {
                        Haptics.light()
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) {
                            selectedDate = Date()
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "location")
                            Text("Jump to today")
                        }
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color(hex: 0xFF6B35))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .strokeBorder(Color(hex: 0xFF6B35).opacity(0.4), lineWidth: 1)
                        )
                    }
                }

                if store.hasMealsPlanned(for: visibleWeekStart) {
                    Button {
                        Haptics.light()
                        showClearWeekAlert = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "eraser")
                            Text("Clear week")
                        }
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color(hex: 0xFFB347))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .strokeBorder(Color(hex: 0xFFB347).opacity(0.4), lineWidth: 1)
                        )
                    }
                }
            }

            if store.hasMealsPlanned {
                Button {
                    Haptics.light()
                    showClearAllAlert = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "trash")
                        Text("Clear all meal plans")
                    }
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color(hex: 0x888888))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                }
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
    let date: Date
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
                        store.addToMealPlan(recipeID: recipe.id, date: date, slot: slot)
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
