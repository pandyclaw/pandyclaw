import SwiftUI

struct CommunityFeedView: View {
    @Environment(RecipeStore.self) private var store
    @State private var posts: [CommunityPost] = []
    @State private var showPostSheet = false
    @State private var hasLoaded = false

    var body: some View {
        ZStack {
            Color(hex: 0x0A0A0A).ignoresSafeArea()

            VStack(spacing: 0) {
                header

                ScrollView {
                    LazyVStack(spacing: 16) {
                        // Always-visible hero CTA — the single biggest lever
                        // for getting users to post. Sits above the feed so
                        // it's the first thing they see every time.
                        ShareCookCTA {
                            Haptics.light()
                            showPostSheet = true
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 4)

                        if !posts.isEmpty {
                            // Social-proof counter — cheap dopamine, zero backend cost.
                            socialProofStrip
                                .padding(.horizontal, 16)

                            ForEach(posts) { post in
                                CommunityPostCard(post: post) { reaction in
                                    react(postID: post.id, reaction: reaction)
                                }
                            }
                            .padding(.horizontal, 16)
                        } else if hasLoaded {
                            emptyState
                                .padding(.horizontal, 16)
                                .padding(.top, 24)
                        }
                    }
                    .padding(.bottom, 100)
                }
                .scrollIndicators(.hidden)
            }
        }
        .navigationBarHidden(true)
        .task {
            posts = await SupabaseManager.shared.fetchFeed()
            hasLoaded = true
        }
        .refreshable {
            posts = await SupabaseManager.shared.fetchFeed()
            hasLoaded = true
        }
        .sheet(isPresented: $showPostSheet) {
            PostCookView { newPost in
                posts.insert(newPost, at: 0)
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Community")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white)
                Text("Real cooks, real meals")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.55))
            }
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 14)
    }

    // MARK: - Social proof strip

    private var socialProofStrip: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(Color.green)
                .frame(width: 6, height: 6)
            Text("^[\(posts.count) cook](inflect: true) shared recently")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.6))
            Spacer()
        }
        .padding(.top, 4)
    }

    // MARK: - Empty state

    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "fork.knife.circle.fill")
                .font(.system(size: 56))
                .foregroundStyle(Color(hex: 0xFF6B35).opacity(0.9))
                .padding(.top, 12)

            Text("No cooks shared yet")
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundStyle(.white)

            Text("Be the first to share a meal you made.\nYour cook could inspire someone else tonight.")
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.6))
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)

            Button {
                Haptics.medium()
                showPostSheet = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "camera.fill")
                    Text("Post your first cook")
                        .fontWeight(.semibold)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 22)
                .padding(.vertical, 13)
                .background(Capsule().fill(Color(hex: 0xFF6B35)))
            }
            .padding(.top, 6)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(hex: 0x141414))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .strokeBorder(Color.white.opacity(0.06), lineWidth: 1)
                )
        )
    }

    private func react(postID: String, reaction: String) {
        Haptics.light()
        guard let i = posts.firstIndex(where: { $0.id == postID }) else { return }
        var p = posts[i]
        Task { await SupabaseManager.shared.toggleReaction(postID: postID, reaction: reaction) }

        // remove previous
        if let prev = p.userReaction {
            switch prev {
            case "fire": p.fireCount = max(0, p.fireCount - 1)
            case "heart": p.heartCount = max(0, p.heartCount - 1)
            case "chef": p.chefCount = max(0, p.chefCount - 1)
            default: break
            }
        }

        if p.userReaction == reaction {
            p.userReaction = nil
        } else {
            switch reaction {
            case "fire": p.fireCount += 1
            case "heart": p.heartCount += 1
            case "chef": p.chefCount += 1
            default: break
            }
            p.userReaction = reaction
        }

        posts[i] = p
    }
}

// MARK: - Share Cook Hero CTA

/// Always-visible hero card that sits above the feed. The primary lever for
/// turning passive readers into posters. Large tap target, aspirational copy,
/// obvious affordance. Based on the same pattern as NYT Cooking's "Add a
/// note" card and Untappd's "Check in" prompt.
struct ShareCookCTA: View {
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: 0xFF6B35), Color(hex: 0xFFB347)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 52, height: 52)
                    Image(systemName: "camera.fill")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text("Share your cook")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                    Text("Post what you made today")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.6))
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.35))
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color(hex: 0x161616))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [
                                        Color(hex: 0xFF6B35).opacity(0.5),
                                        Color(hex: 0xFF6B35).opacity(0.1)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
            )
        }
        .buttonStyle(.plain)
    }
}
