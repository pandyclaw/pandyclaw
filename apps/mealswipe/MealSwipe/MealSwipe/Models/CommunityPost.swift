import Foundation

struct UserProfile: Identifiable, Codable {
    let id: String
    let username: String
    let avatarURL: String?

    static let mock = UserProfile(id: "u1", username: "ChefAlex", avatarURL: nil)
}

enum PostStatus: String {
    case published
    case flagged
    case hidden
}

struct CommunityPost: Identifiable, Equatable {
    let id: String
    let userID: String
    let username: String
    let recipeID: String
    let recipeName: String
    let photoURL: String?
    let caption: String
    var fireCount: Int
    var heartCount: Int
    var chefCount: Int
    let createdAt: Date
    var userReaction: String?
    var status: PostStatus

    /// True if this post is flagged and the viewer is the author.
    /// Shows "under review" badge instead of hiding the post.
    var isUnderReview: Bool { status == .flagged }

    static func mock(recipeName: String, idx: Int) -> CommunityPost {
        let users = ["ChefAlex", "FoodieMia", "PastaPete", "SpiceQueen", "GrillDan", "VeggieVic", "BakerBea", "SaucyTom"]
        let captions = [
            "First time making this — turned out amazing!",
            "My family devoured it 🔥",
            "Better than the restaurant version honestly",
            "Easy weeknight win",
            "Added extra garlic, no regrets",
            "Worth every minute",
            "New favorite!",
            "Crispy on the outside, juicy inside"
        ]
        return CommunityPost(
            id: "post-\(idx)-\(UUID().uuidString.prefix(6))",
            userID: "user-\(idx % users.count)",
            username: users[idx % users.count],
            recipeID: "r-\(idx)",
            recipeName: recipeName,
            photoURL: nil,
            caption: captions[idx % captions.count],
            fireCount: Int.random(in: 3...87),
            heartCount: Int.random(in: 1...42),
            chefCount: Int.random(in: 0...19),
            createdAt: Date().addingTimeInterval(-Double(idx) * 3600 * Double.random(in: 1...8)),
            userReaction: nil,
            status: .published
        )
    }
}

extension Date {
    func timeAgoDisplay() -> String {
        let seconds = -Int(self.timeIntervalSinceNow)
        if seconds < 60 { return "just now" }
        if seconds < 3600 { return "\(seconds / 60)m ago" }
        if seconds < 86400 { return "\(seconds / 3600)h ago" }
        let days = seconds / 86400
        if days < 7 { return "\(days)d ago" }
        if days < 30 { return "\(days / 7)w ago" }
        return "\(days / 30)mo ago"
    }
}
