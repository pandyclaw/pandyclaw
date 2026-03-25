import Foundation

// MARK: - Enums

enum SignalType: String, Codable, CaseIterable, Identifiable {
    case prediction, technical, convergence
    var id: String { rawValue }

    var label: String {
        switch self {
        case .prediction: "Prediction"
        case .technical: "Technical"
        case .convergence: "Convergence"
        }
    }

    var icon: String {
        switch self {
        case .prediction: "chart.pie.fill"
        case .technical: "waveform.path.ecg"
        case .convergence: "arrow.triangle.merge"
        }
    }
}

enum SignalDirection: String, Codable, CaseIterable, Identifiable {
    case bullish, bearish, neutral
    var id: String { rawValue }

    var label: String {
        switch self {
        case .bullish: "Bullish"
        case .bearish: "Bearish"
        case .neutral: "Neutral"
        }
    }

    var icon: String {
        switch self {
        case .bullish: "arrow.up.right"
        case .bearish: "arrow.down.right"
        case .neutral: "arrow.right"
        }
    }
}

enum StockAction: String, Codable {
    case buy, sell, hold

    var label: String {
        switch self {
        case .buy: "BUY"
        case .sell: "SELL"
        case .hold: "HOLD"
        }
    }
}

enum OddsTrend: String, Codable {
    case up, down, flat

    var icon: String {
        switch self {
        case .up: "arrow.up"
        case .down: "arrow.down"
        case .flat: "arrow.right"
        }
    }
}

enum CatalystImpact: String, Codable {
    case high, medium, low

    var label: String {
        switch self {
        case .high: "HIGH"
        case .medium: "MED"
        case .low: "LOW"
        }
    }
}

// MARK: - Structs

struct PredictionMarket: Codable {
    let question: String
    let yesOdds: Int
    let noOdds: Int
    let volume: Int
    let trend: OddsTrend
    let source: String

    var formattedVolume: String {
        if volume >= 1_000_000 {
            return "$\(String(format: "%.1f", Double(volume) / 1_000_000))M"
        } else if volume >= 1_000 {
            return "$\(String(format: "%.0f", Double(volume) / 1_000))K"
        }
        return "$\(volume)"
    }
}

struct StockData: Codable {
    let ticker: String
    let price: Double
    let change: Double
    let changePercent: Double
    let signal: StockAction
    let technicalScore: Int

    var formattedPrice: String {
        "$\(String(format: "%.2f", price))"
    }

    var formattedChange: String {
        let sign = change >= 0 ? "+" : ""
        return "\(sign)\(String(format: "%.2f", change)) (\(sign)\(String(format: "%.2f", changePercent))%)"
    }
}

struct Catalyst: Identifiable, Codable {
    let id: String
    let date: Date
    let event: String
    let impact: CatalystImpact

    init(date: Date, event: String, impact: CatalystImpact) {
        self.id = "\(event)-\(date.timeIntervalSince1970)"
        self.date = date
        self.event = event
        self.impact = impact
    }

    var formattedDate: String {
        date.formatted(.dateTime.month(.abbreviated).day())
    }
}

struct OddsPoint: Identifiable, Codable {
    let id: String
    let date: Date
    let odds: Double
    let price: Double

    init(date: Date, odds: Double, price: Double) {
        self.id = "\(date.timeIntervalSince1970)"
        self.date = date
        self.odds = odds
        self.price = price
    }
}

struct ConfidenceBreakdown: Codable {
    let predictionMarket: Int
    let technical: Int
}

// MARK: - Signal

struct Signal: Identifiable, Codable {
    let id: String
    let title: String
    let sector: String
    let type: SignalType
    let direction: SignalDirection
    let strength: Int
    let confidence: Int
    let predictionMarket: PredictionMarket
    let stock: StockData
    let catalysts: [Catalyst]
    let confidenceBreakdown: ConfidenceBreakdown
    let relatedSignalIds: [String]
    let timestamp: Date
    let oddsHistory: [OddsPoint]

    var isConvergence: Bool { type == .convergence }

    var convergenceStrength: Double {
        Double(min(predictionMarket.yesOdds, stock.technicalScore))
    }
}
