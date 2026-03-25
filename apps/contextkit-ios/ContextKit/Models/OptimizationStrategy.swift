import Foundation

enum OptimizationStrategy: String, CaseIterable, Identifiable {
    case full = "full"
    case summary = "summary"
    case smartPack = "smart-pack"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .full: "Full"
        case .summary: "Summary"
        case .smartPack: "Smart Pack"
        }
    }

    var icon: String {
        switch self {
        case .full: "doc.text.fill"
        case .summary: "text.alignleft"
        case .smartPack: "archivebox.fill"
        }
    }

    var description: String {
        switch self {
        case .full:
            "Include complete file contents. Best for small codebases or when full context is critical."
        case .summary:
            "Extract signatures, types, and key comments. Reduces tokens by ~60-80%."
        case .smartPack:
            "Intelligent packing: full for key files, summaries for support files. Best balance of context and tokens."
        }
    }

    var estimatedReduction: Double {
        switch self {
        case .full: 1.0
        case .summary: 0.3
        case .smartPack: 0.5
        }
    }
}
