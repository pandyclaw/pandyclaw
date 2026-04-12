import SwiftUI

struct RecipeListView: View {
    @Environment(RecipeStore.self) private var store
    @Environment(SubscriptionManager.self) private var subscriptions
    let title: String
    let recipes: [Recipe]
    @State private var selectedRecipe: Recipe?

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 14) {
                ForEach(recipes) { recipe in
                    Button {
                        selectedRecipe = recipe
                    } label: {
                        HStack(spacing: 12) {
                            RecipeImageView(recipe: recipe, height: 80, width: 80, cornerRadius: 12)

                            VStack(alignment: .leading, spacing: 4) {
                                Text(recipe.name)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(.white)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)
                                Text("\(recipe.cuisine) · \(recipe.totalTime) min")
                                    .font(.system(size: 12))
                                    .foregroundStyle(Color(hex: 0x888888))
                                HStack(spacing: 6) {
                                    Image(systemName: "flame.fill")
                                        .font(.system(size: 10))
                                        .foregroundStyle(Color(hex: 0xFF6B35))
                                    Text("\(recipe.calories) cal")
                                        .font(.system(size: 11))
                                        .foregroundStyle(Color(hex: 0x888888))
                                }
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(Color(hex: 0x555555))
                        }
                        .padding(12)
                        .background(Color(hex: 0x1A1A1A))
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 100)
        }
        .background(Color(hex: 0x0F0F0F))
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .fullScreenCover(item: $selectedRecipe) { recipe in
            RecipeDetailView(recipe: recipe)
                .environment(store)
                .environment(subscriptions)
        }
    }
}
