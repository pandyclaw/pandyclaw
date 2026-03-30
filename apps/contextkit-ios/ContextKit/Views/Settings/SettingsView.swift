import AuthenticationServices
import SwiftUI

struct SettingsView: View {
    @Environment(AuthViewModel.self) private var authVM
    @State private var showPaywall = false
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

                // Go Pro
                if !authVM.isPro {
                    Section {
                        Button {
                            showPaywall = true
                        } label: {
                            HStack {
                                Image(systemName: "star.fill")
                                    .foregroundStyle(Theme.emerald)
                                Text("Go Pro")
                                    .foregroundStyle(Theme.zinc100)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundStyle(Theme.zinc500)
                            }
                        }
                    } header: {
                        Text("Upgrade")
                            .foregroundStyle(Theme.zinc400)
                    }
                    .listRowBackground(Theme.cardBackground)
                }

                // Defaults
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

                // Token budget quick-set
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

                // About
                Section {
                    row(label: "Version", value: "1.0.0")
                    row(label: "Build", value: "1")
                    row(label: "Platform", value: "iOS 17+")
                    row(label: "Engine", value: "chars/4 approx")

                    HStack {
                        Spacer()
                        VStack(spacing: 4) {
                            Image(systemName: "hammer.fill")
                                .font(.title2)
                                .foregroundStyle(Theme.emerald)
                                .accessibilityLabel("ContextKit app icon")
                            Text("ContextKit")
                                .font(.headline)
                                .foregroundStyle(Theme.zinc100)
                            Text("PandyClaw - AI Agent Platform")
                                .font(.caption)
                                .foregroundStyle(Theme.zinc500)
                        }
                        .padding(.vertical, 8)
                        Spacer()
                    }
                } header: {
                    Text("About")
                        .foregroundStyle(Theme.zinc400)
                }
                .listRowBackground(Theme.cardBackground)

                // Help
                Section {
                    NavigationLink {
                        SupportView()
                    } label: {
                        Label("Contact Support", systemImage: "envelope")
                            .foregroundStyle(Theme.zinc100)
                    }
                } header: {
                    Text("Help")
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
