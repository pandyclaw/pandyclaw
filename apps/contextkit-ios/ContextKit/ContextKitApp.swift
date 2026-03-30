import SwiftUI

@main
struct ContextKitApp: App {
    @State private var templateStore = TemplateStore()
    @State private var playgroundState = PlaygroundState()
    @State private var authViewModel = AuthViewModel()

    var body: some Scene {
        WindowGroup {
            if authViewModel.isAuthenticated || authViewModel.isGuest {
                ContentView()
                    .environment(templateStore)
                    .environment(playgroundState)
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
