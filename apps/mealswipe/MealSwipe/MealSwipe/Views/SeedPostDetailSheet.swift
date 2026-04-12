import SwiftUI

/// Full Instagram-style detail view for a seed community post.
/// Users can like comments, reply inline (content-filtered), repost,
/// and share. All interactions persist to `SeedInteractions` in
/// UserDefaults since seed posts don't exist in Supabase.
struct SeedPostDetailSheet: View {
    @Environment(RecipeStore.self) private var store
    @Environment(SubscriptionManager.self) private var subscriptions
    @Environment(\.dismiss) private var dismiss
    let post: SeedCommunity.SeedPost

    @State private var showRecipe = false
    @State private var showShareSheet = false

    // Mirrors of SeedInteractions state so the view redraws on tap.
    @State private var interactionState = SeedInteractions.snapshot()
    @State private var localShareBump = 0

    // Inline reply composer state — tracks which comment we're
    // replying to, the draft text, and any content-filter error.
    @State private var replyingToCommentID: String?
    @State private var replyDraft: String = ""
    @State private var replyError: String?
    @FocusState private var replyFieldFocused: Bool

    private var author: SeedCommunity.SeedProfile? {
        SeedCommunity.shared.profile(post.profileID)
    }

    private var recipe: Recipe? {
        store.allRecipes.first { $0.id == post.recipeID }
    }

    private var currentUsername: String {
        SupabaseManager.shared.currentUser?.username ?? "you"
    }

