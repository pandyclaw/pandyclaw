import SwiftUI

struct OnboardingView: View {
    @AppStorage("pulse-onboarded") private var hasOnboarded = false
    @StateObject private var prefs = PreferencesService.shared
    @State private var selected: Set<String> = []

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
    ]

    private var remaining: Int {
        max(0, 2 - selected.count)
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer().frame(height: 60)

            // Header
            VStack(spacing: 12) {
                Text("PULSE")
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundStyle(.red)
                    .tracking(4)

                Text("What interests you?")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white)

                Text("Pick at least 2 topics to personalize your feed")
                    .font(.subheadline)
                    .foregroundStyle(.gray)
            }
            .padding(.bottom, 32)

            // Topic Grid
            ScrollView {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(Topic.all) { topic in
                        TopicChip(
                            topic: topic,
                            isSelected: selected.contains(topic.id)
                        ) {
                            withAnimation(.spring(response: 0.3)) {
                                if selected.contains(topic.id) {
                                    selected.remove(topic.id)
                                } else {
                                    selected.insert(topic.id)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
            }

            Spacer()

            // Continue Button
            Button {
                let generator = UIImpactFeedbackGenerator(style: .medium)
                generator.impactOccurred()
                prefs.selectedTopics = Array(selected)
                hasOnboarded = true
            } label: {
                Text(remaining > 0 ? "Select \(remaining) more topic\(remaining == 1 ? "" : "s")" : "Continue")
                    .font(.headline)
                    .foregroundStyle(.black)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(selected.count >= 2 ? Color("Emerald") : Color.gray.opacity(0.3))
                    )
            }
            .disabled(selected.count < 2)
            .padding(.horizontal, 20)
            .padding(.bottom, 40)
        }
        .background(Color(hex: "#0a0a0a"))
    }
}

// MARK: - Topic Chip

struct TopicChip: View {
    let topic: Topic
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Text(topic.emoji)
                    .font(.title2)

                Text(topic.label)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(topic.color)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? topic.color.opacity(0.15) : Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(isSelected ? topic.color.opacity(0.5) : Color.clear, lineWidth: 1.5)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    OnboardingView()
        .preferredColorScheme(.dark)
}
