import SwiftUI

/// Community feed card for a bundled seed post. Same visual language
/// as the real CommunityPostCard but backed by SeedCommunity data.
/// Every engagement action (reactions, share, repost) is wired to
/// `SeedInteractions` which persists to UserDefaults. Tapping the
/// comment count or photo opens SeedPostDetailSheet for the full
/// thread including the inline reply composer.
struct SeedPostCard: View {
    @Environment(RecipeStore.self) private var store
    let post: SeedCommunity.SeedPost
    var onOpenDetail: () -> Void

    // Local mirrors of the interaction state so the view redraws on tap.
    // SeedInteractions writes straight to UserDefaults, so we need this
    // view to remember what it wrote until the next launch reads it back.
    @State private var activeReaction: String?
    @State private var isReposted: Bool = false
    @State private var localShareBump: Int = 0
    @State private var showShareSheet: Bool = false

    private var author: SeedCommunity.SeedProfile? {
        SeedCommunity.shared.profile(post.profileID)
    }

    private var recipe: Recipe? {
        store.allRecipes.first { $0.id == post.recipeID }
    }

    private var shareText: String {
        "\(author?.username ?? "a cook") made \(post.recipeName) on MealSwipe:\n\n\(post.caption)"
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
        .onAppear {
            activeReaction = SeedInteractions.reaction(for: post.id)
            isReposted = SeedInteractions.isReposted(post.id)
        }
        .sheet(isPresented: $showShareSheet, onDismiss: {
            SeedInteractions.incrementShare(post.id)
            localShareBump += 1
        }) {
            ShareSheet(items: [shareText])
        }
    }

    // MARK: - Header (avatar + name + time)

    private var header: some View {
        HStack(spacing: 12) {
            avatarCircle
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
            Text(SeedCommunity.Loader.relativeTime(minutesAgo: post.relativeMinutesAgo))
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.5))
        }
        .padding(.horizontal, 14)
        .padding(.top, 14)
    }

    private var avatarCircle: some View {
        ZStack {
            Circle()
                .fill(Color(hexString: author?.avatarColor ?? "#FF6B35"))
                .frame(width: 40, height: 40)
            Text(String((author?.username ?? "?").prefix(1)).uppercased())
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(.white)
        }
    }

    // MARK: - Photo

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

    // MARK: - Engagement bar

    private var engagementBar: some View {
        HStack(spacing: 10) {
            reactionChip(emoji: "🔥", count: post.fireCount, reaction: "fire")
            reactionChip(emoji: "❤️", count: post.heartCount, reaction: "heart")
            reactionChip(emoji: "👨‍🍳", count: post.chefCount, reaction: "chef")
            Spacer()
            commentButton
            shareButton
            repostButton
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 14)
    }

    private var commentButton: some View {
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
    }

    private var shareButton: some View {
        Button {
            Haptics.light()
            showShareSheet = true
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "square.and.arrow.up")
                Text("\(post.shareCount + localShareBump)")
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundStyle(.white.opacity(0.8))
        }
    }

    private var repostButton: some View {
        Button {
            Haptics.light()
            SeedInteractions.toggleRepost(post.id)
            isReposted.toggle()
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "arrow.2.squarepath")
                Text("\(post.repostCount + (isReposted ? 1 : 0))")
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundStyle(isReposted ? Color(hex: 0xFF6B35) : .white.opacity(0.8))
        }
    }

    private func reactionChip(emoji: String, count: Int, reaction: String) -> some View {
        let isActive = activeReaction == reaction
        let displayCount = count + (isActive ? 1 : 0)
        return Button {
            Haptics.light()
            SeedInteractions.toggle(reaction: reaction, on: post.id)
            activeReaction = SeedInteractions.reaction(for: post.id)
        } label: {
            HStack(spacing: 4) {
                Text(emoji).font(.system(size: 14))
                Text("\(displayCount)")
                    .font(.system(size: 12, weight: .semibold))
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(chipBackground(isActive: isActive))
            .overlay(chipBorder(isActive: isActive))
            .foregroundStyle(isActive ? Color(hex: 0xFF6B35) : .white.opacity(0.85))
        }
    }

    private func chipBackground(isActive: Bool) -> some View {
        Capsule().fill(isActive ? Color(hex: 0xFF6B35).opacity(0.25) : Color(hex: 0x1F1F1F))
    }

    private func chipBorder(isActive: Bool) -> some View {
        Capsule().strokeBorder(isActive ? Color(hex: 0xFF6B35) : Color.clear, lineWidth: 1)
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
