import SwiftUI

struct RecipeDetailView: View {
    @Environment(RecipeStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let recipe: Recipe

    @State private var checkedIngredients: Set<String> = []
    @State private var showCookingMode = false

    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color(hex: 0x0A0A0A)
                .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // 1. Hero image
                    ZStack(alignment: .bottom) {
                        UnsplashImageView(
                            query: recipe.unsplashQuery,
                            height: 280,
                            fallbackGradient: recipe.gradientForImage
                        )

                        LinearGradient(
                            colors: [.clear, Color(hex: 0x0A0A0A)],
                            startPoint: .center,
                            endPoint: .bottom
                        )
                        .frame(height: 100)
                    }

                    VStack(alignment: .leading, spacing: 20) {
                        // 3. Recipe title
                        Text(recipe.name)
                            .font(.title2)
                            .bold()
                            .foregroundStyle(.white)
                            .lineLimit(3)
                            .fixedSize(horizontal: false, vertical: true)

                        // 4. Cuisine + mood badge row
                        HStack(spacing: 8) {
                            Text(recipe.cuisine)
                                .font(.caption)
                                .fontWeight(.medium)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Capsule().fill(recipe.moodCategory.color.opacity(0.2)))
                                .foregroundStyle(recipe.moodCategory.color)

                            Text(recipe.moodCategory.rawValue)
                                .font(.caption)
                                .fontWeight(.medium)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Capsule().fill(.white.opacity(0.1)))
                                .foregroundStyle(.white.opacity(0.7))
                        }

                        // 5. Description
                        Text(recipe.description)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .lineLimit(4)
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)

                        // 6. Stats grid — 2×2
                        LazyVGrid(columns: columns, spacing: 12) {
                            DetailStatCell(icon: "clock", value: "\(recipe.totalTime) min", label: "Time")
                            DetailStatCell(icon: "person.2", value: "\(recipe.servings)", label: "Servings")
                            DetailStatCell(icon: "flame", value: "\(recipe.calories)", label: "Calories")
                            DetailStatCell(icon: "chart.bar.fill", value: recipe.difficultyText, label: "Difficulty")
                        }

                        // 7. Divider
                        Divider().overlay(Color(hex: 0x333333))

                        // 8. Ingredients section
                        Text("Ingredients")
                            .font(.title3)
                            .bold()
                            .foregroundStyle(.white)

                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(recipe.ingredients) { ingredient in
                                HStack(alignment: .top, spacing: 8) {
                                    Text("•")
                                        .foregroundStyle(recipe.moodCategory.color)
                                    Text("\(ingredient.amount) \(ingredient.unit) \(ingredient.name)")
                                        .font(.subheadline)
                                        .foregroundStyle(.white.opacity(0.85))
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                            }
                        }

                        // 9. Divider
                        Divider().overlay(Color(hex: 0x333333))

                        // 10. Instructions section
                        Text("Instructions")
                            .font(.title3)
                            .bold()
                            .foregroundStyle(.white)

                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(Array(recipe.steps.enumerated()), id: \.offset) { index, step in
                                HStack(alignment: .top, spacing: 12) {
                                    Text("\(index + 1)")
                                        .font(.caption)
                                        .fontWeight(.bold)
                                        .foregroundStyle(.white)
                                        .frame(width: 26, height: 26)
                                        .background(Circle().fill(recipe.moodCategory.color))

                                    Text(step)
                                        .font(.subheadline)
                                        .foregroundStyle(.white.opacity(0.85))
                                        .fixedSize(horizontal: false, vertical: true)
                                        .lineSpacing(3)
                                }
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color(hex: 0x1A1A1A))
                                )
                            }
                        }

                        // 11. Start Cooking button
                        Button {
                            Haptics.medium()
                            showCookingMode = true
                        } label: {
                            Text("Start Cooking")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 56)
                                .background(
                                    RoundedRectangle(cornerRadius: 16)
                                        .fill(Color(hex: 0xFF6B35))
                                )
                        }
                        .padding(.top, 8)

                        // 12. Safe area bottom padding
                        Spacer(minLength: 40)
                    }
                    .padding(.horizontal, 20)
                }
            }
            .scrollIndicators(.hidden)
            .ignoresSafeArea(edges: .top)
        }
        // Back/close button
        .safeAreaInset(edge: .top, alignment: .leading) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(.ultraThinMaterial))
            }
            .padding(.leading, 16)
            .padding(.top, 4)
        }
        .fullScreenCover(isPresented: $showCookingMode) {
            CookingModeView(recipe: recipe)
        }
    }
}

// MARK: - Detail Stat Cell

struct DetailStatCell: View {
    let icon: String
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundStyle(.gray)
            Text(value)
                .font(.headline)
                .bold()
                .foregroundStyle(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(label)
                .font(.caption2)
                .foregroundStyle(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(hex: 0x1A1A1A))
        )
    }
}

// MARK: - Ingredient Row (used by other views)

struct IngredientRow: View {
    let ingredient: Ingredient
    let isChecked: Bool
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(alignment: .top) {
                Image(systemName: isChecked ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isChecked ? .green : .gray)
                    .padding(.top, 2)

                Text("\(ingredient.amount) \(ingredient.unit)")
                    .fontWeight(.semibold)
                    .foregroundStyle(.white.opacity(isChecked ? 0.5 : 1))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .layoutPriority(1)

                Text(ingredient.name)
                    .foregroundStyle(.white.opacity(isChecked ? 0.4 : 0.8))
                    .fixedSize(horizontal: false, vertical: true)

                Spacer()
            }
            .strikethrough(isChecked)
            .padding(.vertical, 6)
        }
    }
}
