import AuthenticationServices
import SwiftUI

struct SettingsView: View {
    @Environment(AuthViewModel.self) private var auth
    @AppStorage("polymarketEnabled") private var polymarketEnabled = true
    @AppStorage("kalshiEnabled") private var kalshiEnabled = true
    @AppStorage("convergenceAlerts") private var convergenceAlerts = true
    @AppStorage("priceAlerts") private var priceAlerts = true
    @State private var showPaywall = false

    var body: some View {
        NavigationStack {
            Form {
                accountSection

                if auth.isAuthenticated && !auth.isPro {
                    Section {
                        Button {
                            showPaywall = true
                        } label: {
                            Label {
                                Text("Go Pro")
                                    .foregroundStyle(.white)
                            } icon: {
                                Image(systemName: "star.fill")
                                    .foregroundStyle(.yellow)
                            }
                        }
                    }
                }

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

                Section("Help") {
                    NavigationLink {
                        SupportView()
                    } label: {
                        Label("Contact Support", systemImage: "envelope")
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
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }

    @ViewBuilder
    private var accountSection: some View {
        Section("Account") {
            if auth.isAuthenticated {
                HStack {
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Signed In")
                                .foregroundStyle(.white)
                            if let email = auth.userEmail {
                                Text(email)
                                    .font(.caption)
                                    .foregroundStyle(Theme.zinc400)
                            }
                        }
                    } icon: {
                        Image(systemName: "person.crop.circle.fill")
                            .foregroundStyle(Theme.emerald)
                    }
                    Spacer()
                }

                Button(role: .destructive) {
                    Task { await auth.signOut() }
                } label: {
                    Label {
                        Text("Sign Out")
                    } icon: {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                    }
                }
            } else {
                SignInWithAppleButton(.signIn) { request in
                    request.requestedScopes = [.email]
                } onCompletion: { result in
                    auth.handleAppleSignIn(result)
                }
                .signInWithAppleButtonStyle(.white)
                .frame(height: 44)

                if auth.isLoading {
                    HStack {
                        Spacer()
                        ProgressView()
                            .tint(Theme.emerald)
                        Spacer()
                    }
                }

                if let error = auth.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(Theme.critical)
                }
            }
        }
    }
}
