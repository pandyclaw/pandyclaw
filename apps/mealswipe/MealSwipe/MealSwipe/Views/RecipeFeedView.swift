import SwiftUI

struct RecipeFeedView: View {
    @Environment(RecipeStore.self) private var store
    @Environment(SubscriptionManager.self) private var subscriptions
    @State private var selectedRecipe: Recipe?
    @State private var selectedCuisine: String? = nil
    @State private var showDetail = false
    @State private var showPaywall = false

    var body: some View {
        ZStack {
            Color(red: 0.04, green: 0.04, blue: 0.04)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                // Header
                HStack {
                    Text("Discover")
                        .font(.system(size: 28, weight: .bold))
                        .foregroundStyle(.white)
                    Spacer()
                    if !subscriptions.hasUnlimitedSwipes {
                        Text("\(subscriptions.remainingSwipes) swipes left")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Color(hex: 0xFF6B35))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color(hex: 0xFF6B35).opacity(0.15))
                            .clipShape(Capsule())
                    }
                }
                .padding(.horizontal)

                // Mood filter chips
                ScrollView(.horizontal) {
                    HStack(spacing: 10) {
                        moodChip(label: "All", emoji: nil, isSelected: store.selectedMood == nil) {
                            Haptics.light()
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                store.selectMood(nil)
                            }
                        }
                        ForEach(MoodCategory.allCases) { mood in
                            moodChip(label: mood.rawValue, emoji: mood.emoji, isSelected: store.selectedMood == mood) {
                                Haptics.light()
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                    store.selectMood(mood)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .scrollIndicators(.hidden)

                // Cuisine filter chips
                ScrollView(.horizontal) {
                    HStack(spacing: 8) {
                        ForEach(["All","Italian","Japanese","Mexican","Chinese","Indian","American","Thai","Mediterranean","Korean","French"], id: \.self) { cuisine in
                            Button {
                                let newCuisine = cuisine == "All" ? nil : cuisine
                                withAnimation(.spring(response: 0.3)) {
                                    selectedCuisine = newCuisine
                                }
                                store.selectCuisine(newCuisine)
                                Haptics.light()
                            } label: {
                                Text(cuisine)
                                    .font(.caption)
                                    .fontWeight(.semibold)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(Capsule().fill(
                                        (selectedCuisine == cuisine || (cuisine == "All" && selectedCuisine == nil))
                                        ? Color(red:1,green:0.42,blue:0.21) : Color(white:0.15)))
                                    .foregroundStyle(.white)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .scrollIndicators(.hidden)

                if store.hasMoreCards {
                    CardStackView(
                        onTapCard: { recipe in
                            selectedRecipe = recipe
                            showDetail = true
                        },
                        onSwipe: {
                            Haptics.medium()
                            subscriptions.recordSwipe()
                            if !subscriptions.canSwipe {
                                showPaywall = true
                            }
                        }
                    )
                    .padding(.horizontal)

                    // Action buttons
                    HStack(spacing: 40) {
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
                            store.advanceCard(saved: true)
                            subscriptions.recordSwipe()
                            if !subscriptions.canSwipe {
                                showPaywall = true
                            }
                        }
                    }
                    .padding(.bottom, 8)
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
        }
        .navigationBarHidden(true)
        .onAppear { store.ensureCardsLoaded() }
        .fullScreenCover(isPresented: $showDetail) {
            if let recipe = selectedRecipe {
                RecipeDetailView(recipe: recipe)
            }
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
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
                .frame(width: 60, height: 60)
                .background(
                    Circle()
                        .fill(color.opacity(0.15))
                        .overlay(Circle().strokeBorder(color.opacity(0.3), lineWidth: 1))
                )
        }
    }
}
