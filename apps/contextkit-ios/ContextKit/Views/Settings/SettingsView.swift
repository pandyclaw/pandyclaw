import AuthenticationServices
import SwiftUI

struct SettingsView: View {
    @Environment(AuthViewModel.self) private var authVM
    @State private var showPaywall = false
    @State private var showDeleteConfirmation = false
    @AppStorage("defaultStrategy") private var defaultStrategy = "smart-pack"
    @AppStorage("defaultTokenBudget") private var defaultTokenBudget = 128_000
    @AppStorage("outputFormat") private var outputFormat = "xml"

    private let strategies = ["full", "summary", "smart-pack"]
    private let formats = ["text", "xml", "markdown"]
    private let budgetPresets = [
        ("32K", 32_000), ("64K", 64_000), ("100K", 100_000),
        ("128K", 128_000), ("200K", 200_000),
    ]

    var body: some View {
        NavigationStack {
            List {
                // Account
                accountSection

                // Preferences
                Section {
                    Picker("Default Strategy", selection: $defaultStrategy) {
                        ForEach(strategies, id: \.self) { s in
                            Text(s).tag(s)
                        }
                    }
                    .foregroundStyle(Theme.zinc100)

                    Picker("Token Budget", selection: $defaultTokenBudget) {
                        ForEach(budgetPresets, id: \.1) { preset in
                            Text(preset.0).tag(preset.1)
                        }
                    }
                    .foregroundStyle(Theme.zinc100)

                    Picker("Output Format", selection: $outputFormat) {
                        ForEach(formats, id: \.self) { f in
                            Text(f).tag(f)
                        }
                    }
                    .foregroundStyle(Theme.zinc100)
                } header: {
                    Text("Defaults")
                        .foregroundStyle(Theme.zinc400)
                }
                .listRowBackground(Theme.cardBackground)

                Section {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Quick Set Budget")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(Theme.zinc200)
                        LazyVGrid(columns: [
                            GridItem(.flexible()), GridItem(.flexible()),
                            GridItem(.flexible()), GridItem(.flexible()),
                        ], spacing: 8) {
                            ForEach(budgetPresets, id: \.1) { preset in
                                Button {
                                    defaultTokenBudget = preset.1
                                } label: {
                                    Text(preset.0)
                                        .font(.caption.weight(.medium))
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 8)
                                        .background(defaultTokenBudget == preset.1 ? Theme.emerald : Theme.zinc800)
                                        .foregroundStyle(defaultTokenBudget == preset.1 ? Theme.zinc950 : Theme.zinc300)
                                        .clipShape(RoundedRectangle(cornerRadius: 6))
                                }
                            }
                        }
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text("Token Budget")
                        .foregroundStyle(Theme.zinc400)
                }
                .listRowBackground(Theme.cardBackground)

                // Pro
                Section {
                    if authVM.isPro {
                        Link(destination: URL(string: "https://apps.apple.com/account/subscriptions")!) {
                            HStack {
                                Label("Manage Subscription", systemImage: "creditcard")
                                    .foregroundStyle(Theme.zinc100)
                                Spacer()
                                Image(systemName: "arrow.up.right")
                                    .font(.caption)
                                    .foregroundStyle(Theme.zinc500)
                            }
                        }
                    } else {
                        Button {
                            showPaywall = true
                        } label: {
                            HStack {
                                Image(systemName: "crown.fill")
                                    .foregroundStyle(Theme.emerald)
                                Text("Go Pro")
                                    .foregroundStyle(Theme.zinc100)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundStyle(Theme.zinc500)
                            }
                        }
                    }
                } header: {
                    Text("Pro")
                        .foregroundStyle(Theme.zinc400)
                }
                .listRowBackground(Theme.cardBackground)

                // About
                Section {
                    row(label: "Version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                    row(label: "Build", value: Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1")

                    Link(destination: URL(string: "https://apps.apple.com/app/id6740595345?action=write-review")!) {
                        HStack {
                            Label("Rate App", systemImage: "star.fill")
                                .foregroundStyle(Theme.zinc100)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundStyle(Theme.zinc500)
                        }
                    }

                    NavigationLink {
                        SupportView()
                    } label: {
                        Label("Contact Support", systemImage: "envelope")
                            .foregroundStyle(Theme.zinc100)
                    }
                } header: {
                    Text("About")
                        .foregroundStyle(Theme.zinc400)
                }
                .listRowBackground(Theme.cardBackground)

                // Legal
                Section {
                    Link(destination: URL(string: "https://pandyclaw.com/privacy")!) {
                        HStack {
                            Label("Privacy Policy", systemImage: "hand.raised.fill")
                                .foregroundStyle(Theme.zinc100)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundStyle(Theme.zinc500)
                        }
                    }

                    Link(destination: URL(string: "https://pandyclaw.com/terms")!) {
                        HStack {
                            Label("Terms of Service", systemImage: "doc.text.fill")
                                .foregroundStyle(Theme.zinc100)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption)
                                .foregroundStyle(Theme.zinc500)
                        }
                    }
                } header: {
                    Text("Legal")
                        .foregroundStyle(Theme.zinc400)
                }
                .listRowBackground(Theme.cardBackground)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Settings")
            .sheet(isPresented: $showPaywall) {
                PaywallView()
            }
        }
    }

    private var accountSection: some View {
        Section {
            if authVM.isAuthenticated {
                HStack {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.title2)
                        .foregroundStyle(Theme.emerald)
                        .accessibilityLabel("User account")
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Signed In")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(Theme.zinc100)
                        if let email = authVM.userEmail {
                            Text(email)
                                .font(.caption)
                                .foregroundStyle(Theme.zinc400)
                        }
                    }
                    Spacer()
                }

                Button(role: .destructive) {
                    Task { await authVM.signOut() }
                } label: {
                    HStack {
                        Spacer()
                        Text("Sign Out")
                        Spacer()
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
                        if let url = URL(string: "https://contextkit.pandyclaw.com/account/delete") {
                            UIApplication.shared.open(url)
                        }
                    }
                } message: {
                    Text("This will permanently delete your account and all associated data. This action cannot be undone.")
                }
            } else {
                SignInWithAppleButton(.signIn) { request in
                    let (_, hashedNonce) = authVM.prepareAppleSignIn()
                    request.requestedScopes = [.email, .fullName]
                    request.nonce = hashedNonce
                } onCompletion: { result in
                    Task { await authVM.handleAppleSignIn(result) }
                }
                .signInWithAppleButtonStyle(.white)
                .frame(height: 44)
            }

            if authVM.isLoading {
                HStack {
                    Spacer()
                    ProgressView()
                        .tint(Theme.emerald)
                    Spacer()
                }
            }

            if let error = authVM.errorMessage {
                Text(error)
                    .font(.caption)
                    .foregroundStyle(Theme.danger)
            }
        } header: {
            Text("Account")
                .foregroundStyle(Theme.zinc400)
        }
        .listRowBackground(Theme.cardBackground)
    }

    private func row(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(Theme.zinc300)
            Spacer()
            Text(value)
                .foregroundStyle(Theme.zinc500)
        }
    }
}
