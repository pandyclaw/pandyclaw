import Foundation

struct UserPreferences: Codable {
    var selectedTopics: [String]
    var savedCardIds: [Int]
    var ttsSpeed: Double

    static let `default` = UserPreferences(
        selectedTopics: [],
        savedCardIds: [],
        ttsSpeed: 1.0
    )
}
