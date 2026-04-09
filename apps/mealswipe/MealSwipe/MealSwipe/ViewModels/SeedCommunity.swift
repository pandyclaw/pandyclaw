import Foundation
import SwiftUI

/// Bundled seed community content — 40 fake profiles, 25 posts, ~100
/// comments with replies. Loaded from Resources/seed-community.json at
/// launch and merged into the Community feed alongside real Supabase
/// posts so the feed feels populated from the first install.
///
/// Seed posts are read-only from the data model's perspective:
/// reactions on seed posts are stored locally via @AppStorage, not
/// sent to Supabase. Comments and replies are not writable. As real
/// users start posting, the seed content stays in the feed but gets
/// pushed further down the scroll.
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
        let relativeHoursAgo: Int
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

        /// Display-ready relative timestamp ("14h ago", "2d ago").
        /// Seed posts don't have absolute timestamps — we render the
        /// configured relativeHoursAgo directly so the feed looks
        /// stable regardless of when the user opens the app.
        static func relativeTime(hoursAgo: Int) -> String {
            if hoursAgo < 1 { return "just now" }
            if hoursAgo < 24 { return "\(hoursAgo)h ago" }
            let days = hoursAgo / 24
            if days == 1 { return "1d ago" }
            if days < 7 { return "\(days)d ago" }
            let weeks = days / 7
            if weeks == 1 { return "1w ago" }
            return "\(weeks)w ago"
        }

        static func relativeTime(minutesAgo: Int) -> String {
            if minutesAgo < 1 { return "just now" }
            if minutesAgo < 60 { return "\(minutesAgo)m ago" }
            let hours = minutesAgo / 60
            if hours < 24 { return "\(hours)h ago" }
            let days = hours / 24
            if days == 1 { return "1d ago" }
            return "\(days)d ago"
        }
    }
}

// MARK: - Local reaction state for seed posts

/// Users can tap reactions on seed posts too — their taps are stored
/// locally via @AppStorage since the seed posts don't exist in
/// Supabase. Storing a JSON blob keyed by seed post id so a user's
/// reactions persist across launches.
enum SeedLocalReactions {
    private static let key = "seedPostLocalReactions"

    /// Returns the current user's reaction on a seed post, or nil.
    /// Valid values: "fire" / "heart" / "chef" / nil.
    static func reaction(for postID: String) -> String? {
        guard let data = UserDefaults.standard.data(forKey: key),
              let dict = try? JSONDecoder().decode([String: String].self, from: data)
        else { return nil }
        return dict[postID]
    }

    /// Toggles a reaction on a seed post. Returns the new count delta
    /// for the tapped reaction so the UI can update optimistically.
    static func toggle(reaction: String, on postID: String) {
        var dict = load()
        if dict[postID] == reaction {
            dict.removeValue(forKey: postID)
        } else {
            dict[postID] = reaction
        }
        save(dict)
    }

    static func clear() {
        UserDefaults.standard.removeObject(forKey: key)
    }

    private static func load() -> [String: String] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let dict = try? JSONDecoder().decode([String: String].self, from: data)
        else { return [:] }
        return dict
    }

    private static func save(_ dict: [String: String]) {
        if let data = try? JSONEncoder().encode(dict) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
