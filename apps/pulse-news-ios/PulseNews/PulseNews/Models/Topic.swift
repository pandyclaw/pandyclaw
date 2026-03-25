import SwiftUI

struct Topic: Identifiable, Codable, Hashable {
    let id: String
    let label: String
    let emoji: String
    let colorHex: String

    var color: Color {
        Color(hex: colorHex)
    }

    static let all: [Topic] = [
        Topic(id: "markets", label: "Markets & Stocks", emoji: "📈", colorHex: "#34d399"),
        Topic(id: "crypto", label: "Crypto & Web3", emoji: "🪙", colorHex: "#c084fc"),
        Topic(id: "ai", label: "AI & Technology", emoji: "🤖", colorHex: "#60a5fa"),
        Topic(id: "business", label: "Business & Startups", emoji: "🚀", colorHex: "#fbbf24"),
        Topic(id: "world", label: "World News", emoji: "🌍", colorHex: "#fb7185"),
        Topic(id: "health", label: "Health & Science", emoji: "🧬", colorHex: "#2dd4bf"),
        Topic(id: "realestate", label: "Real Estate", emoji: "🏠", colorHex: "#fb923c"),
        Topic(id: "sidehustles", label: "Side Hustles", emoji: "💰", colorHex: "#facc15"),
    ]

    static func find(_ id: String) -> Topic? {
        all.first { $0.id == id }
    }
}

// MARK: - Color hex extension

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        let scanner = Scanner(string: hex)
        var rgbValue: UInt64 = 0
        scanner.scanHexInt64(&rgbValue)
        let r = Double((rgbValue & 0xFF0000) >> 16) / 255.0
        let g = Double((rgbValue & 0x00FF00) >> 8) / 255.0
        let b = Double(rgbValue & 0x0000FF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
