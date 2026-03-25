import Foundation

struct ConvergenceResult {
    let isConverging: Bool
    let strength: Int
    let direction: SignalDirection
}

enum ConvergenceEngine {
    static func evaluate(_ signal: Signal) -> ConvergenceResult {
        let pmBullish = signal.predictionMarket.yesOdds > 55
        let techBullish = signal.stock.technicalScore > 60 && signal.stock.signal == .buy
        let pmBearish = signal.predictionMarket.noOdds > 55
        let techBearish = signal.stock.technicalScore < 40 && signal.stock.signal == .sell

        if pmBullish && techBullish {
            let strength = min(signal.predictionMarket.yesOdds, signal.stock.technicalScore)
            return ConvergenceResult(isConverging: true, strength: strength, direction: .bullish)
        }
        if pmBearish && techBearish {
            let strength = min(signal.predictionMarket.noOdds, 100 - signal.stock.technicalScore)
            return ConvergenceResult(isConverging: true, strength: strength, direction: .bearish)
        }
        return ConvergenceResult(isConverging: false, strength: 0, direction: .neutral)
    }

    static func activeAlerts(_ signals: [Signal]) -> [Signal] {
        signals.filter {
            let result = evaluate($0)
            return result.isConverging && result.strength > 65
        }
    }
}
