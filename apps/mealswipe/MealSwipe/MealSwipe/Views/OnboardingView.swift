import SwiftUI

struct OnboardingView: View {
    @Environment(RecipeStore.self) private var store
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var currentPage = 0
    @State private var pageUnlockTime: Date = Date()
    @State private var canAdvance = false
    @State private var selectedDietary: Set<String> = Set(UserDefaults.standard.stringArray(forKey: "dietaryPreferences") ?? [])
    @State private var selectedCuisines: Set<String> = []
    @State private var selectedMoods: Set<String> = []
    private let dietaryOptions = ["vegan","vegetarian","gluten-free","dairy-free","nut-free","egg-free","halal","low-carb"]
    private let cuisineOptions = ["Italian","Japanese","Mexican","Chinese","Indian","Thai","American","Mediterranean","Korean","French","Vietnamese","Greek","Spanish","Brazilian","Ethiopian","Peruvian","German","British","Caribbean","Middle Eastern","Turkish","Moroccan","Indonesian"]

    var body: some View {
        ZStack {
            Color(hex: 0x0F0F0F).ignoresSafeArea()

            TabView(selection: $currentPage) {
                // Page 1: Welcome
                VStack(spacing: 24) {
                    Spacer()
                    Image(systemName: "fork.knife.circle.fill")
                        .font(.system(size: 80))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color(hex: 0xFF6B35), Color(hex: 0xFFAA00)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Text("Welcome to MealSwipe")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(.white)
                    Text("Your personal chef, one swipe away")
                        .font(.system(size: 16))
                        .foregroundStyle(Color(hex: 0x888888))
                    Spacer()
                    nextButton
                }
                .tag(0)

                // Page 2: Dietary prefs (mood selection moved to Page 3)
                VStack(spacing: 20) {
                    Spacer()
                    Text("Any dietary preferences?")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    Text("We'll prioritize matching recipes")
                        .font(.system(size: 14))
                        .foregroundStyle(Color(hex: 0x888888))

                    let cols = [GridItem(.flexible()), GridItem(.flexible())]
                    LazyVGrid(columns: cols, spacing: 12) {
                        ForEach(dietaryOptions, id: \.self) { tag in
                            let isOn = selectedDietary.contains(tag)
                            Button {
                                Haptics.light()
                                if isOn { selectedDietary.remove(tag) } else { selectedDietary.insert(tag) }
                                UserDefaults.standard.set(Array(selectedDietary), forKey: "dietaryPreferences")
                            } label: {
                                Text(tag)
                                    .font(.system(size: 15, weight: .semibold))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(isOn ? Color(hex: 0xFF6B35) : Color(hex: 0x1A1A1A))
                                    .foregroundStyle(isOn ? .white : Color(hex: 0xCCCCCC))
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                    }
                    .padding(.horizontal, 24)

                    Spacer()
                    nextButton
                }
                .tag(1)

                // Page 3: Pick cuisines you love
                VStack(spacing: 20) {
                    Spacer()
                    Text("Pick 3 cuisines you love")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    Text("We'll learn your taste over time")
                        .font(.system(size: 14))
                        .foregroundStyle(Color(hex: 0x888888))

                    let cols = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]
                    LazyVGrid(columns: cols, spacing: 10) {
                        ForEach(cuisineOptions, id: \.self) { cuisine in
                            let isOn = selectedCuisines.contains(cuisine)
                            Button {
                                Haptics.light()
                                if isOn { selectedCuisines.remove(cuisine) }
                                else { selectedCuisines.insert(cuisine) }
                            } label: {
                                Text(cuisine)
                                    .font(.system(size: 13, weight: .semibold))
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.8)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(isOn ? Color(hex: 0xFF6B35) : Color(hex: 0x1A1A1A))
                                    .foregroundStyle(isOn ? .white : Color(hex: 0xCCCCCC))
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                    }
                    .padding(.horizontal, 20)

                    Spacer()
                    nextButton
                }
                .tag(2)

                // Page 4: Pick favorite moods
                VStack(spacing: 20) {
                    Spacer()
                    Text("Pick your favorite moods")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    Text("How do you like to eat?")
                        .font(.system(size: 14))
                        .foregroundStyle(Color(hex: 0x888888))

                    VStack(spacing: 12) {
                        ForEach(MoodCategory.allCases) { mood in
                            let isOn = selectedMoods.contains(mood.rawValue)
                            Button {
                                Haptics.light()
                                if isOn { selectedMoods.remove(mood.rawValue) }
                                else { selectedMoods.insert(mood.rawValue) }
                            } label: {
                                HStack(spacing: 14) {
                                    Text(mood.emoji).font(.system(size: 26))
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(mood.rawValue)
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundStyle(.white)
                                        Text(mood.subtitle)
                                            .font(.system(size: 12))
                                            .foregroundStyle(Color(hex: 0x888888))
                                    }
                                    Spacer()
                                    Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(isOn ? Color(hex: 0xFF6B35) : Color(hex: 0x555555))
                                }
                                .padding(14)
                                .background(isOn ? Color(hex: 0xFF6B35).opacity(0.15) : Color(hex: 0x1A1A1A))
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                        }
                    }
                    .padding(.horizontal, 24)

                    Spacer()
                    nextButton
                }
                .tag(3)

                // Page 5: Ready — gates on recipes being loaded
                VStack(spacing: 24) {
                    Spacer()
                    if store.allRecipes.isEmpty {
                        // Still loading — show progress
                        ProgressView()
                            .tint(Color(hex: 0xFF6B35))
                            .scaleEffect(1.5)
                        Text("Preparing your recipes...")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(.white)
                        Text("This only happens once")
                            .font(.system(size: 14))
                            .foregroundStyle(Color(hex: 0x666666))
                    } else {
                        Image(systemName: "hand.thumbsup.fill")
                            .font(.system(size: 64))
                            .foregroundStyle(Color(hex: 0xFF6B35))
                        Text("Ready to Cook!")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(.white)
                        Text("\(store.allRecipes.count) recipes loaded.\nSwipe right to save, left to skip!")
                            .font(.system(size: 16))
                            .foregroundStyle(Color(hex: 0x888888))
                            .multilineTextAlignment(.center)
                    }
                    Spacer()

                    Button {
                        store.preferenceEngine.setInitialPreferences(
                            cuisines: Array(selectedCuisines),
                            moods: Array(selectedMoods)
                        )
                        store.loadFeedRecipes()
                        withAnimation {
                            hasCompletedOnboarding = true
                        }
                    } label: {
                        HStack {
                            if store.allRecipes.isEmpty {
                                ProgressView().tint(.white)
                            }
                            Text(store.allRecipes.isEmpty ? "Loading..." : "Let's get started")
                                .font(.system(size: 17, weight: .bold))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            LinearGradient(
                                colors: store.allRecipes.isEmpty
                                    ? [Color(hex: 0x333333), Color(hex: 0x333333)]
                                    : [Color(hex: 0xFF6B35), Color(hex: 0xFF8F35)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                    }
                    .disabled(store.allRecipes.isEmpty)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 40)
                }
                .tag(4)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
        }
    }

    private var nextButton: some View {
        Button {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                currentPage += 1
                canAdvance = false
                // Gate: user must spend at least 2s on each page
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                    canAdvance = true
                }
            }
        } label: {
            HStack {
                Text("Next")
                    .font(.system(size: 17, weight: .semibold))
                Image(systemName: "arrow.right")
            }
            .foregroundStyle(canAdvance ? Color(hex: 0xFF6B35) : Color(hex: 0xFF6B35).opacity(0.3))
        }
        .disabled(!canAdvance)
        .padding(.bottom, 40)
        .onAppear {
            // First page starts unlocked after 1.5s
            canAdvance = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation { canAdvance = true }
            }
        }
    }
}
