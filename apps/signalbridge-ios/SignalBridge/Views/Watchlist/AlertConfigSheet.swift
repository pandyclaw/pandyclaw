import SwiftUI

struct AlertConfigSheet: View {
    let signal: Signal
    @State var config: AlertConfig
    @Environment(WatchlistStore.self) private var watchlist
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Toggle("Enable Alerts", isOn: $config.enabled)
                        .tint(Theme.emerald)
                } header: {
                    Text(signal.stock.ticker)
                }

                Section("Convergence") {
                    Toggle("Alert when prediction + technical agree", isOn: $config.convergenceAlert)
                        .tint(Theme.emerald)
                }

                Section("Price Threshold") {
                    HStack {
                        Text("Alert above")
                            .foregroundStyle(Theme.zinc400)
                        Spacer()
                        TextField(
                            "e.g. \(String(format: "%.0f", signal.stock.price * 1.05))",
                            value: $config.priceThreshold,
                            format: .number
                        )
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                    }
                }

                Section("Odds Threshold") {
                    HStack {
                        Text("Alert above")
                            .foregroundStyle(Theme.zinc400)
                        Spacer()
                        TextField(
                            "e.g. 75",
                            value: $config.oddsThreshold,
                            format: .number
                        )
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 80)
                        Text("%")
                            .foregroundStyle(Theme.zinc500)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Alert Config")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Theme.zinc400)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        let generator = UINotificationFeedbackGenerator()
                        generator.notificationOccurred(.success)
                        watchlist.updateAlert(for: signal.id, config: config)
                        dismiss()
                    }
                    .foregroundStyle(Theme.emerald)
                    .fontWeight(.semibold)
                    .accessibilityLabel("Save alert configuration")
                }
            }
        }
        .presentationDetents([.medium])
    }
}
