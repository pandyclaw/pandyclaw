import SwiftUI

struct DashboardView: View {
    @Environment(SignalStore.self) private var store
    @Environment(AuthViewModel.self) private var auth
    @State private var selectedFilter: SignalType? = nil

    var body: some View {
        @Bindable var store = store

        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Convergence alerts
                    let alerts = ConvergenceEngine.activeAlerts(store.signals)
                    if !alerts.isEmpty {
                        ConvergenceAlertBanner(signals: alerts)
                            .proGate("Convergence Alerts", isLocked: !auth.isPro)
                    }

                    // Filter chips
                    filterChips

                    // Prediction Markets section
                    VStack(alignment: .leading, spacing: 10) {
                        Label("Prediction Markets", systemImage: "chart.pie.fill")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Theme.zinc300)
                            .padding(.horizontal)

                        ScrollView(.horizontal, showsIndicators: false) {
                            LazyHStack(spacing: 12) {
                                ForEach(store.predictionSignals) { signal in
                                    NavigationLink(value: signal.id) {
                                        PredictionMarketRow(signal: signal)
                                            .overlay(alignment: .topTrailing) {
                                                if !auth.isPro {
                                                    Text("Delayed 15 min")
                                                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                                                        .foregroundStyle(Theme.zinc400)
                                                        .padding(.horizontal, 6)
                                                        .padding(.vertical, 2)
                                                        .background(Theme.zinc800.opacity(0.9), in: Capsule())
                                                        .padding(6)
                                                }
                                            }
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal)
                        }
                    }

                    // Stock Signals section
                    VStack(alignment: .leading, spacing: 10) {
                        Label("Stock Signals", systemImage: "waveform.path.ecg")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Theme.zinc300)
                            .padding(.horizontal)

                        LazyVStack(spacing: 8) {
                            ForEach(store.stockSignals) { signal in
                                NavigationLink(value: signal.id) {
                                    StockSignalRow(signal: signal)
                                        .overlay(alignment: .topTrailing) {
                                            if !auth.isPro {
                                                Text("Delayed 15 min")
                                                    .font(.system(size: 8, weight: .bold, design: .monospaced))
                                                    .foregroundStyle(Theme.zinc400)
                                                    .padding(.horizontal, 6)
                                                    .padding(.vertical, 2)
                                                    .background(Theme.zinc800.opacity(0.9), in: Capsule())
                                                    .padding(6)
                                            }
                                        }
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .background(Theme.background)
            .dismissKeyboardOnTap()
            .navigationTitle("SignalBridge")
            .navigationDestination(for: String.self) { id in
                if let signal = store.signal(for: id) {
                    SignalDetailView(signal: signal)
                }
            }
        }
    }

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip("All", isSelected: selectedFilter == nil) {
                    selectedFilter = nil
                    store.filterType = nil
                }
                ForEach(SignalType.allCases) { type in
                    filterChip(type.label, isSelected: selectedFilter == type) {
                        selectedFilter = type
                        store.filterType = type
                    }
                }
            }
            .padding(.horizontal)
        }
    }

    private func filterChip(_ label: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(isSelected ? .white : Theme.zinc400)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Theme.emerald.opacity(0.3) : Theme.zinc800.opacity(0.5))
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .stroke(isSelected ? Theme.emerald.opacity(0.5) : Color.clear, lineWidth: 1)
                )
        }
    }
}
