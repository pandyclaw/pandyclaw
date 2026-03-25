import SwiftUI

struct StockSignalRow: View {
    let signal: Signal

    private var stock: StockData { signal.stock }

    var body: some View {
        HStack(spacing: 12) {
            // Ticker + price
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(stock.ticker)
                        .font(.system(size: 15, weight: .bold, design: .monospaced))
                        .foregroundStyle(.white)

                    DirectionBadge(direction: signal.direction)
                }

                Text(signal.title)
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.zinc400)
                    .lineLimit(1)
            }

            Spacer()

            // Price + change
            VStack(alignment: .trailing, spacing: 2) {
                Text(stock.formattedPrice)
                    .font(.system(size: 14, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.white)

                Text(stock.formattedChange)
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(stock.change >= 0 ? Theme.emerald : Theme.critical)
            }

            // Action badge
            Text(stock.signal.label)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(Theme.actionColor(stock.signal))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Theme.actionColor(stock.signal).opacity(0.15))
                .clipShape(Capsule())

            // Strength gauge
            StrengthGauge(value: signal.strength, label: "STR", size: 40)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Theme.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(signal.isConvergence ? Theme.emerald.opacity(0.3) : Theme.cardBorder, lineWidth: 1)
                )
        )
    }
}
