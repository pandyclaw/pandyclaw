import SwiftUI

struct SettingsView: View {
    @AppStorage("polymarketEnabled") private var polymarketEnabled = true
    @AppStorage("kalshiEnabled") private var kalshiEnabled = true
    @AppStorage("convergenceAlerts") private var convergenceAlerts = true
    @AppStorage("priceAlerts") private var priceAlerts = true

    var body: some View {
        NavigationStack {
            Form {
                Section("Data Sources") {
                    Toggle(isOn: $polymarketEnabled) {
                        Label {
                            Text("Polymarket")
                                .foregroundStyle(.white)
                        } icon: {
                            Image(systemName: "globe")
                                .foregroundStyle(Theme.emerald)
                        }
                    }
                    .tint(Theme.emerald)

                    Toggle(isOn: $kalshiEnabled) {
                        Label {
                            Text("Kalshi")
                                .foregroundStyle(.white)
                        } icon: {
                            Image(systemName: "building.columns")
                                .foregroundStyle(Theme.low)
                        }
                    }
                    .tint(Theme.emerald)
                }

                Section("Notifications") {
                    Toggle(isOn: $convergenceAlerts) {
                        Label {
                            Text("Convergence Alerts")
                                .foregroundStyle(.white)
                        } icon: {
                            Image(systemName: "arrow.triangle.merge")
                                .foregroundStyle(Theme.emerald)
                        }
                    }
                    .tint(Theme.emerald)

                    Toggle(isOn: $priceAlerts) {
                        Label {
                            Text("Price Alerts")
                                .foregroundStyle(.white)
                        } icon: {
                            Image(systemName: "bell.badge")
                                .foregroundStyle(Theme.medium)
                        }
                    }
                    .tint(Theme.emerald)
                }

                Section("Display") {
                    HStack {
                        Label {
                            Text("Theme")
                                .foregroundStyle(.white)
                        } icon: {
                            Image(systemName: "paintbrush")
                                .foregroundStyle(Theme.zinc400)
                        }
                        Spacer()
                        Text("Dark")
                            .foregroundStyle(Theme.zinc400)
                    }
                }

                Section("About") {
                    HStack {
                        Text("Version")
                            .foregroundStyle(.white)
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(Theme.zinc500)
                    }

                    HStack {
                        Text("Build")
                            .foregroundStyle(.white)
                        Spacer()
                        Text("1")
                            .foregroundStyle(Theme.zinc500)
                    }

                    HStack {
                        Label {
                            Text("PandyClaw")
                                .foregroundStyle(.white)
                        } icon: {
                            Image(systemName: "link")
                                .foregroundStyle(Theme.emerald)
                        }
                        Spacer()
                        Text("AI Agent Platform")
                            .foregroundStyle(Theme.zinc500)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Settings")
        }
    }
}
