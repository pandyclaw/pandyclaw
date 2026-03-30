import SwiftUI

@main
struct SignalBridgeApp: App {
    @State private var signalStore = SignalStore()
    @State private var watchlistStore = WatchlistStore()
    @State private var authViewModel = AuthViewModel()

    var body: some Scene {
        WindowGroup {
            if authViewModel.isAuthenticated || authViewModel.isGuest {
                ContentView()
                    .environment(signalStore)
                    .environment(watchlistStore)
                    .environment(authViewModel)
                    .preferredColorScheme(.dark)
            } else {
                LoginView()
                    .environment(authViewModel)
                    .preferredColorScheme(.dark)
            }
        }
    }
}
