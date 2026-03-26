import SwiftUI

@main
struct SignalBridgeApp: App {
    @State private var signalStore = SignalStore()
    @State private var watchlistStore = WatchlistStore()
    @State private var authViewModel = AuthViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(signalStore)
                .environment(watchlistStore)
                .environment(authViewModel)
                .preferredColorScheme(.dark)
        }
    }
}
