import Foundation

enum Platform: String, Codable, CaseIterable, Identifiable {
    case google = "Google"
    case yelp = "Yelp"
    case tripAdvisor = "TripAdvisor"

    var id: String { rawValue }

    var color: String {
        switch self {
        case .google: return "GoogleBlue"
        case .yelp: return "YelpRed"
        case .tripAdvisor: return "TripGreen"
        }
    }

    var icon: String {
        switch self {
        case .google: return "g.circle.fill"
        case .yelp: return "y.circle.fill"
        case .tripAdvisor: return "t.circle.fill"
        }
    }
}

enum ReviewStatus: String, Codable, CaseIterable, Identifiable {
    case pending = "Pending"
    case drafted = "Drafted"
    case approved = "Approved"
    case published = "Published"

    var id: String { rawValue }

    var color: String {
        switch self {
        case .pending: return "amber"
        case .drafted: return "blue"
        case .approved: return "emerald"
        case .published: return "zinc"
        }
    }
}

struct Review: Identifiable, Codable {
    let id: UUID
    let authorName: String
    let text: String
    let rating: Int
    let platform: Platform
    let date: Date
    var response: String?
    var status: ReviewStatus

    var hasResponse: Bool { response != nil && !(response?.isEmpty ?? true) }

    static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .medium
        return f
    }()

    var formattedDate: String {
        Review.dateFormatter.string(from: date)
    }
}
