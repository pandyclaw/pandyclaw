import SwiftUI

struct ProfileView: View {
    @StateObject private var prefs = PreferencesService.shared
    @State private var selectedTopics: Set<String> = []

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

                // Topics section
                VStack(alignment: .leading, spacing: 16) {
                    Text("Your Topics")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .padding(.horizontal, 20)

                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(Topic.all) { topic in
                            TopicChip(
                                topic: topic,
                                isSelected: selectedTopics.contains(topic.id)
                            ) {
                                withAnimation(.spring(response: 0.3)) {
                                    if selectedTopics.contains(topic.id) {
                                        if selectedTopics.count > 2 {
                                            selectedTopics.remove(topic.id)
                                        }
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

                // TTS Speed section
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

                // Stats section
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

                // Reset
                Button {
                    UserDefaults.standard.set(false, forKey: "pulse-onboarded")
                    // Force onboarding flow
                } label: {
                    Text("Reset Onboarding")
                        .font(.subheadline)
                        .foregroundStyle(Color(hex: "#71717a"))
                        .padding(.top, 32)
                }
            }
        }
        .background(Color(hex: "#0a0a0a"))
        .onAppear {
            selectedTopics = Set(prefs.selectedTopics)
        }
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
