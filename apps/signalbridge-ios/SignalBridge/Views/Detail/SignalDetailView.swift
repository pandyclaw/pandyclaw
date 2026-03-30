import SwiftUI

struct SignalDetailView: View {
    let signal: Signal
    @Environment(WatchlistStore.self) private var watchlist
    @Environment(SignalStore.self) private var store
    @Environment(AuthViewModel.self) private var auth
    @State private var showPaywall = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header
                headerSection

                // Charts
                VStack(alignment: .leading, spacing: 8) {
                    Text("Odds & Price (30d)")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.zinc300)
                    OddsChartView(data: signal.oddsHistory)
                        .frame(height: 220)
                }
                .padding()
                .background(cardStyle)

                // Confidence breakdown
                VStack(alignment: .leading, spacing: 8) {
                    Text("Confidence Breakdown")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.zinc300)
                    ConfidenceBreakdownView(breakdown: signal.confidenceBreakdown)
                }
                .padding()
                .background(cardStyle)

                // Prediction market card
                predictionCard

                // Stock card
                stockCard

                // Catalysts
                VStack(alignment: .leading, spacing: 8) {
                    Text("Catalysts Timeline")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.zinc300)
                    CatalystTimelineView(catalysts: signal.catalysts)
                }
                .padding()
                .background(cardStyle)

                // Related signals
                if !signal.relatedSignalIds.isEmpty {
                    relatedSection
                }
            }
            .padding()
        }
        .background(Theme.background)
        .navigationTitle(signal.stock.ticker)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    let generator = UIImpactFeedbackGenerator(style: .medium)
                    generator.impactOccurred()
                    if watchlist.isWatched(signal.id) {
                        watchlist.toggle(signal.id)
                    } else if !auth.isPro && watchlist.watchedIds.count >= 3 {
                        showPaywall = true
                    } else {
                        watchlist.toggle(signal.id)
                    }
                } label: {
                    Image(systemName: watchlist.isWatched(signal.id) ? "star.fill" : "star")
                        .foregroundStyle(watchlist.isWatched(signal.id) ? Theme.medium : Theme.zinc400)
                }
                .accessibilityLabel(watchlist.isWatched(signal.id) ? "Remove from watchlist" : "Add to watchlist")
            }
        }
        .sheet(isPresented: $showPaywall) { PaywallView() }
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                SignalTypeBadge(type: signal.type)
                DirectionBadge(direction: signal.direction)
                Spacer()
                Text(signal.sector)
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.zinc400)
            }

            Text(signal.title)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(.white)

            HStack(spacing: 16) {
                StrengthGauge(value: signal.strength, label: "Strength", size: 64)
                StrengthGauge(value: signal.confidence, label: "Confidence", size: 64)

                if signal.isConvergence {
                    VStack(spacing: 4) {
                        Image(systemName: "arrow.triangle.merge")
                            .font(.system(size: 20))
                            .foregroundStyle(Theme.emerald)
                        Text("Converging")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundStyle(Theme.emerald)
                    }
                    .frame(width: 64)
                }

                Spacer()
            }
        }
        .padding()
        .background(cardStyle)
    }

    private var predictionCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Prediction Market", systemImage: "chart.pie.fill")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.zinc300)

            Text(signal.predictionMarket.question)
                .font(.system(size: 13))
                .foregroundStyle(.white)

            HStack(spacing: 20) {
                VStack(spacing: 2) {
                    Text("YES")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(Theme.zinc500)
                    Text("\(signal.predictionMarket.yesOdds)%")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.emerald)
                }
                VStack(spacing: 2) {
                    Text("NO")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(Theme.zinc500)
                    Text("\(signal.predictionMarket.noOdds)%")
                        .font(.system(size: 24, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.critical)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text(signal.predictionMarket.source)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Theme.zinc400)
                    Text(signal.predictionMarket.formattedVolume)
                        .font(.system(size: 12, weight: .medium, design: .monospaced))
                        .foregroundStyle(Theme.zinc300)
                    HStack(spacing: 3) {
                        TrendIndicator(trend: signal.predictionMarket.trend)
                        Text(signal.predictionMarket.trend.rawValue.capitalized)
                            .font(.system(size: 10))
                            .foregroundStyle(Theme.trendColor(signal.predictionMarket.trend))
                    }
                }
            }
        }
        .padding()
        .background(cardStyle)
    }

    private var stockCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Technical Analysis", systemImage: "waveform.path.ecg")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.zinc300)

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(signal.stock.ticker)
                        .font(.system(size: 20, weight: .bold, design: .monospaced))
                        .foregroundStyle(.white)
                    Text(signal.stock.formattedPrice)
                        .font(.system(size: 16, weight: .semibold, design: .monospaced))
                        .foregroundStyle(.white)
                    Text(signal.stock.formattedChange)
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundStyle(signal.stock.change >= 0 ? Theme.emerald : Theme.critical)
                }

                Spacer()

                VStack(spacing: 6) {
                    StrengthGauge(value: signal.stock.technicalScore, label: "Tech", size: 56)
                    Text(signal.stock.signal.label)
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Theme.actionColor(signal.stock.signal))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 3)
                        .background(Theme.actionColor(signal.stock.signal).opacity(0.15))
                        .clipShape(Capsule())
                }
            }
        }
        .padding()
        .background(cardStyle)
    }

    private var relatedSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Related Signals")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.zinc300)

            ForEach(store.relatedSignals(for: signal)) { related in
                NavigationLink(value: related.id) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(related.stock.ticker)
                                .font(.system(size: 13, weight: .bold, design: .monospaced))
                                .foregroundStyle(.white)
                            Text(related.title)
                                .font(.system(size: 11))
                                .foregroundStyle(Theme.zinc400)
                                .lineLimit(1)
                        }
                        Spacer()
                        DirectionBadge(direction: related.direction)
                    }
                    .padding(10)
                    .background(
                        RoundedRectangle(cornerRadius: 8)
                            .fill(Theme.zinc800.opacity(0.3))
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding()
        .background(cardStyle)
    }

    private var cardStyle: some View {
        RoundedRectangle(cornerRadius: 12)
            .fill(Theme.cardBackground)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Theme.cardBorder, lineWidth: 1)
            )
    }
}
