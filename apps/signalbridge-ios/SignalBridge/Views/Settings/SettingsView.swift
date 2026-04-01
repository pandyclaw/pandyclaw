import AuthenticationServices
import SwiftUI

struct SettingsView: View {
    @Environment(AuthViewModel.self) private var auth
    @AppStorage("polymarketEnabled") private var polymarketEnabled = true
    @AppStorage("kalshiEnabled") private var kalshiEnabled = true
    @AppStorage("convergenceAlerts") private var convergenceAlerts = true
    @AppStorage("priceAlerts") private var priceAlerts = true
    @State private var showPaywall = false
    @State private var showDeleteConfirmation = false

    var body: some View {
        NavigationStack {
            List {
                // Account
                accountSection

                // Preferences
                Section("Data Sources") {
                    Toggle(isOn: $polymarketEnabled) {
                        Label {
                            Text("Polymarket")
                                .foregroundStyle(Theme.textPrimary)
                        } icon: {
                            Image(systemName: "globe")
                                .foregroundStyle(Theme.emerald)
                        }
                    }
                    .tint(Theme.emerald)

                    Toggle(isOn: $kalshiEnabled) {
                        Label {
                            Text("Kalshi")
                                .foregroundStyle(Theme.textPrimary)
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
                                .foregroundStyle(Theme.textPrimary)
                        } icon: {
                            Image(systemName: "arrow.triangle.merge")
                                .foregroundStyle(Theme.emerald)
                        }
                    }
                    .tint(Theme.emerald)

                    Toggle(isOn: $priceAlerts) {
                        Label {
                            Text("Price Alerts")
                                .foregroundStyle(Theme.textPrimary)
                        } icon: {
                            Image(systemName: "bell.badge")
                                .foregroundStyle(Theme.medium)
                        }
                    }
                    .tint(Theme.emerald)
                }

                // Pro
                Section("Pro") {
                    if auth.isPro {
                        Link(destination: URL(string: "https://apps.apple.com/account/subscriptions")!) {
                            HStack {
                                Label("Manage Subscription", systemImage: "creditcard")
                                    .foregroundStyle(Theme.textPrimary)
                                Spacer()
                                Image(systemName: "arrow.up.right")
                                    .font(.caption2)
                                    .foregroundStyle(Theme.zinc400)
                            }
                        }
                    } else {
                        Button {
                            showPaywall = true
                        } label: {
                            Label {
                                Text("Go Pro")
                                    .foregroundStyle(Theme.textPrimary)
                            } icon: {
                                Image(systemName: "crown.fill")
                                    .foregroundStyle(Theme.emerald)
                            }
                        }
                    }
                }

                // About
                Section("About") {
                    HStack {
                        Text("Version")
                            .foregroundStyle(Theme.textPrimary)
                        Spacer()
                        Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                            .foregroundStyle(Theme.zinc500)
                    }

                    HStack {
                        Text("Build")
                            .foregroundStyle(Theme.textPrimary)
                        Spacer()
                        Text(Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1")
                            .foregroundStyle(Theme.zinc500)
                    }

                    Link(destination: URL(string: "https://apps.apple.com/app/id6740595472?action=write-review")!) {
                        HStack {
                            Label("Rate App", systemImage: "star.fill")
                                .foregroundStyle(Theme.textPrimary)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundStyle(Theme.zinc400)
                        }
                    }

                    NavigationLink {
                        SupportView()
                    } label: {
                        Label("Contact Support", systemImage: "envelope")
                    }
                }

                // Legal
                Section("Legal") {
                    Link(destination: URL(string: "https://pandyclaw.com/privacy")!) {
                        HStack {
                            Label("Privacy Policy", systemImage: "hand.raised.fill")
                                .foregroundStyle(Theme.textPrimary)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundStyle(Theme.zinc400)
                        }
                    }

                    Link(destination: URL(string: "https://pandyclaw.com/terms")!) {
                        HStack {
                            Label("Terms of Service", systemImage: "doc.text.fill")
                                .foregroundStyle(Theme.textPrimary)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundStyle(Theme.zinc400)
                        }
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
                                .foregroundStyle(Theme.textPrimary)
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

                Button(role: .destructive) {
                    showDeleteConfirmation = true
                } label: {
                    Label {
                        Text("Delete Account")
                    } icon: {
                        Image(systemName: "trash")
                    }
                }
                .alert("Delete Account", isPresented: $showDeleteConfirmation) {
                    Button("Cancel", role: .cancel) {}
                    Button("Delete Account", role: .destructive) {
                        if let url = URL(string: "https://signalbridge.pandyclaw.com/account/delete") {
                            UIApplication.shared.open(url)
                        }
                    }
                } message: {
                    Text("This will permanently delete your account and all associated data. This action cannot be undone.")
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
