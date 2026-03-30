import SwiftUI

struct AudioPlayerView: View {
    let card: NewsCard
    @StateObject private var tts = TTSService.shared
    @State private var isExpanded = false

    var body: some View {
        VStack(spacing: 0) {
            Divider()
                .background(Color.white.opacity(0.1))

            HStack(spacing: 16) {
                // Play/Pause
                Button {
                    let generator = UIImpactFeedbackGenerator(style: .light)
                    generator.impactOccurred()
                    if tts.isPlaying {
                        tts.togglePlayPause()
                    } else {
                        tts.speak("\(card.headline). \(card.fullArticle)")
                    }
                } label: {
                    Image(systemName: tts.isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .font(.system(size: 38))
                        .foregroundStyle(Color("Emerald"))
                }
                .accessibilityLabel(tts.isPlaying ? "Pause audio" : "Play article audio")

                VStack(alignment: .leading, spacing: 2) {
                    Text("Listen to article")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.white)

                    Text(estimatedDuration)
                        .font(.caption2)
                        .foregroundStyle(Color(hex: "#71717a"))
                }

                Spacer()

                // Speed toggle
                Button {
                    tts.cycleSpeed()
                } label: {
                    Text("\(tts.speed, specifier: tts.speed == 1.0 ? "%.0f" : "%.1f")x")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(Color.white.opacity(0.1))
                        )
                }

                // Stop
                if tts.isPlaying {
                    Button {
                        tts.stop()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(Color(hex: "#52525b"))
                    }
                    .accessibilityLabel("Stop audio")
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .background(.ultraThinMaterial)
    }

    private var estimatedDuration: String {
        let wordCount = card.fullArticle.split(separator: " ").count
        let minutes = max(1, Int(ceil(Double(wordCount) / (150 * tts.speed))))
        return "\(minutes) min listen"
    }
}
