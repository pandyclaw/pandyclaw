import SwiftUI

/// User-managed pantry inventory. Two purposes:
///
/// 1. **Grocery list filter** — any ingredient listed here is skipped
///    when the meal-prep Generate Grocery List runs, on top of the
///    static pantry-staples filter. So if the user already has chicken
///    stock and tomato paste, they won't show up on the shopping list
///    even though they're not "salt or pepper" basics.
///
/// 2. **"Cook with what you have"** — the PantryRecipesSheet presented
///    from the button at the bottom of this view ranks catalog recipes
///    by how much of each recipe the user already has on hand.
///
/// Data lives in `store.pantryInventory` as a Set<String> of
/// normalized lowercased names, persisted to UserDefaults.
struct PantryView: View {
    @Environment(RecipeStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var newItemText: String = ""
    @State private var showCookSheet = false
    @State private var showClearAlert = false
    @FocusState private var addFieldFocused: Bool

    private var sortedItems: [String] {
        Array(store.pantryInventory).sorted()
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: 0x0A0A0A).ignoresSafeArea()

                VStack(spacing: 0) {
                    addBar
                    if store.pantryInventory.isEmpty {
                        emptyState
                    } else {
                        itemList
                    }
                }
            }
            .navigationTitle("My Pantry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        Haptics.light()
                        dismiss()
                    }
                    .foregroundStyle(Color(hex: 0xFF6B35))
                }
                if !store.pantryInventory.isEmpty {
                    ToolbarItem(placement: .primaryAction) {
                        Button(role: .destructive) {
                            showClearAlert = true
                        } label: {
                            Image(systemName: "trash")
                        }
                        .foregroundStyle(Color(hex: 0xFFB347))
                    }
                }
            }
            .toolbarBackground(Color(hex: 0x0A0A0A), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showCookSheet) {
            PantryRecipesSheet()
        }
        .alert("Clear pantry?", isPresented: $showClearAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Clear Pantry", role: .destructive) {
                withAnimation { store.clearPantry() }
            }
        } message: {
            Text("This removes every item from your pantry. Recipes in \"Cook with what you have\" will be based on an empty pantry until you add items again.")
        }
    }

    // MARK: - Add bar

    private var addBar: some View {
        VStack(spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: "plus.circle")
                    .foregroundStyle(Color(hex: 0xFF6B35))
                TextField("", text: $newItemText, prompt: Text("Add an ingredient (e.g. chicken)").foregroundStyle(Color(hex: 0x555555)))
                    .foregroundStyle(.white)
                    .autocorrectionDisabled(true)
                    .textInputAutocapitalization(.never)
                    .focused($addFieldFocused)
                    .onSubmit { addCurrent() }
                if !newItemText.isEmpty {
                    Button {
                        Haptics.light()
                        addCurrent()
                    } label: {
                        Image(systemName: "return")
                            .foregroundStyle(Color(hex: 0xFF6B35))
                    }
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(hex: 0x141414))
            )

            Text("Anything you already have at home. These are skipped in your grocery list and used to find recipes you can cook right now.")
                .font(.caption2)
                .foregroundStyle(Color(hex: 0x666666))
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 8)
    }

    // MARK: - Empty state

    private var emptyState: some View {
        VStack(spacing: 14) {
            Spacer().frame(height: 28)
            Image(systemName: "basket")
                .font(.system(size: 56))
                .foregroundStyle(Color(hex: 0xFF6B35).opacity(0.7))
            Text("Your pantry is empty")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.white)
            Text("Add ingredients you already have at home. They'll get skipped in your grocery lists, and we can suggest recipes you can make right now.")
                .font(.system(size: 14))
                .foregroundStyle(Color(hex: 0x888888))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 32)
            Spacer()
        }
    }

    // MARK: - Item list

    private var itemList: some View {
        VStack(spacing: 0) {
            List {
                Section {
                    ForEach(sortedItems, id: \.self) { name in
                        HStack(spacing: 12) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(Color(hex: 0xFF6B35))
                            Text(name.capitalized)
                                .foregroundStyle(.white)
                            Spacer()
                        }
                        .listRowBackground(Color(hex: 0x141414))
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                withAnimation { store.removeFromPantry(name) }
                            } label: {
                                Label("Remove", systemImage: "trash")
                            }
                        }
                    }
                } header: {
                    Text("^[\(store.pantryInventory.count) item](inflect: true) on hand")
                        .font(.caption)
                        .foregroundStyle(Color(hex: 0x888888))
                        .textCase(nil)
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)

            // Cook-with-what-you-have CTA
            Button {
                Haptics.medium()
                showCookSheet = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "sparkles")
                    Text("Find recipes I can make")
                        .fontWeight(.semibold)
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color(hex: 0xFF6B35))
                )
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 20)
        }
    }

    // MARK: - Actions

    private func addCurrent() {
        let trimmed = newItemText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        withAnimation {
            store.addToPantry(trimmed)
        }
        newItemText = ""
        addFieldFocused = true
    }
}

