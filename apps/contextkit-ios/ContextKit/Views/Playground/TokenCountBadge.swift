import SwiftUI

struct TokenCountBadge: View {
    @Environment(PlaygroundState.self) private var state

    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Raw Tokens")
                    .font(.caption)
                    .foregroundStyle(Theme.zinc500)
                Text(formatNumber(state.rawTokenCount))
                    .font(.title2.weight(.bold).monospacedDigit())
                    .foregroundStyle(Theme.zinc100)
            }

            Divider()
                .frame(height: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text("Optimized")
                    .font(.caption)
                    .foregroundStyle(Theme.zinc500)
                Text(formatNumber(state.optimizedTokenCount))
                    .font(.title2.weight(.bold).monospacedDigit())
                    .foregroundStyle(Theme.budgetColor(ratio: state.budgetRatio))
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text("Savings")
                    .font(.caption)
                    .foregroundStyle(Theme.zinc500)
                let savings = state.rawTokenCount > 0
                    ? Int((1.0 - state.strategy.estimatedReduction) * 100)
                    : 0
                Text("\(savings)%")
                    .font(.title2.weight(.bold).monospacedDigit())
                    .foregroundStyle(Theme.emerald)
            }
        }
        .padding(16)
        .background(Theme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Theme.cardBorder, lineWidth: 1)
        )
    }

    private func formatNumber(_ n: Int) -> String {
        if n >= 1000 {
            return String(format: "%.1fK", Double(n) / 1000.0)
        }
        return "\(n)"
    }
}
