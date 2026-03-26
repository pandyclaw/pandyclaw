import SwiftUI

@main
struct ReviewBotApp: App {
    @StateObject private var reviewService = ReviewService()
    @State private var auth = AuthViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(reviewService)
                .environment(auth)
                .preferredColorScheme(.dark)
        }
    }
}