// MARK: - PantryRecipesSheet

/// "Cook with what you have" discovery sheet. Ranks catalog recipes by
/// how many of their ingredients the user has in their pantry (plus
/// the static staples). Shows a coverage badge on each card and
/// hides recipes where coverage is below 40% (otherwise the list
/// devolves into "here are all 1000 recipes sorted by how many have
/// salt in them" which is useless).
struct PantryRecipesSheet: View {
    @Environment(RecipeStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var selectedRecipe: Recipe?

    private var matches: [RecipeStore.PantryMatch] {
        store.recipesByPantryCoverage()
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: 0x0A0A0A).ignoresSafeArea()

                if matches.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            header
                            ForEach(matches) { match in
                                matchCard(match)
                            }
                        }
                        .padding(16)
                    }
                    .scrollIndicators(.hidden)
                }
            }
            .navigationTitle("Cook with what you have")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color(hex: 0xFF6B35))
                }
            }
            .toolbarBackground(Color(hex: 0x0A0A0A), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
        .fullScreenCover(item: $selectedRecipe) { recipe in
            RecipeDetailView(recipe: recipe)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Best matches for your pantry")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.white)
            Text("Recipes where you already have most of the ingredients. We skip recipes under 40% coverage.")
                .font(.caption)
                .foregroundStyle(Color(hex: 0x888888))
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, 4)
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "fork.knife.circle")
                .font(.system(size: 56))
                .foregroundStyle(Color(hex: 0x888888))
            Text("No close matches")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.white)
            Text("Add a few more ingredients to your pantry and we'll find recipes you can make without a grocery run.")
                .font(.system(size: 14))
                .foregroundStyle(Color(hex: 0x888888))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 36)
        }
    }

    private func matchCard(_ match: RecipeStore.PantryMatch) -> some View {
        Button {
            Haptics.light()
            selectedRecipe = match.recipe
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top, spacing: 12) {
                    RecipeImageView(recipe: match.recipe, height: 64, width: 64, cornerRadius: 10)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(match.recipe.name)
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(.white)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                        HStack(spacing: 8) {
                            Text(match.recipe.cuisine)
                            Text("·")
                            Text("\(match.recipe.totalTime) min")
                        }
                        .font(.caption)
                        .foregroundStyle(Color(hex: 0x888888))
                        coverageBadge(match: match)
                    }
                    Spacer(minLength: 0)
                }

                if !match.missing.isEmpty {
                    Text(missingSummary(match.missing))
                        .font(.caption)
                        .foregroundStyle(Color(hex: 0xAAAAAA))
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color(hex: 0x141414))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .strokeBorder(Color.white.opacity(0.05), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }

    private func coverageBadge(match: RecipeStore.PantryMatch) -> some View {
        let missingCount = match.total - match.have
        let label: String
        let color: Color
        if missingCount == 0 {
            label = "You have everything"
            color = .green
        } else if missingCount == 1 {
            label = "Missing 1 ingredient"
            color = Color(hex: 0xFF6B35)
        } else {
            label = "Missing \(missingCount) ingredients"
            color = Color(hex: 0xFFB347)
        }
        return HStack(spacing: 4) {
            Image(systemName: missingCount == 0 ? "checkmark.circle.fill" : "basket")
                .font(.system(size: 10))
            Text(label)
                .font(.system(size: 11, weight: .semibold))
        }
        .foregroundStyle(color)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Capsule().fill(color.opacity(0.15)))
    }

    private func missingSummary(_ missing: [String]) -> String {
        let preview = missing.prefix(4).map { $0.capitalized }.joined(separator: ", ")
        if missing.count > 4 {
            return "Need: \(preview) + \(missing.count - 4) more"
        }
        return "Need: \(preview)"
    }
}
