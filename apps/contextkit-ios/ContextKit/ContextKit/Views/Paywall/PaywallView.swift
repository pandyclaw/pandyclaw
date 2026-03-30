import SwiftUI
import StoreKit

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var products: [Product] = []
    @State private var purchasing = false
    @State private var error: String?

    let monthlyId  = "com.pandyclaw.contextkit.pro.monthly"
    let annualId   = "com.pandyclaw.contextkit.pro.annual"
    let lifetimeId = "com.pandyclaw.contextkit.pro.lifetime"
    let appName    = "ContextKit"
    let features   = ["Unlimited token budget", "All framework templates", "Team sharing", "Priority analysis", "Cloud sync"]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Hero
                    VStack(spacing: 8) {
                        Text("Unlock \(appName) Pro")
                            .font(.title.bold())
                            .foregroundStyle(Theme.textPrimary)
                        Text("Get access to all premium features")
                            .font(.subheadline)
                            .foregroundStyle(Theme.textSecondary)
                    }
                    .padding(.top, 20)

                    // Features
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(features, id: \.self) { feature in
                            HStack(spacing: 12) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(Theme.accent)
                                Text(feature)
                                    .foregroundStyle(Theme.textPrimary)
                                    .font(.subheadline)
                            }
                        }
                    }
                    .padding(Theme.cardPadding)
                    .background(Theme.card)
                    .overlay(RoundedRectangle(cornerRadius: Theme.cardCornerRadius).stroke(Theme.border, lineWidth: 1))
                    .clipShape(RoundedRectangle(cornerRadius: Theme.cardCornerRadius))

                    // Monthly / Annual cards
                    VStack(spacing: 12) {
                        ForEach(products.filter { $0.id != lifetimeId }.sorted(by: { $0.price < $1.price })) { product in
                            let isAnnual = product.subscription?.subscriptionPeriod.unit == .year
                            Button { Task { await purchase(product) } } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(isAnnual ? "Annual" : "Monthly")
                                            .font(.headline)
                                            .foregroundStyle(Theme.textPrimary)
                                        if isAnnual {
                                            Text("Best Value — Save 33%+")
                                                .font(.caption)
                                                .foregroundStyle(Theme.accent)
                                        }
                                    }
                                    Spacer()
                                    Text(product.displayPrice)
                                        .font(.title3.bold())
                                        .foregroundStyle(Theme.textPrimary)
                                }
                                .padding(Theme.cardPadding)
                                .background(isAnnual ? Theme.accent.opacity(0.15) : Theme.card)
                                .overlay(
                                    RoundedRectangle(cornerRadius: Theme.buttonCornerRadius)
                                        .stroke(isAnnual ? Theme.accent : Theme.border, lineWidth: isAnnual ? 2 : 1)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: Theme.buttonCornerRadius))
                            }
                            .disabled(purchasing)
                        }
                    }

                    // Lifetime card
                    if let lifetime = products.first(where: { $0.id == lifetimeId }) {
                        Button { Task { await purchase(lifetime) } } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack(spacing: 6) {
                                        Text("Lifetime Pro")
                                            .font(.headline)
                                            .foregroundStyle(Theme.textPrimary)
                                        Text("One-Time")
                                            .font(.caption2.weight(.semibold))
                                            .foregroundStyle(Theme.accent)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Theme.accent.opacity(0.15))
                                            .clipShape(Capsule())
                                    }
                                    Text("Own it forever")
                                        .font(.caption)
                                        .foregroundStyle(Theme.accent)
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text(lifetime.displayPrice)
                                        .font(.title3.bold())
                                        .foregroundStyle(Theme.textPrimary)
                                    Text("one time")
                                        .font(.caption2)
                                        .foregroundStyle(Theme.textSecondary)
                                }
                            }
                            .padding(Theme.cardPadding)
                            .background(Theme.card)
                            .overlay(RoundedRectangle(cornerRadius: Theme.buttonCornerRadius).stroke(Theme.accent, lineWidth: 1.5))
                            .clipShape(RoundedRectangle(cornerRadius: Theme.buttonCornerRadius))
                        }
                        .disabled(purchasing)
                    }

                    if purchasing { ProgressView().tint(Theme.accent) }
                    if let error {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(Theme.error)
                    }

                    Button("Restore Purchases") { Task { await restorePurchases() } }
                        .font(.footnote)
                        .foregroundStyle(Theme.textSecondary)

                    Text("Payment is charged to your Apple ID. Subscription auto-renews unless cancelled 24 hours before the end of the current period.")
                        .font(.caption2)
                        .foregroundStyle(Theme.textSecondary.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .padding()
            }
            .background(Theme.background)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(Theme.textSecondary)
                }
            }
        }
        .task { await loadProducts() }
    }

    private func loadProducts() async {
        do { products = try await Product.products(for: [monthlyId, annualId, lifetimeId]) }
        catch { self.error = "Could not load products" }
    }

    private func purchase(_ product: Product) async {
        purchasing = true; error = nil
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if case .verified = verification { dismiss() }
                else { self.error = "Purchase could not be verified" }
            case .userCancelled: break
            case .pending: self.error = "Purchase pending approval"
            @unknown default: break
            }
        } catch { self.error = error.localizedDescription }
        purchasing = false
    }

    private func restorePurchases() async { try? await AppStore.sync() }
}
