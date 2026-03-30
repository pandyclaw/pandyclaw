import AuthenticationServices
import SwiftUI


// Business category options for Picker
private let businessCategories = [
    "Restaurant", "Cafe", "Bar & Nightclub", "Hotel", "Retail Store",
    "Salon & Spa", "Medical Practice", "Dental Office", "Law Firm",
    "Gym & Fitness", "Auto Service", "Real Estate", "Photography",
    "Contractor", "Cleaning Service", "Pet Services", "Child Care",
    "Event Venue", "Travel & Tourism", "Financial Services", "Other"
]

struct SettingsView: View {
    @EnvironmentObject var reviewService: ReviewService
    @Environment(AuthViewModel.self) private var auth
    @State private var showToneConfig = false
    @State private var showPaywall = false

    var body: some View {
        List {
            // Account
            accountSection

            // Preferences
            Section {
                HStack {
                    Label("Business Name", systemImage: "building.2.fill")
                    Spacer()
                    TextField("Name", text: $reviewService.businessProfile.name)
                        .multilineTextAlignment(.trailing)
                        .foregroundStyle(Color(UIColor.systemGray))
                }

                Picker(selection: $reviewService.businessProfile.category) {
                    ForEach(businessCategories, id: \.self) { category in
                        Text(category).tag(category)
                    }
                } label: {
                    Label("Category", systemImage: "tag.fill")
                }
            } header: {
                Text("Business Profile")
            }

            Section {
                Picker(selection: $reviewService.businessProfile.preferredTone) {
                    ForEach(ResponseTone.allCases) { tone in
                        Label(tone.rawValue, systemImage: tone.icon).tag(tone)
                    }
                } label: {
                    Label("Preferred Tone", systemImage: "waveform")
                }

                Button {
                    showToneConfig = true
                } label: {
                    HStack {
                        Label("Advanced Tone Config", systemImage: "slider.horizontal.3")
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption2)
                            .foregroundStyle(Color(UIColor.systemGray3))
                    }
                }
                .tint(.white)

                NavigationLink {
                    CustomPhrasesView()
                } label: {
                    HStack {
                        Label("Custom Phrases", systemImage: "text.quote")
                        Spacer()
                        Text("\(reviewService.businessProfile.customPhrases.count)")
                            .foregroundStyle(Color(UIColor.systemGray))
                    }
                }
            } header: {
                Text("Response Style")
            }

            Section {
                Toggle(isOn: $reviewService.businessProfile.autoRespondPositive) {
                    Label("4-5 Star Reviews", systemImage: "hand.thumbsup.fill")
                }
                .tint(Color("Emerald"))

                Toggle(isOn: $reviewService.businessProfile.autoRespondNeutral) {
                    Label("3 Star Reviews", systemImage: "hand.raised.fill")
                }
                .tint(Color("Emerald"))

                Toggle(isOn: $reviewService.businessProfile.autoRespondNegative) {
                    Label("1-2 Star Reviews", systemImage: "hand.thumbsdown.fill")
                }
                .tint(Color("Emerald"))
            } header: {
                Text("Auto-Response Rules")
            } footer: {
                Text("When enabled, AI responses are auto-generated for new reviews matching these criteria. You can still review before publishing.")
            }

            Section {
                Toggle(isOn: $reviewService.businessProfile.notificationsEnabled) {
                    Label("Push Notifications", systemImage: "bell.fill")
                }
                .tint(Color("Emerald"))
                .onChange(of: reviewService.businessProfile.notificationsEnabled) { _, newValue in
                    if newValue {
                        NotificationService.shared.requestPermission()
                    }
                }

                Button {
                    NotificationService.shared.scheduleNewReviewNotification(
                        authorName: "Demo User",
                        platform: .google
                    )
                    UINotificationFeedbackGenerator().notificationOccurred(.success)
                } label: {
                    Label("Send Test Notification", systemImage: "bell.badge.fill")
                }
                .tint(Color("Emerald"))
            } header: {
                Text("Notifications")
            }

            // Pro
            Section {
                if auth.isPro {
                    Link(destination: URL(string: "https://apps.apple.com/account/subscriptions")!) {
                        HStack {
                            Label("Manage Subscription", systemImage: "creditcard")
                                .foregroundStyle(.white)
                            Spacer()
                            Image(systemName: "arrow.up.right")
                                .font(.caption2)
                                .foregroundStyle(Color(UIColor.systemGray3))
                        }
                    }
                } else {
                    Button {
                        showPaywall = true
                    } label: {
                        HStack {
                            Label("Go Pro", systemImage: "crown.fill")
                                .foregroundStyle(Color("Emerald"))
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption2)
                                .foregroundStyle(Color(UIColor.systemGray3))
                        }
                    }
                    .tint(.white)
                }
            } header: {
                Text("Pro")
            }

