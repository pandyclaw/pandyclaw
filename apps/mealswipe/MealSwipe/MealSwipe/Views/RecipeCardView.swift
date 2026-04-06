import SwiftUI

struct RecipeCardView: View {
    let recipe: Recipe
    var isTop: Bool = false

    var body: some View {
        ZStack(alignment: .bottom) {
            // Background image
            UnsplashImageView(
                query: recipe.unsplashQuery,
                height: 460,
                fallbackGradient: recipe.gradientForImage
            )
            .clipShape(RoundedRectangle(cornerRadius: 24))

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

            // Content
            VStack(alignment: .leading, spacing: 8) {
                // Name
                Text(recipe.name)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .minimumScaleFactor(0.75)

                // Description
                Text(recipe.description)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.65))
                    .lineLimit(2)
                    .lineSpacing(2)

                // Metadata — single line
                Text("⏱ \(recipe.totalTime) min · 🔥 \(recipe.calories) cal")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
                    .lineLimit(1)

                // Tags — limit to 1
                if let tag = recipe.tags.first {
                    Text(tag)
                        .font(.caption2)
                        .fontWeight(.medium)
                        .lineLimit(1)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Capsule().fill(.white.opacity(0.15)))
                        .foregroundStyle(.white.opacity(0.8))
                }
            }
            .padding(20)
            .padding(.bottom, 4)
        }
        .frame(height: 460)
        .clipped()
        .shadow(color: .black.opacity(0.3), radius: 12, y: 8)
    }
}
