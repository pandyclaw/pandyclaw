import SwiftUI
import Charts

struct DashboardView: View {
    @Environment(AuthViewModel.self) private var auth
    @StateObject private var engine = ScanEngine()
    @State private var showPaywall = false

    private var avgScore: Int {
        let scans = engine.scanHistory
        guard !scans.isEmpty else { return 0 }
        return scans.reduce(0) { $0 + $1.score } / scans.count
    }

    private var criticalFindings: Int {
        engine.scanHistory.filter { $0.score < 40 }.count
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Quick Stats
                    statsCards

                    // Score Trend Chart
                    trendChart

                    // Recent Scans
                    recentScans
                }
                .padding()
            }
            .background(Theme.background)
            .navigationTitle("Dashboard")
        }
    }

    // MARK: - Stats Cards

    private var statsCards: some View {
        HStack(spacing: 12) {
            StatCard(label: "Total Scans", value: "\(engine.scanHistory.count)")
            StatCard(label: "Avg. Score", value: "\(avgScore)")
            StatCard(label: "Critical", value: "\(criticalFindings)", valueColor: criticalFindings > 0 ? Theme.critical : Theme.emerald)
        }
    }

    // MARK: - Trend Chart

    private var trendChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Score Trend")
                .font(.headline)
                .foregroundStyle(.white)

            Chart(MockData.trendData) { point in
                LineMark(
                    x: .value("Date", point.date),
                    y: .value("Score", point.score)
                )
                .foregroundStyle(Theme.emerald)
                .interpolationMethod(.catmullRom)

                PointMark(
                    x: .value("Date", point.date),
                    y: .value("Score", point.score)
                )
                .foregroundStyle(Theme.emerald)
                .symbolSize(30)

                AreaMark(
                    x: .value("Date", point.date),
                    y: .value("Score", point.score)
                )
                .foregroundStyle(
                    LinearGradient(
                        colors: [Theme.emerald.opacity(0.3), Theme.emerald.opacity(0.0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .interpolationMethod(.catmullRom)
            }
            .chartYScale(domain: 0...100)
            .chartYAxis {
                AxisMarks(values: [0, 25, 50, 75, 100]) { value in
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
            .frame(height: 200)
        }
        .padding()
        .background(Theme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Theme.cardBorder, lineWidth: 1)
        )
    }

    // MARK: - Recent Scans

    private var visibleScans: [ScanResult] {
        if auth.isPro {
            return engine.scanHistory
        }
        return Array(engine.scanHistory.prefix(3))
    }

    private var hasHiddenScans: Bool {
        !auth.isPro && engine.scanHistory.count > 3
    }

    private var recentScans: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Scans")
                .font(.headline)
                .foregroundStyle(.white)

            ForEach(visibleScans) { scan in
                NavigationLink(destination: ResultsDetailView(result: scan)) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(scan.url)
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(.white)
                                .lineLimit(1)
                                .truncationMode(.middle)

                            Text(scan.scannedAt, style: .date)
                                .font(.caption)
                                .foregroundStyle(Theme.zinc500)
                        }

                        Spacer()

                        Text("\(scan.score)/100")
                            .font(.subheadline.monospacedDigit())
                            .foregroundStyle(Theme.zinc300)

                        Text(scan.grade)
                            .font(.title2.weight(.black))
                            .foregroundStyle(Theme.gradeColor(scan.grade))
                            .frame(width: 30)
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 16)
                }
            }

            // Locked row for free users
            if hasHiddenScans {
                Button {
                    showPaywall = true
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: "lock.fill")
                            .foregroundStyle(Theme.zinc400)
                        Text("View full scan history — Pro")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(Theme.zinc400)
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption)
                            .foregroundStyle(Theme.zinc600)
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 16)
                }
                .sheet(isPresented: $showPaywall) { PaywallView() }
            }
        }
        .padding()
        .background(Theme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Theme.cardBorder, lineWidth: 1)
        )
    }
}

// MARK: - Stat Card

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
                .font(.title.weight(.bold).monospacedDigit())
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

#Preview {
    DashboardView()
        .environment(AuthViewModel())
        .preferredColorScheme(.dark)
}
