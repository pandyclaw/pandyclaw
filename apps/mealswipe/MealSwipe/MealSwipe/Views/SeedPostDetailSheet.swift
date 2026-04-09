import SwiftUI

/// Full Instagram-style detail view for a seed community post.
/// Shows the full post + every comment + nested replies + comment
/// likes + share/repost metrics. Read-only for MVP — users cannot
/// write new comments or replies on seed content, only view.
///
/// If a user wants to see the underlying recipe, the "View recipe"
/// button opens the full RecipeDetailView.
struct SeedPostDetailSheet: View {
    @Environment(RecipeStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let post: SeedCommunity.SeedPost

    @State private var showRecipe = false

    private var author: SeedCommunity.SeedProfile? {
        SeedCommunity.shared.profile(post.profileID)
    }

    private var recipe: Recipe? {
        store.allRecipes.first { $0.id == post.recipeID }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: 0x0A0A0A).ignoresSafeArea()

                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 20) {
                        authorHeader
                        if let recipe {
                            RecipeImageView(recipe: recipe, height: 260)
                                .frame(height: 260)
                                .clipped()
                        }
                        captionSection
                        engagementRow
                        Divider().overlay(Color(hex: 0x2A2A2A))
                        commentsHeader
                        commentsList
                        Color.clear.frame(height: 40)
                    }
                }
                .scrollIndicators(.hidden)
            }
            .navigationTitle("Post")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(Color(hex: 0xFF6B35))
                }
                if recipe != nil {
                    ToolbarItem(placement: .primaryAction) {
                        Button {
                            showRecipe = true
                        } label: {
                            Text("View recipe")
                                .font(.system(size: 14, weight: .semibold))
                        }
                        .foregroundStyle(Color(hex: 0xFF6B35))
                    }
                }
            }
            .toolbarBackground(Color(hex: 0x0A0A0A), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
        .fullScreenCover(isPresented: $showRecipe) {
            if let recipe {
                RecipeDetailView(recipe: recipe)
            }
        }
    }

    // MARK: - Header

    private var authorHeader: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Color(hexString: author?.avatarColor ?? "#FF6B35"))
                    .frame(width: 44, height: 44)
                Text(String((author?.username ?? "?").prefix(1)).uppercased())
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(author?.username ?? "cook")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white)
                Text("made \(post.recipeName) · \(SeedCommunity.Loader.relativeTime(hoursAgo: post.relativeHoursAgo))")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.55))
                    .lineLimit(1)
            }
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
    }

    // MARK: - Caption

    private var captionSection: some View {
        Text(post.caption)
            .font(.system(size: 15))
            .foregroundStyle(.white.opacity(0.9))
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 16)
    }

    // MARK: - Engagement

    private var engagementRow: some View {
        HStack(spacing: 18) {
            reactionStat(emoji: "🔥", count: post.fireCount)
            reactionStat(emoji: "❤️", count: post.heartCount)
            reactionStat(emoji: "👨‍🍳", count: post.chefCount)
            Spacer()
            metricStat(icon: "square.and.arrow.up", count: post.shareCount)
            metricStat(icon: "arrow.2.squarepath", count: post.repostCount)
        }
        .padding(.horizontal, 16)
    }

    private func reactionStat(emoji: String, count: Int) -> some View {
        HStack(spacing: 4) {
            Text(emoji).font(.system(size: 16))
            Text("\(count)")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.white.opacity(0.9))
        }
    }

    private func metricStat(icon: String, count: Int) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 13))
            Text("\(count)")
                .font(.system(size: 12, weight: .semibold))
        }
        .foregroundStyle(.white.opacity(0.55))
    }

    // MARK: - Comments

    private var commentsHeader: some View {
        HStack {
            Text("Comments")
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(.white)
            Text("(\(post.totalCommentCount))")
                .font(.system(size: 14))
                .foregroundStyle(.white.opacity(0.55))
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.top, 4)
    }

    private var commentsList: some View {
        VStack(alignment: .leading, spacing: 18) {
            ForEach(post.comments) { comment in
                commentThread(comment: comment)
            }
        }
        .padding(.horizontal, 16)
    }

    private func commentThread(comment: SeedCommunity.SeedComment) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            commentRow(comment: comment, isReply: false)
            if !comment.replies.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(comment.replies) { reply in
                        replyRow(reply)
                    }
                }
                .padding(.leading, 44) // indent under the comment avatar
            }
        }
    }

    private func commentRow(comment: SeedCommunity.SeedComment, isReply: Bool) -> some View {
        let commenter = SeedCommunity.shared.profile(comment.profileID)
        return HStack(alignment: .top, spacing: 10) {
            ZStack {
                Circle()
                    .fill(Color(hexString: commenter?.avatarColor ?? "#888888"))
                    .frame(width: isReply ? 28 : 34, height: isReply ? 28 : 34)
                Text(String((commenter?.username ?? "?").prefix(1)).uppercased())
                    .font(.system(size: isReply ? 11 : 13, weight: .bold))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(commenter?.username ?? "cook")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)
                    Text(SeedCommunity.Loader.relativeTime(minutesAgo: comment.relativeMinutesAgo))
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.4))
                }
                Text(comment.text)
                    .font(.system(size: 14))
                    .foregroundStyle(.white.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 14) {
                    HStack(spacing: 3) {
                        Image(systemName: "heart")
                            .font(.system(size: 11))
                        Text("\(comment.likeCount)")
                            .font(.system(size: 11, weight: .semibold))
                    }
                    .foregroundStyle(.white.opacity(0.5))

                    Text("Reply")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.5))
                }
            }
            Spacer(minLength: 0)
        }
    }

    private func replyRow(_ reply: SeedCommunity.SeedReply) -> some View {
        let replier = SeedCommunity.shared.profile(reply.profileID)
        return HStack(alignment: .top, spacing: 10) {
            ZStack {
                Circle()
                    .fill(Color(hexString: replier?.avatarColor ?? "#888888"))
                    .frame(width: 26, height: 26)
                Text(String((replier?.username ?? "?").prefix(1)).uppercased())
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(replier?.username ?? "cook")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white)
                    Text(SeedCommunity.Loader.relativeTime(minutesAgo: reply.relativeMinutesAgo))
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.4))
                }
                Text(reply.text)
                    .font(.system(size: 13))
                    .foregroundStyle(.white.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 3) {
                    Image(systemName: "heart")
                        .font(.system(size: 10))
                    Text("\(reply.likeCount)")
                        .font(.system(size: 10, weight: .semibold))
                }
                .foregroundStyle(.white.opacity(0.5))
            }
            Spacer(minLength: 0)
        }
    }
}
