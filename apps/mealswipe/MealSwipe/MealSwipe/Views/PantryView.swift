import SwiftUI

/// User-managed pantry inventory. Backed by the canonical ingredient
/// dictionary — the user adds ingredients via a searchable preset
/// picker, and matching against recipes uses resolver.match quality
/// (exact / parent / substitute) rather than brittle string compare.
///
/// Three data buckets shown in three sections:
///   1. **Canonical items grouped by category** — Produce, Proteins,
///      Dairy & Eggs, etc. Sorted supermarket-aisle order.
///   2. **Custom (freeform) items** — anything the user typed that
///      didn't resolve to a canonical. Stored as raw lowercased
///      strings. Shown under a "Custom" section with a warning
///      that these only participate in basic substring matching.
///   3. **Empty state** — when both buckets are empty.
///
/// Delete affordances:
///   - Per-row trash button (explicit, always visible)
///   - Swipe-to-delete (discoverable power-user action)
///
/// Add affordances:
///   - "+ Add ingredient" button opens `IngredientPickerSheet`
struct PantryView: View {
    @Environment(RecipeStore.self) private var store
    @Environment(SubscriptionManager.self) private var subscriptions
    @Environment(\.dismiss) private var dismiss
    @State private var showPicker = false
    @State private var showCookSheet = false
    @State private var showClearAlert = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: 0x0A0A0A).ignoresSafeArea()

                if store.pantryIsEmpty {
                    emptyState
                } else {
                    contentList
                }

                // Floating CTA at the bottom for "cook with what you have"
                if !store.pantryIsEmpty {
                    VStack {
                        Spacer()
                        cookCTA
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
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        Haptics.light()
                        showPicker = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                    .foregroundStyle(Color(hex: 0xFF6B35))
                }
                if !store.pantryIsEmpty {
                    ToolbarItem(placement: .bottomBar) {
                        Button(role: .destructive) {
                            showClearAlert = true
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: "trash")
                                Text("Clear pantry")
                            }
                            .font(.caption)
                        }
                        .foregroundStyle(.white.opacity(0.5))
                    }
                }
            }
            .toolbarBackground(Color(hex: 0x0A0A0A), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showPicker) {
            IngredientPickerSheet()
                .environment(store)
        }
        .sheet(isPresented: $showCookSheet) {
            PantryRecipesSheet()
                .environment(store)
                .environment(subscriptions)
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

    // MARK: - Empty state

    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "basket")
                .font(.system(size: 64))
                .foregroundStyle(Color(hex: 0xFF6B35).opacity(0.7))
            Text("Your pantry is empty")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(.white)
            Text("Add the ingredients you already have at home. We'll skip them in your grocery lists and find recipes you can cook right now.")
                .font(.system(size: 14))
                .foregroundStyle(Color(hex: 0x888888))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 32)
            Button {
                Haptics.light()
                showPicker = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "plus.circle.fill")
                    Text("Add ingredient")
                        .fontWeight(.semibold)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 24)
                .padding(.vertical, 14)
                .background(
                    Capsule().fill(Color(hex: 0xFF6B35))
                )
            }
            .padding(.top, 12)
            Spacer()
            Spacer()
        }
    }

    // MARK: - Content list

    private var contentList: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 20) {
                headerSummary
                ForEach(store.pantryGroupedByCategory(), id: \.0) { category, items in
                    categorySection(category: category, items: items)
                }
                if !store.pantryCustomsSorted.isEmpty {
                    customSection
                }
                Color.clear.frame(height: 120) // breathing room for bottom CTA
            }
            .padding(.top, 8)
        }
        .scrollIndicators(.hidden)
    }

    private var headerSummary: some View {
        HStack {
            Text("^[\(store.pantryItemCount) item](inflect: true) on hand")
                .font(.caption)
                .foregroundStyle(Color(hex: 0x888888))
            Spacer()
        }
        .padding(.horizontal, 16)
    }

    private func categorySection(category: IngredientCategory, items: [CanonicalIngredient]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: category.icon)
                    .font(.system(size: 12))
                Text(category.displayName)
                    .font(.system(size: 13, weight: .semibold))
                Text("(\(items.count))")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.4))
                Spacer()
            }
            .foregroundStyle(Color(hex: 0xFF6B35))
            .padding(.horizontal, 16)

            VStack(spacing: 0) {
                ForEach(Array(items.enumerated()), id: \.element.id) { idx, item in
                    pantryRow(item: item)
                    if idx < items.count - 1 {
                        Divider()
                            .overlay(Color(hex: 0x1F1F1F))
                            .padding(.leading, 44)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color(hex: 0x141414))
            )
            .padding(.horizontal, 16)
        }
    }

    private func pantryRow(item: CanonicalIngredient) -> some View {
        HStack(spacing: 12) {
            Text(item.emoji ?? "•")
                .font(.system(size: 16))
                .frame(width: 28, alignment: .center)
                .foregroundStyle(Color(hex: 0xFF6B35))
            Text(item.displayName)
                .font(.system(size: 15))
                .foregroundStyle(.white)
            Spacer()
            Button {
                Haptics.light()
                withAnimation {
                    store.removeCanonical(item.id)
                }
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 13))
                    .foregroundStyle(.white.opacity(0.4))
                    .padding(8)
                    .contentShape(Rectangle())
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 14)
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                withAnimation { store.removeCanonical(item.id) }
            } label: {
                Label("Remove", systemImage: "trash")
            }
        }
    }

    // MARK: - Custom (freeform) section

    private var customSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "pencil.and.list.clipboard")
                    .font(.system(size: 12))
                Text("Custom")
                    .font(.system(size: 13, weight: .semibold))
                Text("(\(store.pantryCustomsSorted.count))")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.4))
                Spacer()
            }
            .foregroundStyle(.white.opacity(0.7))
            .padding(.horizontal, 16)

            VStack(spacing: 0) {
                ForEach(Array(store.pantryCustomsSorted.enumerated()), id: \.element) { idx, custom in
                    customRow(name: custom)
                    if idx < store.pantryCustomsSorted.count - 1 {
                        Divider()
                            .overlay(Color(hex: 0x1F1F1F))
                            .padding(.leading, 44)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color(hex: 0x141414))
            )
            .padding(.horizontal, 16)

            Text("Custom items only match recipes by simple word search. Use the picker whenever possible for better matching.")
                .font(.caption2)
                .foregroundStyle(Color(hex: 0x666666))
                .padding(.horizontal, 18)
        }
    }

    private func customRow(name: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "questionmark.circle")
                .font(.system(size: 14))
                .frame(width: 28, alignment: .center)
                .foregroundStyle(.white.opacity(0.35))
            Text(name.capitalized)
                .font(.system(size: 15))
                .foregroundStyle(.white.opacity(0.85))
            Spacer()
            Button {
                Haptics.light()
                withAnimation {
                    store.removeCustom(name)
                }
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 13))
                    .foregroundStyle(.white.opacity(0.4))
                    .padding(8)
                    .contentShape(Rectangle())
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 14)
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button(role: .destructive) {
                withAnimation { store.removeCustom(name) }
            } label: {
                Label("Remove", systemImage: "trash")
            }
        }
    }

    // MARK: - Cook CTA

    private var cookCTA: some View {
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
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color(hex: 0xFF6B35))
                    .shadow(color: Color(hex: 0xFF6B35).opacity(0.3), radius: 12, y: 4)
            )
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 24)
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
    @Environment(SubscriptionManager.self) private var subscriptions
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
                .environment(store)
                .environment(subscriptions)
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
