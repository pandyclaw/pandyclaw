import Foundation

struct ResponseGenerator {

    // MARK: - Public

    static func generate(for reviewText: String, rating: Int, tone: ResponseTone, businessName: String = "our team") -> String {
        let greeting = greetings[tone] ?? "Thank you for your review."
        let body = bodyForRating(rating, tone: tone, reviewText: reviewText, businessName: businessName)
        let closing = closings[tone] ?? ""
        return [greeting, body, closing].filter { !$0.isEmpty }.joined(separator: " ")
    }

    /// Generates response character by character for typing animation
    static func generateAnimated(for reviewText: String, rating: Int, tone: ResponseTone, businessName: String = "our team") -> [String] {
        let full = generate(for: reviewText, rating: rating, tone: tone, businessName: businessName)
        var result: [String] = []
        var current = ""
        for char in full {
            current.append(char)
            result.append(current)
        }
        return result
    }

    // MARK: - Templates

    private static let greetings: [ResponseTone: String] = [
        .professional: "Thank you for taking the time to share your feedback.",
        .friendly: "Hi there! Thanks so much for your review!",
        .casual: "Hey, thanks for the review!",
        .empathetic: "We truly appreciate you sharing your experience with us."
    ]

    private static let closings: [ResponseTone: String] = [
        .professional: "We value your patronage and look forward to serving you again.",
        .friendly: "We can't wait to see you again soon! 😊",
        .casual: "Hope to see you back soon!",
        .empathetic: "Your satisfaction means the world to us, and we're here whenever you need us."
    ]

    private static func bodyForRating(_ rating: Int, tone: ResponseTone, reviewText: String, businessName: String) -> String {
        switch rating {
        case 5:
            return fiveStarBody(tone: tone, businessName: businessName)
        case 4:
            return fourStarBody(tone: tone, businessName: businessName)
        case 3:
            return threeStarBody(tone: tone, businessName: businessName)
        case 2:
            return twoStarBody(tone: tone, businessName: businessName)
        case 1:
            return oneStarBody(tone: tone, businessName: businessName)
        default:
            return "We appreciate your feedback."
        }
    }

    private static func fiveStarBody(tone: ResponseTone, businessName: String) -> String {
        switch tone {
        case .professional:
            return "We are delighted to hear about your exceptional experience. Our team works hard to deliver the highest quality, and your recognition motivates us to maintain these standards."
        case .friendly:
            return "Wow, this made our day! We're so happy you had such an amazing time with us. The whole team is beaming right now!"
        case .casual:
            return "That's awesome to hear! Really glad you had a great time. The team loves getting feedback like this."
        case .empathetic:
            return "It warms our hearts to know we could create such a positive experience for you. Every member of \(businessName) pours their passion into what they do, and knowing it resonated with you is incredibly meaningful."
        }
    }

    private static func fourStarBody(tone: ResponseTone, businessName: String) -> String {
        switch tone {
        case .professional:
            return "We're pleased you had a positive experience. We're always striving for excellence and appreciate your constructive input on areas where we can improve."
        case .friendly:
            return "So glad you enjoyed your visit! We're always working to make things even better, so thanks for letting us know what we can improve on!"
        case .casual:
            return "Glad you liked it! We're always tweaking things to make them better, so we appreciate the feedback."
        case .empathetic:
            return "We're grateful for your kind words and honest feedback. We understand that there's room to grow, and we're committed to making your next visit even better."
        }
    }

    private static func threeStarBody(tone: ResponseTone, businessName: String) -> String {
        switch tone {
        case .professional:
            return "We appreciate your honest assessment. Your feedback is invaluable in helping us identify areas for improvement. We would welcome the opportunity to exceed your expectations on your next visit."
        case .friendly:
            return "Thanks for the honest feedback! We totally get it — there's room for improvement, and we're on it. We'd love a chance to wow you next time!"
        case .casual:
            return "Fair enough! We hear you on that. We're working on making things better and would love another shot."
        case .empathetic:
            return "We hear you, and we understand your mixed feelings. Your experience matters deeply to us, and we want to assure you that we're taking your feedback to heart to make meaningful improvements."
        }
    }

    private static func twoStarBody(tone: ResponseTone, businessName: String) -> String {
        switch tone {
        case .professional:
            return "We sincerely regret that your experience did not meet our standards. We take this feedback very seriously and are implementing changes to address the issues you've raised."
        case .friendly:
            return "We're really sorry to hear this wasn't a great experience. That's not what we're about, and we want to make it right. Would you be open to giving us another chance?"
        case .casual:
            return "Sorry about that — definitely not our best showing. We're looking into what went wrong and fixing it."
        case .empathetic:
            return "We're truly sorry for the disappointment you experienced. We can only imagine how frustrating that must have been. Please know that we are committed to learning from this and doing better."
        }
    }

    private static func oneStarBody(tone: ResponseTone, businessName: String) -> String {
        switch tone {
        case .professional:
            return "We deeply apologize for the unacceptable experience you described. This falls far below our standards, and we have escalated this matter for immediate review. We would appreciate the opportunity to discuss this further and make amends."
        case .friendly:
            return "We are so sorry about what happened. This is not the experience we want anyone to have. We'd really love a chance to talk with you directly and make things right."
        case .casual:
            return "We messed up, and we're sorry. We're taking a hard look at what happened and making changes. We'd love a chance to make it up to you."
        case .empathetic:
            return "We are deeply sorry for the distressing experience you went through. No guest should ever feel this way, and we take full responsibility. We would be grateful for the chance to speak with you personally and begin to rebuild your trust."
        }
    }
}
