import SwiftUI

@main
struct ReviewBotApp: App {
    @StateObject private var reviewService = ReviewService()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(reviewService)
                .preferredColorScheme(.dark)
        }
    }
}
