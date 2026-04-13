import StoreKit
import SwiftUI

@Observable
@MainActor
final class SubscriptionManager {
    enum SubscriptionTier: Comparable {
        case free
        case plus
        case pro
    }

    static let plusMonthlyID = "com.pandyclaw.MealSwipe.plus.monthly"
    static let plusYearlyID = "com.pandyclaw.MealSwipe.plus.yearly"
    static let proMonthlyID = "com.pandyclaw.MealSwipe.pro.monthly"
    static let proYearlyID = "com.pandyclaw.MealSwipe.pro.yearly"

    static let allProductIDs: Set<String> = [
        plusMonthlyID, plusYearlyID, proMonthlyID, proYearlyID
    ]

    var products: [Product] = []
    var purchasedProductIDs: Set<String> = []
    var currentTier: SubscriptionTier = .free
    /// Message to show user about referral/subscription overlap
    var referralMessage: String? = nil
    /// Triggers the Lifetime Pro celebration
    var showLifetimeProCelebration: Bool = false
    var dailySwipeCount: Int = 0
    private let swipeCountKey = "dailySwipeCount"
    private let swipeDateKey = "swipeCountDate"
    static let freeSwipeLimit = 50
    static let savedRecipeCap = 30

    func canSave(currentSavedCount: Int) -> Bool {
        currentTier >= .plus || currentSavedCount < Self.savedRecipeCap
    }

    init() {
        loadSwipeCount()
    }

    func loadProducts() async {
        do {
            products = try await Product.products(for: Self.allProductIDs)
                .sorted { $0.price < $1.price }
        } catch {
            products = []
        }
    }

    func purchase(_ product: Product) async throws -> StoreKit.Transaction? {
        let result = try await product.purchase()
        switch result {
        case .success(let verification):
            let transaction = try checkVerified(verification)
            await updatePurchasedProducts()
            await transaction.finish()
            return transaction
        case .userCancelled, .pending:
            return nil
        @unknown default:
            return nil
        }
    }

    func restorePurchases() async {
        await updatePurchasedProducts()
    }

    func updatePurchasedProducts() async {
        var purchased: Set<String> = []
        for await result in StoreKit.Transaction.currentEntitlements {
            if let transaction = try? checkVerified(result) {
                purchased.insert(transaction.productID)
            }
        }
        purchasedProductIDs = purchased

        if purchased.contains(Self.proMonthlyID) || purchased.contains(Self.proYearlyID) {
            currentTier = .pro
        } else if purchased.contains(Self.plusMonthlyID) || purchased.contains(Self.plusYearlyID) {
            currentTier = .plus
        } else {
            currentTier = .free
        }

        // DEBUG-only: promote test usernames to Pro after StoreKit
        // resolution, so the override wins over the real entitlement state.
        applyDevOverrideIfNeeded()
    }

    // MARK: - DEBUG-only subscription override

    #if DEBUG
    /// Lowercase usernames that get automatic Pro tier access in Debug
    /// builds. The entire block is wrapped in `#if DEBUG` so it is
    /// compiled out of Release builds — there is no code path in
    /// production that can promote a user to Pro without a real
    /// StoreKit transaction. To add a new dev tester, add their
    /// lowercased username to this set.
    private static let debugProUsernames: Set<String> = [
        "cookmaster",
    ]
    #endif

    /// Applies subscription overrides:
    /// 1. Server-side `pro_override` flag on the Supabase profile (works in
    ///    Release builds — used for Apple reviewer demo accounts).
    /// 2. Debug-only username list (compiled out of Release builds).
    ///
    /// Call this:
    ///   - at the end of `updatePurchasedProducts()` (already wired)
    ///   - after the user sets or changes their username (UsernameEditSheet)
    ///   - after Supabase bootstrap completes (MealSwipeApp)
    func applyDevOverrideIfNeeded() {
        // Server-side Pro override — works in both Debug and Release.
        // Used for Apple reviewer demo accounts and internal testing.
        if let user = SupabaseManager.shared.currentUser, user.proOverride {
            if currentTier != .pro {
                print("⚙️ Promoting '\(user.username)' to Pro tier (server override)")
            }
            currentTier = .pro
            return
        }

        #if DEBUG
        guard let uname = SupabaseManager.shared.currentUser?.username.lowercased(),
              !uname.isEmpty else { return }
        if Self.debugProUsernames.contains(uname) {
            if currentTier != .pro {
                print("⚙️ [DEBUG] Promoting '\(uname)' to Pro tier (dev override)")
            }
            currentTier = .pro
        }
        #endif

        // Referral reward override
        applyReferralRewardIfNeeded()
    }

