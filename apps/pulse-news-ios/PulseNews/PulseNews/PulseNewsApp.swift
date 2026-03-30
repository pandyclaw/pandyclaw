import SwiftUI

@main
struct PulseNewsApp: App {
    @AppStorage("pulse-onboarded") private var hasOnboarded = false
    @State private var authViewModel = AuthViewModel()

    var body: some Scene {
        WindowGroup {
            if !authViewModel.isAuthenticated && !authViewModel.isGuest {
                LoginView()
                    .environment(authViewModel)
                    .preferredColorScheme(.dark)
            } else if hasOnboarded {
                ContentView()
                    .environment(authViewModel)
                    .preferredColorScheme(.dark)
            } else {
                OnboardingView()
                    .environment(authViewModel)
                    .preferredColorScheme(.dark)
            }
        }
    }
}
