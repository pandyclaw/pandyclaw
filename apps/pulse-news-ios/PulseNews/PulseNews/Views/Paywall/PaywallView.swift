import SwiftUI
import StoreKit

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var products: [Product] = []
    @State private var purchasing = false
    @State private var error: String?
    
    let monthlyId = "com.pandyclaw.pulsenews.pro.monthly"
    let annualId = "com.pandyclaw.pulsenews.pro.annual"
    let lifetimeId = "com.pandyclaw.pulsenews.pro.lifetime"
    let appName = "Pulse"
    let features = ["Unlimited daily stories", "Custom topic selection", "AI-powered summaries", "Ad-free experience", "Cloud sync across devices"]
    let accentColor: Color = .green
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Hero
                    VStack(spacing: 8) {
                        Text("Unlock \(appName) Pro")
                            .font(.title.bold())
                            .foregroundColor(.white)
                        Text("Get access to all premium features")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 20)
                    
                    // Features list
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(features, id: \.self) { feature in
                            HStack(spacing: 12) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(accentColor)
                                Text(feature)
                                    .foregroundColor(.white)
                                    .font(.subheadline)
                            }
                        }
                    }
                    .padding()
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(16)
                    
                    // Pricing cards
                    VStack(spacing: 12) {
                        ForEach(products.sorted(by: { $0.price < $1.price })) { product in
                            Button {
                                Task { await purchase(product) }
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(product.subscription?.subscriptionPeriod.unit == .year ? "Annual" : "Monthly")
                                            .font(.headline)
                                            .foregroundColor(.white)
                                        if product.subscription?.subscriptionPeriod.unit == .year {
                                            Text("Best Value — Save 33%+")
                                                .font(.caption)
                                                .foregroundColor(accentColor)
                                        }
                                    }
                                    Spacer()
                                    Text(product.displayPrice)
                                        .font(.title3.bold())
                                        .foregroundColor(.white)
                                }
                                .padding()
                                .background(
                                    product.subscription?.subscriptionPeriod.unit == .year
                                    ? accentColor.opacity(0.2) : Color.white.opacity(0.05)
                                )
                                .cornerRadius(12)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(
                                            product.subscription?.subscriptionPeriod.unit == .year
                                            ? accentColor : Color.clear, lineWidth: 2
                                        )
                                )
                            }
                            .disabled(purchasing)
                        }
                    }

                    // Lifetime card
                    if let lifetime = products.first(where: { $0.id == lifetimeId }) {
                        Button {
                            Task { await purchase(lifetime) }
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack(spacing: 6) {
                                        Text("Lifetime Pro")
                                            .font(.headline)
                                            .foregroundColor(.white)
                                        Text("One-Time")
                                            .font(.caption2.weight(.semibold))
                                            .foregroundColor(Theme.emerald)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(Theme.emerald.opacity(0.15))
                                            .clipShape(Capsule())
                                    }
                                    Text("Own it forever")
                                        .font(.caption)
                                        .foregroundColor(Theme.emerald)
                                }
                                Spacer()
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text(lifetime.displayPrice)
                                        .font(.title3.bold())
                                        .foregroundColor(.white)
                                    Text("one time")
                                        .font(.caption2)
                                        .foregroundColor(Theme.zinc400)
                                }
                            }
                            .padding()
                            .background(Theme.zinc800)
                            .cornerRadius(12)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Theme.emerald, lineWidth: 1.5)
                            )
                        }
                        .disabled(purchasing)
                    }

                    if purchasing {
                        ProgressView()
                            .tint(accentColor)
                    }
                    
                    if let error {
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                    
                    // Restore
                    Button("Restore Purchases") {
                        Task { await restorePurchases() }
                    }
                    .font(.footnote)
                    .foregroundColor(.gray)
                    
                    // Legal
                    Text("Payment is charged to your Apple ID. Subscription auto-renews unless cancelled 24 hours before the end of the current period.")
                        .font(.caption2)
                        .foregroundColor(.gray.opacity(0.6))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .padding()
            }
            .background(Color(uiColor: UIColor(red: 0.09, green: 0.09, blue: 0.11, alpha: 1)))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") { dismiss() }
                        .foregroundColor(.gray)
                }
            }
        }
        .task { await loadProducts() }
    }
    
    private func loadProducts() async {
        do {
            products = try await Product.products(for: [monthlyId, annualId, lifetimeId])
        } catch {
            self.error = "Could not load products"
        }
    }
    
    private func purchase(_ product: Product) async {
        purchasing = true
        error = nil
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                switch verification {
                case .verified(_):
                    dismiss()
                case .unverified:
                    self.error = "Purchase could not be verified"
                }
            case .userCancelled:
                break
            case .pending:
                self.error = "Purchase pending approval"
            @unknown default:
                break
            }
        } catch {
            self.error = error.localizedDescription
        }
        purchasing = false
    }
    
    private func restorePurchases() async {
        try? await AppStore.sync()
    }
}
