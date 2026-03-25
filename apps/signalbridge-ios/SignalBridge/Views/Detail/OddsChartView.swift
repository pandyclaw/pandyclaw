import SwiftUI
import Charts

struct OddsChartView: View {
    let data: [OddsPoint]

    private var priceRange: ClosedRange<Double> {
        let prices = data.map(\.price)
        let min = (prices.min() ?? 0) * 0.98
        let max = (prices.max() ?? 100) * 1.02
        return min...max
    }

    var body: some View {
        Chart {
            ForEach(data) { point in
                // Odds area + line
                AreaMark(
                    x: .value("Date", point.date),
                    y: .value("Odds", point.odds),
                    series: .value("Series", "Odds")
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [Theme.emerald.opacity(0.3), Theme.emerald.opacity(0.02)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

                LineMark(
                    x: .value("Date", point.date),
                    y: .value("Odds", point.odds),
                    series: .value("Series", "Odds")
                )
                .foregroundStyle(Theme.emerald)
                .lineStyle(StrokeStyle(lineWidth: 2))

                // Price line (normalized to odds scale)
                LineMark(
                    x: .value("Date", point.date),
                    y: .value("Odds", normalizedPrice(point.price)),
                    series: .value("Series", "Price")
                )
                .foregroundStyle(Theme.low)
                .lineStyle(StrokeStyle(lineWidth: 2, dash: [5, 3]))
            }
        }
        .chartXAxis {
            AxisMarks(values: .stride(by: .day, count: 7)) { _ in
                AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                    .foregroundStyle(Color(red: 0.44, green: 0.44, blue: 0.48))
                    .font(.system(size: 9))
                AxisGridLine()
                    .foregroundStyle(Color.white.opacity(0.05))
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading, values: .stride(by: 20)) { value in
                AxisValueLabel {
                    if let v = value.as(Double.self) {
                        Text("\(Int(v))%")
                            .font(.system(size: 9))
                            .foregroundStyle(Color(red: 0.32, green: 0.32, blue: 0.36))
                    }
                }
                AxisGridLine()
                    .foregroundStyle(Color.white.opacity(0.05))
            }
            AxisMarks(position: .trailing, values: .automatic(desiredCount: 4)) { value in
                AxisValueLabel {
                    if let v = value.as(Double.self) {
                        Text("$\(denormalizedPrice(v), specifier: "%.0f")")
                            .font(.system(size: 9))
                            .foregroundStyle(Theme.low.opacity(0.7))
                    }
                }
            }
        }
        .chartYScale(domain: 0...100)
        .chartLegend(position: .bottom, spacing: 8) {
            HStack(spacing: 16) {
                HStack(spacing: 4) {
                    Circle().fill(Theme.emerald).frame(width: 6, height: 6)
                    Text("Odds")
                        .font(.system(size: 10))
                        .foregroundStyle(Theme.zinc400)
                }
                HStack(spacing: 4) {
                    RoundedRectangle(cornerRadius: 1)
                        .fill(Theme.low)
                        .frame(width: 12, height: 2)
                    Text("Price")
                        .font(.system(size: 10))
                        .foregroundStyle(Theme.zinc400)
                }
            }
        }
    }

    private func normalizedPrice(_ price: Double) -> Double {
        let range = priceRange
        guard range.upperBound != range.lowerBound else { return 50 }
        return ((price - range.lowerBound) / (range.upperBound - range.lowerBound)) * 100
    }

    private func denormalizedPrice(_ normalized: Double) -> Double {
        let range = priceRange
        return range.lowerBound + (normalized / 100) * (range.upperBound - range.lowerBound)
    }
}
