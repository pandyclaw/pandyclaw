import Foundation

final class UsageLimits {
    static let shared = UsageLimits()
    private let defaults = UserDefaults.standard
    private init() {}

    private func key(_ feature: String) -> String {
        let date = ISO8601DateFormatter().string(from: Date()).prefix(10)
        return "usage.\(feature).\(date)"
    }

    func count(for feature: String) -> Int {
        defaults.integer(forKey: key(feature))
    }

    func increment(_ feature: String) {
        defaults.set(count(for: feature) + 1, forKey: key(feature))
    }

    func canUse(_ feature: String, limit: Int, isPro: Bool) -> Bool {
        guard !isPro else { return true }
        return count(for: feature) < limit
    }

    func remaining(_ feature: String, limit: Int, isPro: Bool) -> Int {
        guard !isPro else { return Int.max }
        return max(0, limit - count(for: feature))
    }
}