    private var shareText: String {
        "\(author?.username ?? "a cook") made \(post.recipeName) on MealSwipe:\n\n\(post.caption)"
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(hex: 0x0A0A0A).ignoresSafeArea()
                scrollBody
            }
            .navigationTitle("Post")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarContent }
            .toolbarBackground(Color(hex: 0x0A0A0A), for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
        .fullScreenCover(isPresented: $showRecipe) {
            if let recipe {
                RecipeDetailView(recipe: recipe)
                    .environment(store)
                    .environment(subscriptions)
            }
        }
        .sheet(isPresented: $showShareSheet, onDismiss: {
            SeedInteractions.incrementShare(post.id)
            localShareBump += 1
        }) {
            ShareSheet(items: [shareText])
                .environment(store)
        }
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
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

    private var scrollBody: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 20) {
                authorHeader
                postPhoto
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

    @ViewBuilder
    private var postPhoto: some View {
        if let recipe {
            RecipeImageView(recipe: recipe, height: 260)
                .frame(height: 260)
                .clipped()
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
                Text("made \(post.recipeName) · \(SeedCommunity.Loader.relativeTime(minutesAgo: post.relativeMinutesAgo))")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.55))
                    .lineLimit(1)
            }
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.top, 10)
    }

    private var captionSection: some View {
        Text(post.caption)
            .font(.system(size: 15))
            .foregroundStyle(.white.opacity(0.9))
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, 16)
    }

    // MARK: - Engagement row

    private var engagementRow: some View {
        HStack(spacing: 18) {
            reactionStat(emoji: "🔥", count: post.fireCount)
            reactionStat(emoji: "❤️", count: post.heartCount)
            reactionStat(emoji: "👨‍🍳", count: post.chefCount)
            Spacer()
            shareStat
            repostStat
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

    private var shareStat: some View {
        Button {
            Haptics.light()
            showShareSheet = true
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "square.and.arrow.up").font(.system(size: 13))
                Text("\(post.shareCount + localShareBump)")
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundStyle(.white.opacity(0.75))
        }
    }

    private var repostStat: some View {
        let isOn = interactionState.reposts.contains(post.id)
        return Button {
            Haptics.light()
            SeedInteractions.toggleRepost(post.id)
            interactionState = SeedInteractions.snapshot()
        } label: {
            HStack(spacing: 4) {
                Image(systemName: "arrow.2.squarepath").font(.system(size: 13))
                Text("\(post.repostCount + (isOn ? 1 : 0))")
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundStyle(isOn ? Color(hex: 0xFF6B35) : .white.opacity(0.75))
        }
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
            commentRow(comment: comment)
            if !comment.replies.isEmpty || !(interactionState.userReplies[comment.id] ?? []).isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(comment.replies) { reply in
                        seedReplyRow(reply)
                    }
                    ForEach(interactionState.userReplies[comment.id] ?? []) { reply in
                        userReplyRow(reply)
                    }
                }
                .padding(.leading, 44)
            }
            if replyingToCommentID == comment.id {
                replyComposer(for: comment.id)
                    .padding(.leading, 44)
            }
        }
    }

    private func commentRow(comment: SeedCommunity.SeedComment) -> some View {
        let commenter = SeedCommunity.shared.profile(comment.profileID)
        let isLiked = interactionState.commentLikes.contains(comment.id)
        return HStack(alignment: .top, spacing: 10) {
            ZStack {
                Circle()
                    .fill(Color(hexString: commenter?.avatarColor ?? "#888888"))
                    .frame(width: 34, height: 34)
                Text(String((commenter?.username ?? "?").prefix(1)).uppercased())
                    .font(.system(size: 13, weight: .bold))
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
                commentActions(commentID: comment.id, baseLikeCount: comment.likeCount, isLiked: isLiked)
            }
            Spacer(minLength: 0)
        }
    }

    private func commentActions(commentID: String, baseLikeCount: Int, isLiked: Bool) -> some View {
        HStack(spacing: 14) {
            Button {
                Haptics.light()
                SeedInteractions.toggleCommentLike(commentID)
                interactionState = SeedInteractions.snapshot()
            } label: {
                HStack(spacing: 3) {
                    Image(systemName: isLiked ? "heart.fill" : "heart")
                        .font(.system(size: 11))
                    Text("\(baseLikeCount + (isLiked ? 1 : 0))")
                        .font(.system(size: 11, weight: .semibold))
                }
                .foregroundStyle(isLiked ? Color(hex: 0xFF6B35) : .white.opacity(0.5))
            }

            Button {
                if replyingToCommentID == commentID {
                    replyingToCommentID = nil
                    replyFieldFocused = false
                } else {
                    replyingToCommentID = commentID
                    replyDraft = ""
                    replyError = nil
                    replyFieldFocused = true
                }
            } label: {
                Text("Reply")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.5))
            }
        }
    }

    private func seedReplyRow(_ reply: SeedCommunity.SeedReply) -> some View {
        let replier = SeedCommunity.shared.profile(reply.profileID)
        let isLiked = interactionState.commentLikes.contains(reply.id)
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
                Button {
                    Haptics.light()
                    SeedInteractions.toggleCommentLike(reply.id)
                    interactionState = SeedInteractions.snapshot()
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: isLiked ? "heart.fill" : "heart")
                            .font(.system(size: 10))
                        Text("\(reply.likeCount + (isLiked ? 1 : 0))")
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundStyle(isLiked ? Color(hex: 0xFF6B35) : .white.opacity(0.5))
                }
            }
            Spacer(minLength: 0)
        }
    }

    private func userReplyRow(_ reply: SeedInteractions.UserReply) -> some View {
        HStack(alignment: .top, spacing: 10) {
            ZStack {
                Circle()
                    .fill(Color(hex: 0xFF6B35))
                    .frame(width: 26, height: 26)
                Text(String(reply.username.prefix(1)).uppercased())
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(reply.username)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white)
                    Text("you")
                        .font(.caption2).bold()
                        .foregroundStyle(Color(hex: 0xFF6B35))
                        .padding(.horizontal, 5).padding(.vertical, 1)
                        .background(Capsule().fill(Color(hex: 0xFF6B35).opacity(0.15)))
                    Text("just now")
                        .font(.caption2)
                        .foregroundStyle(.white.opacity(0.4))
                }
                Text(reply.text)
                    .font(.system(size: 13))
                    .foregroundStyle(.white.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
    }

    // MARK: - Reply composer

    private func replyComposer(for commentID: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                TextField("Write a reply…", text: $replyDraft, axis: .vertical)
                    .font(.system(size: 13))
                    .foregroundStyle(.white)
                    .lineLimit(1...4)
                    .focused($replyFieldFocused)
                    .onChange(of: replyDraft) { _, new in
                        if new.count > 300 { replyDraft = String(new.prefix(300)) }
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Color(hex: 0x1F1F1F)))

                Button {
                    submitReply(for: commentID)
                } label: {
                    Text("Post")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(canSubmitReply ? Color(hex: 0xFF6B35) : .white.opacity(0.3))
                }
                .disabled(!canSubmitReply)
            }
            if let replyError {
                Text(replyError)
                    .font(.caption2)
                    .foregroundStyle(.red.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var canSubmitReply: Bool {
        !replyDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func submitReply(for commentID: String) {
        let text = replyDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        // H-4: cap replies per comment to prevent UserDefaults bloat
        let existing = interactionState.userReplies[commentID] ?? []
        guard existing.count < 10 else {
            replyError = "Maximum 10 replies per comment"
            return
        }
        if let reason = ContentFilter.check(text) {
            replyError = reason.userMessage
            return
        }
        SeedInteractions.addReply(to: commentID, text: text, username: currentUsername)
        interactionState = SeedInteractions.snapshot()
        replyDraft = ""
        replyError = nil
        replyingToCommentID = nil
        replyFieldFocused = false
        Haptics.light()
    }
}
