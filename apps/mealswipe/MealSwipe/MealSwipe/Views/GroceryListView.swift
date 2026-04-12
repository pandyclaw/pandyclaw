import SwiftUI

struct GroceryListView: View {
    @Environment(RecipeStore.self) private var store
    @Environment(SubscriptionManager.self) private var subscriptions
    @Environment(\.dismiss) private var dismiss
    let weekStart: Date
    @State private var groceryItems: [GroceryItem] = []
    @State private var initialized = false
    @State private var showPaywall = false
    @State private var shoppingMode = false

    /// Persist checked items so closing the sheet doesn't lose progress.
    /// Keyed by week start date string.
    private var checkedKey: String {
        "groceryChecked_\(RecipeStore.dayKey(for: weekStart))"
    }

    init(weekStart: Date = RecipeStore.weekStart(for: Date())) {
        self.weekStart = weekStart
    }

    /// Items that have homemade alternative notes
    private var homemadeItems: [GroceryItem] {
        groceryItems.filter { $0.homemadeNote != nil }
    }

    /// Regular grocery items (no homemade alternative)
    private var regularItems: [GroceryItem] {
        groceryItems.filter { $0.homemadeNote == nil }
    }

    var body: some View {
        NavigationStack {
            Group {
                if groceryItems.isEmpty {
                    emptyState
                } else {
                    groceryList
                }
            }
            .background(Color(hex: 0x0F0F0F))
            .navigationTitle("Grocery List")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        saveCheckedState()
                        dismiss()
                    }
                }
                if !groceryItems.isEmpty {
                    ToolbarItem(placement: .primaryAction) {
                        HStack(spacing: 12) {
                            // Shopping mode toggle
                            Button {
                                shoppingMode.toggle()
                                UIApplication.shared.isIdleTimerDisabled = shoppingMode
                            } label: {
                                Image(systemName: shoppingMode ? "cart.fill" : "cart")
                                    .foregroundStyle(shoppingMode ? Color(hex: 0xFF6B35) : .white)
                            }

                            if subscriptions.canExportGroceryList {
                                ShareLink(item: exportText) {
                                    Image(systemName: "square.and.arrow.up")
                                }
                            } else {
                                Button {
                                    showPaywall = true
                                } label: {
                                    HStack(spacing: 4) {
                                        Image(systemName: "square.and.arrow.up")
                                        Text("PRO")
                                            .font(.system(size: 9, weight: .bold))
                                            .padding(.horizontal, 4)
                                            .padding(.vertical, 1)
                                            .background(Color(hex: 0xFF6B35))
                                            .foregroundStyle(.white)
                                            .clipShape(Capsule())
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .onAppear {
                if !initialized {
                    groceryItems = store.generateGroceryList(for: weekStart)
                    restoreCheckedState()
                    initialized = true
                }
            }
            .onDisappear {
                saveCheckedState()
                UIApplication.shared.isIdleTimerDisabled = false
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
                    .environment(store)
                    .environment(subscriptions)
            }
        }
    }

    // MARK: - Checked state persistence

    private func saveCheckedState() {
        let checked = Set(groceryItems.filter(\.isBought).map(\.id))
        if let data = try? JSONEncoder().encode(Array(checked)) {
            UserDefaults.standard.set(data, forKey: checkedKey)
        }
    }

    private func restoreCheckedState() {
        guard let data = UserDefaults.standard.data(forKey: checkedKey),
              let ids = try? JSONDecoder().decode([String].self, from: data)
        else { return }
        let checkedSet = Set(ids)
        for i in groceryItems.indices {
            if checkedSet.contains(groceryItems[i].id) {
                groceryItems[i].isBought = true
            }
        }
    }

    // MARK: - Views

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "cart")
                .font(.system(size: 48))
                .foregroundStyle(Color(hex: 0x444444))
            Text("No meals planned yet")
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(.white)
            Text("Add recipes to your meal plan to generate a grocery list")
                .font(.system(size: 14))
                .foregroundStyle(Color(hex: 0x888888))
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }

    private var groceryList: some View {
        List {
            // Progress bar
            let total = groceryItems.count
            let bought = groceryItems.filter(\.isBought).count
            if total > 0 {
                Section {
                    VStack(spacing: 6) {
                        HStack {
                            Text("\(bought)/\(total) items")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.white)
                            Spacer()
                            Text("\(Int(Double(bought) / Double(total) * 100))%")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundStyle(Color(hex: 0xFF6B35))
                        }
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color(hex: 0x2A2A2A))
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color(hex: 0xFF6B35))
                                    .frame(width: geo.size.width * CGFloat(bought) / CGFloat(max(1, total)))
                            }
                        }
                        .frame(height: 6)
                    }
                    .listRowBackground(Color(hex: 0x141414))
                }
            }

            // Regular grocery items by category
            ForEach(GroceryCategory.allCases) { category in
                let items = regularItems.filter { $0.category == category }
                if !items.isEmpty {
                    Section {
                        ForEach(items) { item in
                            groceryRow(item: item)
                                .listRowBackground(Color(hex: 0x1A1A1A))
                                .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                    Button {
                                        withAnimation {
                                            store.addToPantry(rawName: item.name)
                                            groceryItems.removeAll { $0.id == item.id }
                                            saveCheckedState()
                                        }
                                    } label: {
                                        Label("Have it", systemImage: "basket")
                                    }
                                    .tint(Color(hex: 0xFF6B35))
                                }
                        }
                    } header: {
                        Text("\(category.emoji) \(category.rawValue)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Color(hex: 0xFF6B35))
                    }
                }
            }

            // Optional homemade section
            if !homemadeItems.isEmpty {
                Section {
                    ForEach(homemadeItems) { item in
                        VStack(alignment: .leading, spacing: 4) {
                            groceryRow(item: item)
                            if let note = item.homemadeNote {
                                Text("💡 \(note)")
                                    .font(.caption2)
                                    .foregroundStyle(Color(hex: 0xFF6B35).opacity(0.7))
                                    .padding(.leading, 34)
                            }
                        }
                        .listRowBackground(Color(hex: 0x1A1A1A))
                    }
                } header: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("🏠 Optional Homemade")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Color(hex: 0xFF6B35))
                        Text("These can be store-bought or made from scratch")
                            .font(.caption2)
                            .foregroundStyle(Color(hex: 0x888888))
                    }
                }
            }

            // Info footer
            Section {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "info.circle")
                        .foregroundStyle(Color(hex: 0x888888))
                        .font(.caption)
                        .padding(.top, 2)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("What's not here")
                            .font(.caption).fontWeight(.semibold).foregroundStyle(.white)
                        Text("We skip salt, pepper, water, cooking oils, and baking basics. Anything in your Pantry is also skipped. Swipe right on any item to add it to your Pantry.")
                            .font(.caption2)
                            .foregroundStyle(Color(hex: 0x888888))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.vertical, 6)
                .listRowBackground(Color(hex: 0x141414))
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
    }

    private func groceryRow(item: GroceryItem) -> some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                if let idx = groceryItems.firstIndex(where: { $0.id == item.id }) {
                    groceryItems[idx].isBought.toggle()
                    saveCheckedState()
                }
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: item.isBought ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(item.isBought ? Color(hex: 0xFF6B35) : Color(hex: 0x666666))
                    .font(.system(size: shoppingMode ? 28 : 22))

                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name.capitalized)
                        .font(.system(size: shoppingMode ? 17 : 15, weight: .medium))
                        .foregroundStyle(item.isBought ? Color(hex: 0x666666) : .white)
                        .strikethrough(item.isBought, color: Color(hex: 0x666666))
                    if !item.amount.isEmpty {
                        Text("\(item.amount) \(item.unit)")
                            .font(.system(size: shoppingMode ? 14 : 12))
                            .foregroundStyle(Color(hex: 0x888888))
                    }
                }
                Spacer()
            }
            .padding(.vertical, shoppingMode ? 4 : 0)
        }
    }

    private var exportText: String {
        var text = "🛒 MealSwipe Grocery List\n\n"
        for category in GroceryCategory.allCases {
            let items = groceryItems.filter { $0.category == category }
            if !items.isEmpty {
                text += "\(category.emoji) \(category.rawValue)\n"
                for item in items {
                    let check = item.isBought ? "✅" : "⬜"
                    let qty = item.amount.isEmpty ? "" : " (\(item.amount) \(item.unit))"
                    text += "\(check) \(item.name.capitalized)\(qty)\n"
                }
                text += "\n"
            }
        }
        return text
    }
}
