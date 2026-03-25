import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var reviewService: ReviewService
    @State private var showToneConfig = false

    var body: some View {
        List {
            // Business Profile
            Section {
                HStack {
                    Label("Business Name", systemImage: "building.2.fill")
                    Spacer()
                    TextField("Name", text: $reviewService.businessProfile.name)
                        .multilineTextAlignment(.trailing)
                        .foregroundStyle(Color(UIColor.systemGray))
                }

                HStack {
                    Label("Category", systemImage: "tag.fill")
                    Spacer()
                    TextField("Category", text: $reviewService.businessProfile.category)
                        .multilineTextAlignment(.trailing)
                        .foregroundStyle(Color(UIColor.systemGray))
                }
            } header: {
                Text("Business Profile")
            }

            // Tone Settings
            Section {
                Button {
                    showToneConfig = true
                } label: {
                    HStack {
                        Label("Preferred Tone", systemImage: "waveform")
                        Spacer()
                        Text(reviewService.businessProfile.preferredTone.rawValue)
                            .foregroundStyle(Color(UIColor.systemGray))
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

            // Auto-Response Rules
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

            // Notifications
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

            // About
            Section {
                HStack {
                    Label("Version", systemImage: "info.circle.fill")
                    Spacer()
                    Text("1.0.0")
                        .foregroundStyle(Color(UIColor.systemGray))
                }

                HStack {
                    Label("Powered By", systemImage: "sparkles")
                    Spacer()
                    Text("ReviewBot AI")
                        .foregroundStyle(Color("Emerald"))
                }
            } header: {
                Text("About")
            }
        }
        .navigationTitle("Settings")
        .sheet(isPresented: $showToneConfig) {
            ToneConfigView()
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
    }
    .preferredColorScheme(.dark)
}
