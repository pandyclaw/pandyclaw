import SwiftUI

@main
struct MCPGuardApp: App {
    @State private var authViewModel = AuthViewModel()

    var body: some Scene {
        WindowGroup {
            if authViewModel.isAuthenticated || authViewModel.isGuest {
                ContentView()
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
