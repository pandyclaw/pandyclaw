import SwiftUI
import AuthenticationServices

struct ProfileView: View {
    @StateObject private var prefs = PreferencesService.shared
    @Environment(AuthViewModel.self) private var auth
    @State private var selectedTopics: Set<String> = []
    @State private var showPaywall = false

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("PULSE")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundStyle(.red)
                            .tracking(3)
                        Text("Profile")
                            .font(.title2.weight(.bold))
                            .foregroundStyle(.white)
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 24)

                // Account section
                VStack(spacing: 16) {
                    if auth.isAuthenticated {
                        VStack(spacing: 12) {
                            Image(systemName: "person.crop.circle.fill")
                                .font(.system(size: 48))
                                .foregroundStyle(Color("Emerald"))

                            if let email = auth.user?.email {
                                Text(email)
                                    .font(.subheadline)
                                    .foregroundStyle(.white.opacity(0.7))
                            }

                            Button {
                                Task { await auth.signOut() }
                            } label: {
                                Text("Sign Out")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.red)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(Color.red.opacity(0.12))
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    } else {
                        VStack(spacing: 12) {
                            Image(systemName: "person.crop.circle")
                                .font(.system(size: 48))
                                .foregroundStyle(Color(hex: "#71717a"))

                            Text("Sign in to sync your preferences and unlock Pro features.")
                                .font(.subheadline)
                                .foregroundStyle(Color(hex: "#a1a1aa"))
                                .multilineTextAlignment(.center)

                            SignInWithAppleButton(.signIn) { request in
                                request.requestedScopes = [.email, .fullName]
                            } onCompletion: { _ in }
                            .signInWithAppleButtonStyle(.white)
                            .frame(height: 50)
                            .cornerRadius(10)
                            .overlay {
                                Color.clear
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        Task { await auth.signInWithApple() }
                                    }
                            }
                        }
                    }

                    if let error = auth.errorMessage {
                        Text(error)
                            .font(.caption)
                            .foregroundStyle(.red)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(20)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(hex: "#18181b"))
                )
                .padding(.horizontal, 20)
                .padding(.bottom, 24)

                // Preferences: Topics
                VStack(alignment: .leading, spacing: 16) {
                    Text("Your Topics")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20)

                    if !auth.isPro {
                        Text("Free: \(selectedTopics.count)/3 topics")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 20)
                    }

                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(Topic.all) { topic in
                            let isSelected = selectedTopics.contains(topic.id)
                            let atLimit = !auth.isPro && selectedTopics.count >= 3 && !isSelected
                            TopicChip(
                                topic: topic,
                                isSelected: isSelected,
                                showProBadge: atLimit
                            ) {
                                withAnimation(.spring(response: 0.3)) {
                                    if isSelected {
                                        if selectedTopics.count > 2 {
                                            selectedTopics.remove(topic.id)
                                        }
                                    } else if atLimit {
                                        showPaywall = true
                                    } else {
                                        selectedTopics.insert(topic.id)
                                    }
                                }
                                prefs.selectedTopics = Array(selectedTopics)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }

                // Preferences: Audio Speed
                VStack(alignment: .leading, spacing: 12) {
                    Text("Audio Speed")
                        .font(.headline)
                        .foregroundStyle(.white)

                    HStack(spacing: 12) {
                        ForEach([1.0, 1.5, 2.0], id: \.self) { speed in
                            Button {
                                prefs.ttsSpeed = speed
                            } label: {
                                Text("\(speed, specifier: speed == 1.0 ? "%.0f" : "%.1f")x")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(prefs.ttsSpeed == speed ? .black : .white.opacity(0.7))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(prefs.ttsSpeed == speed ? Color("Emerald") : Color.white.opacity(0.08))
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(20)
                .padding(.top, 12)

                // Preferences: Stats
                VStack(alignment: .leading, spacing: 12) {
                    Text("Stats")
                        .font(.headline)
                        .foregroundStyle(.white)

                    HStack(spacing: 12) {
                        StatBox(value: "\(prefs.selectedTopics.count)", label: "Topics")
                        StatBox(value: "\(prefs.savedCardIds.count)", label: "Saved")
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)

                // Pro
                VStack(alignment: .leading, spacing: 12) {
                    Text("Pro")
                        .font(.headline)
                        .foregroundStyle(.white)

                    if auth.isPro {
                        Link(destination: URL(string: "https://apps.apple.com/account/subscriptions")!) {
                            HStack {
                                Label("Manage Subscription", systemImage: "creditcard")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.white)
                                Spacer()
                                Image(systemName: "arrow.up.right")
                                    .font(.caption)
                                    .foregroundStyle(Color(hex: "#71717a"))
                            }
                            .padding(.vertical, 12)
                            .padding(.horizontal, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color.white.opacity(0.08))
                            )
                        }
                    } else {
                        Button {
                            let generator = UIImpactFeedbackGenerator(style: .medium)
                            generator.impactOccurred()
                            showPaywall = true
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "crown.fill")
                                Text("Go Pro")
                                    .font(.subheadline.weight(.semibold))
                            }
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color("Emerald"))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)

                // About
                VStack(alignment: .leading, spacing: 12) {
                    Text("About")
                        .font(.headline)
                        .foregroundStyle(.white)

                    VStack(spacing: 0) {
                        aboutRow(label: "Version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                        Divider().background(Color.white.opacity(0.08))
                        aboutRow(label: "Build", value: Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1")
                        Divider().background(Color.white.opacity(0.08))

                        Link(destination: URL(string: "https://apps.apple.com/app/id6739154301?action=write-review")!) {
                            HStack {
                                Label("Rate App", systemImage: "star.fill")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.white)
                                Spacer()
                                Image(systemName: "arrow.up.right")
                                    .font(.caption)
                                    .foregroundStyle(Color(hex: "#71717a"))
                            }
                            .padding(.vertical, 12)
                            .padding(.horizontal, 16)
                        }

                        Divider().background(Color.white.opacity(0.08))

                        NavigationLink {
                            SupportView()
                        } label: {
                            HStack {
                                Label("Contact Support", systemImage: "envelope")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.white)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundStyle(Color(hex: "#71717a"))
                            }
                            .padding(.vertical, 12)
                            .padding(.horizontal, 16)
                        }
                        .buttonStyle(.plain)
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color(hex: "#18181b"))
                    )
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)

                // Legal
                VStack(alignment: .leading, spacing: 12) {
                    Text("Legal")
                        .font(.headline)
                        .foregroundStyle(.white)

                    VStack(spacing: 0) {
                        Link(destination: URL(string: "https://pandyclaw.com/privacy")!) {
                            HStack {
                                Label("Privacy Policy", systemImage: "hand.raised.fill")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.white)
                                Spacer()
                                Image(systemName: "arrow.up.right")
                                    .font(.caption)
                                    .foregroundStyle(Color(hex: "#71717a"))
                            }
                            .padding(.vertical, 12)
                            .padding(.horizontal, 16)
                        }

                        Divider().background(Color.white.opacity(0.08))

                        Link(destination: URL(string: "https://pandyclaw.com/terms")!) {
                            HStack {
                                Label("Terms of Service", systemImage: "doc.text.fill")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(.white)
                                Spacer()
                                Image(systemName: "arrow.up.right")
                                    .font(.caption)
                                    .foregroundStyle(Color(hex: "#71717a"))
                            }
                            .padding(.vertical, 12)
                            .padding(.horizontal, 16)
                        }
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color(hex: "#18181b"))
                    )
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)

                // Reset
                Button {
                    UserDefaults.standard.set(false, forKey: "pulse-onboarded")
                } label: {
                    Text("Reset Onboarding")
                        .font(.subheadline)
                        .foregroundStyle(Color(hex: "#71717a"))
                        .padding(.top, 32)
                }
            }
        }
        .background(Color(hex: "#0a0a0a"))
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
        .onAppear {
            selectedTopics = Set(prefs.selectedTopics)
        }
    }

    private func aboutRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundStyle(.white)
            Spacer()
            Text(value)
                .font(.subheadline)
                .foregroundStyle(Color(hex: "#71717a"))
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
    }
}

// MARK: - Stat Box

struct StatBox: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title.weight(.bold))
                .foregroundStyle(Color("Emerald"))
            Text(label)
                .font(.caption)
                .foregroundStyle(Color(hex: "#71717a"))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(hex: "#18181b"))
        )
    }
}
