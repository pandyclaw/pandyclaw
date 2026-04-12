import Foundation
import os

/// File-based JSON cache for recipe data. Stores the recipe index and
/// individual recipe details in Application Support so they persist
/// across launches but can be rebuilt from the server at any time.
///
/// Layout:
///   ~/Library/Application Support/MealSwipe/
///     recipe_index.json          — array of RecipeIndex
///     recipe_details/
///       {recipe_id}.json         — full Recipe
///     catalog_version.json       — { "version": Int, "syncedAt": Date }
final class RecipeCacheManager {
    static let shared = RecipeCacheManager()

    private let log = Logger(subsystem: "com.pandyclaw.MealSwipe", category: "cache")

    private let baseDir: URL
    private let detailDir: URL
    private let indexURL: URL
    private let versionURL: URL

    private init() {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        baseDir = appSupport.appendingPathComponent("MealSwipe", isDirectory: true)
        detailDir = baseDir.appendingPathComponent("recipe_details", isDirectory: true)
        indexURL = baseDir.appendingPathComponent("recipe_index.json")
        versionURL = baseDir.appendingPathComponent("catalog_version.json")

        try? FileManager.default.createDirectory(at: detailDir, withIntermediateDirectories: true)
    }

    // MARK: - Catalog Version

    struct CatalogVersion: Codable {
        let version: Int
        let syncedAt: Date
    }

    func loadCatalogVersion() -> CatalogVersion? {
        guard let data = try? Data(contentsOf: versionURL) else { return nil }
        return try? JSONDecoder().decode(CatalogVersion.self, from: data)
    }

    func saveCatalogVersion(_ version: Int) {
        let cv = CatalogVersion(version: version, syncedAt: Date())
        if let data = try? JSONEncoder().encode(cv) {
            try? data.write(to: versionURL, options: .atomic)
        }
    }

    // MARK: - Recipe Index

    func loadIndex() -> [RecipeIndex]? {
        guard let data = try? Data(contentsOf: indexURL) else { return nil }
        let start = CFAbsoluteTimeGetCurrent()
        let result = try? JSONDecoder().decode([RecipeIndex].self, from: data)
        let elapsed = CFAbsoluteTimeGetCurrent() - start
        if let count = result?.count {
            log.info("Loaded \(count) recipes from cache in \(String(format: "%.2f", elapsed))s")
        }
        return result
    }

    func saveIndex(_ indexes: [RecipeIndex]) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        guard let data = try? encoder.encode(indexes) else { return }
        try? data.write(to: indexURL, options: .atomic)
        log.info("Saved \(indexes.count) recipes to index cache (\(data.count / 1024) KB)")
    }

    // MARK: - Recipe Detail

    func loadDetail(id: String) -> Recipe? {
        let url = detailDir.appendingPathComponent("\(id).json")
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(Recipe.self, from: data)
    }

    func saveDetail(_ recipe: Recipe) {
        let url = detailDir.appendingPathComponent("\(recipe.id).json")
        guard let data = try? JSONEncoder().encode(recipe) else { return }
        try? data.write(to: url, options: .atomic)
    }

    func hasDetail(id: String) -> Bool {
        let url = detailDir.appendingPathComponent("\(id).json")
        return FileManager.default.fileExists(atPath: url.path)
    }

    // MARK: - Cleanup

    func clearAll() {
        try? FileManager.default.removeItem(at: baseDir)
        try? FileManager.default.createDirectory(at: detailDir, withIntermediateDirectories: true)
        log.info("Cleared all recipe caches")
    }

    /// Size of the cache directory in bytes.
    var cacheSize: Int {
        guard let enumerator = FileManager.default.enumerator(at: baseDir, includingPropertiesForKeys: [.fileSizeKey]) else { return 0 }
        var total = 0
        for case let url as URL in enumerator {
            let size = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
            total += size
        }
        return total
    }
}
