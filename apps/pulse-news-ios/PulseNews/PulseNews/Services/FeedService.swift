import Foundation

/// Protocol for fetching news cards — swap implementation for API later
protocol FeedServiceProtocol {
    func fetchCards() async throws -> [NewsCard]
    func fetchCard(id: Int) async throws -> NewsCard?
}

/// Bundled JSON implementation — loads sample data from app bundle
final class BundledFeedService: FeedServiceProtocol {
    static let shared = BundledFeedService()

    private var cachedCards: [NewsCard]?

    func fetchCards() async throws -> [NewsCard] {
        if let cached = cachedCards { return cached }

        guard let url = Bundle.main.url(forResource: "SampleCards", withExtension: "json") else {
            throw FeedError.dataNotFound
        }

        let data = try Data(contentsOf: url)
        let cards = try JSONDecoder().decode([NewsCard].self, from: data)
        cachedCards = cards
        return cards
    }

    func fetchCard(id: Int) async throws -> NewsCard? {
        let cards = try await fetchCards()
        return cards.first { $0.id == id }
    }
}

enum FeedError: LocalizedError {
    case dataNotFound
    case decodingFailed

    var errorDescription: String? {
        switch self {
        case .dataNotFound: return "Sample data not found in bundle"
        case .decodingFailed: return "Failed to decode news cards"
        }
    }
}
