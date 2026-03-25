import SwiftUI
import Charts

struct DashboardView: View {
    @EnvironmentObject private var engine: AnalysisEngine

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    headerStats
                    tokenTrendChart
                    recentAnalyses
                    templateGrid
                }
                .padding()
            }
            .background(Theme.background)
            .navigationTitle("ContextKit")
        }
    }

    // MARK: - Header Stats

    private var headerStats: some View {
        HStack(spacing: 12) {
            StatCard(
                label: "Analyses",
                value: "\(engine.analysisHistory.count)",
                valueColor: Theme.cyan
            )
            StatCard(
                label: "Avg Savings",
                value: avgSavings,
                valueColor: Theme.emerald
            )
            StatCard(
                label: "Files Packed",
                value: "\(totalPacked)",
                valueColor: .white
            )
        }
    }

    private var avgSavings: String {
        let analyses = engine.analysisHistory
        guard !analyses.isEmpty else { return "0%" }
        let avg = analyses.reduce(0.0) { $0 + $1.savings } / Double(analyses.count)
        return String(format: "%.0f%%", avg)
    }

    private var totalPacked: Int {
        engine.analysisHistory.reduce(0) { $0 + $1.packedFiles }
    }

    // MARK: - Token Trend Chart

    private var tokenTrendChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Token Usage Trend")
                .font(.headline)
                .foregroundStyle(.white)

            Chart(MockData.trendData) { point in
                LineMark(
                    x: .value("Date", point.date),
                    y: .value("Tokens", point.tokens)
                )
                .foregroundStyle(Theme.cyan)
                .interpolationMethod(.catmullRom)

                AreaMark(
                    x: .value("Date", point.date),
                    y: .value("Tokens", point.tokens)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [Theme.cyan.opacity(0.3), Theme.cyan.opacity(0.0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .interpolationMethod(.catmullRom)
            }
            .chartYAxis {
                AxisMarks(position: .leading) { _ in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                        .foregroundStyle(Theme.zinc800)
                    AxisValueLabel()
                        .foregroundStyle(Theme.zinc400)
                }
            }
            .chartXAxis {
                AxisMarks { _ in
                    AxisValueLabel()
                        .foregroundStyle(Theme.zinc400)
                }
            }
            .frame(height: 180)
        }
        .padding()
        .background(Theme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Theme.cardBorder, lineWidth: 1)
        )
    }

    // MARK: - Recent Analyses

    private var recentAnalyses: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Analyses")
                .font(.headline)
                .foregroundStyle(.white)

            ForEach(engine.analysisHistory.prefix(5)) { analysis in
                AnalysisRow(analysis: analysis)
            }
        }
    }

    // MARK: - Templates

    private var templateGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Pack Templates")
                .font(.headline)
                .foregroundStyle(.white)

            ForEach(MockData.templates) { template in
                TemplateRow(template: template)
            }
        }
    }
}

// MARK: - Subviews

private struct StatCard: View {
    let label: String
    let value: String
    var valueColor: Color = .white

    var body: some View {
        VStack(spacing: 6) {
            Text(label)
                .font(.caption)
                .foregroundStyle(Theme.zinc400)
            Text(value)
                .font(.title2.weight(.bold).monospacedDigit())
                .foregroundStyle(valueColor)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Theme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Theme.cardBorder, lineWidth: 1)
        )
    }
}

private struct AnalysisRow: View {
    let analysis: CodebaseAnalysis

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(analysis.name)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white)
                Text("\(analysis.packedFiles)/\(analysis.totalFiles) files packed")
                    .font(.caption)
                    .foregroundStyle(Theme.zinc400)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(AnalysisEngine.formatTokens(analysis.packedTokens))
                    .font(.subheadline.weight(.semibold).monospacedDigit())
                    .foregroundStyle(Theme.cyan)
                Text(String(format: "-%.0f%%", analysis.savings))
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Theme.emerald)
            }
        }
        .padding(12)
        .background(Theme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Theme.cardBorder, lineWidth: 1)
        )
    }
}

private struct TemplateRow: View {
    let template: PackTemplate

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: template.icon)
                .font(.title3)
                .foregroundStyle(Theme.cyan)
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 2) {
                Text(template.name)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white)
                Text("\(AnalysisEngine.formatTokens(template.budget)) budget \u{2022} \(template.strategy.label)")
                    .font(.caption)
                    .foregroundStyle(Theme.zinc400)
            }

            Spacer()

            Text(template.language)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(Theme.cyan)
                .padding(.horizontal, 8)
                .padding(.vertical, 3)
                .background(Theme.cyan.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 6))
        }
        .padding(12)
        .background(Theme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Theme.cardBorder, lineWidth: 1)
        )
    }
}