            // About
            Section {
                HStack {
                    Label("Version", systemImage: "info.circle.fill")
                    Spacer()
                    Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                        .foregroundStyle(Color(UIColor.systemGray))
                }

                HStack {
                    Label("Build", systemImage: "hammer.fill")
                    Spacer()
                    Text(Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1")
                        .foregroundStyle(Color(UIColor.systemGray))
                }

                Link(destination: URL(string: "https://apps.apple.com/app/id6740594940?action=write-review")!) {
                    HStack {
                        Label("Rate App", systemImage: "star.fill")
                            .foregroundStyle(.white)
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(.caption2)
                            .foregroundStyle(Color(UIColor.systemGray3))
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
                            .foregroundStyle(.white)
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(.caption2)
                            .foregroundStyle(Color(UIColor.systemGray3))
                    }
                }

                Link(destination: URL(string: "https://pandyclaw.com/terms")!) {
                    HStack {
                        Label("Terms of Service", systemImage: "doc.text.fill")
                            .foregroundStyle(.white)
                        Spacer()
                        Image(systemName: "arrow.up.right")
                            .font(.caption2)
                            .foregroundStyle(Color(UIColor.systemGray3))
                    }
                }
            } header: {
                Text("Legal")
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("Settings")
        .sheet(isPresented: $showToneConfig) {
            ToneConfigView()
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
    }

    @ViewBuilder
    private var accountSection: some View {
        Section {
            if auth.isAuthenticated {
                HStack {
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Signed In")
                                .foregroundStyle(.white)
                            if let email = auth.userEmail {
                                Text(email)
                                    .font(.caption)
                                    .foregroundStyle(Color(UIColor.systemGray))
                            }
                        }
                    } icon: {
                        Image(systemName: "person.crop.circle.fill")
                            .foregroundStyle(Color("Emerald"))
                    }
                    Spacer()
                }

                Button(role: .destructive) {
                    Task { await auth.signOut() }
                } label: {
                    Label("Sign Out", systemImage: "rectangle.portrait.and.arrow.right")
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
                            .tint(Color("Emerald"))
                        Spacer()
                    }
                }

                if let error = auth.errorMessage {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }
        } header: {
            Text("Account")
        }
    }
}

struct CustomPhrasesView: View {
    @EnvironmentObject var reviewService: ReviewService
    @State private var newPhrase: String = ""

    var body: some View {
        List {
            Section {
                ForEach(reviewService.businessProfile.customPhrases, id: \.self) { phrase in
                    Text(phrase)
                        .foregroundStyle(.white)
                }
                .onDelete { indexSet in
                    reviewService.businessProfile.customPhrases.remove(atOffsets: indexSet)
                }
            } header: {
                Text("Your Phrases")
            }

            Section {
                HStack {
                    TextField("Add a custom phrase...", text: $newPhrase)
                    Button {
                        guard !newPhrase.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                        reviewService.businessProfile.customPhrases.append(newPhrase)
                        newPhrase = ""
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .foregroundStyle(Color("Emerald"))
                            .accessibilityLabel("Add phrase")
                    }
                }
            }
        }
        .navigationTitle("Custom Phrases")
    }
}

#Preview {
    NavigationStack {
        SettingsView()
            .environmentObject(ReviewService())
            .environment(AuthViewModel())
    }
    .preferredColorScheme(.dark)
}
