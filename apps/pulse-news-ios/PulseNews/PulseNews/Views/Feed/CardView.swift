import SwiftUI

struct CardView: View {
    let card: NewsCard
    var isPro: Bool = false
    let onTap: () -> Void

    var topicColor: Color {
        card.topic?.color ?? .gray
    }

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 0) {
                // Top: Visual area
                ZStack {
                    // Gradient background
                    LinearGradient(
                        colors: [topicColor.opacity(0.3), Color(hex: "#18181b")],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )

                    // Visual content
                    if let visual = card.visual {
                        VisualContent(visual: visual, topicColor: topicColor, compact: true)
                            .padding(16)
                    }

                    // Category badge (top-left)
                    VStack {
                        HStack {
                            CategoryBadge(card: card)
                            Spacer()

                            // Audio button
                            AudioButtonSmall(card: card, isPro: isPro)
                        }
                        Spacer()
                    }
                    .padding(16)
                }
                .frame(height: 220)

                // Bottom: Text content — flexible height, text never clips
                VStack(alignment: .leading, spacing: 10) {
                    Text(card.headline)
                        .font(.system(size: 19, weight: .bold))
                        .foregroundStyle(.white)
                        .lineLimit(3)
                        .minimumScaleFactor(0.85)        // shrink before truncating
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true) // never clip vertically

                    Text(card.summary)
                        .font(.subheadline)
                        .foregroundStyle(Color(hex: "#a1a1aa"))
                        .lineLimit(3)
                        .minimumScaleFactor(0.9)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)

                    Spacer(minLength: 8)

                    // Footer
                    HStack {
                        Text(card.source)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(Color(hex: "#71717a"))
                            .lineLimit(1)

                        Text("·")
                            .foregroundStyle(Color(hex: "#52525b"))

                        Text(card.timeAgo)
                            .font(.caption)
                            .foregroundStyle(Color(hex: "#71717a"))
                            .lineLimit(1)

                        Spacer()

                        if let sentiment = card.sentiment {
                            SentimentBadge(sentiment: sentiment)
                        }
                    }

                    Text("Tap to read more · Swipe to continue")
                        .font(.caption2)
                        .foregroundStyle(Color(hex: "#52525b"))
                        .lineLimit(1)
                }
                .padding(20)
                .frame(maxWidth: .infinity, minHeight: 160, alignment: .topLeading)
            }
            .background(Color(hex: "#18181b"))
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.white.opacity(0.06), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Sentiment Badge

struct SentimentBadge: View {
    let sentiment: Sentiment

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: iconName)
                .font(.caption2)
            Text(sentiment.rawValue.capitalized)
                .font(.caption2.weight(.semibold))
        }
        .foregroundStyle(color)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.opacity(0.15))
        .clipShape(Capsule())
    }

    private var iconName: String {
        switch sentiment {
        case .bullish: return "arrow.up.right"
        case .bearish: return "arrow.down.right"
        case .neutral: return "minus"
        }
    }

    private var color: Color {
        switch sentiment {
        case .bullish: return Color(hex: "#34d399")
        case .bearish: return Color(hex: "#f87171")
        case .neutral: return Color(hex: "#a1a1aa")
        }
    }
}

// MARK: - Small Audio Button

struct AudioButtonSmall: View {
    let card: NewsCard
    var isPro: Bool = false
    @StateObject private var tts = TTSService.shared
    @State private var showPaywall = false

    var body: some View {
        Button {
            if isPro {
                if tts.isPlaying {
                    tts.stop()
                } else {
                    tts.speak("\(card.headline). \(card.summary)")
                }
            } else {
                showPaywall = true
            }
        } label: {
            Image(systemName: isPro ? (tts.isPlaying ? "speaker.wave.2.fill" : "speaker.wave.2") : "lock.fill")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.7))
                .padding(8)
                .background(.ultraThinMaterial)
                .clipShape(Circle())
        }
        .accessibilityLabel(isPro ? (tts.isPlaying ? "Stop audio" : "Play audio") : "Audio requires Pro")
        .sheet(isPresented: $showPaywall) { PaywallView() }
    }
}
