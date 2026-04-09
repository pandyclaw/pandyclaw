import SwiftUI

/// Community feed card for a bundled seed post. Same visual language
/// as the real CommunityPostCard but backed by SeedCommunity data.
/// Tapping opens SeedPostDetailSheet which shows the full comment
/// tree with replies, comment likes, and share/repost metrics.
struct SeedPostCard: View {
    @Environment(RecipeStore.self) private var store
    let post: SeedCommunity.SeedPost
    var onOpenDetail: () -> Void

    private var author: SeedCommunity.SeedProfile? {
        SeedCommunity.shared.profile(post.profileID)
    }

    private var recipe: Recipe? {
        store.allRecipes.first { $0.id == post.recipeID }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            photo
            caption
            engagementBar
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: 0x141414))
        )
    }

    // MARK: - Header (avatar + name + time)

    private var header: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color(hexString: author?.avatarColor ?? "#FF6B35"))
                    .frame(width: 40, height: 40)
                Text(String((author?.username ?? "?").prefix(1)).uppercased())
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(author?.username ?? "cook")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)
                Text("made \(post.recipeName)")
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.6))
                    .lineLimit(1)
            }

            Spacer()

            Text(SeedCommunity.Loader.relativeTime(hoursAgo: post.relativeHoursAgo))
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.5))
        }
        .padding(.horizontal, 14)
        .padding(.top, 14)
    }

    // MARK: - Photo (uses the referenced recipe's image)

    @ViewBuilder
    private var photo: some View {
        if let recipe {
            Button(action: onOpenDetail) {
                RecipeImageView(recipe: recipe, height: 240)
                    .frame(height: 240)
                    .clipped()
            }
            .buttonStyle(.plain)
        } else {
            Rectangle()
                .fill(Color(hex: 0x1F1F1F))
                .frame(height: 240)
        }
    }

    // MARK: - Caption

    private var caption: some View {
        Text(post.caption)
            .font(.system(size: 14))
            .foregroundStyle(.white.opacity(0.85))
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 14)
    }

    // MARK: - Engagement (reactions + comments + shares + repost)

    private var engagementBar: some View {
        HStack(spacing: 12) {
            reactionChip(emoji: "🔥", count: post.fireCount, reaction: "fire")
            reactionChip(emoji: "❤️", count: post.heartCount, reaction: "heart")
            reactionChip(emoji: "👨‍🍳", count: post.chefCount, reaction: "chef")

            Spacer()

            // Comments button — opens the detail sheet
            Button {
                Haptics.light()
                onOpenDetail()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "bubble.left")
                    Text("\(post.totalCommentCount)")
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundStyle(.white.opacity(0.8))
            }

            // Share — placeholder for MVP
            HStack(spacing: 4) {
                Image(systemName: "square.and.arrow.up")
                Text("\(post.shareCount)")
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundStyle(.white.opacity(0.5))

            // Repost — placeholder for MVP
            HStack(spacing: 4) {
                Image(systemName: "arrow.2.squarepath")
                Text("\(post.repostCount)")
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundStyle(.white.opacity(0.5))
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 14)
    }

    private func reactionChip(emoji: String, count: Int, reaction: String) -> some View {
        let isActive = SeedLocalReactions.reaction(for: post.id) == reaction
        return Button {
            Haptics.light()
            SeedLocalReactions.toggle(reaction: reaction, on: post.id)
        } label: {
            HStack(spacing: 4) {
                Text(emoji).font(.system(size: 14))
                Text("\(count + (isActive ? 1 : 0))")
                    .font(.system(size: 12, weight: .semibold))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(
                Capsule()
                    .fill(isActive ? Color(hex: 0xFF6B35).opacity(0.25) : Color(hex: 0x1F1F1F))
            )
            .overlay(
                Capsule()
                    .strokeBorder(isActive ? Color(hex: 0xFF6B35) : Color.clear, lineWidth: 1)
            )
            .foregroundStyle(isActive ? Color(hex: 0xFF6B35) : .white.opacity(0.85))
        }
    }
}

// MARK: - Hex string color extension

extension Color {
    /// Initialize from a hex string like "#FF6B35" or "FF6B35".
    init(hexString: String) {
        var s = hexString.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.hasPrefix("#") { s = String(s.dropFirst()) }
        var val: UInt64 = 0
        Scanner(string: s).scanHexInt64(&val)
        let r = Double((val >> 16) & 0xFF) / 255.0
        let g = Double((val >> 8) & 0xFF) / 255.0
        let b = Double(val & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
