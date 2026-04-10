import SwiftUI

/// Searchable preset picker for adding canonical ingredients to the
/// pantry. Loads the canonical dictionary once, groups by category,
/// filters by the user's search query. Tapping a row adds the
/// canonical to the pantry and shows a brief confirmation.
///
/// Escape hatch: if the search query doesn't match any canonical,
/// we show a "Can't find it? Add custom" button that adds the raw
/// text as a freeform pantry custom entry.
///
/// Why preset not free text: user typing "tomato" should cleanly
/// map to the canonical `tomato`, not create a new freeform entry
/// that won't match anything. The picker enforces this by default
/// while still allowing edge cases through the custom hatch.
struct IngredientPickerSheet: View {
    @Environment(RecipeStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var searchText: String = ""
    @State private var lastAdded: String?
    @FocusState private var searchFocused: Bool

    private var resolver: IngredientResolver { IngredientResolver.shared }

    /// Filtered list of canonicals grouped by category. When the
    /// search is empty we show the full categorized dictionary.
    /// When searching, we filter against id/name/aliases and flatten
    /// into a single section so results don't jump around.
    private var filteredGrouped: [(IngredientCategory, [CanonicalIngredient])] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if query.isEmpty {
            return resolver.groupedByCategory
        }
        // Flat search across all canonicals, then re-bucket.
        var grouped: [IngredientCategory: [CanonicalIngredient]] = [:]
        for (category, items) in resolver.groupedByCategory {
            let matching = items.filter { canonical in
                if canonical.displayName.lowercased().contains(query) { return true }
                if canonical.id.lowercased().contains(query) { return true }
                for alias in canonical.aliases where alias.lowercased().contains(query) {
                    return true
                }
                return false
            }
            if !matching.isEmpty {
                grouped[category] = matching
            }
        }
        return grouped
            .map { ($0.key, $0.value) }
            .sorted { $0.0.displayOrder < $1.0.displayOrder }
    }

