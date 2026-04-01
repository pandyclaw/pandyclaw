import AuthenticationServices
import SwiftUI

struct SettingsView: View {
    @Environment(AuthViewModel.self) private var auth
    @State private var showPaywall = false
    @State private var showDeleteConfirmation = false
    @AppStorage("autoScanHTTPS") private var autoScanHTTPS = true
    @AppStorage("includeInfoFindings") private var includeInfoFindings = true
    @AppStorage("notifyOnCritical") private var notifyOnCritical = true
    @AppStorage("notifyOnComplete") private var notifyOnComplete = false
    @AppStorage("weeklyDigest") private var weeklyDigest = false
    @AppStorage("scanDepth") private var scanDepth = 1 // 0=Quick, 1=Standard, 2=Deep

    private let scanDepthLabels = ["Quick", "Standard", "Deep"]

    var body: some View {
        NavigationStack {
            List {
                // Account
                accountSection

                // Preferences
                Section {
                    Toggle("Default to HTTPS", isOn: $autoScanHTTPS)
                    Toggle("Include Info-level findings", isOn: $includeInfoFindings)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Scan Depth")
                            .foregroundStyle(Theme.textPrimary)
                        Picker("Scan Depth", selection: $scanDepth) {
                            ForEach(0..<scanDepthLabels.count, id: \.self) { i in
                                Text(scanDepthLabels[i]).tag(i)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text("Scan Preferences").foregroundStyle(Theme.textSecondary)
                } footer: {
                    Text("Quick scans check TLS and auth only. Standard runs all 5 checks. Deep includes header analysis and protocol version checks.")
                }

                Section {
                    Toggle("Critical findings alert", isOn: $notifyOnCritical)
                    Toggle("Scan complete notification", isOn: $notifyOnComplete)
                    Toggle("Weekly security digest", isOn: $weeklyDigest)
                } header: {
                    Text("Notifications")
                } footer: {
                    Text("Get notified about important security events.")
                }

                // Pro
                Section {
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
                } header: {
                    Text("Pro")
                }

                // About
                Section {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                            .foregroundStyle(Theme.zinc400)
                    }
                    HStack {
                        Text("Build")
                        Spacer()
                        Text(Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1")
                            .foregroundStyle(Theme.zinc400)
                    }

                    Link(destination: URL(string: "https://apps.apple.com/app/id6740595079?action=write-review")!) {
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
                } header: {
                    Text("About")
                }

                // Legal
                Section {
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
                } header: {
                    Text("Legal")
                }

                // Data
                Section {
                    Button(role: .destructive) {
                        // Would clear scan history
                    } label: {
                        Text("Clear Scan History")
                    }
                } header: {
                    Text("Data")
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Settings")
            .tint(Theme.emerald)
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
                        if let url = URL(string: "https://mcpguard.pandyclaw.com/account/delete") {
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

#Preview {
    SettingsView()
        .environment(AuthViewModel())
        .preferredColorScheme(.dark)
}
