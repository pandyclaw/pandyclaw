import SwiftUI

@main
struct ContextKitApp: App {
    @StateObject private var analysisEngine = AnalysisEngine()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(analysisEngine)
                .preferredColorScheme(.dark)
        }
    }
}
