import SwiftUI

struct BudgetSlider: View {
    @Environment(PlaygroundState.self) private var state

    var body: some View {
        @Bindable var state = state

        VStack(alignment: .leading, spacing: 12) {
            HStack {
                SectionHeader(title: "Token Budget", icon: "gauge.with.needle.fill")
                Spacer()
                Text(formatBudget(state.tokenBudget))
                    .font(.subheadline.weight(.semibold).monospacedDigit())
                    .foregroundStyle(Theme.zinc200)
            }

            Slider(value: $state.tokenBudget, in: 4000...200000, step: 4000)
                .tint(Theme.emerald)

            HStack {
                Text("4K")
                    .font(.caption2)
                    .foregroundStyle(Theme.zinc600)
                Spacer()
                Text("200K")
                    .font(.caption2)
                    .foregroundStyle(Theme.zinc600)
            }

            // Progress bar
            VStack(alignment: .leading, spacing: 6) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(Theme.zinc800)
                            .frame(height: 8)

                        RoundedRectangle(cornerRadius: 4)
                            .fill(Theme.budgetColor(ratio: state.budgetRatio))
                            .frame(width: min(geo.size.width * state.budgetRatio, geo.size.width), height: 8)
                    }
                }
                .frame(height: 8)

                HStack {
                    Text("\(formatBudget(Double(state.optimizedTokenCount))) used")
                        .font(.caption)
                        .foregroundStyle(Theme.budgetColor(ratio: state.budgetRatio))
                    Spacer()
                    if state.isOverBudget {
                        Label("Over budget!", systemImage: "exclamationmark.triangle.fill")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Theme.danger)
                    } else {
                        Text("\(Int(state.budgetRatio * 100))%")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(Theme.zinc500)
                    }
                }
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

    private func formatBudget(_ value: Double) -> String {
        if value >= 1000 {
            return String(format: "%.0fK", value / 1000.0)
        }
        return "\(Int(value))"
    }
}
