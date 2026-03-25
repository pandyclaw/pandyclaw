import Foundation

enum MockData {
    private static let calendar = Calendar.current
    private static let now = Date()

    private static func date(_ str: String) -> Date {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.date(from: str) ?? Date()
    }

    private static func genOddsHistory(
        startOdds: Double, endOdds: Double,
        startPrice: Double, endPrice: Double,
        days: Int = 30
    ) -> [OddsPoint] {
        (0..<days).map { i in
            let t = Double(i) / Double(days - 1)
            let noise = Double.random(in: -3...3)
            let priceNoise = Double.random(in: -1.5...1.5)
            let d = calendar.date(byAdding: .day, value: -(days - i), to: now)!
            return OddsPoint(
                date: d,
                odds: (startOdds + (endOdds - startOdds) * t + noise).rounded(),
                price: ((startPrice + (endPrice - startPrice) * t + priceNoise) * 100).rounded() / 100
            )
        }
    }

    static let signals: [Signal] = [
        Signal(
            id: "sig-001",
            title: "Fed Rate Cut Probability Surging — Tech Rally Incoming",
            sector: "Technology",
            type: .convergence,
            direction: .bullish,
            strength: 87,
            confidence: 82,
            predictionMarket: PredictionMarket(
                question: "Will the Fed cut rates by 25bp at June FOMC?",
                yesOdds: 72, noOdds: 28, volume: 12_400_000,
                trend: .up, source: "Polymarket"
            ),
            stock: StockData(ticker: "QQQ", price: 590.81, change: 4.22, changePercent: 0.72, signal: .buy, technicalScore: 78),
            catalysts: [
                Catalyst(date: date("2026-04-02"), event: "ISM Manufacturing", impact: .medium),
                Catalyst(date: date("2026-04-04"), event: "Non-Farm Payrolls", impact: .high),
                Catalyst(date: date("2026-06-18"), event: "FOMC Decision", impact: .high),
            ],
            confidenceBreakdown: ConfidenceBreakdown(predictionMarket: 65, technical: 35),
            relatedSignalIds: ["sig-003", "sig-006"],
            timestamp: Date(),
            oddsHistory: genOddsHistory(startOdds: 45, endOdds: 72, startPrice: 565, endPrice: 590)
        ),
        Signal(
            id: "sig-002",
            title: "Election Odds Shift — Defense Sector Divergence",
            sector: "Defense",
            type: .prediction,
            direction: .bullish,
            strength: 74,
            confidence: 68,
            predictionMarket: PredictionMarket(
                question: "Will the incumbent win the 2026 midterm Senate majority?",
                yesOdds: 58, noOdds: 42, volume: 8_900_000,
                trend: .down, source: "Kalshi"
            ),
            stock: StockData(ticker: "LMT", price: 482.30, change: 6.15, changePercent: 1.29, signal: .buy, technicalScore: 71),
            catalysts: [
                Catalyst(date: date("2026-04-15"), event: "Q1 Earnings", impact: .high),
                Catalyst(date: date("2026-05-01"), event: "Defense Budget Vote", impact: .high),
                Catalyst(date: date("2026-11-03"), event: "Midterm Elections", impact: .high),
            ],
            confidenceBreakdown: ConfidenceBreakdown(predictionMarket: 70, technical: 30),
            relatedSignalIds: ["sig-005"],
            timestamp: Date(),
            oddsHistory: genOddsHistory(startOdds: 62, endOdds: 58, startPrice: 460, endPrice: 482)
        ),
        Signal(
            id: "sig-003",
            title: "NVDA Earnings Beat Priced In — Options Market Agrees",
            sector: "Technology",
            type: .convergence,
            direction: .bullish,
            strength: 91,
            confidence: 85,
            predictionMarket: PredictionMarket(
                question: "Will NVDA beat Q1 2026 EPS estimates by >10%?",
                yesOdds: 78, noOdds: 22, volume: 18_700_000,
                trend: .up, source: "Polymarket"
            ),
            stock: StockData(ticker: "NVDA", price: 142.55, change: 3.88, changePercent: 2.8, signal: .buy, technicalScore: 89),
            catalysts: [
                Catalyst(date: date("2026-04-23"), event: "GTC Keynote", impact: .medium),
                Catalyst(date: date("2026-05-28"), event: "Q1 Earnings", impact: .high),
            ],
            confidenceBreakdown: ConfidenceBreakdown(predictionMarket: 55, technical: 45),
            relatedSignalIds: ["sig-001", "sig-006"],
            timestamp: Date(),
            oddsHistory: genOddsHistory(startOdds: 55, endOdds: 78, startPrice: 122, endPrice: 142)
        ),
        Signal(
            id: "sig-004",
            title: "Gold Rally Overextended — Mean Reversion Signal",
            sector: "Commodities",
            type: .technical,
            direction: .bearish,
            strength: 69,
            confidence: 61,
            predictionMarket: PredictionMarket(
                question: "Will gold close above $4,500 by April 30?",
                yesOdds: 64, noOdds: 36, volume: 5_200_000,
                trend: .up, source: "Kalshi"
            ),
            stock: StockData(ticker: "GLD", price: 420.14, change: 16.01, changePercent: 3.96, signal: .sell, technicalScore: 35),
            catalysts: [
                Catalyst(date: date("2026-03-26"), event: "Durable Goods Orders", impact: .medium),
                Catalyst(date: date("2026-04-04"), event: "Non-Farm Payrolls", impact: .high),
            ],
            confidenceBreakdown: ConfidenceBreakdown(predictionMarket: 30, technical: 70),
            relatedSignalIds: ["sig-008"],
            timestamp: Date(),
            oddsHistory: genOddsHistory(startOdds: 40, endOdds: 64, startPrice: 390, endPrice: 420)
        ),
        Signal(
            id: "sig-005",
            title: "Sector Rotation: Energy to Utilities Bet",
            sector: "Energy",
            type: .prediction,
            direction: .bearish,
            strength: 62,
            confidence: 55,
            predictionMarket: PredictionMarket(
                question: "Will crude oil drop below $60/bbl by Q3?",
                yesOdds: 44, noOdds: 56, volume: 6_100_000,
                trend: .up, source: "Polymarket"
            ),
            stock: StockData(ticker: "XLE", price: 84.22, change: -1.33, changePercent: -1.56, signal: .sell, technicalScore: 38),
            catalysts: [
                Catalyst(date: date("2026-04-03"), event: "OPEC+ Meeting", impact: .high),
                Catalyst(date: date("2026-04-10"), event: "EIA Inventory", impact: .medium),
            ],
            confidenceBreakdown: ConfidenceBreakdown(predictionMarket: 60, technical: 40),
            relatedSignalIds: ["sig-002"],
            timestamp: Date(),
            oddsHistory: genOddsHistory(startOdds: 30, endOdds: 44, startPrice: 89, endPrice: 84)
        ),
        Signal(
            id: "sig-006",
            title: "AI Chip Export Ban Odds Dropping — Semis Bullish",
            sector: "Technology",
            type: .convergence,
            direction: .bullish,
            strength: 79,
            confidence: 73,
            predictionMarket: PredictionMarket(
                question: "Will US expand AI chip export restrictions in 2026?",
                yesOdds: 31, noOdds: 69, volume: 9_500_000,
                trend: .down, source: "Kalshi"
            ),
            stock: StockData(ticker: "SMH", price: 268.44, change: 5.92, changePercent: 2.25, signal: .buy, technicalScore: 76),
            catalysts: [
                Catalyst(date: date("2026-04-15"), event: "Commerce Dept Review", impact: .high),
                Catalyst(date: date("2026-05-01"), event: "TSMC Earnings", impact: .medium),
            ],
            confidenceBreakdown: ConfidenceBreakdown(predictionMarket: 60, technical: 40),
            relatedSignalIds: ["sig-001", "sig-003"],
            timestamp: Date(),
            oddsHistory: genOddsHistory(startOdds: 52, endOdds: 31, startPrice: 245, endPrice: 268)
        ),
        Signal(
            id: "sig-007",
            title: "Healthcare Bill Passage — Pharma Upside",
            sector: "Healthcare",
            type: .prediction,
            direction: .bullish,
            strength: 66,
            confidence: 59,
            predictionMarket: PredictionMarket(
                question: "Will drug pricing reform pass the Senate by July?",
                yesOdds: 38, noOdds: 62, volume: 4_300_000,
                trend: .down, source: "Polymarket"
            ),
            stock: StockData(ticker: "XLV", price: 148.90, change: 1.12, changePercent: 0.76, signal: .buy, technicalScore: 64),
            catalysts: [
                Catalyst(date: date("2026-04-20"), event: "Senate Committee Vote", impact: .high),
                Catalyst(date: date("2026-06-15"), event: "Floor Vote Expected", impact: .high),
            ],
            confidenceBreakdown: ConfidenceBreakdown(predictionMarket: 55, technical: 45),
            relatedSignalIds: [],
            timestamp: Date(),
            oddsHistory: genOddsHistory(startOdds: 50, endOdds: 38, startPrice: 144, endPrice: 149)
        ),
        Signal(
            id: "sig-008",
            title: "Inflation Surprise Fading — Bond Rally Setup",
            sector: "Fixed Income",
            type: .convergence,
            direction: .bullish,
            strength: 72,
            confidence: 70,
            predictionMarket: PredictionMarket(
                question: "Will CPI come in below 2.5% for March?",
                yesOdds: 61, noOdds: 39, volume: 11_200_000,
                trend: .up, source: "Kalshi"
            ),
            stock: StockData(ticker: "TLT", price: 91.45, change: 0.88, changePercent: 0.97, signal: .buy, technicalScore: 67),
            catalysts: [
                Catalyst(date: date("2026-04-10"), event: "CPI Release", impact: .high),
                Catalyst(date: date("2026-04-11"), event: "PPI Release", impact: .medium),
            ],
            confidenceBreakdown: ConfidenceBreakdown(predictionMarket: 50, technical: 50),
            relatedSignalIds: ["sig-001", "sig-004"],
            timestamp: Date(),
            oddsHistory: genOddsHistory(startOdds: 42, endOdds: 61, startPrice: 88, endPrice: 91)
        ),
        Signal(
            id: "sig-009",
            title: "China Stimulus Odds Rising — EM Breakout",
            sector: "Emerging Markets",
            type: .prediction,
            direction: .bullish,
            strength: 58,
            confidence: 52,
            predictionMarket: PredictionMarket(
                question: "Will China announce >$500B stimulus by Q2?",
                yesOdds: 47, noOdds: 53, volume: 7_800_000,
                trend: .up, source: "Polymarket"
            ),
            stock: StockData(ticker: "EEM", price: 44.33, change: 0.61, changePercent: 1.4, signal: .hold, technicalScore: 55),
            catalysts: [
                Catalyst(date: date("2026-04-05"), event: "NPC Session", impact: .high),
                Catalyst(date: date("2026-04-20"), event: "GDP Print", impact: .high),
            ],
            confidenceBreakdown: ConfidenceBreakdown(predictionMarket: 65, technical: 35),
            relatedSignalIds: [],
            timestamp: Date(),
            oddsHistory: genOddsHistory(startOdds: 32, endOdds: 47, startPrice: 42, endPrice: 44)
        ),
        Signal(
            id: "sig-010",
            title: "Bitcoin ETF Inflows Accelerating — Crypto Momentum",
            sector: "Crypto",
            type: .technical,
            direction: .bullish,
            strength: 83,
            confidence: 76,
            predictionMarket: PredictionMarket(
                question: "Will BTC exceed $100K by June 2026?",
                yesOdds: 55, noOdds: 45, volume: 22_100_000,
                trend: .up, source: "Polymarket"
            ),
            stock: StockData(ticker: "IBIT", price: 58.72, change: 2.14, changePercent: 3.78, signal: .buy, technicalScore: 81),
            catalysts: [
                Catalyst(date: date("2026-04-01"), event: "SEC ETF Review", impact: .medium),
                Catalyst(date: date("2026-04-15"), event: "Bitcoin Halving Anniversary", impact: .low),
            ],
            confidenceBreakdown: ConfidenceBreakdown(predictionMarket: 45, technical: 55),
            relatedSignalIds: [],
            timestamp: Date(),
            oddsHistory: genOddsHistory(startOdds: 35, endOdds: 55, startPrice: 48, endPrice: 59)
        ),
    ]

    static let sectors: [String] = Array(Set(signals.map(\.sector))).sorted()
}
