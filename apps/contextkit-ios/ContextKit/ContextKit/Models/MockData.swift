import Foundation

enum MockData {
    static let templates: [PackTemplate] = [
        PackTemplate(id: "react", name: "React / Next.js", language: "TypeScript", description: "Optimized for React component trees and Next.js routing", budget: 32_000, strategy: .smartPack, icon: "atom"),
        PackTemplate(id: "python", name: "Python / FastAPI", language: "Python", description: "FastAPI routes, Pydantic models, and business logic", budget: 24_000, strategy: .smartPack, icon: "chevron.left.forwardslash.chevron.right"),
        PackTemplate(id: "node", name: "Node / Express", language: "JavaScript", description: "Express middleware, routes, and service layers", budget: 28_000, strategy: .summary, icon: "server.rack"),
        PackTemplate(id: "swift", name: "Swift / SwiftUI", language: "Swift", description: "SwiftUI views, models, and services", budget: 24_000, strategy: .smartPack, icon: "swift"),
        PackTemplate(id: "go", name: "Go", language: "Go", description: "Go packages, handlers, and interfaces", budget: 24_000, strategy: .full, icon: "terminal.fill"),
    ]

    static let recentAnalyses: [CodebaseAnalysis] = [
        generateAnalysis(name: "mission-control", seed: 42),
        generateAnalysis(name: "api-gateway", seed: 17),
        generateAnalysis(name: "trade-engine", seed: 88),
    ]

    static func generateAnalysis(name: String, seed: Int) -> CodebaseAnalysis {
        let files = generateFiles(for: name, seed: seed)
        let totalTokens = files.reduce(0) { $0 + $1.tokens }
        let totalLines = files.reduce(0) { $0 + $1.lines }
        let budget = 32_000
        let included = files.filter(\.included)
        let packedTokens = included.reduce(0) { $0 + $1.tokens }

        let languages = Dictionary(grouping: files, by: \.language).map { lang, grouped in
            LanguageStat(
                language: lang,
                fileCount: grouped.count,
                tokens: grouped.reduce(0) { $0 + $1.tokens },
                percentage: Double(grouped.count) / Double(files.count) * 100
            )
        }.sorted { $0.tokens > $1.tokens }

        return CodebaseAnalysis(
            name: name,
            totalFiles: files.count,
            totalTokens: totalTokens,
            totalLines: totalLines,
            files: files,
            languages: languages,
            tokenBudget: budget,
            strategy: .smartPack,
            packedTokens: packedTokens,
            packedFiles: included.count,
            savings: Double(totalTokens - packedTokens) / Double(totalTokens) * 100,
            analyzedAt: Date().addingTimeInterval(Double(-seed * 3600))
        )
    }

    private static func generateFiles(for project: String, seed: Int) -> [AnalyzedFile] {
        let base: [(String, String, Int, Int, FilePriority, Double, Bool)] = [
            ("src/index.ts", "TypeScript", 420, 85, .entryPoint, 0.12, true),
            ("src/app/layout.tsx", "TypeScript", 680, 142, .entryPoint, 0.15, true),
            ("src/app/page.tsx", "TypeScript", 1250, 264, .hotPath, 0.08, true),
            ("src/app/api/route.ts", "TypeScript", 890, 187, .hotPath, 0.10, true),
            ("src/lib/types.ts", "TypeScript", 560, 118, .typeDefinition, 0.25, true),
            ("src/lib/models.ts", "TypeScript", 740, 156, .typeDefinition, 0.20, true),
            ("src/services/engine.ts", "TypeScript", 1850, 390, .coreLogic, 0.09, true),
            ("src/services/cache.ts", "TypeScript", 620, 131, .coreLogic, 0.11, true),
            ("src/utils/format.ts", "TypeScript", 340, 72, .utility, 0.18, true),
            ("src/utils/validate.ts", "TypeScript", 280, 59, .utility, 0.22, true),
            ("src/components/Header.tsx", "TypeScript", 450, 95, .coreLogic, 0.14, true),
            ("src/components/Card.tsx", "TypeScript", 380, 80, .utility, 0.16, true),
            ("src/__tests__/engine.test.ts", "TypeScript", 1640, 346, .test, 0.05, false),
            ("src/__tests__/api.test.ts", "TypeScript", 920, 194, .test, 0.06, false),
            ("README.md", "Markdown", 480, 101, .documentation, 0.95, false),
            ("docs/API.md", "Markdown", 320, 67, .documentation, 0.90, false),
        ]

        return base.enumerated().map { i, f in
            let tokenJitter = (seed * (i + 1) * 7) % 200 - 100
            return AnalyzedFile(
                path: f.0,
                language: f.1,
                tokens: max(100, f.2 + tokenJitter),
                lines: f.3,
                priority: f.4,
                dependencies: i < 4 ? ["src/lib/types.ts"] : [],
                commentRatio: f.5,
                included: f.6
            )
        }
    }

    // MARK: - Trend data for charts

    struct TrendPoint: Identifiable {
        let id = UUID()
        let date: Date
        let tokens: Int
    }

    static let trendData: [TrendPoint] = {
        let calendar = Calendar.current
        return (0..<7).map { i in
            let date = calendar.date(byAdding: .day, value: -6 + i, to: Date())!
            let base = 28000
            let variation = [3200, -1800, 4500, -800, 2100, -2400, 1500][i]
            return TrendPoint(date: date, tokens: base + variation)
        }
    }()
}