    /// Check if user has an active referral reward and apply tier override.
    /// Reads from UserDefaults where the referral system stores the reward.
    func applyReferralRewardIfNeeded() {
        guard let rewardTier = UserDefaults.standard.string(forKey: "referralRewardTier"),
              let expiryDate = UserDefaults.standard.object(forKey: "referralRewardExpiry") as? Date
        else { return }

        // Check if reward has expired
        if Date() > expiryDate {
            UserDefaults.standard.removeObject(forKey: "referralRewardTier")
            UserDefaults.standard.removeObject(forKey: "referralRewardExpiry")
            return
        }

        // Referral rewards can UPGRADE beyond paid tier.
        // Plus subscriber + Pro referral = Pro (suggest downgrading subscription).
        // Pro subscriber + Pro referral = no change (already Pro).
        // Any subscriber + Lifetime Pro = Pro forever (suggest cancelling subscription).
        switch rewardTier {
        case "pro":
            if currentTier < .pro {
                currentTier = .pro
                print("⚙️ Referral reward: Pro tier (expires \(expiryDate))")
                if !purchasedProductIDs.isEmpty {
                    referralMessage = "Your referrals earned you Pro! You can downgrade your subscription to save money."
                }
            }
        case "plus":
            if currentTier < .plus {
                currentTier = .plus
                print("⚙️ Referral reward: Plus tier (expires \(expiryDate))")
            }
        case "lifetime_pro":
            currentTier = .pro
            print("⚙️ Referral reward: Lifetime Pro — never expires")
            if !purchasedProductIDs.isEmpty {
                referralMessage = "You earned Lifetime Pro! Cancel your subscription — you'll never lose access."
            }
            showLifetimeProCelebration = true
        default:
            break
        }
    }

    func listenForTransactions() async {
        for await result in StoreKit.Transaction.updates {
            if let _ = try? checkVerified(result) {
                await updatePurchasedProducts()
            }
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.failedVerification
        case .verified(let safe):
            return safe
        }
    }

    // MARK: - Swipe Limiting

    func recordSwipe() {
        resetIfNewDay()
        dailySwipeCount += 1
        UserDefaults.standard.set(dailySwipeCount, forKey: swipeCountKey)
    }

    var canSwipe: Bool {
        resetIfNewDay()
        return currentTier >= .plus || dailySwipeCount < Self.freeSwipeLimit
    }

    var remainingSwipes: Int {
        resetIfNewDay()
        if currentTier >= .plus { return 999 }
        return max(0, Self.freeSwipeLimit - dailySwipeCount)
    }

    private func loadSwipeCount() {
        resetIfNewDay()
    }

    private func resetIfNewDay() {
        let today = Calendar.current.startOfDay(for: Date())
        let lastDate = UserDefaults.standard.object(forKey: swipeDateKey) as? Date ?? .distantPast
        let lastDay = Calendar.current.startOfDay(for: lastDate)
        if today > lastDay {
            dailySwipeCount = 0
            UserDefaults.standard.set(0, forKey: swipeCountKey)
            UserDefaults.standard.set(today, forKey: swipeDateKey)
        } else {
            dailySwipeCount = UserDefaults.standard.integer(forKey: swipeCountKey)
        }
    }

    // MARK: - Feature Gating
    //
    // Free:  Browse, search, 30 saves, 20 swipes/day, basic dietary filters
    // Plus:  Unlimited saves & swipes, meal prep, grocery lists, advanced filters
    // Pro:   Everything in Plus + taste profile, nutrition goals, smart plans,
    //        cook mode voice, family sharing, early access

    // Plus features
    var canAccessMealPrep: Bool { currentTier >= .plus }
    var canExportGroceryList: Bool { currentTier >= .plus }
    var hasUnlimitedSwipes: Bool { currentTier >= .plus }
    var canUseAdvancedFilters: Bool { currentTier >= .plus }

    // Pro features
    var canAccessTasteProfile: Bool { currentTier >= .pro }
    var canTrackNutrition: Bool { currentTier >= .pro }
    var canUseSmartPlans: Bool { currentTier >= .pro }
    var canUseCookMode: Bool { currentTier >= .pro }
    var canShareFamily: Bool { currentTier >= .pro }

    // MARK: - Product Helpers

    var plusMonthly: Product? { products.first { $0.id == Self.plusMonthlyID } }
    var plusYearly: Product? { products.first { $0.id == Self.plusYearlyID } }
    var proMonthly: Product? { products.first { $0.id == Self.proMonthlyID } }
    var proYearly: Product? { products.first { $0.id == Self.proYearlyID } }
}

enum StoreError: Error {
    case failedVerification
}
