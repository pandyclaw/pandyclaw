import SwiftUI

struct WatchlistView: View {
    @Environment(SignalStore.self) private var store
    @Environment(WatchlistStore.self) private var watchlist
    @Environment(AuthViewModel.self) private var auth
    @State private var alertSheetSignal: Signal? = nil

    var body: some View {
        NavigationStack {
            Group {
                let watched = watchlist.watchedSignals(from: store.signals)

                if !auth.isPro {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .font(.caption2)
                        Text("\(min(watchlist.watchedIds.count, 3)) of 3 free slots used")
                            .font(.caption2)
                    }
                    .foregroundStyle(watchlist.watchedIds.count >= 3 ? .red : .secondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(.ultraThinMaterial, in: Capsule())
                    .padding(.top, 8)
                }

                if watched.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(watched) { signal in
                            NavigationLink(value: signal.id) {
                                watchlistRow(signal)
                            }
                            .listRowBackground(Theme.cardBackground)
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    let generator = UIImpactFeedbackGenerator(style: .medium)
                                    generator.impactOccurred()
                                    watchlist.toggle(signal.id)
                                } label: {
                                    Label("Remove", systemImage: "star.slash")
                                }
                            }
                            .swipeActions(edge: .leading) {
                                Button {
                                    alertSheetSignal = signal
                                } label: {
                                    Label("Alerts", systemImage: "bell")
                                }
                                .tint(Theme.emerald)
                            }
                        }
                    }
                    .listStyle(.plain)
                    .refreshable {
                        // Pull-to-refresh: re-evaluate watchlist from current signals
                        try? await Task.sleep(for: .milliseconds(400))
                    }
                }
            }
            .background(Theme.background)
            .navigationTitle("Watchlist")
            .navigationDestination(for: String.self) { id in
                if let signal = store.signal(for: id) {
                    SignalDetailView(signal: signal)
                }
            }
            .sheet(item: $alertSheetSignal) { signal in
                AlertConfigSheet(
                    signal: signal,
                    config: watchlist.alertConfigs[signal.id] ?? AlertConfig(signalId: signal.id)
                )
            }
        }
    }

    private func watchlistRow(_ signal: Signal) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(signal.stock.ticker)
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundStyle(.white)
                    SignalTypeBadge(type: signal.type)
                }
                Text(signal.title)
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.zinc400)
                    .lineLimit(1)
            }

            Spacer()

            if let config = watchlist.alertConfigs[signal.id], config.enabled {
                Image(systemName: "bell.fill")
                    .font(.system(size: 10))
                    .foregroundStyle(Theme.emerald)
                    .accessibilityLabel("Alerts enabled")
            }

            StrengthGauge(value: signal.strength, label: "STR", size: 36)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "star")
                .font(.system(size: 40))
                .foregroundStyle(Theme.zinc600)
                .accessibilityHidden(true)
            Text("No signals watched")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(Theme.zinc400)
            Text("Tap the star on any signal to add it here")
                .font(.system(size: 12))
                .foregroundStyle(Theme.zinc500)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
