import Foundation

struct LanguageTemplate: Identifiable, Codable {
    let id: String
    let name: String
    let language: String
    let icon: String
    let filePatterns: [String]
    let defaultStrategy: String
    let sampleConfig: String
    let sampleCode: String
}
