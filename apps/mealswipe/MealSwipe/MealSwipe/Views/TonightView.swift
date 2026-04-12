import SwiftUI

struct TonightView: View {
    @Environment(RecipeStore.self) private var store
    @Environment(SubscriptionManager.self) private var subscriptions
    @Environment(\.dismiss) private var dismiss

    @State private var hunger: String? = nil
    @State private var timeMinutes: Int? = nil
    @State private var suggestions: [Recipe] = []
    @State private var visibleCount: Int = 5
    @State private var selectedRecipe: Recipe?

    private let hungerOptions = ["Light bite", "Moderate", "Very hungry"]
    private let timeOptions: [(label: String, minutes: Int)] = [
        ("15 min", 15), ("30 min", 30), ("45 min", 45), ("1+ hour", 60)
    ]

    var body: some View {
        ZStack {
            Color(hex: 0x0A0A0A).ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header
                    hungerSection
                    timeSection

                    if !suggestions.isEmpty {
                        resultsSection
                    }

                    Color.clear.frame(height: 40)
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
            }
            .scrollIndicators(.hidden)
        }
        .safeAreaInset(edge: .top, alignment: .leading) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(.ultraThinMaterial))
            }
            .padding(.leading, 16)
            .padding(.top, 4)
        }
        .fullScreenCover(item: $selectedRecipe) { recipe in
            RecipeDetailView(recipe: recipe)
                .environment(store)
                .environment(subscriptions)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("🍽️")
                .font(.system(size: 56))
            Text("What are you eating tonight?")
                .font(.system(size: 26, weight: .bold))
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
            Text("Answer two quick questions and I'll pick dinner.")
                .font(.system(size: 14))
                .foregroundStyle(Color(hex: 0x888888))
        }
        .padding(.top, 8)
    }

    private var hungerSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("How hungry are you?")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(hungerOptions, id: \.self) { option in
                        chip(label: option, isSelected: hunger == option) {
                            Haptics.light()
                            withAnimation(.spring(response: 0.3)) {
                                hunger = option
                                recompute()
                            }
                        }
                    }
                }
            }
        }
    }

    private var timeSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("How much time do you have?")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(timeOptions, id: \.minutes) { option in
                        chip(label: option.label, isSelected: timeMinutes == option.minutes) {
                            Haptics.light()
                            withAnimation(.spring(response: 0.3)) {
                                timeMinutes = option.minutes
                                recompute()
                            }
                        }
                    }
                }
            }
        }
    }

    private func chip(label: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 14, weight: .semibold))
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(isSelected ? Color(hex: 0xFF6B35) : Color(hex: 0x1F1F1F))
                .foregroundStyle(isSelected ? .white : Color(hex: 0xAAAAAA))
                .clipShape(Capsule())
        }
    }

    @ViewBuilder
    private var resultsSection: some View {
        let shown = Array(suggestions.prefix(visibleCount))
        VStack(alignment: .leading, spacing: 14) {
            Text("Tonight's picks")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(.white)

            ForEach(shown) { recipe in
                TonightCard(recipe: recipe) {
                    Haptics.medium()
                    selectedRecipe = recipe
                } onSkip: {
                    Haptics.light()
                    withAnimation {
                        suggestions.removeAll { $0.id == recipe.id }
                    }
                }
            }

            if shown.isEmpty || visibleCount >= suggestions.count {
                VStack(spacing: 10) {
                    Text("Want different options?")
                        .font(.system(size: 14))
                        .foregroundStyle(Color(hex: 0x888888))
                    HStack(spacing: 10) {
                        Button {
                            recompute()
                        } label: {
                            Text("Get 5 more")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(Capsule().fill(Color(hex: 0xFF6B35)))
                        }
                        Button {
                            withAnimation {
                                hunger = nil
                                timeMinutes = nil
                                suggestions = []
                                visibleCount = 5
                            }
                        } label: {
                            Text("Change answers")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(Color(hex: 0xFF6B35))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 10)
                                .background(Capsule().strokeBorder(Color(hex: 0xFF6B35), lineWidth: 1))
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 8)
            }
        }
    }

    private func recompute() {
        guard let h = hunger, let t = timeMinutes else { return }
        suggestions = store.tonightSuggestions(hunger: h, time: t)
        visibleCount = 5
    }
}

private struct TonightCard: View {
    let recipe: Recipe
    let onCook: () -> Void
    let onSkip: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            RecipeImageView(recipe: recipe, height: 200, cornerRadius: 16)

            VStack(alignment: .leading, spacing: 10) {
                Text(recipe.name)
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(.white)
                    .lineLimit(2)

                HStack(spacing: 10) {
                    Label("\(recipe.totalTime) min", systemImage: "clock")
                    Text("·")
                    Text(recipe.cuisine)
                }
                .font(.system(size: 12))
                .foregroundStyle(Color(hex: 0x888888))

                Text(recipe.description)
                    .font(.system(size: 13))
                    .foregroundStyle(.white.opacity(0.75))
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)

                Button(action: onCook) {
                    Text("Cook This Tonight")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            LinearGradient(
                                colors: [Color(hex: 0xFF6B35), Color(hex: 0xFF8F35)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                Button(action: onSkip) {
                    Text("Not feeling it")
                        .font(.system(size: 13))
                        .foregroundStyle(Color(hex: 0x888888))
                        .frame(maxWidth: .infinity)
                        .padding(.top, 2)
                }
            }
            .padding(14)
        }
        .background(Color(hex: 0x1A1A1A))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
