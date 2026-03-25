import SwiftUI

@main
struct SignalBridgeApp: App {
    @State private var signalStore = SignalStore()
    @State private var watchlistStore = WatchlistStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(signalStore)
                .environment(watchlistStore)
                .preferredColorScheme(.dark)
        }
    }
}
