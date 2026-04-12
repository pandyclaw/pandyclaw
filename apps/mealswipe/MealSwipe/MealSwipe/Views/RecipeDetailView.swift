import SwiftUI

struct RecipeDetailView: View {
    @Environment(RecipeStore.self) private var store
    @Environment(SubscriptionManager.self) private var subscriptions
    @Environment(\.dismiss) private var dismiss
    let recipe: Recipe

    @State private var checkedIngredients: Set<String> = []
    @State private var showCookingMode = false
    @State private var showShareSheet = false
    @State private var showCommunityPost = false
    @State private var showPaywall = false
    @State private var showReportRecipe = false
    @AppStorage("useImperialUnits") private var useImperialUnits = false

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
                    // 1. Hero image + wrong photo flag
                    ZStack(alignment: .bottom) {
                        RecipeImageView(recipe: recipe, height: 280)

                        LinearGradient(
                            colors: [.clear, Color(hex: 0x0A0A0A)],
                            startPoint: .center,
                            endPoint: .bottom
                        )
                        .frame(height: 100)

                        HStack {
                            Spacer()
                            Button {
                                Haptics.light()
                                showReportRecipe = true
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: "flag")
                                    Text("Report issue")
                                }
                                .font(.caption2)
                                .foregroundStyle(.white.opacity(0.4))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Capsule().fill(Color.black.opacity(0.5)))
                            }
                        }
                        .padding(.horizontal, 12)
                        .padding(.bottom, 8)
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

                        // Rating row
                        HStack(spacing: 6) {
                            Image(systemName: "star.fill")
                                .font(.caption)
                                .foregroundStyle(.yellow)
                            Text(String(format: "%.1f", recipe.rating))
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundStyle(.white)
                            Text("(\(recipe.ratingCount) ratings)")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.55))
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

                        // Contextual warnings
                        if recipe.isLongCook {
                            warningBanner(
                                icon: "clock.badge.exclamationmark",
                                text: "This recipe takes \(recipe.formattedTotalTime) — plan ahead",
                                tint: Color(hex: 0xFFB347)
                            )
                        }
                        if recipe.isLargeBatch {
                            warningBanner(
                                icon: "person.3.fill",
                                text: "Makes \(recipe.servings) servings — great for meal prep or sharing",
                                tint: Color(hex: 0x4ADE80)
                            )
                        }

                        Divider().overlay(Color(hex: 0x333333))

                        // Collapsible sections
                        CollapsibleSection(
                            title: "Allergen Info",
                            icon: "exclamationmark.triangle.fill",
                            badge: recipe.computedAllergens.isEmpty ? "None detected" : "\(recipe.computedAllergens.count) allergens",
                            defaultExpanded: true
                        ) {
                            allergenDisclosure
                        }

                        Divider().overlay(Color(hex: 0x1F1F1F))

                        CollapsibleSection(
                            title: "Nutrition",
                            icon: "chart.bar.fill",
                            badge: "\(recipe.calories) cal",
                            defaultExpanded: false
                        ) {
                            nutritionBreakdown
                        }

                        Divider().overlay(Color(hex: 0x1F1F1F))

                        CollapsibleSection(
                            title: "Ingredients",
                            icon: "basket.fill",
                            badge: "\(recipe.ingredients.count) items",
                            defaultExpanded: false
                        ) {
                            VStack(alignment: .leading, spacing: 8) {
                                ForEach(recipe.ingredients) { ingredient in
                                    VStack(alignment: .leading, spacing: 2) {
                                        HStack(alignment: .top, spacing: 8) {
                                            Text("•")
                                                .foregroundStyle(recipe.moodCategory.color)
                                            Text(displayIngredient(ingredient))
                                                .font(.subheadline)
                                                .foregroundStyle(.white.opacity(0.85))
                                                .fixedSize(horizontal: false, vertical: true)
                                        }
                                        if let note = ingredient.note, !note.isEmpty {
                                            Text("💡 \(note)")
                                                .font(.caption2)
                                                .foregroundStyle(Color(hex: 0xFF6B35).opacity(0.8))
                                                .padding(.leading, 16)
                                        }
                                    }
                                }
                            }
                        }

                        Divider().overlay(Color(hex: 0x1F1F1F))

                        CollapsibleSection(
                            title: "Instructions",
                            icon: "list.number",
                            badge: "\(recipe.steps.count) steps",
                            defaultExpanded: false
                        ) {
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
                                    .background(RoundedRectangle(cornerRadius: 12).fill(Color(hex: 0x1A1A1A)))
                                }
                            }
                        }

                        if !recipe.dietaryTags.isEmpty {
                            Divider().overlay(Color(hex: 0x1F1F1F))

                            CollapsibleSection(
                                title: "Dietary Info",
                                icon: "leaf.fill",
                                badge: "\(recipe.dietaryTags.count) tags",
                                defaultExpanded: true
                            ) {
                                TagWrapView(tags: recipe.dietaryTags)
                            }
                        }

                        // Allergy disclaimer
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.caption)
                                .foregroundStyle(Color(hex: 0xFFB347))
                                .padding(.top, 1)
                            Text("Dietary tags are for guidance only. Always review the full ingredient list. You are solely responsible for determining whether this recipe is safe for your dietary needs or allergies.")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.5))
                                .lineSpacing(3)
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color(hex: 0x1A1A1A))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .strokeBorder(Color(hex: 0xFFB347).opacity(0.3), lineWidth: 1)
                                )
                        )

                        // Cooking safety disclaimer
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "flame.fill")
                                .font(.caption)
                                .foregroundStyle(.red.opacity(0.7))
                                .padding(.top, 1)
                            Text("Cooking safety: Cook times and temperatures are estimates. Always use a food thermometer for meat, poultry, and seafood. USDA safe minimums: poultry 165°F (74°C), ground meat 160°F (71°C), steaks/fish 145°F (63°C). Timers in this app are guides — always verify doneness before serving.")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.5))
                                .lineSpacing(3)
                                .fixedSize(horizontal: false, vertical: true)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color(hex: 0x1A1A1A))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .strokeBorder(Color.red.opacity(0.2), lineWidth: 1)
                                )
                        )

                        // 11. Start Cooking button
                        Button {
                            Haptics.medium()
                            store.preferenceEngine.recordInteraction(recipe: recipe, type: .cook)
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

                        // I Made This button
                        Button {
                            Haptics.light()
                            showCommunityPost = true
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "camera.fill")
                                Text("I Made This")
                            }
                            .font(.headline)
                            .foregroundStyle(Color(hex: 0xFF6B35))
                            .frame(maxWidth: .infinity)
                            .frame(height: 54)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .strokeBorder(Color(hex: 0xFF6B35), lineWidth: 2)
                            )
                        }

                        // 12. Safe area bottom padding
                        Spacer(minLength: 40)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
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
        .safeAreaInset(edge: .top, alignment: .trailing) {
            HStack(spacing: 10) {
                // Save / unsave heart button. Filled orange when saved,
                // outlined white when not. Free tier is capped at 30
                // saves — tapping at the cap opens the paywall instead.
                Button {
                    Haptics.medium()
                    if store.isSaved(recipe) {
                        store.unsaveRecipe(recipe)
                    } else if store.canSaveRecipe {
                        store.saveRecipe(recipe)
                    } else {
                        showPaywall = true
                    }
                } label: {
                    Image(systemName: store.isSaved(recipe) ? "heart.fill" : "heart")
                        .font(.headline)
                        .foregroundStyle(store.isSaved(recipe) ? Color(hex: 0xFF6B35) : .white)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(.ultraThinMaterial))
                }

                Button {
                    showShareSheet = true
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(.ultraThinMaterial))
                }
            }
            .padding(.trailing, 16)
            .padding(.top, 4)
        }
        .fullScreenCover(isPresented: $showCookingMode) {
            CookingModeView(recipe: recipe)
                .environment(store)
        }
        .onAppear {
            store.preferenceEngine.recordInteraction(recipe: recipe, type: .detail)
            if let downloadLoc = recipe.unsplashDownloadLocation, !downloadLoc.isEmpty {
                Task {
                    await UnsplashCompliance.triggerDownload(url: downloadLoc)
                }
            }
        }
        .sheet(isPresented: $showShareSheet) {
            ShareSheet(items: [shareText])
                .environment(store)
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
                .environment(store)
                .environment(subscriptions)
        }
        .sheet(isPresented: $showCommunityPost) {
            PostCookView(prefilledRecipe: recipe) { _ in }
                .environment(store)
                .environment(subscriptions)
        }
        .sheet(isPresented: $showReportRecipe) {
            ReportRecipeSheet(recipe: recipe)
        }
    }

    // MARK: - Nutrition breakdown

    private var nutritionBreakdown: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Per serving (serves \(recipe.servings))")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.5))
            Text("Nutrition values are estimates based on standard ingredient data and may vary by portion size, brand, and preparation. Not a substitute for professional dietary advice.")
                .font(.system(size: 10))
                .foregroundStyle(.white.opacity(0.3))
                .fixedSize(horizontal: false, vertical: true)

            nutritionBar(label: "Protein", grams: recipe.nutrition.protein, dvPct: recipe.nutritionDV.proteinPct, color: Color(hex: 0x3B82F6))
            nutritionBar(label: "Carbs", grams: recipe.nutrition.carbs, dvPct: recipe.nutritionDV.carbsPct, color: Color(hex: 0xF59E0B))
            nutritionBar(label: "Fat", grams: recipe.nutrition.fat, dvPct: recipe.nutritionDV.fatPct, color: Color(hex: 0xEAB308))
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color(hex: 0x1A1A1A)))
    }

    private func nutritionBar(label: String, grams: Int, dvPct: Int, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(label)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.white)
                Spacer()
                Text("\(grams)g")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.white)
                Text("(\(dvPct)% DV)")
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.4))
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color.opacity(0.15))
                        .frame(height: 6)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(width: geo.size.width * CGFloat(min(dvPct, 100)) / 100.0, height: 6)
                }
            }
            .frame(height: 6)
        }
    }

    // MARK: - Warning banner

    private func warningBanner(icon: String, text: String, tint: Color) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundStyle(tint)
                .padding(.top, 1)
            Text(text)
                .font(.system(size: 13))
                .foregroundStyle(.white.opacity(0.8))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(tint.opacity(0.08))
                .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(tint.opacity(0.2), lineWidth: 1))
        )
    }

    // MARK: - Allergen disclosure

    @ViewBuilder
    private var allergenDisclosure: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let coverage = recipe.allergenCoverage, !coverage.isComplete {
                // Fail-safe warning — couldn't fully resolve ingredients
                HStack(alignment: .top, spacing: 6) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(Color(hex: 0xFFB347))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Allergen info incomplete")
                            .font(.caption).bold()
                            .foregroundStyle(Color(hex: 0xFFB347))
                        Text("We couldn't identify \(coverage.unresolved.count) ingredient\(coverage.unresolved.count == 1 ? "" : "s"). Review the recipe manually if you have allergies.")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.7))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 10).fill(Color(hex: 0x2A1F10)))
            }

            if recipe.computedAllergens.isEmpty {
                if let coverage = recipe.allergenCoverage, coverage.isComplete {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.seal.fill")
                            .foregroundStyle(Color(hex: 0x4ADE80))
                        Text("No common allergens")
                            .font(.caption).bold()
                            .foregroundStyle(Color(hex: 0x4ADE80))
                    }
                }
            } else {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Contains")
                        .font(.caption).bold()
                        .foregroundStyle(.white.opacity(0.6))
                    allergenChips
                }
            }
        }
    }

    private var allergenChips: some View {
        let display = recipe.computedAllergens.filter { $0 != "animal_product" }
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(display, id: \.self) { tag in
                    HStack(spacing: 4) {
                        Image(systemName: iconFor(allergen: tag))
                            .font(.system(size: 10, weight: .bold))
                        Text(friendlyName(for: tag))
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(Color(hex: 0x3A1A1A)))
                    .foregroundStyle(Color(hex: 0xFFB4A0))
                }
            }
        }
    }

    private func iconFor(allergen: String) -> String {
        switch allergen {
        case "gluten", "wheat": return "allergens"
        case "dairy": return "drop.circle.fill"
        case "egg": return "oval.fill"
        case "peanut", "tree_nut": return "leaf.arrow.circlepath"
        case "shellfish", "fish": return "fish.fill"
        case "soy": return "leaf"
        case "sesame": return "circle.dotted"
        case "meat": return "flame"
        case "pork", "beef": return "circle.slash"
        case "alcohol": return "wineglass"
        case "sulfite": return "sparkle"
        default: return "circle.fill"
        }
    }

    private func friendlyName(for allergen: String) -> String {
        switch allergen {
        case "tree_nut": return "tree nuts"
        case "animal_product": return "animal products"
        default: return allergen
        }
    }

    private func reportWrongPhoto() {
        var reported = Set(UserDefaults.standard.stringArray(forKey: "reportedWrongPhotos") ?? [])
        reported.insert(recipe.id)
        UserDefaults.standard.set(Array(reported), forKey: "reportedWrongPhotos")
    }

    private func displayIngredient(_ ing: Ingredient) -> String {
        guard useImperialUnits, let amt = Double(ing.amount) else {
            return "\(ing.amount) \(ing.unit) \(ing.name)"
        }
        let unit = ing.unit.lowercased()
        switch unit {
        case "g":
            return "\(format(amt / 28.35)) oz \(ing.name)"
        case "ml":
            return "\(format(amt / 29.57)) fl oz \(ing.name)"
        case "kg":
            return "\(format(amt * 2.205)) lbs \(ing.name)"
        default:
            return "\(ing.amount) \(ing.unit) \(ing.name)"
        }
    }

    private func format(_ d: Double) -> String {
        String(format: "%.1f", d)
    }

    private var shareText: String {
        let ingList = recipe.ingredients.map { "- \($0.amount) \($0.unit) \($0.name)" }.joined(separator: "\n")
        let stepList = recipe.steps.enumerated().map { "\($0.offset + 1). \($0.element)" }.joined(separator: "\n")
        return "\(recipe.name)\n\nIngredients:\n\(ingList)\n\nInstructions:\n\(stepList)\n\nShared from MealSwipe"
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    func updateUIViewController(_ vc: UIActivityViewController, context: Context) {}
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


// MARK: - TagWrapView (reliable tag wrapping without custom Layout)

/// Wraps a list of string tags into a multi-row capsule layout.
/// Uses `FlowLayout` (defined below) for correct row wrapping — the previous
/// alignmentGuide-based implementation undersized its total height, which
/// clipped the bottom row of chips (e.g. "nut-free") in half.
struct TagWrapView: View {
    let tags: [String]

    var body: some View {
        FlowLayout(spacing: 8) {
            ForEach(tags, id: \.self) { tag in
                Text(tag)
                    .font(.caption)
                    .fontWeight(.medium)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Capsule().fill(Color.green.opacity(0.15)))
                    .foregroundStyle(Color.green.opacity(0.9))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - FlowLayout (wrapping tag row)

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = computeRows(proposal: proposal, subviews: subviews)
        let height = rows.map { $0.map { $0.sizeThatFits(.unspecified).height }.max() ?? 0 }.reduce(0) { $0 + $1 + spacing } - spacing
        return CGSize(width: proposal.width ?? 0, height: max(height, 0))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = computeRows(proposal: ProposedViewSize(width: bounds.width, height: nil), subviews: subviews)
        var y = bounds.minY
        for row in rows {
            var x = bounds.minX
            let rowHeight = row.map { $0.sizeThatFits(.unspecified).height }.max() ?? 0
            for subview in row {
                let size = subview.sizeThatFits(.unspecified)
                subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += rowHeight + spacing
        }
    }

    private func computeRows(proposal: ProposedViewSize, subviews: Subviews) -> [[LayoutSubview]] {
        var rows: [[LayoutSubview]] = [[]]
        var currentX: CGFloat = 0
        let maxWidth = proposal.width ?? .infinity
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > maxWidth && !(rows.last?.isEmpty ?? true) {
                rows.append([])
                currentX = 0
            }
            rows[rows.count - 1].append(subview)
            currentX += size.width + spacing
        }
        return rows
    }
}

// MARK: - Report Recipe Sheet

struct ReportRecipeSheet: View {
    @Environment(\.dismiss) private var dismiss
    let recipe: Recipe

    @State private var selectedCategory: String?
    @State private var details = ""
    @State private var isSubmitting = false
    @State private var submitted = false
    @State private var errorMessage: String?

    private let categories: [(id: String, title: String, icon: String)] = [
        ("wrong_image", "Wrong or unrelated photo", "photo"),
        ("wrong_ingredients", "Incorrect ingredients", "list.bullet"),
        ("missing_allergen", "Missing or wrong allergen info", "exclamationmark.triangle"),
        ("wrong_nutrition", "Incorrect nutrition values", "flame"),
        ("wrong_cuisine", "Wrong cuisine category", "globe"),
        ("offensive_content", "Offensive or inappropriate", "eye.slash"),
        ("duplicate_recipe", "Duplicate recipe", "doc.on.doc"),
        ("other", "Something else", "ellipsis.circle"),
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: 0x0A0A0A).ignoresSafeArea()
                if submitted {
                    VStack(spacing: 16) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 56))
                            .foregroundStyle(Color(hex: 0xFF6B35))
                        Text("Report Submitted")
                            .font(.title3).bold().foregroundStyle(.white)
                        Text("Thank you for helping improve MealSwipe.")
                            .font(.subheadline).foregroundStyle(.gray)
                            .multilineTextAlignment(.center)
                        Button("Done") { dismiss() }
                            .font(.headline).foregroundStyle(Color(hex: 0xFF6B35))
                            .padding(.top, 8)
                    }
                } else if let cat = selectedCategory {
                    VStack(alignment: .leading, spacing: 16) {
                        Button { withAnimation { selectedCategory = nil } } label: {
                            HStack(spacing: 6) { Image(systemName: "chevron.left"); Text("Back") }
                                .font(.subheadline).foregroundStyle(Color(hex: 0xFF6B35))
                        }
                        Text(categories.first { $0.id == cat }?.title ?? "")
                            .font(.headline).foregroundStyle(.white)
                        TextField("", text: $details, prompt: Text("Add details (optional)...").foregroundStyle(.white.opacity(0.3)), axis: .vertical)
                            .foregroundStyle(.white).lineLimit(3...6)
                            .padding(14).background(RoundedRectangle(cornerRadius: 12).fill(Color(hex: 0x141414)))
                        if let err = errorMessage {
                            Text(err).font(.caption).foregroundStyle(.red)
                        }
                        Spacer()
                        Button {
                            Task {
                                isSubmitting = true; errorMessage = nil
                                do {
                                    try await SupabaseManager.shared.reportRecipe(recipeID: recipe.id, category: cat, details: details.isEmpty ? nil : details)
                                    withAnimation { submitted = true }
                                } catch { errorMessage = "Failed. Try again." }
                                isSubmitting = false
                            }
                        } label: {
                            Text(isSubmitting ? "Submitting..." : "Submit Report")
                                .fontWeight(.semibold).frame(maxWidth: .infinity)
                                .padding(.vertical, 16).background(Color(hex: 0xFF6B35))
                                .foregroundStyle(.white).clipShape(RoundedRectangle(cornerRadius: 14))
                        }.disabled(isSubmitting)
                    }.padding(20)
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("What's wrong?").font(.title3).bold().foregroundStyle(.white)
                            Text(recipe.name).font(.subheadline).foregroundStyle(Color(hex: 0xFF6B35)).padding(.bottom, 8)
                            ForEach(categories, id: \.id) { cat in
                                Button { withAnimation { selectedCategory = cat.id } } label: {
                                    HStack(spacing: 14) {
                                        Image(systemName: cat.icon).font(.system(size: 18)).frame(width: 24).foregroundStyle(Color(hex: 0xFF6B35))
                                        Text(cat.title).font(.system(size: 15)).foregroundStyle(.white)
                                        Spacer()
                                        Image(systemName: "chevron.right").font(.caption).foregroundStyle(.white.opacity(0.3))
                                    }
                                    .padding(.horizontal, 16).padding(.vertical, 14)
                                    .background(Color(hex: 0x1A1A1A)).clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                            }
                        }.padding(20)
                    }
                }
            }
            .navigationTitle("Report Recipe").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() }.foregroundStyle(.white.opacity(0.7)) } }
        }.preferredColorScheme(.dark)
    }
}
