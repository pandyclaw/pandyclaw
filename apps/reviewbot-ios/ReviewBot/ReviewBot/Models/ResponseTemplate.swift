import Foundation

struct ResponseTemplate: Identifiable, Codable {
    let id: UUID
    let name: String
    let tone: ResponseTone
    let ratingRange: ClosedRange<Int>
    let template: String

    init(id: UUID = UUID(), name: String, tone: ResponseTone, ratingRange: ClosedRange<Int>, template: String) {
        self.id = id
        self.name = name
        self.tone = tone
        self.ratingRange = ratingRange
        self.template = template
    }
}
