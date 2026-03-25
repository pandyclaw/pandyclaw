import SwiftUI

@main
struct ContextKitApp: App {
    @State private var templateStore = TemplateStore()
    @State private var playgroundState = PlaygroundState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(templateStore)
                .environment(playgroundState)
                .preferredColorScheme(.dark)
        }
    }
}
