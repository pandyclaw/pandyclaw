import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            PlaygroundView()
                .tabItem {
                    Label("Playground", systemImage: "hammer.fill")
                }
                .tag(0)

            TemplatesView()
                .tabItem {
                    Label("Templates", systemImage: "doc.on.doc.fill")
                }
                .tag(1)

            DocsView()
                .tabItem {
                    Label("Docs", systemImage: "book.fill")
                }
                .tag(2)

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(3)
        }
        .tint(Theme.emerald)
        .toolbarBackground(Theme.background, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
    }
}

#Preview {
    ContentView()
        .environment(TemplateStore())
        .environment(PlaygroundState())
        .preferredColorScheme(.dark)
}
