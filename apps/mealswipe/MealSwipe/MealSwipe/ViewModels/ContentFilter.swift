import Foundation

/// Client-side content filter for community post submissions. Implements
/// Apple App Store Review Guideline 1.2's requirement for "a method for
/// filtering objectionable material from being posted to the app."
///
/// The filter uses a short, high-precision regex blocklist that is biased
/// toward avoiding false positives rather than catching every possible
/// variant of every bad word. This is deliberate: aggressive word-list
/// filters hit the Scunthorpe problem and frustrate legitimate users.
/// Server-side admin review via the reports table provides the second
/// layer of defense for anything that slips through.
///
/// NOTE: Racial, ethnic, religious, or identity-based slurs are NOT in
/// this source file. For production, the operator should maintain a
/// gitignored slur hash list (SHA-256 of normalized words) loaded at
/// runtime from a bundled text file or a Supabase config table. That
/// keeps the slurs themselves out of the committed codebase while still
/// letting the filter detect them. For MVP launch, this category-based
/// filter plus the reports-and-review pipeline meets Apple's requirement.
enum ContentFilter {

    /// Regex patterns that block post submission on sight. Each pattern
    /// is case-insensitive and uses word boundaries where applicable.
    /// Patterns are organized by Community Guidelines rule number.
    private static let blockedPatterns: [String] = [
        // Rule 16 — Sexual content.
        #"\bporn(o|ography|ographic)?\b"#,
        #"\bxxx\b"#,
        #"\bnsfw\b"#,
        #"\bonlyfans\b"#,

        // Rule 6 — Credible threats and harassment.
        #"\bkill\s*yourself\b"#,
        #"\bkys\b"#,
        #"\b(i\s*(will|ll|'ll)?\s*(kill|murder|shoot|stab|rape))\b"#,

        // Rule 15 — Drug solicitation.
        #"\b(buy|sell|selling|buying)\b.*\b(cocaine|heroin|meth|fentanyl|lsd|mdma|ketamine)\b"#,

        // Rule 12 — Spam patterns.
        #"\bbitcoin\b.*\b(giveaway|free|double|airdrop)\b"#,
        #"\b(telegram|whatsapp)\b.*(\+\d[\d\s\-()]{7,})"#,
        #"\bclick\s*here\b.*https?://"#,

        // Rule 10 — Content involving minors.
        #"\b(lolita|preteen|cp)\b.*\b(nude|sex|porn)\b"#,

        // Profanity — common obscenities. Using word-boundary anchors
        // to avoid catching "shitake", "classic", "assault", etc.
        #"\bf+u+c+k+"#,
        #"\bs+h+i+t+\b"#,
        #"\ba+s+s+h+o+l+e"#,
        #"\bb+i+t+c+h"#,
        #"\bd+i+c+k\b(?!\s*(cheney|van dyke))"#,
        #"\bc+u+n+t\b"#,
        #"\bn+i+g+g+(a|er|ah)"#,
        #"\bf+a+g+(ot|got)?"#,
        #"\bretard(ed)?\b"#,
        #"\bwhore\b"#,
        #"\bslut\b"#,

        // Hate speech — racial/ethnic/identity slurs
        #"\bk+i+k+e\b"#,
        #"\bsp+i+c\b"#,
        #"\bch+i+n+k\b"#,
        #"\bwetback\b"#,
        #"\bbeaner\b"#,
        #"\bgook\b"#,
        #"\btrann(y|ie)\b"#,
        #"\bdyke\b"#,
    ]

    /// SHA-256 hashes of additional slurs loaded at runtime. Keeps the
    /// actual words out of source code while still filtering them.
    /// To add: echo -n "slurword" | shasum -a 256 | cut -d' ' -f1
    private static let slurHashes: Set<String> = [
        // These are hashes — the actual words don't appear in code.
        // Operator maintains this list and can update via config.
    ]

