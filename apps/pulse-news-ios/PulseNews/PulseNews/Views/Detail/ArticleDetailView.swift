import SwiftUI

struct ArticleDetailView: View {
    let card: NewsCard
    @StateObject private var prefs = PreferencesService.shared
    @StateObject private var tts = TTSService.shared
    @Environment(\.dismiss) private var dismiss

    private var topicColor: Color {
        card.topic?.color ?? .gray
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Hero visual
                    ZStack {
                        LinearGradient(
                            colors: [topicColor.opacity(0.4), Color(hex: "#0a0a0a")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )

                        if let visual = card.visual {
                            VisualContent(visual: visual, topicColor: topicColor, compact: false)
                                .padding(20)
                        }
                    }
                    .frame(height: 280)

                    VStack(alignment: .leading, spacing: 20) {
                        // Badges
                        HStack(spacing: 8) {
                            CategoryBadge(card: card)

                            if let sentiment = card.sentiment {
                                SentimentBadge(sentiment: sentiment)
                            }
                        }

                        // Headline — flexible so long titles never clip
                        Text(card.headline)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundStyle(.white)
                            .lineLimit(4)
                            .minimumScaleFactor(0.85)
                            .fixedSize(horizontal: false, vertical: true)

                        // Meta
                        HStack(spacing: 6) {
                            Text(card.source)
                                .font(.subheadline.weight(.medium))
                                .foregroundStyle(Color(hex: "#a1a1aa"))
                            Text("·")
                                .foregroundStyle(Color(hex: "#52525b"))
                            Text(card.timeAgo)
                                .font(.subheadline)
                                .foregroundStyle(Color(hex: "#71717a"))
                        }

                        // Summary callout
                        HStack(spacing: 0) {
                            Rectangle()
                                .fill(topicColor)
                                .frame(width: 3)

                            Text(card.summary)
                                .font(.body)
                                .italic()
                                .foregroundStyle(Color(hex: "#d4d4d8"))
                                .padding(.leading, 14)
                        }
                        .padding(.vertical, 4)

                        // Full article
                        Text(card.fullArticle)
                            .font(.body)
                            .foregroundStyle(Color(hex: "#a1a1aa"))
                            .lineSpacing(6)

                        // Why it matters
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 6) {
                                Image(systemName: "lightbulb.fill")
                                    .foregroundStyle(topicColor)
                                Text("Why it matters")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                            }

                            Text(card.whyItMatters)
                                .font(.subheadline)
                                .foregroundStyle(Color(hex: "#d4d4d8"))
                                .lineSpacing(4)
                        }
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(topicColor.opacity(0.08))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(topicColor.opacity(0.2), lineWidth: 1)
                                )
                        )

                        // Spacer for audio player
                        Spacer().frame(height: 80)
                    }
                    .padding(20)
                }
            }

            // Bottom audio player bar
            AudioPlayerView(card: card)
        }
        .background(Color(hex: "#0a0a0a"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    let generator = UIImpactFeedbackGenerator(style: .light)
                    generator.impactOccurred()
                    if prefs.isCardSaved(card.id) {
                        prefs.unsaveCard(card.id)
                    } else {
                        prefs.saveCard(card.id)
                    }
                } label: {
                    Image(systemName: prefs.isCardSaved(card.id) ? "bookmark.fill" : "bookmark")
                        .foregroundStyle(prefs.isCardSaved(card.id) ? Color("Emerald") : .white)
                }
                .accessibilityLabel(prefs.isCardSaved(card.id) ? "Remove bookmark" : "Bookmark article")
            }

            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: card.headline) {
                    Image(systemName: "square.and.arrow.up")
                }
                .accessibilityLabel("Share article")
            }
        }
    }
}
