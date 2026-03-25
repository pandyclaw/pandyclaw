import Foundation

// MARK: - Enums

enum FilePriority: String, Codable, CaseIterable, Comparable {
    case entryPoint = "entry_point"
    case hotPath = "hot_path"
    case typeDefinition = "type_definition"
    case coreLogic = "core_logic"
    case utility
    case test
    case documentation

    var label: String {
        switch self {
        case .entryPoint: return "Entry Point"
        case .hotPath: return "Hot Path"
        case .typeDefinition: return "Type Def"
        case .coreLogic: return "Core Logic"
        case .utility: return "Utility"
        case .test: return "Test"
        case .documentation: return "Docs"
        }
    }

    var icon: String {
        switch self {
        case .entryPoint: return "arrow.right.circle.fill"
        case .hotPath: return "flame.fill"
        case .typeDefinition: return "t.square.fill"
        case .coreLogic: return "gearshape.2.fill"
        case .utility: return "wrench.fill"
        case .test: return "checkmark.circle.fill"
        case .documentation: return "doc.text.fill"
        }
    }

    var rank: Int {
        switch self {
        case .entryPoint: return 0
        case .hotPath: return 1
        case .typeDefinition: return 2
        case .coreLogic: return 3
        case .utility: return 4
        case .test: return 5
        case .documentation: return 6
        }
    }

    static func < (lhs: FilePriority, rhs: FilePriority) -> Bool {
        lhs.rank < rhs.rank
    }
}

enum PackStrategy: String, Codable, CaseIterable {
    case full
    case summary
    case smartPack = "smart-pack"

    var label: String {
        switch self {
        case .full: return "Full"
        case .summary: return "Summary"
        case .smartPack: return "Smart Pack"
        }
    }

    var description: String {
        switch self {
        case .full: return "Include complete file contents"
        case .summary: return "Signatures, imports, and comments only"
        case .smartPack: return "Compress whitespace, remove inline comments"
        }
    }
}

// MARK: - Models

struct AnalyzedFile: Identifiable, Codable {
    var id = UUID()
    let path: String
    let language: String
    let tokens: Int
    let lines: Int
    let priority: FilePriority
    let dependencies: [String]
    let commentRatio: Double
    let included: Bool

    enum CodingKeys: String, CodingKey {
        case path, language, tokens, lines, priority, dependencies, commentRatio, included
    }

    var filename: String {
        (path as NSString).lastPathComponent
    }

    var directory: String {
        (path as NSString).deletingLastPathComponent
    }
}

struct CodebaseAnalysis: Identifiable, Codable {
    var id = UUID()
    let name: String
    let totalFiles: Int
    let totalTokens: Int
    let totalLines: Int
    let files: [AnalyzedFile]
    let languages: [LanguageStat]
    let tokenBudget: Int
    let strategy: PackStrategy
    let packedTokens: Int
    let packedFiles: Int
    let savings: Double
    let analyzedAt: Date

    enum CodingKeys: String, CodingKey {
        case name, totalFiles, totalTokens, totalLines, files, languages
        case tokenBudget, strategy, packedTokens, packedFiles, savings, analyzedAt
    }

    var budgetUsage: Double {
        guard tokenBudget > 0 else { return 0 }
        return Double(packedTokens) / Double(tokenBudget) * 100
    }

    var includedFiles: [AnalyzedFile] {
        files.filter(\.included)
    }
}

struct LanguageStat: Identifiable, Codable {
    var id: String { language }
    let language: String
    let fileCount: Int
    let tokens: Int
    let percentage: Double
}

struct PackTemplate: Identifiable {
    let id: String
    let name: String
    let language: String
    let description: String
    let budget: Int
    let strategy: PackStrategy
    let icon: String
}
