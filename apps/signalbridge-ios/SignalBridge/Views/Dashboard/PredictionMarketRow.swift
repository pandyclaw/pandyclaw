import SwiftUI

struct PredictionMarketRow: View {
    let signal: Signal

    private var pm: PredictionMarket { signal.predictionMarket }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                SignalTypeBadge(type: signal.type)
                Spacer()
                TrendIndicator(trend: pm.trend)
            }

            Text(pm.question)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(.white)
                .lineLimit(2)
                .multilineTextAlignment(.leading)

            HStack(spacing: 14) {
                VStack(spacing: 2) {
                    Text("YES")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(Theme.zinc500)
                    Text("\(pm.yesOdds)%")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.emerald)
                }

                VStack(spacing: 2) {
                    Text("NO")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(Theme.zinc500)
                    Text("\(pm.noOdds)%")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.critical)
                }

                Spacer()
            }

            HStack {
                Text(pm.source)
                    .font(.system(size: 10))
                    .foregroundStyle(Theme.zinc500)
                Spacer()
                Text(pm.formattedVolume)
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundStyle(Theme.zinc400)
            }
        }
        .padding(12)
        .frame(width: 220)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Theme.cardBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Theme.cardBorder, lineWidth: 1)
                )
        )
    }
}
