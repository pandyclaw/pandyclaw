import SwiftUI

extension Notification.Name {
    static let switchToHomeTab = Notification.Name("switchToHomeTab")
}

struct ContentView: View {
    @Environment(RecipeStore.self) private var store
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                HomeView()
            }
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }
            .tag(0)

            NavigationStack {
                RecipeFeedView()
            }
            .tabItem {
                Label("Discover", systemImage: "magnifyingglass")
            }
            .tag(1)

            NavigationStack {
                MealPrepView()
            }
            .tabItem {
                Label("Meal Prep", systemImage: "calendar")
            }
            .tag(2)

            NavigationStack {
                CookbookView()
            }
            .tabItem {
                Label("Cookbook", systemImage: "book.closed.fill")
            }
            .tag(3)

            NavigationStack {
                CommunityFeedView()
            }
            .tabItem {
                Label("Community", systemImage: "person.2.fill")
            }
            .tag(4)
        }
        .tint(Color(hex: 0xFF6B35))
        .onReceive(NotificationCenter.default.publisher(for: .switchToHomeTab)) { _ in
            selectedTab = 0
        }
    }
}