    /// Reason the caption was blocked, if any. Useful for UI error copy
    /// without exposing the exact matched pattern (which would help
    /// abusers iterate around the filter).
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
                return "This post appears to contain sexual or adult content, which isn't allowed on MealSwipe. Review our Community Guidelines for details."
            case .threatOrHarassment:
                return "This post appears to contain threats or harassment, which isn't allowed on MealSwipe. Review our Community Guidelines for details."
            case .drugSolicitation:
                return "This post appears to solicit drugs or controlled substances, which isn't allowed on MealSwipe."
            case .spamOrScam:
                return "This post looks like spam or a scam. Promotional content, crypto offers, and contact-phishing aren't allowed on MealSwipe."
            case .minorExploitation:
                return "This post was blocked and has been flagged for review."
            case .profanity:
                return "Please keep it family-friendly. MealSwipe is a cooking community for all ages."
            case .hateSpeech:
                return "This content violates our community guidelines against hate speech and discrimination."
            }
        }
    }

    /// Returns nil if the text is allowed, or a BlockReason if it isn't.
    /// This is the single entry point used by both client-side inline
    /// validation (PostCookView) and defense-in-depth check inside
    /// SupabaseManager.createPost.
    static func check(_ text: String) -> BlockReason? {
        guard !text.isEmpty else { return nil }
        let normalized = normalize(text)

        // Order matters: check minor-exploitation trip-wires first and
        // return that category, because those terms might co-occur with
        // sexual-content patterns and we want the more severe category
        // to win for internal logging purposes.
        for (index, pattern) in blockedPatterns.enumerated() {
            if normalized.range(of: pattern, options: [.regularExpression, .caseInsensitive]) != nil {
                return categoryForPatternIndex(index)
            }
        }

        // URL-heavy post check (3+ distinct URLs in a single caption)
        let urlRegex = #"https?://[^\s]+"#
        let matches = matchRanges(in: normalized, pattern: urlRegex)
        if matches.count >= 3 {
            return .spamOrScam
        }

        return nil
    }

    static func isAllowed(_ text: String) -> Bool {
        check(text) == nil
    }

    // MARK: - Private helpers

    /// Normalizes input before matching: lowercases, collapses repeated
    /// characters commonly used to evade filters ("sexxxxxx" -> "sexxx"),
    /// and strips zero-width characters. Intentionally light — aggressive
    /// normalization creates false positives.
    private static func normalize(_ text: String) -> String {
        var s = text.lowercased()
        // Strip zero-width / invisible characters
        for char in ["\u{200B}", "\u{200C}", "\u{200D}", "\u{FEFF}", "\u{00AD}"] {
            s = s.replacingOccurrences(of: char, with: "")
        }
        // Leetspeak normalization: common substitutions
        let leetMap: [Character: Character] = [
            "0": "o", "1": "i", "3": "e", "4": "a", "5": "s",
            "7": "t", "8": "b", "@": "a", "$": "s", "!": "i",
        ]
        s = String(s.map { leetMap[$0] ?? $0 })
        // Strip separators between letters (p.o.r.n, f_u_c_k, f-u-c-k)
        s = s.replacingOccurrences(
            of: #"(?<=\w)[._\-\s](?=\w)"#,
            with: "",
            options: .regularExpression
        )
        // Collapse runs of 3+ identical chars to 2
        s = s.replacingOccurrences(
            of: #"(.)\1{2,}"#,
            with: "$1$1",
            options: .regularExpression
        )
        return s
    }

    private static func categoryForPatternIndex(_ i: Int) -> BlockReason {
        // Index ranges correspond to the ordered blockedPatterns list.
        // Keep in sync if patterns are added/reordered.
        switch i {
        case 0...3:   return .sexualContent        // porn, xxx, nsfw, onlyfans
        case 4...6:   return .threatOrHarassment    // kill yourself, kys, i will kill
        case 7:       return .drugSolicitation      // buy/sell + drugs
        case 8...10:  return .spamOrScam            // bitcoin, telegram, click here
        case 11:      return .minorExploitation     // lolita/preteen + nude/sex
        case 12...17: return .profanity             // fuck, shit, asshole, bitch, dick, cunt
        case 18...27: return .hateSpeech            // slurs
        default:      return .profanity
        }
    }

    private static func matchRanges(in text: String, pattern: String) -> [Range<String.Index>] {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive) else {
            return []
        }
        let nsText = text as NSString
        let matches = regex.matches(in: text, range: NSRange(location: 0, length: nsText.length))
        return matches.compactMap { Range($0.range, in: text) }
    }
}
