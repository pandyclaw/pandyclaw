import SwiftUI

struct ProGate: ViewModifier {
    let featureName: String
    let isLocked: Bool
    @State private var showPaywall = false

    func body(content: Content) -> some View {
        content
            .overlay(isLocked ? lockedOverlay : nil)
    }

    @ViewBuilder
    private var lockedOverlay: some View {
        ZStack {
            Color.black.opacity(0.65)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            VStack(spacing: 8) {
                Image(systemName: "lock.fill")
                    .font(.title2)
                    .foregroundStyle(.white)
                Text("Pro Feature")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.white)
                Text(featureName)
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
            }
            .padding(12)
        }
        .onTapGesture { showPaywall = true }
        .sheet(isPresented: $showPaywall) { PaywallView() }
    }
}

extension View {
    func proGate(_ featureName: String, isLocked: Bool) -> some View {
        modifier(ProGate(featureName: featureName, isLocked: isLocked))
    }
}

struct UsageIndicator: View {
    let feature: String
    let limit: Int
    let isPro: Bool
    let icon: String

    private var remaining: Int {
        UsageLimits.shared.remaining(feature, limit: limit, isPro: isPro)
    }

    var body: some View {
        if !isPro {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.caption2)
                Text(remaining == 0 ? "Limit reached" : "\(remaining) of \(limit) remaining today")
                    .font(.caption2)
            }
            .foregroundStyle(remaining == 0 ? .red : .secondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(.ultraThinMaterial, in: Capsule())
        }
    }
}
