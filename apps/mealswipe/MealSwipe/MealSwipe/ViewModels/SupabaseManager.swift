import Foundation
import Supabase

@Observable
@MainActor
final class SupabaseManager {
    static let shared = SupabaseManager()

    let client: SupabaseClient
    var currentUser: UserProfile?

    private init() {
        self.client = SupabaseClient(
            supabaseURL: Secrets.supabaseURL,
            supabaseKey: Secrets.supabasePublishableKey
        )
    }

    // MARK: - Auth

    /// Restore session if one exists, otherwise sign in anonymously.
    func bootstrap() async {
        do {
            let session = try await client.auth.session
            await loadProfile(userID: session.user.id)
        } catch {
            do {
                let session = try await client.auth.signInAnonymously()
                await loadProfile(userID: session.user.id)
            } catch {
                print("supabase bootstrap failed:", error)
            }
        }
    }

    /// Set or update the username for the current auth user.
    func setUsername(_ username: String) async {
        guard let uid = try? await client.auth.session.user.id else { return }
        let trimmed = username.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        struct ProfileUpsert: Encodable {
            let id: UUID
            let username: String
        }
        do {
            try await client
                .from("profiles")
                .upsert(ProfileUpsert(id: uid, username: trimmed), onConflict: "id")
                .execute()
            currentUser = UserProfile(id: uid.uuidString, username: trimmed, avatarURL: nil)
        } catch {
            print("setUsername failed:", error)
        }
    }

    private func loadProfile(userID: UUID) async {
        struct Row: Decodable { let id: UUID; let username: String; let avatar_url: String? }
        do {
            let row: Row = try await client
                .from("profiles")
                .select()
                .eq("id", value: userID)
                .single()
                .execute()
                .value
            currentUser = UserProfile(id: row.id.uuidString, username: row.username, avatarURL: row.avatar_url)
        } catch {
            currentUser = nil
        }
    }

    // MARK: - Reports and blocks (Apple Guideline 1.2)

    /// Submit a content report against a community post. Uses upsert so
    /// that re-reporting the same post updates the existing row rather
    /// than failing on the unique (reporter_id, post_id) constraint.
    func reportPost(postID: String, category: String, details: String?) async throws {
        guard let uid = try? await client.auth.session.user.id,
              let postUUID = UUID(uuidString: postID) else { return }
        struct ReportRow: Encodable {
            let reporter_id: UUID
            let post_id: UUID
            let category: String
            let details: String?
        }
        try await client
            .from("reports")
            .upsert(
                ReportRow(reporter_id: uid, post_id: postUUID, category: category, details: details),
                onConflict: "reporter_id,post_id"
            )
            .execute()
    }

    /// Block another user. After blocking, their posts will be filtered
    /// out of the caller's feed on the next fetch.
    func blockUser(_ blockedID: String) async throws {
        guard let uid = try? await client.auth.session.user.id,
              let blockedUUID = UUID(uuidString: blockedID),
              uid != blockedUUID else { return }
        struct BlockRow: Encodable {
            let blocker_id: UUID
            let blocked_id: UUID
        }
        try await client
            .from("blocks")
            .upsert(
                BlockRow(blocker_id: uid, blocked_id: blockedUUID),
                onConflict: "blocker_id,blocked_id"
            )
            .execute()
    }

    /// Unblock a previously-blocked user.
    func unblockUser(_ blockedID: String) async throws {
        guard let uid = try? await client.auth.session.user.id,
              let blockedUUID = UUID(uuidString: blockedID) else { return }
        try await client
            .from("blocks")
            .delete()
            .eq("blocker_id", value: uid)
            .eq("blocked_id", value: blockedUUID)
            .execute()
    }

    /// Fetch the set of user IDs the current user has blocked. Called on
    /// feed load to filter out posts from blocked users.
    func fetchBlockedUserIDs() async -> Set<String> {
        guard let uid = try? await client.auth.session.user.id else { return [] }
        struct BlockRow: Decodable { let blocked_id: UUID }
        do {
            let rows: [BlockRow] = try await client
                .from("blocks")
                .select("blocked_id")
                .eq("blocker_id", value: uid)
                .execute()
                .value
            return Set(rows.map { $0.blocked_id.uuidString })
        } catch {
            return []
        }
    }

    // MARK: - Account deletion (Apple Guideline 5.1.1(v))

