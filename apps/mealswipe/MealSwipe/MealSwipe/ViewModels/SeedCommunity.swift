import Foundation
import SwiftUI

/// Bundled seed community content — 40 fake profiles, 25 posts, ~100
/// comments with replies. Loaded from Resources/seed-community.json at
/// launch and merged into the Community feed alongside real Supabase
/// posts so the feed feels populated from the first install.
///
/// Seed posts are read-only at the data-model level: the user cannot
/// edit them in Supabase. But the user CAN interact with them locally:
/// reactions, comment likes, replies, reposts, and shares are all
/// persisted in UserDefaults via `SeedInteractions`.
enum SeedCommunity {

    static let shared = Loader()

    // MARK: - Models

    struct SeedProfile: Codable, Identifiable, Hashable {
        let id: String
        let username: String
        let avatarColor: String // hex "#FF6B35"
    }

    struct SeedReply: Codable, Identifiable, Hashable {
        let id: String
        let profileID: String
        let text: String
        let relativeMinutesAgo: Int
        let likeCount: Int
    }

    struct SeedComment: Codable, Identifiable, Hashable {
        let id: String
        let profileID: String
        let text: String
        let relativeMinutesAgo: Int
        let likeCount: Int
        let replies: [SeedReply]
    }

    struct SeedPost: Codable, Identifiable, Hashable {
        let id: String
        let profileID: String
        let recipeID: String
        let recipeName: String
        let cuisine: String
        let caption: String
        let fireCount: Int
        let heartCount: Int
        let chefCount: Int
        let shareCount: Int
        let repostCount: Int
        let relativeMinutesAgo: Int
        let comments: [SeedComment]

        var totalCommentCount: Int {
            comments.count + comments.reduce(0) { $0 + $1.replies.count }
        }
    }

    struct SeedBundle: Codable {
        let version: Int
        let profiles: [SeedProfile]
        let posts: [SeedPost]
    }

    // MARK: - Loader

    @Observable
    final class Loader {
        private(set) var profiles: [String: SeedProfile] = [:]
        private(set) var posts: [SeedPost] = []

        init() {
            load()
        }

        private func load() {
            guard let url = Bundle.main.url(forResource: "seed-community", withExtension: "json"),
                  let data = try? Data(contentsOf: url),
                  let bundle = try? JSONDecoder().decode(SeedBundle.self, from: data)
            else {
                print("⚠️ seed-community.json not found or malformed")
                return
            }
            profiles = Dictionary(uniqueKeysWithValues: bundle.profiles.map { ($0.id, $0) })
            posts = bundle.posts
        }

        func profile(_ id: String) -> SeedProfile? {
            profiles[id]
        }

        /// Display-ready relative timestamp handling the full range from
        /// "just now" to "N months ago". The seed bundle mixes posts from
        /// a few minutes ago up through several months so the feed looks
        /// like an organic timeline, not a cluster around one value.
        static func relativeTime(minutesAgo: Int) -> String {
            if minutesAgo < 1 { return "just now" }
            if minutesAgo < 60 { return "\(minutesAgo)m ago" }
            let hours = minutesAgo / 60
            if hours < 24 { return "\(hours)h ago" }
            let days = hours / 24
            if days < 7 {
                return days == 1 ? "1d ago" : "\(days)d ago"
            }
            let weeks = days / 7
            if weeks < 5 {
                return weeks == 1 ? "1w ago" : "\(weeks)w ago"
            }
            let months = days / 30
            return months == 1 ? "1mo ago" : "\(months)mo ago"
        }
    }
}

// MARK: - Local interaction state for seed posts

/// All of a user's interactions with bundled seed content (reactions,
/// comment likes, replies, reposts, shares) are persisted locally as a
/// single JSON blob in UserDefaults. Seed posts don't exist in Supabase,
/// so none of this round-trips to a server — it just keeps the UI
/// coherent across app launches.
enum SeedInteractions {
    private static let key = "seedInteractions"

    struct UserReply: Codable, Identifiable, Hashable {
        let id: UUID
        let text: String
        let createdAt: Date
        let username: String
    }

    struct State: Codable {
        var postReactions: [String: String] = [:]          // postID -> "fire"|"heart"|"chef"
        var commentLikes: Set<String> = []                 // commentID or replyID
        var reposts: Set<String> = []                      // postID
        var shares: [String: Int] = [:]                    // postID -> count
        var userReplies: [String: [UserReply]] = [:]       // commentID -> replies
    }

    // MARK: Read

    static func snapshot() -> State {
        guard let data = UserDefaults.standard.data(forKey: key),
              let state = try? JSONDecoder().decode(State.self, from: data)
        else { return State() }
        return state
    }

    static func reaction(for postID: String) -> String? {
        snapshot().postReactions[postID]
    }

    static func isCommentLiked(_ commentID: String) -> Bool {
        snapshot().commentLikes.contains(commentID)
    }

    static func isReposted(_ postID: String) -> Bool {
        snapshot().reposts.contains(postID)
    }

    static func shareCount(for postID: String) -> Int {
        snapshot().shares[postID] ?? 0
    }

    static func replies(for commentID: String) -> [UserReply] {
        snapshot().userReplies[commentID] ?? []
    }

    // MARK: Write

    static func toggle(reaction: String, on postID: String) {
        mutate { state in
            if state.postReactions[postID] == reaction {
                state.postReactions.removeValue(forKey: postID)
            } else {
                state.postReactions[postID] = reaction
            }
        }
    }

    static func toggleCommentLike(_ commentID: String) {
        mutate { state in
            if state.commentLikes.contains(commentID) {
                state.commentLikes.remove(commentID)
            } else {
                state.commentLikes.insert(commentID)
            }
        }
    }

    static func toggleRepost(_ postID: String) {
        mutate { state in
            if state.reposts.contains(postID) {
                state.reposts.remove(postID)
            } else {
                state.reposts.insert(postID)
            }
        }
    }

    static func incrementShare(_ postID: String) {
        mutate { state in
            state.shares[postID, default: 0] += 1
        }
    }

    static func addReply(to commentID: String, text: String, username: String) {
        mutate { state in
            var list = state.userReplies[commentID] ?? []
            list.append(UserReply(id: UUID(), text: text, createdAt: Date(), username: username))
            state.userReplies[commentID] = list
        }
    }

    static func clear() {
        UserDefaults.standard.removeObject(forKey: key)
    }

    private static func mutate(_ block: (inout State) -> Void) {
        var state = snapshot()
        block(&state)
        if let data = try? JSONEncoder().encode(state) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
