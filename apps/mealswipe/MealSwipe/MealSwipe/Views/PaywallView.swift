import SwiftUI
import StoreKit

struct PaywallView: View {
    @Environment(SubscriptionManager.self) private var subscriptions
    @Environment(RecipeStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var isYearly = true
    @State private var isPurchasing = false
    @State private var selectedTier: PaywallTier = .plus

    enum PaywallTier {
        case plus, pro
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    heroSection
                    tierSelector
                    featureComparison
                    pricingSection
                    ctaButton
                    restoreButton
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 40)
            }
            .background(Color(hex: 0x0F0F0F))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(Color(hex: 0x444444))
                            .font(.system(size: 24))
                    }
                }
            }
        }
    }

    // MARK: - Hero

    private var heroSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "crown.fill")
                .font(.system(size: 48))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color(hex: 0xFF6B35), Color(hex: 0xFFAA00)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Text("Unlock MealSwipe \(selectedTier == .plus ? "Plus" : "Pro")")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(.white)

            if subscriptions.currentTier == .free {
                if store.savedCount >= RecipeStore.savedRecipeCap {
                    Text("You've saved \(store.savedCount) recipes — upgrade to save your entire cookbook")
                        .font(.system(size: 14, weight: .semibold))
                        .multilineTextAlignment(.center)
                        .foregroundStyle(Color(hex: 0xFF6B35))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(Color(hex: 0xFF6B35).opacity(0.15))
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                } else {
                    Text("You've used \(subscriptions.dailySwipeCount)/\(SubscriptionManager.freeSwipeLimit) free swipes today")
                        .font(.system(size: 14))
                        .foregroundStyle(Color(hex: 0xFF6B35))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                        .background(Color(hex: 0xFF6B35).opacity(0.15))
                        .clipShape(Capsule())
                }
                Text("\(store.savedCount)/\(RecipeStore.savedRecipeCap) recipe saves used")
                    .font(.system(size: 12))
                    .foregroundStyle(Color(hex: 0x888888))
            }
        }
        .padding(.top, 20)
    }

    // MARK: - Tier Selector

    private var tierSelector: some View {
        HStack(spacing: 0) {
            tierTab(tier: .plus, label: "Plus")
            tierTab(tier: .pro, label: "Pro")
        }
        .background(Color(hex: 0x1A1A1A))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func tierTab(tier: PaywallTier, label: String) -> some View {
        Button {
            withAnimation(.spring(response: 0.3)) {
                selectedTier = tier
            }
        } label: {
            Text(label)
                .font(.system(size: 16, weight: .semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(selectedTier == tier ? Color(hex: 0xFF6B35) : .clear)
                .foregroundStyle(selectedTier == tier ? .white : Color(hex: 0x888888))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
    }

    // MARK: - Feature Comparison

    private var featureComparison: some View {
        VStack(spacing: 0) {
            featureRow("10 swipes/day", free: true, plus: true, pro: true)
            Divider().overlay(Color(hex: 0x2A2A2A))
            featureRow("Unlimited swipes", free: false, plus: false, pro: true)
            Divider().overlay(Color(hex: 0x2A2A2A))
            featureRow("Save up to 30 recipes", free: true, plus: true, pro: true)
            Divider().overlay(Color(hex: 0x2A2A2A))
            featureRow("Unlimited saved recipes", free: false, plus: true, pro: true)
            Divider().overlay(Color(hex: 0x2A2A2A))
            featureRow("Meal prep planner", free: false, plus: true, pro: true)
            Divider().overlay(Color(hex: 0x2A2A2A))
            featureRow("Grocery list export", free: false, plus: true, pro: true)
            Divider().overlay(Color(hex: 0x2A2A2A))
            featureRow("Nutrition tracking", free: false, plus: false, pro: true)
        }
        .padding(16)
        .background(Color(hex: 0x1A1A1A))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func featureRow(_ feature: String, free: Bool, plus: Bool, pro: Bool) -> some View {
        HStack {
            Text(feature)
                .font(.system(size: 14))
                .foregroundStyle(.white)
            Spacer()
            HStack(spacing: 24) {
                checkmark(free, label: "Free")
                checkmark(plus, label: "Plus")
                checkmark(pro, label: "Pro")
            }
        }
        .padding(.vertical, 10)
    }

    private func checkmark(_ enabled: Bool, label: String) -> some View {
        VStack(spacing: 2) {
            Image(systemName: enabled ? "checkmark.circle.fill" : "xmark.circle")
                .foregroundStyle(enabled ? Color(hex: 0xFF6B35) : Color(hex: 0x444444))
                .font(.system(size: 16))
        }
        .frame(width: 40)
    }

    // MARK: - Pricing

    private var pricingSection: some View {
        VStack(spacing: 12) {
            // Monthly/Yearly toggle
            HStack(spacing: 0) {
                Button {
                    withAnimation(.spring(response: 0.3)) { isYearly = false }
                } label: {
                    Text("Monthly")
                        .font(.system(size: 14, weight: .medium))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(!isYearly ? Color(hex: 0xFF6B35) : .clear)
                        .foregroundStyle(!isYearly ? .white : Color(hex: 0x888888))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                Button {
                    withAnimation(.spring(response: 0.3)) { isYearly = true }
                } label: {
                    HStack(spacing: 4) {
                        Text("Yearly")
                            .font(.system(size: 14, weight: .medium))
                        Text("Save 40%")
                            .font(.system(size: 10, weight: .bold))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.green.opacity(0.2))
                            .foregroundStyle(.green)
                            .clipShape(Capsule())
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(isYearly ? Color(hex: 0xFF6B35) : .clear)
                    .foregroundStyle(isYearly ? .white : Color(hex: 0x888888))
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
            .padding(4)
            .background(Color(hex: 0x1A1A1A))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // Price display
            if let product = currentProduct {
                VStack(spacing: 4) {
                    Text(product.displayPrice)
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(.white)
                    Text(isYearly ? "per year" : "per month")
                        .font(.system(size: 14))
                        .foregroundStyle(Color(hex: 0x888888))
                }
            } else {
                VStack(spacing: 4) {
                    Text(fallbackPrice)
                        .font(.system(size: 32, weight: .bold))
                        .foregroundStyle(.white)
                    Text(isYearly ? "per year" : "per month")
                        .font(.system(size: 14))
                        .foregroundStyle(Color(hex: 0x888888))
                }
            }
        }
    }

    private var currentProduct: Product? {
        switch (selectedTier, isYearly) {
        case (.plus, false): return subscriptions.plusMonthly
        case (.plus, true): return subscriptions.plusYearly
        case (.pro, false): return subscriptions.proMonthly
        case (.pro, true): return subscriptions.proYearly
        }
    }

    private var fallbackPrice: String {
        switch (selectedTier, isYearly) {
        case (.plus, false): return "$4.99"
        case (.plus, true): return "$34.99"
        case (.pro, false): return "$9.99"
        case (.pro, true): return "$69.99"
        }
    }

    // MARK: - CTA

    private var ctaButton: some View {
        Button {
            Haptics.heavy()
            Task {
                guard let product = currentProduct else { return }
                isPurchasing = true
                _ = try? await subscriptions.purchase(product)
                isPurchasing = false
            }
        } label: {
            HStack {
                if isPurchasing {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("Start 7-Day Free Trial")
                        .font(.system(size: 17, weight: .bold))
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                LinearGradient(
                    colors: [Color(hex: 0xFF6B35), Color(hex: 0xFF8F35)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .disabled(isPurchasing)
    }

    private var restoreButton: some View {
        Button {
            Task {
                await subscriptions.restorePurchases()
            }
        } label: {
            Text("Restore Purchases")
                .font(.system(size: 14))
                .foregroundStyle(Color(hex: 0x888888))
        }
    }
}