    /// Permanently delete the current user's account, all their content,
    /// and their auth record. Calls the `delete_current_user` RPC which
    /// runs as SECURITY DEFINER and removes photos, profile (cascading
    /// to posts and reactions), and the auth.users row in a single
    /// transaction. After success, the client should clear all local
    /// state and restart the onboarding flow.
    func deleteAccount() async throws {
        try await client
            .rpc("delete_current_user")
            .execute()
        // Deleting auth.users invalidates the session on the server side.
        // Signing out locally clears the refresh token and keychain cache.
        try? await client.auth.signOut()
        currentUser = nil
    }

    // MARK: - Feed

    private struct PostRow: Decodable {
        let id: UUID
        let user_id: UUID
        let recipe_id: String
        let recipe_name: String
        let photo_url: String?
        let caption: String
        let fire_count: Int
        let heart_count: Int
        let chef_count: Int
        let created_at: Date
        let profiles: ProfileEmbed?
        let reactions: [ReactionEmbed]?

        struct ProfileEmbed: Decodable { let username: String }
        struct ReactionEmbed: Decodable { let reaction: String }

        func toModel() -> CommunityPost {
            CommunityPost(
                id: id.uuidString,
                userID: user_id.uuidString,
                username: profiles?.username ?? "anon",
                recipeID: recipe_id,
                recipeName: recipe_name,
                photoURL: photo_url,
                caption: caption,
                fireCount: fire_count,
                heartCount: heart_count,
                chefCount: chef_count,
                createdAt: created_at,
                userReaction: reactions?.first?.reaction
            )
        }
    }

    func fetchFeed(limit: Int = 50) async -> [CommunityPost] {
        let uid = (try? await client.auth.session.user.id)?.uuidString ?? ""
        do {
            let rows: [PostRow] = try await client
                .from("community_posts")
                .select("*, profiles(username), reactions(reaction)")
                .eq("reactions.user_id", value: uid)
                .order("created_at", ascending: false)
                .limit(limit)
                .execute()
                .value
            return rows.map { $0.toModel() }
        } catch {
            print("fetchFeed failed:", error)
            return []
        }
    }

    // MARK: - Create post

    func createPost(recipeID: String, recipeName: String, caption: String, photoData: Data?) async -> CommunityPost? {
        guard let uid = try? await client.auth.session.user.id else { return nil }

        // Apple Guideline 1.2 — defense-in-depth content filter. The
        // client-side PostCookView should also check this before calling
        // createPost, but we re-check here so bypasses (via URL schemes,
        // debugger, etc.) still hit the filter.
        if ContentFilter.check(caption) != nil {
            print("createPost blocked by content filter")
            return nil
        }

        var photoURL: String? = nil
        if let data = photoData {
            let path = "\(uid.uuidString)/\(UUID().uuidString).jpg"
            do {
                try await client.storage
                    .from("post_photos")
                    .upload(path, data: data, options: FileOptions(contentType: "image/jpeg", upsert: false))
                photoURL = try client.storage.from("post_photos").getPublicURL(path: path).absoluteString
            } catch {
                print("photo upload failed:", error)
            }
        }

        struct Insert: Encodable {
            let user_id: UUID
            let recipe_id: String
            let recipe_name: String
            let photo_url: String?
            let caption: String
        }
        struct Inserted: Decodable { let id: UUID; let created_at: Date }

        do {
            let row: Inserted = try await client
                .from("community_posts")
                .insert(Insert(user_id: uid, recipe_id: recipeID, recipe_name: recipeName, photo_url: photoURL, caption: caption), returning: .representation)
                .select("id, created_at")
                .single()
                .execute()
                .value
            return CommunityPost(
                id: row.id.uuidString,
                userID: uid.uuidString,
                username: currentUser?.username ?? "You",
                recipeID: recipeID,
                recipeName: recipeName,
                photoURL: photoURL,
                caption: caption,
                fireCount: 0,
                heartCount: 0,
                chefCount: 0,
                createdAt: row.created_at,
                userReaction: nil
            )
        } catch {
            print("createPost failed:", error)
            return nil
        }
    }

    // MARK: - Reactions

    func toggleReaction(postID: String, reaction: String) async {
        guard let pid = UUID(uuidString: postID) else { return }
        struct Args: Encodable { let p_post_id: UUID; let p_reaction: String }
        do {
            try await client.rpc("toggle_reaction", params: Args(p_post_id: pid, p_reaction: reaction)).execute()
        } catch {
            print("toggleReaction failed:", error)
        }
    }
}
