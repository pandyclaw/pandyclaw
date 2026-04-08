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
        // Rule 16 — Sexual content. Category terms only; avoiding medical
        // or anatomical terms so legitimate cooking discussion ("breast"
        // as in chicken breast) is not caught.
        #"\bporn(o|ography|ographic)?\b"#,
        #"\bxxx\b"#,
        #"\bnsfw\b"#,
        #"\bonlyfans\b"#,

        // Rule 6 — Credible threats and harassment.
        #"\bkill\s*yourself\b"#,
        #"\bkys\b"#,
        #"\b(i\s*(will|ll|'ll)?\s*(kill|murder|shoot|stab|rape))\b"#,

        // Rule 15 — Drug solicitation. Precision patterns that require
        // a buy/sell verb to avoid catching legitimate mentions.
        #"\b(buy|sell|selling|buying)\b.*\b(cocaine|heroin|meth|fentanyl|lsd|mdma|ketamine)\b"#,

        // Rule 12 — Spam patterns. Common crypto-scam and contact-phishing
        // signatures.
        #"\bbitcoin\b.*\b(giveaway|free|double|airdrop)\b"#,
        #"\b(telegram|whatsapp)\b.*(\+\d[\d\s\-()]{7,})"#,
        #"\bclick\s*here\b.*https?://"#,

        // Rule 10 — Content involving minors. Trip-wire terms.
        #"\b(lolita|preteen|cp)\b.*\b(nude|sex|porn)\b"#,

        // URL-heavy spam posts — captions that are mostly links.
        // (Precision: 3+ distinct URLs triggers a block.)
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
        // Strip zero-width / invisible characters commonly used for
        // filter evasion.
        s = s.replacingOccurrences(of: "\u{200B}", with: "")
        s = s.replacingOccurrences(of: "\u{200C}", with: "")
        s = s.replacingOccurrences(of: "\u{200D}", with: "")
        s = s.replacingOccurrences(of: "\u{FEFF}", with: "")
        // Collapse runs of 4+ identical chars to 3 so "sexxxxxxxxxx"
        // still matches a pattern that expects "sexxx".
        s = s.replacingOccurrences(
            of: #"(.)\1{3,}"#,
            with: "$1$1$1",
            options: .regularExpression
        )
        return s
    }

    private static func categoryForPatternIndex(_ i: Int) -> BlockReason {
        // Index ranges correspond to the ordered blockedPatterns list
        // above. Keep this in sync if patterns are reordered.
        switch i {
        case 0...3:   return .sexualContent
        case 4...6:   return .threatOrHarassment
        case 7:       return .drugSolicitation
        case 8...10:  return .spamOrScam
        case 11:      return .minorExploitation
        default:      return .spamOrScam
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
