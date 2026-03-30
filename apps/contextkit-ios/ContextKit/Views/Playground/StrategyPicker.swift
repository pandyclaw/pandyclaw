import SwiftUI

struct StrategyPicker: View {
    @Environment(PlaygroundState.self) private var state

    var body: some View {
        @Bindable var state = state

        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Strategy", icon: "slider.horizontal.3")

            Picker("Strategy", selection: $state.strategy) {
                ForEach(OptimizationStrategy.allCases) { strategy in
                    Text(strategy.label).tag(strategy)
                }
            }
            .pickerStyle(.segmented)

            HStack(alignment: .top, spacing: 12) {
                Image(systemName: state.strategy.icon)
                    .font(.title3)
                    .foregroundStyle(Theme.emerald)
                    .frame(width: 24)
                    .accessibilityLabel("Strategy: \(state.strategy.label)")

                Text(state.strategy.description)
                    .font(.subheadline)
                    .foregroundStyle(Theme.zinc400)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }
}
