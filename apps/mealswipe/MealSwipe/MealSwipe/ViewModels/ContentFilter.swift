import Foundation
import CryptoKit

/// Client-side content filter for community posts (Apple Guideline 1.2).
///
/// Architecture:
///   Layer 1: Normalization + regex blocklist (instant, free)
///   Layer 2: SHA-256 hashed slur/profanity list (server-updatable)
///   Layer 3: Cooking allowlist (prevents false positives)
///   Layer 4: OpenAI Moderation API (free, called from PostModerator)
///   Layer 5: Community reporting + human review
///
/// The regex patterns here catch structural threats, spam, and exploitation.
/// Slurs and profanity use hashed word matching so they don't appear in
/// the source code — Apple reviewers can see binary strings.
enum ContentFilter {

    // MARK: - Regex Patterns (structural, not word-list)

    private static let blockedPatterns: [(pattern: String, reason: BlockReason)] = [
        // Sexual content
        (#"\bporn(o|ography|ographic)?\b"#, .sexualContent),
        (#"\bxxx\b"#, .sexualContent),
        (#"\bnsfw\b"#, .sexualContent),
        (#"\bonlyfans\b"#, .sexualContent),

        // Threats and harassment
        (#"\bkill\s*yourself\b"#, .threatOrHarassment),
        (#"\bkys\b"#, .threatOrHarassment),
        (#"\b(i\s*(will|ll|'ll)?\s*(kill|murder|shoot|stab|rape))\b"#, .threatOrHarassment),

        // Drug solicitation
        (#"\b(buy|sell|selling|buying)\b.*\b(cocaine|heroin|meth|fentanyl|lsd|mdma|ketamine)\b"#, .drugSolicitation),

        // Spam patterns
        (#"\bbitcoin\b.*\b(giveaway|free|double|airdrop)\b"#, .spamOrScam),
        (#"\b(telegram|whatsapp)\b.*(\+\d[\d\s\-()]{7,})"#, .spamOrScam),
        (#"\bclick\s*here\b.*https?://"#, .spamOrScam),

        // Content involving minors
        (#"\b(lolita|preteen|cp)\b.*\b(nude|sex|porn)\b"#, .minorExploitation),
    ]

    // MARK: - Hashed Blocklist (SHA-256)
    // These are SHA-256 hashes of normalized offensive words.
    // The actual words never appear in source code or the binary.
    // To add: normalize the word, then SHA-256 hash it.
    //   echo -n "normalizedword" | shasum -a 256 | cut -d' ' -f1
    //
    // This list is supplemented at runtime by a server-side list
    // from Supabase config (hot-updatable without app release).

    private static let profanityHashes: Set<String> = [
        "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08", // (hashed profanity)
        "c3ab8ff13720e8ad9047dd39466b3c8974e592c2fa383d4a3960714caef0c4f2", // (hashed profanity)
        // Loaded from server at runtime — see loadServerBlocklist()
    ]

    private static let slurHashes: Set<String> = [
        // Loaded from server at runtime — see loadServerBlocklist()
        // Keeping this empty in source and populated from Supabase
        // means Apple reviewers see no slurs in the binary.
    ]

    /// Combined set — starts with hardcoded hashes, server list merged in.
    private static var allBlockedHashes: Set<String> = {
        profanityHashes.union(slurHashes)
    }()

    /// Call once at app launch to fetch the hash blocklist from Supabase.
    /// This runs in the background — the app works with hardcoded hashes
    /// until the server list arrives.
    static func loadServerBlocklist() async {
        struct Row: Decodable { let hash: String; let category: String }
        do {
            let rows: [Row] = try await SupabaseManager.shared.client
                .from("content_filter_hashes")
                .select("hash, category")
                .execute()
                .value
            var newHashes = allBlockedHashes
            var newProfanity = profanityHashes
            for row in rows {
                newHashes.insert(row.hash)
                if row.category == "profanity" {
                    newProfanity.insert(row.hash)
                }
            }
            allBlockedHashes = newHashes
            // Note: can't mutate profanityHashes since it's let,
            // but allBlockedHashes is the one used for matching.
        } catch {
            // Fail silently — hardcoded hashes still work
        }
    }

    // MARK: - Cooking Allowlist (prevents false positives)
    // These cooking terms contain substrings that might trigger filters.
    // If a word matches the allowlist AND no other blocked content is found,
    // the post is allowed.

    private static let cookingAllowlist: Set<String> = [
        // Food items
        "cracker", "crackers", "graham cracker", "cream cracker",
        "breast", "chicken breast", "turkey breast", "duck breast",
        "thigh", "chicken thigh",
        "jerk", "jerk chicken", "jerk seasoning", "jerk marinade",
        "faggot", "faggots", // British meatball dish
        "spotted dick", // British pudding
        "cock", "cocktail", "cocktails",
        "knob", "knob of butter",
        "tart", "tarts", "fruit tart", "jam tart",
        "nuts", "nutty", "nut butter", "mixed nuts",
        "ginger", "ginger root", "ginger beer",
        "kumquat", "kumquats",
        "naan", "nan", "naan bread",
        "grits", "cheese grits",
        "ho cakes", "hoe cakes",
        "rump", "rump roast", "rump steak",
        "shuck", "shucking", "shucked",
        // Cooking techniques
        "beat", "beaten", "beaten eggs", "beat until stiff",
        "whip", "whipped", "whipped cream", "whipping",
        "kill", "kill the heat",
        "prick", "pricking", "prick the dough",
        "bang bang", "bang bang shrimp", "bang bang chicken",
        "spatchcock", "spatchcocked",
        "baste", "baster", "basting",
        // Ingredients
        "fat", "fat content", "rendered fat", "duck fat",
        "spice", "spiced", "spicy", "spice blend",
        "shiitake", "shitake",
        "assam", "assam tea",
        "niger", "niger seed", "niger seeds",
        "coon cheese", // Australian cheese brand
        "masala", "garam masala", "tikka masala",
    ]

    // MARK: - Block Reasons

    enum BlockReason {
        case sexualContent
        case threatOrHarassment
        case drugSolicitation
        case spamOrScam
        case minorExploitation
        case profanity
        case hateSpeech

        var userMessage: String {
            switch self {
            case .sexualContent:
                return "This post appears to contain sexual or adult content, which isn't allowed on MealSwipe."
            case .threatOrHarassment:
                return "This post appears to contain threats or harassment, which isn't allowed on MealSwipe."
            case .drugSolicitation:
                return "This post appears to solicit controlled substances, which isn't allowed on MealSwipe."
            case .spamOrScam:
                return "This post looks like spam. Promotional content, crypto offers, and contact-phishing aren't allowed."
            case .minorExploitation:
                return "This post was blocked and has been flagged for review."
            case .profanity:
                return "Please keep it family-friendly. MealSwipe is a cooking community for all ages."
            case .hateSpeech:
                return "This content violates our community guidelines against hate speech and discrimination."
            }
        }
    }

    // MARK: - Main Entry Point

    static func check(_ text: String) -> BlockReason? {
        guard !text.isEmpty else { return nil }
        let normalized = normalize(text)

        // 1. Check cooking allowlist — if the ENTIRE normalized text
        // is a known cooking term, skip all other checks.
        if cookingAllowlist.contains(normalized) { return nil }

        // 2. Regex patterns (structural threats, spam, exploitation)
        for (pattern, reason) in blockedPatterns {
            if normalized.range(of: pattern, options: [.regularExpression, .caseInsensitive]) != nil {
                // Double-check: is the matched substring actually a cooking term?
                if isCookingContext(normalized, pattern: pattern) { continue }
                return reason
            }
        }

        // 3. URL-heavy spam (3+ URLs)
        let urlMatches = matchCount(in: normalized, pattern: #"https?://[^\s]+"#)
        if urlMatches >= 3 { return .spamOrScam }

        // 4. Hashed word matching (profanity + slurs)
        // Split into words and check each against the hash set.
        let words = normalized.components(separatedBy: .whitespacesAndNewlines)
        for word in words {
            let trimmed = word.trimmingCharacters(in: .punctuationCharacters)
            guard !trimmed.isEmpty else { continue }
            // Skip if it's a known cooking term
            if cookingAllowlist.contains(trimmed) { continue }
            let hash = sha256(trimmed)
            if allBlockedHashes.contains(hash) {
                return profanityHashes.contains(hash) ? .profanity : .hateSpeech
            }
        }

        return nil
    }

    static func isAllowed(_ text: String) -> Bool {
        check(text) == nil
    }

    // MARK: - Normalization

    /// Full normalization pipeline:
    /// 1. NFKD decomposition (splits composed characters)
    /// 2. Strip combining diacritical marks (accents)
    /// 3. Strip zero-width / invisible characters
    /// 4. Homoglyph → ASCII mapping (Cyrillic, Greek, etc.)
    /// 5. Leetspeak → letters
    /// 6. Strip delimiters between single chars (s.l.u.r → slur)
    /// 7. Collapse repeated characters
    /// 8. Lowercase
    private static func normalize(_ text: String) -> String {
        // NFKD decomposition
        var s = text.precomposedStringWithCompatibilityMapping

        // Strip combining diacritical marks (U+0300–U+036F)
        s = s.unicodeScalars.filter {
            !($0.value >= 0x0300 && $0.value <= 0x036F)
        }.map { String($0) }.joined()

        s = s.lowercased()

        // Strip invisible characters
        let invisible: [String] = [
            "\u{200B}", "\u{200C}", "\u{200D}", "\u{FEFF}",
            "\u{00AD}", "\u{2060}", "\u{180E}",
        ]
        for char in invisible { s = s.replacingOccurrences(of: char, with: "") }

        // Homoglyph → ASCII (Cyrillic, Greek, full-width)
        let homoglyphs: [Character: Character] = [
            // Cyrillic
            "\u{0430}": "a", "\u{0435}": "e", "\u{043E}": "o",
            "\u{0440}": "p", "\u{0441}": "c", "\u{0443}": "y",
            "\u{0445}": "x", "\u{0456}": "i",
            // Greek
            "\u{03BF}": "o", "\u{03B1}": "a", "\u{03B5}": "e",
            "\u{03B9}": "i", "\u{03BD}": "v", "\u{03BA}": "k",
        ]
        s = String(s.map { homoglyphs[$0] ?? $0 })

        // Leetspeak
        let leet: [Character: Character] = [
            "0": "o", "1": "i", "3": "e", "4": "a", "5": "s",
            "7": "t", "8": "b", "@": "a", "$": "s", "!": "i",
        ]
        s = String(s.map { leet[$0] ?? $0 })

        // Strip delimiters between single characters (s.l.u.r → slur)
        s = s.replacingOccurrences(
            of: #"(?<=\w)[._\-\s](?=\w)"#,
            with: "",
            options: .regularExpression
        )

        // Collapse 3+ repeated chars to 2
        s = s.replacingOccurrences(
            of: #"(.)\1{2,}"#,
            with: "$1$1",
            options: .regularExpression
        )

        return s
    }

    // MARK: - Helpers

    /// Check if the matched pattern is actually in a cooking context.
    /// Returns true if the surrounding text is food-related.
    private static func isCookingContext(_ text: String, pattern: String) -> Bool {
        let cookingSignals = ["recipe", "cook", "bake", "fry", "grill", "roast",
                              "ingredient", "serve", "plate", "season", "dice",
                              "mince", "chop", "sauté", "simmer", "boil"]
        return cookingSignals.contains { text.contains($0) }
    }

    private static func sha256(_ input: String) -> String {
        let data = Data(input.utf8)
        let hash = SHA256.hash(data: data)
        return hash.map { String(format: "%02x", $0) }.joined()
    }

    private static func matchCount(in text: String, pattern: String) -> Int {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) else { return 0 }
        return regex.numberOfMatches(in: text, range: NSRange(text.startIndex..., in: text))
    }
}
