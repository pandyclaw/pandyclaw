import Foundation
import Supabase
import os

/// Unified logger for Supabase-facing operations. Marked with category
/// "supabase" so it can be filtered separately in Console.app. Privacy
/// qualifiers on interpolated values (`privacy: .private`) cause the
/// value to be redacted as `<private>` in release builds and sysdiagnose
/// logs — this matters because error descriptions from the Supabase SDK
/// often include user IDs, post IDs, and occasionally row contents.
private let log = Logger(subsystem: "com.pandyclaw.MealSwipe", category: "supabase")

@Observable
@MainActor
final class SupabaseManager {
    static let shared = SupabaseManager()

    let client: SupabaseClient
    var currentUser: UserProfile?

    private init() {
        self.client = SupabaseClient(
            supabaseURL: Secrets.supabaseURL,
            supabaseKey: Secrets.supabasePublishableKey,
            options: .init(
                auth: .init(
                    autoRefreshToken: true,
                    // Opt-in to the new session emission behavior per
                    // supabase-swift#822 — suppresses the deprecation
                    // warning about local session emission.
                    emitLocalSessionAsInitialSession: true
                )
            )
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
                log.error("supabase bootstrap failed: \(error.localizedDescription, privacy: .private)")
            }
        }
    }

    /// Error type surfaced to the UI when setUsername rejects the
    /// requested username for policy reasons.
    enum UsernameError: Error, LocalizedError {
        case empty
        case tooShort
        case tooLong
        case invalidCharacters
        case containsURL
        case contentPolicy(String)

        var errorDescription: String? {
            switch self {
            case .empty:              return "Please enter a username."
            case .tooShort:           return "Username must be at least 2 characters."
            case .tooLong:            return "Username must be 24 characters or fewer."
            case .invalidCharacters:  return "Username can only contain letters, numbers, periods, and underscores."
            case .containsURL:        return "Usernames cannot contain links."
            case .contentPolicy(let msg): return msg
            }
        }
    }

    /// Set or update the username for the current auth user. Throws
    /// on policy rejection so the UI can show a specific error message.
    ///
    /// Applies the same ContentFilter used on post captions so a user
    /// cannot pick a slur, threat, spam, or drug-solicitation username
    /// that would then appear on every post they make. Also enforces
    /// a conservative character set (letters, digits, period,
    /// underscore) that matches what the community-guidelines.html
    /// doc promises and blocks embedded URLs outright.
    func setUsername(_ username: String) async throws {
        let trimmed = username.trimmingCharacters(in: .whitespacesAndNewlines)

        // Length + charset gates first — cheap and deterministic.
        guard !trimmed.isEmpty else { throw UsernameError.empty }
        guard trimmed.count >= 2 else { throw UsernameError.tooShort }
        guard trimmed.count <= 24 else { throw UsernameError.tooLong }
        let allowed = CharacterSet.letters
            .union(.decimalDigits)
            .union(CharacterSet(charactersIn: "._"))
        guard trimmed.unicodeScalars.allSatisfy({ allowed.contains($0) }) else {
            throw UsernameError.invalidCharacters
        }
        // Even though the charset above already blocks `/`, explicitly
        // check for URL-like patterns for a clearer error message.
        if trimmed.range(of: #"https?://|www\.|\.com\b|\.net\b"#,
                         options: [.regularExpression, .caseInsensitive]) != nil {
            throw UsernameError.containsURL
        }
        // Community Guidelines filter (Apple 1.2) — applied to the
        // username string identically to post captions.
        if let reason = ContentFilter.check(trimmed) {
            throw UsernameError.contentPolicy(reason.userMessage)
        }

        guard let uid = try? await client.auth.session.user.id else { return }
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
            log.error("setUsername failed: \(error.localizedDescription, privacy: .private)")
            throw error
        }
    }

    private func loadProfile(userID: UUID) async {
        struct Row: Decodable {
            let id: UUID; let username: String; let avatar_url: String?
            let pro_override: Bool?
        }
        do {
            let row: Row = try await client
                .from("profiles")
                .select()
                .eq("id", value: userID)
                .single()
                .execute()
                .value
            currentUser = UserProfile(
                id: row.id.uuidString,
                username: row.username,
                avatarURL: row.avatar_url,
                proOverride: row.pro_override ?? false
            )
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

    /// Submit a report against a recipe (wrong image, missing allergen,
    /// incorrect ingredients, etc.). Uses upsert so re-reporting the same
    /// recipe updates the existing row.
    func reportRecipe(recipeID: String, category: String, details: String?) async throws {
        guard let uid = try? await client.auth.session.user.id else { return }
        struct ReportRow: Encodable {
            let reporter_id: UUID
            let recipe_id: String
            let category: String
            let details: String?
        }
        try await client
            .from("recipe_reports")
            .upsert(
                ReportRow(reporter_id: uid, recipe_id: recipeID, category: category, details: details),
                onConflict: "reporter_id,recipe_id"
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

    // MARK: - Data export (GDPR Art. 20 / CPRA § 1798.130 portability)

    /// Assembles the authenticated user's data into a single JSON blob
    /// suitable for sharing via the iOS share sheet (email, Files,
    /// Dropbox, etc.). Fetches:
    ///   - Profile (username, anonymous user id)
    ///   - Community posts authored by the user
    ///   - Reactions given by the user
    ///   - User-submitted recipes
    ///   - Reports filed by the user
    ///   - Blocks created by the user
    ///
    /// Returns the serialized JSON Data on success, nil on any fetch
    /// failure. The data is assembled client-side from the live Supabase
    /// tables, so there is no separate export endpoint to maintain.
    func exportMyData() async -> Data? {
        guard let uid = try? await client.auth.session.user.id else { return nil }

        // Schemas for the export payload — kept local to this method
        // so the export format stays self-contained and can be tweaked
        // without touching anything that decodes the live feed.
        struct Export: Encodable {
            let exportGeneratedAt: Date
            let schemaVersion: Int
            let profile: ProfileExport
            let posts: [PostExport]
            let reactions: [ReactionExport]
            let userRecipes: [RecipeExport]
            let reports: [ReportExport]
            let blocks: [BlockExport]
        }
        struct ProfileExport: Codable {
            let id: UUID
            let username: String?
            let avatarURL: String?
            let createdAt: Date?
        }
        struct PostExport: Codable {
            let id: UUID
            let recipeID: String
            let userRecipeID: UUID?
            let recipeName: String
            let caption: String
            let photoURL: String?
            let fireCount: Int
            let heartCount: Int
            let chefCount: Int
            let createdAt: Date
        }
        struct ReactionExport: Codable {
            let postID: UUID
            let reaction: String
            let createdAt: Date
        }
        struct RecipeExport: Codable {
            let id: UUID
            let name: String
            let cuisine: String?
            let mood: String?
            let prepTime: Int?
            let cookTime: Int?
            let servings: Int?
            let difficulty: Int?
            let ingredients: [ExportIngredient]
            let steps: [String]
            let allergens: [String]
            let photoURL: String?
            let createdAt: Date
        }
        struct ExportIngredient: Codable {
            let amount: String
            let unit: String
            let name: String
        }
        struct ReportExport: Codable {
            let postID: UUID
            let category: String
            let details: String?
            let status: String
            let createdAt: Date
        }
        struct BlockExport: Codable {
            let blockedID: UUID
            let createdAt: Date
        }

        // --- Profile ---
        struct ProfileRow: Decodable {
            let id: UUID
            let username: String?
            let avatar_url: String?
            let created_at: Date?
        }
        let profile: ProfileExport
        do {
            let row: ProfileRow = try await client
                .from("profiles")
                .select("id, username, avatar_url, created_at")
                .eq("id", value: uid)
                .single()
                .execute()
                .value
            profile = ProfileExport(
                id: row.id,
                username: row.username,
                avatarURL: row.avatar_url,
                createdAt: row.created_at
            )
        } catch {
            log.error("exportMyData profile fetch failed: \(error.localizedDescription, privacy: .private)")
            return nil
        }

        // --- Posts ---
        struct PostRow: Decodable {
            let id: UUID
            let recipe_id: String
            let user_recipe_id: UUID?
            let recipe_name: String
            let caption: String
            let photo_url: String?
            let fire_count: Int
            let heart_count: Int
            let chef_count: Int
            let created_at: Date
        }
        let posts: [PostExport]
        do {
            let rows: [PostRow] = try await client
                .from("community_posts")
                .select("id, recipe_id, user_recipe_id, recipe_name, caption, photo_url, fire_count, heart_count, chef_count, created_at")
                .eq("user_id", value: uid)
                .order("created_at", ascending: false)
                .execute()
                .value
            posts = rows.map {
                PostExport(
                    id: $0.id,
                    recipeID: $0.recipe_id,
                    userRecipeID: $0.user_recipe_id,
                    recipeName: $0.recipe_name,
                    caption: $0.caption,
                    photoURL: $0.photo_url,
                    fireCount: $0.fire_count,
                    heartCount: $0.heart_count,
                    chefCount: $0.chef_count,
                    createdAt: $0.created_at
                )
            }
        } catch {
            log.error("exportMyData posts fetch failed: \(error.localizedDescription, privacy: .private)")
            return nil
        }

        // --- Reactions ---
        struct ReactionRow: Decodable {
            let post_id: UUID
            let reaction: String
            let created_at: Date
        }
        var reactions: [ReactionExport] = []
        do {
            let rows: [ReactionRow] = try await client
                .from("reactions")
                .select("post_id, reaction, created_at")
                .eq("user_id", value: uid)
                .execute()
                .value
            reactions = rows.map {
                ReactionExport(postID: $0.post_id, reaction: $0.reaction, createdAt: $0.created_at)
            }
        } catch {
            log.error("exportMyData reactions fetch failed: \(error.localizedDescription, privacy: .private)")
        }

        // --- User recipes ---
        var userRecipes: [RecipeExport] = []
        do {
            struct URRow: Decodable {
                let id: UUID
                let name: String
                let cuisine: String?
                let mood: String?
                let prep_time: Int?
                let cook_time: Int?
                let servings: Int?
                let difficulty: Int?
                let ingredients: [ExportIngredient]
                let steps: [String]
                let allergens: [String]
                let photo_url: String?
                let created_at: Date
            }
            let rows: [URRow] = try await client
                .from("user_recipes")
                .select("id, name, cuisine, mood, prep_time, cook_time, servings, difficulty, ingredients, steps, allergens, photo_url, created_at")
                .eq("user_id", value: uid)
                .execute()
                .value
            userRecipes = rows.map {
                RecipeExport(
                    id: $0.id,
                    name: $0.name,
                    cuisine: $0.cuisine,
                    mood: $0.mood,
                    prepTime: $0.prep_time,
                    cookTime: $0.cook_time,
                    servings: $0.servings,
                    difficulty: $0.difficulty,
                    ingredients: $0.ingredients,
                    steps: $0.steps,
                    allergens: $0.allergens,
                    photoURL: $0.photo_url,
                    createdAt: $0.created_at
                )
            }
        } catch {
            log.error("exportMyData user recipes fetch failed: \(error.localizedDescription, privacy: .private)")
        }

        // --- Reports ---
        struct ReportRow: Decodable {
            let post_id: UUID
            let category: String
            let details: String?
            let status: String
            let created_at: Date
        }
        var reports: [ReportExport] = []
        do {
            let rows: [ReportRow] = try await client
                .from("reports")
                .select("post_id, category, details, status, created_at")
                .eq("reporter_id", value: uid)
                .execute()
                .value
            reports = rows.map {
                ReportExport(postID: $0.post_id, category: $0.category, details: $0.details, status: $0.status, createdAt: $0.created_at)
            }
        } catch {
            log.error("exportMyData reports fetch failed: \(error.localizedDescription, privacy: .private)")
        }

        // --- Blocks ---
        struct BlockRow: Decodable {
            let blocked_id: UUID
            let created_at: Date
        }
        var blocks: [BlockExport] = []
        do {
            let rows: [BlockRow] = try await client
                .from("blocks")
                .select("blocked_id, created_at")
                .eq("blocker_id", value: uid)
                .execute()
                .value
            blocks = rows.map {
                BlockExport(blockedID: $0.blocked_id, createdAt: $0.created_at)
            }
        } catch {
            log.error("exportMyData blocks fetch failed: \(error.localizedDescription, privacy: .private)")
        }

        let payload = Export(
            exportGeneratedAt: Date(),
            schemaVersion: 1,
            profile: profile,
            posts: posts,
            reactions: reactions,
            userRecipes: userRecipes,
            reports: reports,
            blocks: blocks
        )

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return try? encoder.encode(payload)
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

        struct ProfileEmbed: Decodable { let username: String; let rank_title: String? }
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
                userReaction: reactions?.first?.reaction,
                status: .published,
                rankTitle: profiles?.rank_title
            )
        }
    }

    func fetchFeed(limit: Int = 50) async -> [CommunityPost] {
        let uid = (try? await client.auth.session.user.id)?.uuidString ?? ""
        do {
            let rows: [PostRow] = try await client
                .from("community_posts")
                .select("*, profiles(username, rank_title), reactions(reaction)")
                .eq("reactions.user_id", value: uid)
                .order("created_at", ascending: false)
                .limit(limit)
                .execute()
                .value
            return rows.map { $0.toModel() }
        } catch {
            log.error("fetchFeed failed: \(error.localizedDescription, privacy: .private)")
            return []
        }
    }

    // MARK: - Create post (catalog recipe)

    private var lastPostTime: Date?
    private let postCooldown: TimeInterval = 30

    // Rate limits — prevents spam + controls GPT moderation cost
    private var hourlyPostCount: Int = 0
    private var hourlyResetDate: Date = .distantPast
    private var dailyPostCount: Int = 0
    private var dailyResetDate: Date = .distantPast
    private var monthlyPostCount: Int = 0
    private var monthlyResetDate: Date = .distantPast

    private let maxPostsPerHour = 10
    private let maxPostsPerDay = 30
    private let maxPostsPerMonth = 200

    private func checkRateLimits() -> Bool {
        let now = Date()

        // Hourly reset
        if now.timeIntervalSince(hourlyResetDate) > 3600 {
            hourlyPostCount = 0
            hourlyResetDate = now
        }

        // Daily reset
        if !Calendar.current.isDate(now, inSameDayAs: dailyResetDate) {
            dailyPostCount = 0
            dailyResetDate = now
        }

        // Monthly reset
        let nowMonth = Calendar.current.component(.month, from: now)
        let resetMonth = Calendar.current.component(.month, from: monthlyResetDate)
        if nowMonth != resetMonth {
            monthlyPostCount = 0
            monthlyResetDate = now
        }

        if hourlyPostCount >= maxPostsPerHour {
            log.notice("Post blocked — hourly limit (\(maxPostsPerHour)/hr)")
            return false
        }
        if dailyPostCount >= maxPostsPerDay {
            log.notice("Post blocked — daily limit (\(maxPostsPerDay)/day)")
            return false
        }
        if monthlyPostCount >= maxPostsPerMonth {
            log.notice("Post blocked — monthly limit (\(maxPostsPerMonth)/mo)")
            return false
        }
        return true
    }

    private func recordPost() {
        lastPostTime = Date()
        hourlyPostCount += 1
        dailyPostCount += 1
        monthlyPostCount += 1
    }

    func createPost(recipeID: String, recipeName: String, caption: String, photoData: Data?) async -> CommunityPost? {
        if let last = lastPostTime, Date().timeIntervalSince(last) < postCooldown { return nil }
        guard checkRateLimits() else {
            log.notice("Post blocked — hourly rate limit (\(maxPostsPerHour)/hr)")
            return nil
        }
        guard let uid = try? await client.auth.session.user.id else { return nil }

        // Apple Guideline 1.2 — defense-in-depth content filter. The
        // client-side PostCookView should also check this before calling
        // createPost, but we re-check here so bypasses (via URL schemes,
        // debugger, etc.) still hit the filter.
        if ContentFilter.check(caption) != nil {
            log.notice("createPost blocked by content filter")
            return nil
        }

        var photoURL: String? = nil
        if let data = photoData {
            photoURL = await uploadPostPhoto(data: data, ownerUID: uid)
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
            recordPost()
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
                userReaction: nil,
                status: .published
            )
        } catch {
            log.error("createPost failed: \(error.localizedDescription, privacy: .private)")
            return nil
        }
    }

    // MARK: - Create user recipe (custom)

    // Post cooldown applies to user recipe posts too

    /// Creates a user-submitted recipe in the user_recipes table and
    /// attaches it to a new community post. Returns the resulting
    /// CommunityPost on success, or nil on any failure (photo upload,
    /// recipe insert, content filter, post insert). Caller should
    /// surface a generic "couldn't share" error.
    func createUserRecipePost(_ recipe: UserRecipe, caption: String, photoData: Data?) async -> CommunityPost? {
        if let last = lastPostTime, Date().timeIntervalSince(last) < postCooldown { return nil }
        guard checkRateLimits() else {
            log.notice("User recipe post blocked — hourly rate limit")
            return nil
        }
        guard let uid = try? await client.auth.session.user.id else { return nil }

        // Apply the content filter to both the caption AND every
        // user-facing text field in the recipe itself, since the
        // recipe is publicly visible alongside the post.
        if ContentFilter.check(caption) != nil ||
           ContentFilter.check(recipe.name) != nil ||
           recipe.steps.contains(where: { ContentFilter.check($0) != nil }) ||
           recipe.ingredients.contains(where: {
               ContentFilter.check($0.name) != nil ||
               ContentFilter.check($0.amount) != nil ||
               ContentFilter.check($0.unit) != nil
           }) {
            log.notice("createUserRecipePost blocked by content filter")
            return nil
        }

        var photoURL: String? = nil
        if let data = photoData {
            photoURL = await uploadPostPhoto(data: data, ownerUID: uid)
        }

        // 1. Insert the user_recipes row.
        struct RecipeInsert: Encodable {
            let user_id: UUID
            let name: String
            let cuisine: String?
            let mood: String?
            let prep_time: Int
            let cook_time: Int
            let servings: Int
            let difficulty: Int
            let ingredients: [IngredientJSON]
            let steps: [String]
            let allergens: [String]
            let photo_url: String?
        }
        struct IngredientJSON: Encodable {
            let amount: String
            let unit: String
            let name: String
        }
        struct RecipeRow: Decodable { let id: UUID; let created_at: Date }

        let recipePayload = RecipeInsert(
            user_id: uid,
            name: recipe.name,
            cuisine: recipe.cuisine,
            mood: recipe.mood,
            prep_time: recipe.prepTime,
            cook_time: recipe.cookTime,
            servings: recipe.servings,
            difficulty: recipe.difficulty,
            ingredients: recipe.ingredients.map { IngredientJSON(amount: $0.amount, unit: $0.unit, name: $0.name) },
            steps: recipe.steps,
            allergens: recipe.allergens,
            photo_url: photoURL
        )

        let insertedRecipe: RecipeRow
        do {
            insertedRecipe = try await client
                .from("user_recipes")
                .insert(recipePayload, returning: .representation)
                .select("id, created_at")
                .single()
                .execute()
                .value
        } catch {
            log.error("createUserRecipe failed: \(error.localizedDescription, privacy: .private)")
            return nil
        }

        // 2. Insert the community post referencing the new user_recipe row.
        //    recipe_id is left blank because the new user_recipe_id
        //    column points at the full user recipe.
        struct PostInsert: Encodable {
            let user_id: UUID
            let recipe_id: String
            let user_recipe_id: UUID
            let recipe_name: String
            let photo_url: String?
            let caption: String
        }
        struct PostRow: Decodable { let id: UUID; let created_at: Date }

        do {
            let postRow: PostRow = try await client
                .from("community_posts")
                .insert(
                    PostInsert(
                        user_id: uid,
                        recipe_id: "",
                        user_recipe_id: insertedRecipe.id,
                        recipe_name: recipe.name,
                        photo_url: photoURL,
                        caption: caption
                    ),
                    returning: .representation
                )
                .select("id, created_at")
                .single()
                .execute()
                .value
            recordPost()
            return CommunityPost(
                id: postRow.id.uuidString,
                userID: uid.uuidString,
                username: currentUser?.username ?? "You",
                recipeID: insertedRecipe.id.uuidString,
                recipeName: recipe.name,
                photoURL: photoURL,
                caption: caption,
                fireCount: 0,
                heartCount: 0,
                chefCount: 0,
                createdAt: postRow.created_at,
                userReaction: nil,
                status: .published
            )
        } catch {
            log.error("createUserRecipePost post insert failed: \(error.localizedDescription, privacy: .private)")
            return nil
        }
    }

    /// Shared photo upload helper used by both the catalog-recipe and
    /// user-recipe post paths. Strips EXIF/GPS metadata from the image
    /// data before upload so the public URL cannot leak location or
    /// device info. Returns the public URL on success, nil on any
    /// failure (the post is still created with photo_url = nil).
    private func uploadPostPhoto(data: Data, ownerUID: UUID) async -> String? {
        // Strip EXIF / GPS / maker metadata client-side. The privacy
        // policy promises no location collection — if we uploaded the
        // raw bytes, that promise would be false the moment a user
        // posts a photo they took with Location Services enabled.
        let sanitized = PhotoSanitizer.stripEXIF(data)

        let path = "\(ownerUID.uuidString)/\(UUID().uuidString).jpg"
        do {
            try await client.storage
                .from("post_photos")
                .upload(path, data: sanitized, options: FileOptions(contentType: "image/jpeg", upsert: false))
            return try client.storage.from("post_photos").getPublicURL(path: path).absoluteString
        } catch {
            log.error("photo upload failed: \(error.localizedDescription, privacy: .private)")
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
            log.error("toggleReaction failed: \(error.localizedDescription, privacy: .private)")
        }
    }
}
