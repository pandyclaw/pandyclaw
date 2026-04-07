import StoreKit
import SwiftUI

@Observable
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
    var dailySwipeCount: Int = 0
    private let swipeCountKey = "dailySwipeCount"
    private let swipeDateKey = "swipeCountDate"
    static let freeSwipeLimit = 20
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
        return currentTier >= .pro || dailySwipeCount < Self.freeSwipeLimit
    }

    var remainingSwipes: Int {
        resetIfNewDay()
        if currentTier >= .pro { return 999 }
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

    var canAccessMealPrep: Bool { currentTier >= .plus }
    var canExportGroceryList: Bool { currentTier >= .plus }
    var canTrackNutrition: Bool { currentTier >= .pro }
    var hasUnlimitedSwipes: Bool { currentTier >= .pro }

    // MARK: - Product Helpers

    var plusMonthly: Product? { products.first { $0.id == Self.plusMonthlyID } }
    var plusYearly: Product? { products.first { $0.id == Self.plusYearlyID } }
    var proMonthly: Product? { products.first { $0.id == Self.proMonthlyID } }
    var proYearly: Product? { products.first { $0.id == Self.proYearlyID } }
}

enum StoreError: Error {
    case failedVerification
}
