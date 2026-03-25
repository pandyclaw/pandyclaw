import SwiftUI

@Observable
class PlaygroundState {
    var codeText: String = ""
    var strategy: OptimizationStrategy = .smartPack
    var tokenBudget: Double = 128_000

    var rawTokenCount: Int {
        max(codeText.count / 4, 0)
    }

    var optimizedTokenCount: Int {
        Int(Double(rawTokenCount) * strategy.estimatedReduction)
    }

    var budgetRatio: Double {
        guard tokenBudget > 0 else { return 0 }
        return Double(optimizedTokenCount) / tokenBudget
    }

    var isOverBudget: Bool {
        budgetRatio > 1.0
    }

    func loadSample(_ code: String) {
        codeText = code
    }

    func clear() {
        codeText = ""
    }
}
