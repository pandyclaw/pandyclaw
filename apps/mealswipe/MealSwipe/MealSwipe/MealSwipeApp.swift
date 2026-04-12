import SwiftUI
import BackgroundTasks

@main
struct MealSwipeApp: App {
    @State private var store = RecipeStore()
    @State private var subscriptions = SubscriptionManager()
    @State private var showSplash = true
    @State private var showUsernamePrompt = false
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @AppStorage("hasSetUsername") private var hasSetUsername = false
    /// One-time cooking-safety acknowledgment. Set true when the user taps
    /// "I Understand" on SafetyAcknowledgmentView. Gating Community access
    /// on this flag is the strongest evidence in a future cooking-injury
    /// lawsuit that the user was warned and affirmatively accepted the risks.
    @AppStorage("hasAcknowledgedSafety") private var hasAcknowledgedSafety = false

    static let bgTaskID = "com.pandyclaw.MealSwipe.catalogSync"

    init() {
        configureTabBarAppearance()
        // Background task registration. The "not advertised in Info.plist"
        // warning appears in simulator but works on device when the
        // BGTaskSchedulerPermittedIdentifiers capability is set in
        // Signing & Capabilities. Foreground .task sync is the primary
        // sync mechanism — background refresh is a bonus.
        BGTaskScheduler.shared.register(forTaskWithIdentifier: Self.bgTaskID, using: nil) { task in
            guard let bgTask = task as? BGAppRefreshTask else { return }
            Task { @MainActor in
                await RecipeStore().syncCatalog()
                bgTask.setTaskCompleted(success: true)
            }
        }
        let request = BGAppRefreshTaskRequest(identifier: Self.bgTaskID)
        request.earliestBeginDate = Date(timeIntervalSinceNow: 4 * 3600)
        try? BGTaskScheduler.shared.submit(request)
    }

    private func configureTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        // Solid, less transparent dark background with subtle blur
        appearance.backgroundColor = UIColor(red: 0.08, green: 0.08, blue: 0.08, alpha: 1.0)
        appearance.backgroundEffect = nil
        // Top hairline border
        appearance.shadowColor = UIColor.white.withAlphaComponent(0.18)

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                // Prevent white flash before views render
                Color.black.ignoresSafeArea()

                if showSplash {
                    // Splash screen while recipes load
                    VStack(spacing: 16) {
                        Image(systemName: "fork.knife")
                            .font(.system(size: 48))
                            .foregroundStyle(Color(hex: 0xFF6B35))
                        Text("MealSwipe")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundStyle(.white)
                        ProgressView()
                            .tint(Color(hex: 0xFF6B35))
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(hex: 0x0F0F0F).ignoresSafeArea())
                    .onAppear {
                        // Dismiss splash once recipes are loaded
                        Task {
                            while store.allRecipes.isEmpty {
                                try? await Task.sleep(nanoseconds: 100_000_000) // 100ms
                            }
                            withAnimation(.easeOut(duration: 0.3)) {
                                showSplash = false
                            }
                        }
                    }
                }

                if hasCompletedOnboarding {
                    ContentView()
                        .environment(store)
                        .environment(subscriptions)
                        .preferredColorScheme(.dark)
                        .task {
                            await subscriptions.loadProducts()
                            await subscriptions.updatePurchasedProducts()
                        }
                        .task {
                            await subscriptions.listenForTransactions()
                        }
                        .task {
                            await SupabaseManager.shared.bootstrap()
                            if !hasSetUsername {
                                showUsernamePrompt = true
                            }
                            // DEBUG-only: apply dev subscription override
                            // if the restored username matches a test account.
                            subscriptions.applyDevOverrideIfNeeded()
                        }
                        .sheet(isPresented: $showUsernamePrompt) {
                            UsernameEditSheet(initial: SupabaseManager.shared.currentUser?.username ?? "")
                                .environment(store)
                                .environment(subscriptions)
                        }
                        // Cooking-safety acknowledgment — blocks the main
                        // app until the user explicitly accepts. Only show
                        // after any username sheet is dismissed to avoid
                        // "only one sheet at a time" conflict.
                        .fullScreenCover(isPresented: Binding(
                            get: { !hasAcknowledgedSafety && !showUsernamePrompt },
                            set: { _ in }
                        )) {
                            SafetyAcknowledgmentView {
                                withAnimation {
                                    hasAcknowledgedSafety = true
                                }
                            }
                            .environment(store)
                            .environment(subscriptions)
                            .preferredColorScheme(.dark)
                            .interactiveDismissDisabled(true)
                        }
                } else {
                    OnboardingView()
                        .environment(store)
                        .environment(subscriptions)
                        .preferredColorScheme(.dark)
                }

                if showSplash {
                    LaunchSplashView()
                        .transition(.opacity)
                        .zIndex(1)
                }
            }
            .task {
                // Start catalog sync + content filter load in parallel with onboarding.
                // withTaskCancellationHandler ensures these complete even if the view re-renders.
                await withTaskGroup(of: Void.self) { group in
                    group.addTask { await store.syncCatalog() }
                    group.addTask { await ContentFilter.loadServerBlocklist() }
                }
            }
            .onAppear {
                // Poll for recipes to be loaded, then hide splash.
                // Checks both allRecipes (bundled fallback) and
                // allRecipeIndexes (server-synced) — whichever loads first.
                func checkLoaded() {
                    if !store.allRecipes.isEmpty || !store.allRecipeIndexes.isEmpty {
                        withAnimation(.easeOut(duration: 0.35)) {
                            showSplash = false
                        }
                    } else {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                            checkLoaded()
                        }
                    }
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    checkLoaded()
                }
                // Hard timeout — don't block forever if both sources fail
                DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
                    if showSplash {
                        withAnimation(.easeOut(duration: 0.35)) {
                            showSplash = false
                        }
                    }
                }
            }
        }
    }
}

struct LaunchSplashView: View {
    var body: some View {
        ZStack {
            Color(red: 1.0, green: 0.420, blue: 0.208) // #FF6B35
                .ignoresSafeArea()
            Text("MealSwipe")
                .font(.system(size: 44, weight: .heavy))
                .foregroundStyle(.white)
        }
    }
}
