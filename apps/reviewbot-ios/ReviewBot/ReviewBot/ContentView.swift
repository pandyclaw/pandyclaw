import SwiftUI

struct ContentView: View {
    @State private var selectedTab: Tab = .dashboard

    enum Tab: String, CaseIterable {
        case dashboard = "Dashboard"
        case reviews = "Reviews"
        case demo = "Try It"
        case settings = "Settings"

        var icon: String {
            switch self {
            case .dashboard: return "chart.bar.fill"
            case .reviews: return "star.bubble.fill"
            case .demo: return "sparkles"
            case .settings: return "gearshape.fill"
            }
        }
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            ForEach(Tab.allCases, id: \.self) { tab in
                tabContent(for: tab)
                    .tabItem {
                        Label(tab.rawValue, systemImage: tab.icon)
                    }
                    .tag(tab)
            }
        }
        .tint(Theme.emerald)
        .toolbarBackground(Theme.background, for: .tabBar)
        .toolbarBackground(.visible, for: .tabBar)
    }

    @ViewBuilder
    private func tabContent(for tab: Tab) -> some View {
        switch tab {
        case .dashboard:
            NavigationStack { DashboardView() }
        case .reviews:
            NavigationStack { ReviewsListView() }
        case .demo:
            NavigationStack { DemoView() }
        case .settings:
            NavigationStack { SettingsView() }
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(ReviewService())
        .preferredColorScheme(.dark)
}
