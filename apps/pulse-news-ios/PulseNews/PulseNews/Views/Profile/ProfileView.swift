import SwiftUI
import AuthenticationServices

struct ProfileView: View {
    @StateObject private var prefs = PreferencesService.shared
    @Environment(AuthViewModel.self) private var auth
    @State private var selectedTopics: Set<String> = []
    @State private var showPaywall = false
    private let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

    var body: some View {
        NavigationStack {
            List {
                accountSection
                topicsSection
                audioSpeedSection
                proSection
                aboutSection
                legalSection
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Profile")
            .tint(Theme.accent)
            .sheet(isPresented: $showPaywall) { PaywallView() }
        }
        .onAppear { selectedTopics = Set(prefs.selectedTopics) }
    }

    @ViewBuilder private var accountSection: some View {
        Section {
            if auth.isAuthenticated {
                HStack {
                    Image(systemName: "person.crop.circle.fill").font(.title2).foregroundStyle(Theme.accent)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Signed In").font(.subheadline.weight(.medium)).foregroundStyle(Theme.textPrimary)
                        if let email = auth.user?.email {
                            Text(email).font(.caption).foregroundStyle(Theme.textSecondary)
                        }
                    }
                    Spacer()
                }
                Button(role: .destructive) { Task { await auth.signOut() } } label: {
                    HStack { Spacer(); Text("Sign Out"); Spacer() }
                }
            } else {
                SignInWithAppleButton(.signIn) { req in req.requestedScopes = [.email, .fullName] }
                    onCompletion: { _ in Task { await auth.signInWithApple() } }
                    .signInWithAppleButtonStyle(.white).frame(height: 44)
            }
            if let e = auth.errorMessage { Text(e).font(.caption).foregroundStyle(Theme.error) }
        } header: { Text("Account").foregroundStyle(Theme.textSecondary) }
        .listRowBackground(Theme.card)
    }

    @ViewBuilder private var topicsSection: some View {
        Section {
            if !auth.isPro {
                HStack {
                    Text("Topics selected").foregroundStyle(Theme.textPrimary)
                    Spacer()
                    Text("\(selectedTopics.count)/3 (Free)").foregroundStyle(Theme.textSecondary).font(.caption)
                }
            }
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(Topic.all) { topic in
                    let sel = selectedTopics.contains(topic.id)
                    let limit = !auth.isPro && selectedTopics.count >= 3 && !sel
                    TopicChip(topic: topic, isSelected: sel, showProBadge: limit) {
                        withAnimation(.spring(response: 0.3)) {
                            if sel { if selectedTopics.count > 2 { selectedTopics.remove(topic.id) } }
                            else if limit { showPaywall = true }
                            else { selectedTopics.insert(topic.id) }
                        }
                        prefs.selectedTopics = Array(selectedTopics)
                    }
                }
            }
            .padding(.vertical, 4)
        } header: { Text("Topics").foregroundStyle(Theme.textSecondary) }
        .listRowBackground(Theme.card)
    }

    @ViewBuilder private var audioSpeedSection: some View {
        Section {
            HStack(spacing: 12) {
                ForEach([1.0, 1.5, 2.0], id: \.self) { speed in
                    Button { prefs.ttsSpeed = speed } label: {
                        Text("\(speed, specifier: speed == 1.0 ? "%.0f" : "%.1f")x")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(prefs.ttsSpeed == speed ? Theme.background : Theme.textPrimary)
                            .frame(maxWidth: .infinity).padding(.vertical, 10)
                            .background(RoundedRectangle(cornerRadius: 8)
                                .fill(prefs.ttsSpeed == speed ? Theme.accent : Theme.border))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 4)
        } header: { Text("Audio Speed").foregroundStyle(Theme.textSecondary) }
        .listRowBackground(Theme.card)
    }

    @ViewBuilder private var proSection: some View {
        Section {
            if auth.isPro {
                Link(destination: URL(string: "https://apps.apple.com/account/subscriptions")!) {
                    HStack {
                        Label("Manage Subscription", systemImage: "creditcard").foregroundStyle(Theme.textPrimary)
                        Spacer()
                        Image(systemName: "arrow.up.right").font(.caption).foregroundStyle(Theme.textSecondary)
                    }
                }
            } else {
                Button { showPaywall = true } label: {
                    HStack {
                        Image(systemName: "crown.fill").foregroundStyle(Theme.accent)
                        Text("Go Pro").foregroundStyle(Theme.textPrimary)
                        Spacer()
                        Image(systemName: "chevron.right").font(.caption).foregroundStyle(Theme.textSecondary)
                    }
                }
            }
        } header: { Text("Pro").foregroundStyle(Theme.textSecondary) }
        .listRowBackground(Theme.card)
    }

    @ViewBuilder private var aboutSection: some View {
        Section {
            HStack {
                Text("Version").foregroundStyle(Theme.textPrimary)
                Spacer()
                Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                    .foregroundStyle(Theme.textSecondary)
            }
            HStack {
                Text("Build").foregroundStyle(Theme.textPrimary)
                Spacer()
                Text(Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1")
                    .foregroundStyle(Theme.textSecondary)
            }
            Link(destination: URL(string: "https://apps.apple.com/app/id6739154301?action=write-review")!) {
                HStack {
                    Label("Rate App", systemImage: "star.fill").foregroundStyle(Theme.textPrimary)
                    Spacer()
                    Image(systemName: "arrow.up.right").font(.caption).foregroundStyle(Theme.textSecondary)
                }
            }
            NavigationLink { SupportView() } label: {
                Label("Contact Support", systemImage: "envelope").foregroundStyle(Theme.textPrimary)
            }
        } header: { Text("About").foregroundStyle(Theme.textSecondary) }
        .listRowBackground(Theme.card)
    }

    @ViewBuilder private var legalSection: some View {
        Section {
            Link(destination: URL(string: "https://pandyclaw.com/privacy")!) {
                HStack {
                    Label("Privacy Policy", systemImage: "hand.raised.fill").foregroundStyle(Theme.textPrimary)
                    Spacer()
                    Image(systemName: "arrow.up.right").font(.caption).foregroundStyle(Theme.textSecondary)
                }
            }
            Link(destination: URL(string: "https://pandyclaw.com/terms")!) {
                HStack {
                    Label("Terms of Service", systemImage: "doc.text.fill").foregroundStyle(Theme.textPrimary)
                    Spacer()
                    Image(systemName: "arrow.up.right").font(.caption).foregroundStyle(Theme.textSecondary)
                }
            }
        } header: { Text("Legal").foregroundStyle(Theme.textSecondary) }
        .listRowBackground(Theme.card)
    }
}

struct StatBox: View {
    let value: String
    let label: String
    var body: some View {
        VStack(spacing: 4) {
            Text(value).font(.title.weight(.bold)).foregroundStyle(Theme.accent)
            Text(label).font(.caption).foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 16)
        .background(RoundedRectangle(cornerRadius: Theme.cardCornerRadius).fill(Theme.card))
    }
}
