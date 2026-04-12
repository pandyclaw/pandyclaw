import SwiftUI

/// Pro feature: set daily nutrition goals and track planned meals against them.
struct NutritionGoalsView: View {
    @Environment(RecipeStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @AppStorage("nutritionGoal_calories") private var goalCalories = 2000
    @AppStorage("nutritionGoal_protein") private var goalProtein = 50
    @AppStorage("nutritionGoal_carbs") private var goalCarbs = 250
    @AppStorage("nutritionGoal_fat") private var goalFat = 65
    @AppStorage("healthKit_enabled") private var healthKitEnabled = false

    @State private var todaySteps: Int = 0
    @State private var todayActiveCal: Int = 0

    private var todayPlan: DayPlan {
        store.plan(for: Date())
    }

    private var todayNutrition: (calories: Int, protein: Int, carbs: Int, fat: Int) {
        var cal = 0, pro = 0, carbs = 0, fat = 0
        for recipeID in todayPlan.allRecipeIDs {
            if let recipe = store.allRecipes.first(where: { $0.id == recipeID }) {
                cal += recipe.nutrition.calories
                pro += recipe.nutrition.protein
                carbs += recipe.nutrition.carbs
                fat += recipe.nutrition.fat
            }
        }
        return (cal, pro, carbs, fat)
    }

    private var weekStart: Date { RecipeStore.weekStart(for: Date()) }

    private var weekNutrition: (calories: Int, protein: Int, carbs: Int, fat: Int) {
        var cal = 0, pro = 0, carbs = 0, fat = 0
        for date in RecipeStore.datesInWeek(containing: Date()) {
            let plan = store.plan(for: date)
            for recipeID in plan.allRecipeIDs {
                if let recipe = store.allRecipes.first(where: { $0.id == recipeID }) {
                    cal += recipe.nutrition.calories
                    pro += recipe.nutrition.protein
                    carbs += recipe.nutrition.carbs
                    fat += recipe.nutrition.fat
                }
            }
        }
        return (cal, pro, carbs, fat)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: 0x0A0A0A).ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                        todaySection
                        if healthKitEnabled {
                            calorieBalanceSection
                        }
                        weekSection
                        goalsSection
                        healthKitToggle
                        Color.clear.frame(height: 40)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                }
                .scrollIndicators(.hidden)
            }
            .navigationTitle("Nutrition Goals")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color(hex: 0xFF6B35))
                }
            }
            .toolbarBackground(Color(hex: 0x0A0A0A), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Today

    private var todaySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Today")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.white)

            if todayPlan.allRecipeIDs.isEmpty {
                Text("No meals planned today. Add recipes to your meal plan to track nutrition.")
                    .font(.system(size: 13))
                    .foregroundStyle(.gray)
            } else {
                ringRow("Calories", current: todayNutrition.calories, goal: goalCalories, unit: "cal", color: Color(hex: 0xFF6B35))
                ringRow("Protein", current: todayNutrition.protein, goal: goalProtein, unit: "g", color: Color(hex: 0x3B82F6))
                ringRow("Carbs", current: todayNutrition.carbs, goal: goalCarbs, unit: "g", color: Color(hex: 0xF59E0B))
                ringRow("Fat", current: todayNutrition.fat, goal: goalFat, unit: "g", color: Color(hex: 0xEF4444))
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(hex: 0x141414)))
    }

    private func ringRow(_ label: String, current: Int, goal: Int, unit: String, color: Color) -> some View {
        let pct = goal > 0 ? min(Double(current) / Double(goal), 1.5) : 0
        let over = current > goal

        return HStack(spacing: 14) {
            ZStack {
                Circle()
                    .stroke(color.opacity(0.2), lineWidth: 5)
                Circle()
                    .trim(from: 0, to: min(pct, 1.0))
                    .stroke(over ? Color.red : color, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                    .rotationEffect(.degrees(-90))
            }
            .frame(width: 44, height: 44)

            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)
                Text("\(current) / \(goal) \(unit)")
                    .font(.system(size: 12))
                    .foregroundStyle(over ? .red : .gray)
            }

            Spacer()

            Text("\(Int(min(pct, 1.0) * 100))%")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(over ? .red : color)
        }
    }

    // MARK: - Week

    private var weekSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("This Week")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.white)

            let wn = weekNutrition
            let weekGoalCal = goalCalories * 7

            HStack(spacing: 12) {
                weekStat("Calories", value: wn.calories, goal: weekGoalCal, unit: "cal")
                weekStat("Protein", value: wn.protein, goal: goalProtein * 7, unit: "g")
                weekStat("Carbs", value: wn.carbs, goal: goalCarbs * 7, unit: "g")
                weekStat("Fat", value: wn.fat, goal: goalFat * 7, unit: "g")
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(hex: 0x141414)))
    }

    private func weekStat(_ label: String, value: Int, goal: Int, unit: String) -> some View {
        let pct = goal > 0 ? Int(Double(value) / Double(goal) * 100) : 0
        return VStack(spacing: 4) {
            Text("\(value)")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(.white)
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(.gray)
            Text("\(pct)%")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Color(hex: 0xFF6B35))
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Goals Editor

    private var goalsSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Daily Goals")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.white)

            goalStepper("Calories", value: $goalCalories, range: 1000...4000, step: 100, unit: "cal")
            goalStepper("Protein", value: $goalProtein, range: 20...200, step: 5, unit: "g")
            goalStepper("Carbs", value: $goalCarbs, range: 50...500, step: 10, unit: "g")
            goalStepper("Fat", value: $goalFat, range: 20...200, step: 5, unit: "g")

            // Quick presets
            HStack(spacing: 8) {
                presetButton("Cutting", cal: 1500, pro: 120, carbs: 130, fat: 50)
                presetButton("Maintain", cal: 2000, pro: 50, carbs: 250, fat: 65)
                presetButton("Bulking", cal: 2800, pro: 150, carbs: 350, fat: 80)
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(hex: 0x141414)))
    }

    private func goalStepper(_ label: String, value: Binding<Int>, range: ClosedRange<Int>, step: Int, unit: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.white)
                .frame(width: 70, alignment: .leading)

            Spacer()

            Button {
                let new = value.wrappedValue - step
                if new >= range.lowerBound { value.wrappedValue = new }
            } label: {
                Image(systemName: "minus.circle.fill")
                    .foregroundStyle(Color(hex: 0xFF6B35))
            }

            Text("\(value.wrappedValue) \(unit)")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 80)
                .multilineTextAlignment(.center)

            Button {
                let new = value.wrappedValue + step
                if new <= range.upperBound { value.wrappedValue = new }
            } label: {
                Image(systemName: "plus.circle.fill")
                    .foregroundStyle(Color(hex: 0xFF6B35))
            }
        }
    }

    // MARK: - Calorie Balance (HealthKit)

    private var calorieBalanceSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Calorie Balance")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.white)

            HStack(spacing: 0) {
                VStack(spacing: 4) {
                    Image(systemName: "fork.knife")
                        .font(.system(size: 18))
                        .foregroundStyle(Color(hex: 0xFF6B35))
                    Text("\(todayNutrition.calories)")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)
                    Text("Eaten")
                        .font(.system(size: 11))
                        .foregroundStyle(.gray)
                }
                .frame(maxWidth: .infinity)

                VStack(spacing: 4) {
                    Image(systemName: "minus")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.gray)
                }
                .frame(width: 30)

                VStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 18))
                        .foregroundStyle(.orange)
                    Text("\(todayActiveCal)")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)
                    Text("Burned")
                        .font(.system(size: 11))
                        .foregroundStyle(.gray)
                }
                .frame(maxWidth: .infinity)

                VStack(spacing: 4) {
                    Image(systemName: "equal")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundStyle(.gray)
                }
                .frame(width: 30)

                let net = todayNutrition.calories - todayActiveCal
                VStack(spacing: 4) {
                    Image(systemName: net > 0 ? "arrow.up.circle" : "arrow.down.circle")
                        .font(.system(size: 18))
                        .foregroundStyle(net > goalCalories ? .red : .green)
                    Text("\(abs(net))")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)
                    Text("Net")
                        .font(.system(size: 11))
                        .foregroundStyle(.gray)
                }
                .frame(maxWidth: .infinity)
            }

            HStack(spacing: 6) {
                Image(systemName: "figure.walk")
                    .font(.system(size: 12))
                Text("\(todaySteps) steps today")
                    .font(.system(size: 12))
            }
            .foregroundStyle(.gray)
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(hex: 0x141414)))
        .task {
            todaySteps = await HealthKitManager.shared.todaySteps()
            todayActiveCal = await HealthKitManager.shared.todayActiveCalories()
        }
    }

    // MARK: - HealthKit Toggle

    private var healthKitToggle: some View {
        VStack(alignment: .leading, spacing: 10) {
            Toggle(isOn: $healthKitEnabled) {
                HStack(spacing: 10) {
                    Image(systemName: "heart.fill")
                        .foregroundStyle(.red)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Apple Health")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(.white)
                        Text("Sync steps, calories burned, and nutrition data")
                            .font(.system(size: 12))
                            .foregroundStyle(.gray)
                    }
                }
            }
            .tint(Color(hex: 0xFF6B35))
            .onChange(of: healthKitEnabled) { _, enabled in
                if enabled {
                    Task {
                        let granted = await HealthKitManager.shared.requestAuthorization()
                        if !granted { healthKitEnabled = false }
                    }
                }
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color(hex: 0x141414)))
    }

    private func presetButton(_ label: String, cal: Int, pro: Int, carbs: Int, fat: Int) -> some View {
        Button {
            goalCalories = cal
            goalProtein = pro
            goalCarbs = carbs
            goalFat = fat
        } label: {
            Text(label)
                .font(.system(size: 12, weight: .semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity)
                .background(Capsule().fill(Color(hex: 0x2A2A2A)))
                .foregroundStyle(.white)
        }
        .buttonStyle(.plain)
    }
}
