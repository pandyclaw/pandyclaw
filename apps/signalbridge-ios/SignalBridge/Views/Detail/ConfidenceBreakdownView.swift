import SwiftUI

struct ConfidenceBreakdownView: View {
    let breakdown: ConfidenceBreakdown

    var body: some View {
        VStack(spacing: 12) {
            // Stacked horizontal bar
            GeometryReader { geo in
                HStack(spacing: 0) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Theme.low)
                        .frame(width: geo.size.width * CGFloat(breakdown.predictionMarket) / 100)

                    RoundedRectangle(cornerRadius: 4)
                        .fill(Theme.emerald)
                        .frame(width: geo.size.width * CGFloat(breakdown.technical) / 100)
                }
            }
            .frame(height: 12)
            .clipShape(RoundedRectangle(cornerRadius: 4))

            // Labels
            HStack {
                HStack(spacing: 6) {
                    Circle().fill(Theme.low).frame(width: 8, height: 8)
                    Text("Prediction Market")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.zinc400)
                    Text("\(breakdown.predictionMarket)%")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                }

                Spacer()

                HStack(spacing: 6) {
                    Circle().fill(Theme.emerald).frame(width: 8, height: 8)
                    Text("Technical")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.zinc400)
                    Text("\(breakdown.technical)%")
                        .font(.system(size: 12, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                }
            }
        }
    }
}
