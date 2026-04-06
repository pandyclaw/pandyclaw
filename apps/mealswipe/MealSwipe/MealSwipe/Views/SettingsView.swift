import SwiftUI

struct SettingsView: View {
    @Environment(RecipeStore.self) private var store
    @Environment(SubscriptionManager.self) private var subscriptions
    @Environment(\.dismiss) private var dismiss

    @AppStorage("pref_vegetarian") private var vegetarian = false
    @AppStorage("pref_vegan") private var vegan = false
    @AppStorage("pref_glutenFree") private var glutenFree = false
    @AppStorage("pref_dairyFree") private var dairyFree = false
    @AppStorage("pref_nutFree") private var nutFree = false

    @State private var showPaywall = false
    @State private var showResetRecipesAlert = false
    @State private var showResetMealsAlert = false

    private var tierLabel: String {
        switch subscriptions.currentTier {
        case .free: return "Free"
        case .plus: return "Plus"
        case .pro: return "Pro"
        }
    }

    var body: some View {
        NavigationStack {
            List {
                // Account
                Section("Account") {
                    HStack {
                        Text("Subscription")
                        Spacer()
                        Text(tierLabel)
                            .foregroundStyle(subscriptions.currentTier == .free ? Color(hex: 0x888888) : Color(hex: 0xFF6B35))
                            .fontWeight(.semibold)
                    }
                    .listRowBackground(Color(hex: 0x1A1A1A))

                    Button {
                        showPaywall = true
                    } label: {
                        HStack {
                            Text("Manage Subscription")
                                .foregroundStyle(.white)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption)
                                .foregroundStyle(Color(hex: 0x444444))
                        }
                    }
                    .listRowBackground(Color(hex: 0x1A1A1A))
                }

                // Preferences
                Section("Dietary Preferences") {
                    Toggle("Vegetarian", isOn: $vegetarian)
                        .listRowBackground(Color(hex: 0x1A1A1A))
                    Toggle("Vegan", isOn: $vegan)
                        .listRowBackground(Color(hex: 0x1A1A1A))
                    Toggle("Gluten-Free", isOn: $glutenFree)
                        .listRowBackground(Color(hex: 0x1A1A1A))
                    Toggle("Dairy-Free", isOn: $dairyFree)
                        .listRowBackground(Color(hex: 0x1A1A1A))
                    Toggle("Nut-Free", isOn: $nutFree)
                        .listRowBackground(Color(hex: 0x1A1A1A))
                }

                // App
                Section("App") {
                    Link(destination: URL(string: "https://apps.apple.com/app/mealswipe")!) {
                        HStack {
                            Label("Rate on App Store", systemImage: "star")
                                .foregroundStyle(.white)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundStyle(Color(hex: 0x444444))
                        }
                    }
                    .listRowBackground(Color(hex: 0x1A1A1A))

                    Button {
                        shareApp()
                    } label: {
                        Label("Share MealSwipe", systemImage: "square.and.arrow.up")
                            .foregroundStyle(.white)
                    }
                    .listRowBackground(Color(hex: 0x1A1A1A))

                    Link(destination: URL(string: "https://mealswipe.app/privacy")!) {
                        HStack {
                            Label("Privacy Policy", systemImage: "hand.raised")
                                .foregroundStyle(.white)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundStyle(Color(hex: 0x444444))
                        }
                    }
                    .listRowBackground(Color(hex: 0x1A1A1A))

                    Link(destination: URL(string: "https://mealswipe.app/terms")!) {
                        HStack {
                            Label("Terms of Service", systemImage: "doc.text")
                                .foregroundStyle(.white)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundStyle(Color(hex: 0x444444))
                        }
                    }
                    .listRowBackground(Color(hex: 0x1A1A1A))
                }

                // Data
                Section("Data") {
                    Button(role: .destructive) {
                        showResetRecipesAlert = true
                    } label: {
                        Label("Reset Saved Recipes", systemImage: "heart.slash")
                    }
                    .listRowBackground(Color(hex: 0x1A1A1A))

                    Button(role: .destructive) {
                        showResetMealsAlert = true
                    } label: {
                        Label("Reset Meal Plans", systemImage: "calendar.badge.minus")
                    }
                    .listRowBackground(Color(hex: 0x1A1A1A))
                }

                // About
                Section {
                    HStack {
                        Spacer()
                        VStack(spacing: 4) {
                            Text("MealSwipe v\(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")")
                                .font(.caption)
                                .foregroundStyle(Color(hex: 0x888888))
                            Text("Made with \u{2665} by MealSwipe")
                                .font(.caption2)
                                .foregroundStyle(Color(hex: 0x666666))
                        }
                        Spacer()
                    }
                    .listRowBackground(Color.clear)
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Color(hex: 0x0F0F0F))
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .tint(Color(hex: 0xFF6B35))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
            .alert("Reset Saved Recipes?", isPresented: $showResetRecipesAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Reset", role: .destructive) {
                    store.resetSavedRecipes()
                }
            } message: {
                Text("This will remove all recipes from your cookbook. This cannot be undone.")
            }
            .alert("Reset Meal Plans?", isPresented: $showResetMealsAlert) {
                Button("Cancel", role: .cancel) {}
                Button("Reset", role: .destructive) {
                    store.resetMealPlans()
                }
            } message: {
                Text("This will clear your entire weekly meal plan. This cannot be undone.")
            }
        }
    }

    private func shareApp() {
        let url = URL(string: "https://apps.apple.com/app/mealswipe")!
        let activity = UIActivityViewController(activityItems: ["Check out MealSwipe - your personal chef, one swipe away!", url], applicationActivities: nil)
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let root = windowScene.windows.first?.rootViewController {
            root.present(activity, animated: true)
        }
    }
}
