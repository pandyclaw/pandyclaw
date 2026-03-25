import Foundation

// MARK: - Visual Types

enum Sentiment: String, Codable {
    case bullish, bearish, neutral
}

enum ChartType: String, Codable {
    case line, bar, donut, area
}

enum InfographicLayout: String, Codable {
    case comparison, timeline, features
}

struct ChartDataPoint: Codable, Identifiable {
    var id: String { label }
    let label: String
    let value: Double
    let color: String?
}

struct InfographicItem: Codable, Identifiable {
    var id: String { label }
    let icon: String
    let label: String
    let value: String
    let highlight: Bool?
}

struct MapMarker: Codable, Identifiable {
    var id: String { label }
    let lat: Double
    let lng: Double
    let label: String
    let color: String?
}

enum Visual: Codable {
    case stat(StatConfig)
    case chart(ChartConfig)
    case infographic(InfographicConfig)
    case map(MapConfig)

    struct StatConfig: Codable {
        let bigNumber: String
        let label: String
        let sublabel: String?
        let trend: String // "up", "down", "neutral"
        let comparison: String?
        let accentColor: String?
    }

    struct ChartConfig: Codable {
        let chartType: ChartType
        let data: [ChartDataPoint]
        let xLabel: String?
        let yLabel: String?
        let accentColor: String?
    }

    struct InfographicConfig: Codable {
        let layout: InfographicLayout
        let title: String?
        let items: [InfographicItem]
        let accentColor: String?
    }

    struct MapConfig: Codable {
        let center: [Double]
        let zoom: Int
        let markers: [MapMarker]
    }

    // Custom Codable for tagged union
    enum CodingKeys: String, CodingKey {
        case type, config
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = try container.decode(String.self, forKey: .type)
        switch type {
        case "stat":
            self = .stat(try container.decode(StatConfig.self, forKey: .config))
        case "chart":
            self = .chart(try container.decode(ChartConfig.self, forKey: .config))
        case "infographic":
            self = .infographic(try container.decode(InfographicConfig.self, forKey: .config))
        case "map":
            self = .map(try container.decode(MapConfig.self, forKey: .config))
        default:
            throw DecodingError.dataCorrupted(.init(codingPath: decoder.codingPath, debugDescription: "Unknown visual type: \(type)"))
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .stat(let config):
            try container.encode("stat", forKey: .type)
            try container.encode(config, forKey: .config)
        case .chart(let config):
            try container.encode("chart", forKey: .type)
            try container.encode(config, forKey: .config)
        case .infographic(let config):
            try container.encode("infographic", forKey: .type)
            try container.encode(config, forKey: .config)
        case .map(let config):
            try container.encode("map", forKey: .type)
            try container.encode(config, forKey: .config)
        }
    }
}

// MARK: - NewsCard

struct NewsCard: Identifiable, Codable {
    let id: Int
    let topicId: String
    let category: String
    let headline: String
    let summary: String
    let source: String
    let timeAgo: String
    let sentiment: Sentiment?
    let imageUrl: String?
    let fullArticle: String
    let whyItMatters: String
    let relatedIds: [Int]
    let visual: Visual?

    var topic: Topic? {
        Topic.find(topicId)
    }
}
