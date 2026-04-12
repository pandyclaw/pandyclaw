import Foundation
import SwiftUI

/// User rank computed from post count and reactions received.
/// Displayed as a badge next to usernames in the community feed.
enum UserRank: String, Codable, CaseIterable, Comparable {
    case homeCook = "Home Cook"
    case lineCook = "Line Cook"
    case sousChef = "Sous Chef"
    case headChef = "Head Chef"
    case executiveChef = "Executive Chef"
    case masterChef = "Master Chef"

    var emoji: String {
        switch self {
        case .homeCook: return "🍳"
        case .lineCook: return "🔪"
        case .sousChef: return "👨‍🍳"
        case .headChef: return "⭐"
        case .executiveChef: return "🏆"
        case .masterChef: return "👑"
        }
    }

    var color: Color {
        switch self {
        case .homeCook: return Color(hex: 0x888888)
        case .lineCook: return Color(hex: 0x4ADE80)
        case .sousChef: return Color(hex: 0x3B82F6)
        case .headChef: return Color(hex: 0xA855F7)
        case .executiveChef: return Color(hex: 0xFF6B35)
        case .masterChef: return Color(hex: 0xFFD700)
        }
    }

    var minPosts: Int {
        switch self {
        case .homeCook: return 0
        case .lineCook: return 3
        case .sousChef: return 10
        case .headChef: return 25
        case .executiveChef: return 50
        case .masterChef: return 100
        }
    }

    /// Compute rank from post count and reactions received.
    static func from(posts: Int, reactions: Int) -> UserRank {
        if posts >= 100 && reactions >= 1000 { return .masterChef }
        if posts >= 50 && reactions >= 500 { return .executiveChef }
        if posts >= 25 && reactions >= 100 { return .headChef }
        if posts >= 10 || reactions >= 50 { return .sousChef }
        if posts >= 3 { return .lineCook }
        return .homeCook
    }

    /// Compute rank from the server-side rank_title string.
    static func from(title: String) -> UserRank {
        UserRank(rawValue: title) ?? .homeCook
    }

    // Comparable — higher rank > lower rank
    private var sortOrder: Int {
        switch self {
        case .homeCook: return 0
        case .lineCook: return 1
        case .sousChef: return 2
        case .headChef: return 3
        case .executiveChef: return 4
        case .masterChef: return 5
        }
    }

    static func < (lhs: UserRank, rhs: UserRank) -> Bool {
        lhs.sortOrder < rhs.sortOrder
    }
}

/// Cuisine-specific expertise level. Shown when posting about a cuisine
/// the user has frequently cooked. A user with 50+ Japanese recipes posted
/// gets "Japanese Master" badge on their Japanese food posts.
enum CuisineExpertise: String {
    case novice = "Novice"          // 0-4 posts in this cuisine
    case enthusiast = "Enthusiast"  // 5-14
    case specialist = "Specialist"  // 15-29
    case expert = "Expert"          // 30-49
    case master = "Master"          // 50+

    var emoji: String {
        switch self {
        case .novice: return "🌱"
        case .enthusiast: return "🔥"
        case .specialist: return "💫"
        case .expert: return "🎯"
        case .master: return "👑"
        }
    }

    static func from(postCount: Int) -> CuisineExpertise {
        switch postCount {
        case 50...: return .master
        case 30...: return .expert
        case 15...: return .specialist
        case 5...:  return .enthusiast
        default:    return .novice
        }
    }

    /// Returns a display string like "🎯 Japanese Expert"
    static func label(cuisine: String, postCount: Int) -> String? {
        let level = from(postCount: postCount)
        guard level != .novice else { return nil } // Don't show for beginners
        return "\(level.emoji) \(cuisine) \(level.rawValue)"
    }
}

/// Compact rank badge view — emoji + title in a small capsule.
struct RankBadge: View {
    let rank: UserRank
    var cuisineExpertise: String? = nil

    var body: some View {
        HStack(spacing: 4) {
            HStack(spacing: 3) {
                Text(rank.emoji)
                    .font(.system(size: 10))
                Text(rank.rawValue)
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(rank.color)
            }
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(Capsule().fill(rank.color.opacity(0.15)))

            if let expertise = cuisineExpertise {
                Text(expertise)
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(Color(hex: 0xFFB347))
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(Color(hex: 0xFFB347).opacity(0.12)))
            }
        }
    }
}