    private var hasResults: Bool {
        filteredGrouped.contains { !$0.1.isEmpty }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: 0x0A0A0A).ignoresSafeArea()
                VStack(spacing: 0) {
                    searchBar
                    if !hasResults && !searchText.isEmpty {
                        noResultsState
                    } else {
                        resultsList
                    }
                }
            }
            .navigationTitle("Add Ingredient")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        Haptics.light()
                        dismiss()
                    }
                    .foregroundStyle(Color(hex: 0xFF6B35))
                }
            }
            .toolbarBackground(Color(hex: 0x0A0A0A), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
        .onAppear {
            searchFocused = true
        }
    }

    // MARK: - Search bar

    private var searchBar: some View {
        VStack(spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(Color(hex: 0x888888))
                TextField("", text: $searchText,
                          prompt: Text("Search ingredients (e.g. tomato, chicken thigh)")
                    .foregroundStyle(Color(hex: 0x555555)))
                    .foregroundStyle(.white)
                    .autocorrectionDisabled(true)
                    .textInputAutocapitalization(.never)
                    .focused($searchFocused)
                if !searchText.isEmpty {
                    Button {
                        Haptics.light()
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(Color(hex: 0x666666))
                    }
                }
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(hex: 0x141414))
            )

            if let lastAdded {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.circle.fill")
                    Text("Added \(lastAdded)")
                    Spacer()
                }
                .font(.caption)
                .foregroundStyle(Color(hex: 0x4ADE80))
                .padding(.horizontal, 4)
                .transition(.opacity)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 4)
    }

    // MARK: - Results list

    private var resultsList: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 18) {
                ForEach(filteredGrouped, id: \.0) { category, items in
                    categoryBlock(category: category, items: items)
                }
                Color.clear.frame(height: 40)
            }
            .padding(.top, 12)
        }
        .scrollIndicators(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    private func categoryBlock(category: IngredientCategory, items: [CanonicalIngredient]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: category.icon)
                    .font(.system(size: 12))
                Text(category.displayName.uppercased())
                    .font(.system(size: 11, weight: .bold))
                    .tracking(1)
                Spacer()
                Text("\(items.count)")
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.3))
            }
            .foregroundStyle(Color(hex: 0xFF6B35))
            .padding(.horizontal, 16)

            VStack(spacing: 0) {
                ForEach(Array(items.enumerated()), id: \.element.id) { idx, item in
                    pickerRow(item: item)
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

    private func pickerRow(item: CanonicalIngredient) -> some View {
        let alreadyInPantry = store.pantryCanonicals.contains(item.id)
        return Button {
            guard !alreadyInPantry else { return }
            Haptics.light()
            store.addCanonical(item.id)
            withAnimation { lastAdded = item.displayName }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                withAnimation {
                    if lastAdded == item.displayName { lastAdded = nil }
                }
            }
        } label: {
            HStack(spacing: 12) {
                Text(item.emoji ?? "•")
                    .font(.system(size: 16))
                    .frame(width: 28, alignment: .center)
                    .foregroundStyle(Color(hex: 0xFF6B35))
                VStack(alignment: .leading, spacing: 1) {
                    Text(item.displayName)
                        .font(.system(size: 15))
                        .foregroundStyle(.white)
                    if !item.allergens.isEmpty {
                        Text(allergenSummary(item.allergens))
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.4))
                            .lineLimit(1)
                    }
                }
                Spacer()
                if alreadyInPantry {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Color(hex: 0x4ADE80))
                        .font(.system(size: 18))
                } else {
                    Image(systemName: "plus.circle")
                        .foregroundStyle(Color(hex: 0xFF6B35))
                        .font(.system(size: 18))
                }
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .opacity(alreadyInPantry ? 0.55 : 1.0)
    }

    /// Short human-readable allergen preview for the picker row.
    /// Shows up to 3 tags; prefers the "headline" allergens users
    /// care most about (gluten, dairy, nuts, fish/shellfish).
    private func allergenSummary(_ tags: [String]) -> String {
        let priority = ["gluten", "dairy", "egg", "peanut", "tree_nut", "shellfish", "fish", "soy", "sesame"]
        let prioritized = priority.filter { tags.contains($0) }
        let rest = tags.filter { !priority.contains($0) && !["meat", "animal_product"].contains($0) }
        let combined = (prioritized + rest).prefix(3)
        let friendly: [String] = combined.map { tag in
            switch tag {
            case "tree_nut": return "tree nuts"
            case "animal_product": return "animal"
            default: return tag
            }
        }
        return "Contains: " + friendly.joined(separator: ", ")
    }

    // MARK: - No-results + custom escape hatch

    private var noResultsState: some View {
        VStack(spacing: 16) {
            Spacer().frame(height: 40)
            Image(systemName: "magnifyingglass")
                .font(.system(size: 44))
                .foregroundStyle(Color(hex: 0x555555))
            Text("No matches for \"\(searchText)\"")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
            Text("We couldn't find this ingredient in our dictionary. You can still add it as a custom pantry item — it just won't benefit from smart matching.")
                .font(.system(size: 13))
                .foregroundStyle(Color(hex: 0x888888))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 32)

            Button {
                Haptics.light()
                let trimmed = String(searchText.trimmingCharacters(in: .whitespacesAndNewlines).prefix(50))
                guard !trimmed.isEmpty else { return }
                _ = store.addToPantry(rawName: trimmed)
                withAnimation { lastAdded = trimmed }
                searchText = ""
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    withAnimation {
                        if lastAdded == trimmed { lastAdded = nil }
                    }
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "plus")
                    Text("Add \"\(searchText)\" as custom")
                        .fontWeight(.semibold)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Capsule().fill(Color(hex: 0xFF6B35)))
            }
            .padding(.top, 8)
            Spacer()
        }
        .padding(.horizontal, 16)
    }
}
