import SwiftUI

@main
struct MealSwipeApp: App {
    @State private var store = RecipeStore()
    @State private var subscriptions = SubscriptionManager()
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    var body: some Scene {
        WindowGroup {
            if hasCompletedOnboarding {
                ContentView()
                    .environment(store)
                    .environment(subscriptions)
                    .preferredColorScheme(.dark)
                    .task {
                        await subscriptions.loadProducts()
                        await subscriptions.updatePurchasedProducts()
                    }
                    .task {
                        await subscriptions.listenForTransactions()
                    }
            } else {
                OnboardingView()
                    .environment(store)
                    .environment(subscriptions)
                    .preferredColorScheme(.dark)
            }
        }
    }
}
