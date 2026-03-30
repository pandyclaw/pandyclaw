import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                FeedView()
            }
            .tabItem {
                Label("Feed", systemImage: "rectangle.stack.fill")
            }
            .tag(0)

            NavigationStack {
                SavedView()
            }
            .tabItem {
                Label("Saved", systemImage: "bookmark.fill")
            }
            .tag(1)

            NavigationStack {
                ProfileView()
            }
            .tabItem {
                Label("Profile", systemImage: "person.fill")
            }
            .tag(2)
        }
        .tint(Theme.emerald)
        .toolbarBackground(Theme.background, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
        .dismissKeyboardOnTap()
    }
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
