import Foundation

@MainActor
final class AnalysisEngine: ObservableObject {
    @Published var isAnalyzing = false
    @Published var currentStep = 0
    @Published var result: CodebaseAnalysis?
    @Published var error: String?
    @Published var analysisHistory: [CodebaseAnalysis] = MockData.recentAnalyses

    private var stepTimer: Timer?

    enum AnalysisStep: String, CaseIterable {
        case scanning = "Scanning files..."
        case tokenizing = "Counting tokens..."
        case classifying = "Classifying file types..."
        case dependencies = "Mapping dependencies..."
        case packing = "Packing context..."
        case complete = "Analysis complete"

        var icon: String {
            switch self {
            case .scanning: return "folder.badge.gearshape"
            case .tokenizing: return "number.circle.fill"
            case .classifying: return "tag.fill"
            case .dependencies: return "arrow.triangle.branch"
            case .packing: return "archivebox.fill"
            case .complete: return "checkmark.circle.fill"
            }
        }
    }

    var currentStepLabel: String {
        let steps = AnalysisStep.allCases
        guard currentStep < steps.count else { return "" }
        return steps[currentStep].rawValue
    }

    var currentStepIcon: String {
        let steps = AnalysisStep.allCases
        guard currentStep < steps.count else { return "circle" }
        return steps[currentStep].icon
    }

    func analyze(path: String, budget: Int, strategy: PackStrategy) {
        error = nil
        result = nil

        let trimmed = path.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            error = "Please enter a codebase path or URL."
            return
        }

        isAnalyzing = true
        currentStep = 0

        stepTimer?.invalidate()
        stepTimer = Timer.scheduledTimer(withTimeInterval: 0.6, repeats: true) { [weak self] timer in
            Task { @MainActor in
                guard let self else { timer.invalidate(); return }
                if self.currentStep < AnalysisStep.allCases.count - 1 {
                    self.currentStep += 1
                } else {
                    timer.invalidate()
                }
            }
        }

        Task {
            try? await Task.sleep(for: .seconds(3.0))
            stepTimer?.invalidate()

            let name = (trimmed as NSString).lastPathComponent
            let seed = abs(trimmed.hashValue % 1000)
            let analysis = MockData.generateAnalysis(name: name.isEmpty ? "project" : name, seed: seed)
            self.result = analysis
            self.analysisHistory.insert(analysis, at: 0)
            self.isAnalyzing = false
        }
    }

    // MARK: - Token estimation

    static func estimateTokens(_ text: String) -> Int {
        max(1, text.count / 4)
    }

    static func formatTokens(_ count: Int) -> String {
        if count >= 1_000_000 {
            return String(format: "%.1fM", Double(count) / 1_000_000)
        } else if count >= 1_000 {
            return String(format: "%.1fK", Double(count) / 1_000)
        }
        return "\(count)"
    }
}
