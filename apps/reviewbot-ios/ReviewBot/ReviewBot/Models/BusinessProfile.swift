import Foundation

enum ResponseTone: String, Codable, CaseIterable, Identifiable {
    case professional = "Professional"
    case friendly = "Friendly"
    case casual = "Casual"
    case empathetic = "Empathetic"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .professional: return "briefcase.fill"
        case .friendly: return "hand.wave.fill"
        case .casual: return "face.smiling.fill"
        case .empathetic: return "heart.fill"
        }
    }

    var description: String {
        switch self {
        case .professional: return "Polished and business-appropriate"
        case .friendly: return "Warm and approachable"
        case .casual: return "Relaxed and conversational"
        case .empathetic: return "Understanding and compassionate"
        }
    }
}

struct BusinessProfile: Codable {
    var name: String
    var category: String
    var preferredTone: ResponseTone
    var customPhrases: [String]
    var autoRespondPositive: Bool
    var autoRespondNeutral: Bool
    var autoRespondNegative: Bool
    var notificationsEnabled: Bool

    static let `default` = BusinessProfile(
        name: "My Business",
        category: "Restaurant",
        preferredTone: .professional,
        customPhrases: ["We appreciate your feedback", "Thank you for choosing us"],
        autoRespondPositive: true,
        autoRespondNeutral: false,
        autoRespondNegative: false,
        notificationsEnabled: true
    )
}
