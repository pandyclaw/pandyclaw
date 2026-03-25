import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Feed", systemImage: "rectangle.stack.fill", value: 0) {
                NavigationStack {
                    FeedView()
                }
            }
            Tab("Saved", systemImage: "bookmark.fill", value: 1) {
                NavigationStack {
                    SavedView()
                }
            }
            Tab("Profile", systemImage: "person.fill", value: 2) {
                NavigationStack {
                    ProfileView()
                }
            }
        }
        .tint(Color("Emerald"))
    }
}

#Preview {
    ContentView()
        .preferredColorScheme(.dark)
}
