import SwiftUI

struct RecipePickerSheetSimple: View {
    @Environment(RecipeStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var query: String = ""
    let onSelect: (Recipe) -> Void

    var filtered: [Recipe] {
        if query.isEmpty { return store.allRecipes }
        return store.allRecipes.filter {
            $0.name.localizedCaseInsensitiveContains(query)
        }
    }

    var body: some View {
        NavigationStack {
            List(filtered) { recipe in
                Button {
                    Haptics.light()
                    onSelect(recipe)
                    dismiss()
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(recipe.name)
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundStyle(.white)
                            Text(recipe.cuisine)
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.6))
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.4))
                    }
                    .listRowBackground(Color(hex: 0x141414))
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(Color(hex: 0x0A0A0A))
            .searchable(text: $query, prompt: "Search recipes")
            .navigationTitle("Pick a recipe")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color(hex: 0xFF6B35))
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
