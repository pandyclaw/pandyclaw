import SwiftUI

struct RecipeCardView: View {
    let recipe: Recipe
    var isTop: Bool = false

    @State private var matchesPreferences: Bool = false

    private func computeMatchesPreferences() -> Bool {
        let prefs = UserDefaults.standard.stringArray(forKey: "dietaryPreferences") ?? []
        guard !prefs.isEmpty else { return false }
        let tagsLower = recipe.dietaryTags.map { $0.lowercased() }
        return prefs.contains { tagsLower.contains($0.lowercased()) }
    }

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Background image fills the card's container — no hardcoded
            // height means the card can flex to whatever vertical space the
            // parent VStack gives it.
            RecipeImageView(recipe: recipe, cornerRadius: 24)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Bottom gradient overlay
            VStack {
                Spacer()
                LinearGradient(
                    colors: [.clear, .black.opacity(0.85)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 200)
            }
            .clipShape(RoundedRectangle(cornerRadius: 24))

            // Top-left: category color dot
            VStack {
                HStack {
                    Circle()
                        .fill(recipe.moodCategory.color)
                        .frame(width: 12, height: 12)
                        .padding(16)
                    Spacer()
                }
                Spacer()
            }

            // Preference match pill (bottom-left, above title)
            if matchesPreferences {
                VStack {
                    Spacer()
                    HStack {
                        Text("Matches preferences")
                            .font(.system(size: 10, weight: .bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Capsule().fill(Color.green.opacity(0.9)))
                            .foregroundStyle(.white)
                            .padding(.leading, 20)
                            .padding(.bottom, 140)
                        Spacer()
                    }
                }
            }

            // Content — constrained to card width so long descriptions wrap
            // instead of running off the right edge and being clipped.
            VStack(alignment: .leading, spacing: 8) {
                Text(recipe.name)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .minimumScaleFactor(0.75)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text(recipe.description)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.75))
                    .lineLimit(2)
                    .lineSpacing(2)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Text("⏱ \(recipe.totalTime) min  ·  🔥 \(recipe.calories) cal")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.8))
                    .lineLimit(1)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if let tag = recipe.tags.first {
                    Text(tag)
                        .font(.caption2)
                        .fontWeight(.medium)
                        .lineLimit(1)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Capsule().fill(.white.opacity(0.18)))
                        .foregroundStyle(.white.opacity(0.95))
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .shadow(color: .black.opacity(0.35), radius: 14, y: 8)
        .onAppear { matchesPreferences = computeMatchesPreferences() }
    }
}
