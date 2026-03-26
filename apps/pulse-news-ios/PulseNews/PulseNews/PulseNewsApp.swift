import SwiftUI

@main
struct PulseNewsApp: App {
    @AppStorage("pulse-onboarded") private var hasOnboarded = false
    @State private var authViewModel = AuthViewModel()

    var body: some Scene {
        WindowGroup {
            if hasOnboarded {
                ContentView()
                    .environment(authViewModel)
                    .preferredColorScheme(.dark)
            } else {
                OnboardingView()
                    .preferredColorScheme(.dark)
            }
        }
    }
}
