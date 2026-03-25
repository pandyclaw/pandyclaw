import SwiftUI
import Charts

// MARK: - Bar Chart

struct BarChartView: View {
    let data: [ChartDataPoint]
    let accentColor: Color

    var body: some View {
        Chart(data) { point in
            BarMark(
                x: .value("Label", point.label),
                y: .value("Value", point.value)
            )
            .foregroundStyle(
                point.color != nil
                    ? Color(hex: point.color!)
                    : accentColor
            )
            .cornerRadius(4)
        }
        .chartXAxis {
            AxisMarks { _ in
                AxisValueLabel()
                    .foregroundStyle(Color(hex: "#71717a"))
                    .font(.system(size: 9))
            }
        }
        .chartYAxis {
            AxisMarks { _ in
                AxisValueLabel()
                    .foregroundStyle(Color(hex: "#52525b"))
                    .font(.system(size: 9))
                AxisGridLine()
                    .foregroundStyle(Color.white.opacity(0.05))
            }
        }
    }
}

// MARK: - Area Chart

struct AreaChartView: View {
    let data: [ChartDataPoint]
    let accentColor: Color

    var body: some View {
        Chart(data) { point in
            AreaMark(
                x: .value("Label", point.label),
                y: .value("Value", point.value)
            )
            .foregroundStyle(
                LinearGradient(
                    colors: [accentColor.opacity(0.4), accentColor.opacity(0.05)],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )

            LineMark(
                x: .value("Label", point.label),
                y: .value("Value", point.value)
            )
            .foregroundStyle(accentColor)
            .lineStyle(StrokeStyle(lineWidth: 2))
        }
        .chartXAxis {
            AxisMarks { _ in
                AxisValueLabel()
                    .foregroundStyle(Color(hex: "#71717a"))
                    .font(.system(size: 9))
            }
        }
        .chartYAxis {
            AxisMarks { _ in
                AxisValueLabel()
                    .foregroundStyle(Color(hex: "#52525b"))
                    .font(.system(size: 9))
                AxisGridLine()
                    .foregroundStyle(Color.white.opacity(0.05))
            }
        }
    }
}

// MARK: - Line Chart

struct LineChartView: View {
    let data: [ChartDataPoint]
    let accentColor: Color

    var body: some View {
        Chart(data) { point in
            LineMark(
                x: .value("Label", point.label),
                y: .value("Value", point.value)
            )
            .foregroundStyle(accentColor)
            .lineStyle(StrokeStyle(lineWidth: 2))

            PointMark(
                x: .value("Label", point.label),
                y: .value("Value", point.value)
            )
            .foregroundStyle(accentColor)
            .symbolSize(20)
        }
        .chartXAxis {
            AxisMarks { _ in
                AxisValueLabel()
                    .foregroundStyle(Color(hex: "#71717a"))
                    .font(.system(size: 9))
            }
        }
        .chartYAxis {
            AxisMarks { _ in
                AxisValueLabel()
                    .foregroundStyle(Color(hex: "#52525b"))
                    .font(.system(size: 9))
                AxisGridLine()
                    .foregroundStyle(Color.white.opacity(0.05))
            }
        }
    }
}

// MARK: - Donut Chart

struct DonutChartView: View {
    let data: [ChartDataPoint]
    let accentColor: Color

    var body: some View {
        Chart(data) { point in
            SectorMark(
                angle: .value("Value", point.value),
                innerRadius: .ratio(0.6),
                angularInset: 2
            )
            .foregroundStyle(
                point.color != nil
                    ? Color(hex: point.color!)
                    : accentColor.opacity(0.5 + Double(data.firstIndex(where: { $0.label == point.label }) ?? 0) * 0.1)
            )
            .cornerRadius(4)
        }
        .chartBackground { _ in
            VStack(spacing: 2) {
                let total = data.reduce(0) { $0 + $1.value }
                Text("$\(total / 1_000_000_000, specifier: "%.1f")B")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                Text("Total")
                    .font(.system(size: 10))
                    .foregroundStyle(Color(hex: "#71717a"))
            }
        }
        .chartLegend(position: .bottom, spacing: 8) {
            HStack(spacing: 12) {
                ForEach(data.prefix(4)) { point in
                    HStack(spacing: 4) {
                        Circle()
                            .fill(point.color != nil ? Color(hex: point.color!) : accentColor)
                            .frame(width: 6, height: 6)
                        Text(point.label)
                            .font(.system(size: 8))
                            .foregroundStyle(Color(hex: "#a1a1aa"))
                    }
                }
            }
        }
    }
}
