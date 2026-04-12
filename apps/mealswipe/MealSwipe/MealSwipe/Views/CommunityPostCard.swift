import SwiftUI

struct CommunityPostCard: View {
    let post: CommunityPost
    let onReact: (String) -> Void
    /// Called when the user chooses "Report post" from the overflow menu.
    /// Parent sheets a ReportPostSheet and updates the feed on submit.
    var onReport: (() -> Void)? = nil
    /// Called when the user chooses "Block user" from the overflow menu.
    var onBlockUser: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header: avatar + username + recipe name + overflow menu
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(LinearGradient(
                            colors: [Color(hex: 0xFF6B35), Color(hex: 0xFFB347)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ))
                        .frame(width: 44, height: 44)
                    Text(String(post.username.prefix(1)).uppercased())
                        .font(.headline)
                        .bold()
                        .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(post.username)
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(.white)
                        RankBadge(rank: UserRank.from(title: post.rankTitle ?? "Home Cook"))
                    }
                    Text("made \(post.recipeName)")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.6))
                        .lineLimit(1)
                }

                Spacer()

                Text(post.createdAt.timeAgoDisplay())
                    .font(.caption2)
                    .foregroundStyle(.white.opacity(0.5))

                // Overflow menu with Report / Block — required by
                // Apple Guideline 1.2 (UGC apps must allow reporting
                // offensive content and blocking abusive users).
                Menu {
                    Button {
                        onReport?()
                    } label: {
                        Label("Report post", systemImage: "exclamationmark.bubble")
                    }
                    Button(role: .destructive) {
                        onBlockUser?()
                    } label: {
                        Label("Block @\(post.username)", systemImage: "hand.raised")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.55))
                        .frame(width: 32, height: 32)
                        .contentShape(Rectangle())
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 14)

            // Photo
            ZStack {
                Rectangle()
                    .fill(Color(hex: 0x1F1F1F))
                    .aspectRatio(1, contentMode: .fit)

                if let urlString = post.photoURL, let url = URL(string: urlString) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let img):
                            img.resizable().scaledToFill()
                        default:
                            fallback
                        }
                    }
                } else {
                    fallback
                }
            }
            .clipped()

            // Caption
            if !post.caption.isEmpty {
                Text(post.caption)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 14)
            }

            // Reactions
            HStack(spacing: 10) {
                ReactionButton(
                    emoji: "🔥",
                    count: post.fireCount,
                    isActive: post.userReaction == "fire"
                ) { onReact("fire") }

                ReactionButton(
                    emoji: "❤️",
                    count: post.heartCount,
                    isActive: post.userReaction == "heart"
                ) { onReact("heart") }

                ReactionButton(
                    emoji: "👨‍🍳",
                    count: post.chefCount,
                    isActive: post.userReaction == "chef"
                ) { onReact("chef") }

                Spacer()

                Button {
                    Haptics.light()
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.7))
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(Color(hex: 0x222222)))
                }
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 14)
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(hex: 0x141414))
        )
    }

    private var fallback: some View {
        VStack(spacing: 10) {
            Image(systemName: "fork.knife")
                .font(.system(size: 44))
                .foregroundStyle(Color(hex: 0xFF6B35))
            Text(post.recipeName)
                .font(.headline)
                .foregroundStyle(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
        }
    }
}

struct ReactionButton: View {
    let emoji: String
    let count: Int
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Text(emoji).font(.subheadline)
                Text("\(count)")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(isActive ? Color(hex: 0xFF6B35) : .white.opacity(0.8))
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(isActive ? Color(hex: 0xFF6B35).opacity(0.2) : Color(hex: 0x222222))
            )
            .overlay(
                Capsule()
                    .strokeBorder(isActive ? Color(hex: 0xFF6B35) : Color.clear, lineWidth: 1)
            )
        }
    }
}
