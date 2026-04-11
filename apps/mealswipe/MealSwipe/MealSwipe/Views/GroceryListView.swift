import SwiftUI

struct GroceryListView: View {
    @Environment(RecipeStore.self) private var store
    @Environment(SubscriptionManager.self) private var subscriptions
    @Environment(\.dismiss) private var dismiss
    /// Monday of the week whose grocery list we're displaying. Defaults
    /// to the current week for callers that don't supply one.
    let weekStart: Date
    @State private var groceryItems: [GroceryItem] = []
    @State private var initialized = false
    @State private var showPaywall = false

    init(weekStart: Date = RecipeStore.weekStart(for: Date())) {
        self.weekStart = weekStart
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
                    Button("Done") { dismiss() }
                }
                if !groceryItems.isEmpty {
                    ToolbarItem(placement: .primaryAction) {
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
            .onAppear {
                if !initialized {
                    groceryItems = store.generateGroceryList(for: weekStart)
                    initialized = true
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
                    .environment(store)
                    .environment(subscriptions)
            }
        }
    }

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
            ForEach(GroceryCategory.allCases) { category in
                let items = groceryItems.filter { $0.category == category }
                if !items.isEmpty {
                    Section {
                        ForEach(items) { item in
                            groceryRow(item: item)
                                .listRowBackground(Color(hex: 0x1A1A1A))
                                .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                    Button {
                                        // Move to pantry + remove from list
                                        withAnimation {
                                            store.addToPantry(rawName: item.name)
                                            groceryItems.removeAll { $0.id == item.id }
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

            // Explains why the list doesn't include things like salt
            // and olive oil — tells the user the filter exists so they
            // aren't surprised. Also hints at the swipe-to-pantry action.
            Section {
                HStack(alignment: .top, spacing: 10) {
                    Image(systemName: "info.circle")
                        .foregroundStyle(Color(hex: 0x888888))
                        .font(.caption)
                        .padding(.top, 2)
                    VStack(alignment: .leading, spacing: 3) {
                        Text("What's not here")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(.white)
                        Text("We skip salt, pepper, water, cooking oils, and baking basics since most kitchens already have them. Anything in your Pantry is also skipped. Swipe any row to the right and tap \"Have it\" to add it to your Pantry.")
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
                }
            }
        } label: {
            HStack(spacing: 12) {
                Image(systemName: item.isBought ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(item.isBought ? Color(hex: 0xFF6B35) : Color(hex: 0x666666))
                    .font(.system(size: 22))

                VStack(alignment: .leading, spacing: 2) {
                    Text(item.name.capitalized)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(item.isBought ? Color(hex: 0x666666) : .white)
                        .strikethrough(item.isBought, color: Color(hex: 0x666666))
                    if !item.amount.isEmpty {
                        Text("\(item.amount) \(item.unit)")
                            .font(.system(size: 12))
                            .foregroundStyle(Color(hex: 0x888888))
                    }
                }
                Spacer()
            }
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
