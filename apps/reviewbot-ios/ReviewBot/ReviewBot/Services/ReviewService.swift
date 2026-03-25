import Foundation
import Combine

class ReviewService: ObservableObject {
    @Published var reviews: [Review] = []
    @Published var businessProfile: BusinessProfile = .default
    @Published var isLoading = false

    init() {
        loadSampleReviews()
    }

    func loadSampleReviews() {
        guard let url = Bundle.main.url(forResource: "SampleReviews", withExtension: "json") else {
            reviews = Self.fallbackReviews
            return
        }
        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            reviews = try decoder.decode([Review].self, from: data)
        } catch {
            reviews = Self.fallbackReviews
        }
    }

    func refreshReviews() async {
        await MainActor.run { isLoading = true }
        try? await Task.sleep(nanoseconds: 800_000_000)
        await MainActor.run {
            isLoading = false
        }
    }

    func updateResponse(for reviewID: UUID, response: String) {
        guard let index = reviews.firstIndex(where: { $0.id == reviewID }) else { return }
        reviews[index].response = response
        reviews[index].status = .drafted
    }

    func approveResponse(for reviewID: UUID) {
        guard let index = reviews.firstIndex(where: { $0.id == reviewID }) else { return }
        reviews[index].status = .approved
    }

    func publishResponse(for reviewID: UUID) {
        guard let index = reviews.firstIndex(where: { $0.id == reviewID }) else { return }
        reviews[index].status = .published
    }

    // MARK: - Computed Stats

    var totalReviews: Int { reviews.count }

    var averageRating: Double {
        guard !reviews.isEmpty else { return 0 }
        return Double(reviews.reduce(0) { $0 + $1.rating }) / Double(reviews.count)
    }

    var responseRate: Double {
        guard !reviews.isEmpty else { return 0 }
        let responded = reviews.filter { $0.hasResponse }.count
        return Double(responded) / Double(reviews.count) * 100
    }

    var pendingCount: Int {
        reviews.filter { $0.status == .pending }.count
    }

    var reviewsByPlatform: [Platform: Int] {
        Dictionary(grouping: reviews, by: \.platform).mapValues(\.count)
    }

    var ratingDistribution: [Int: Int] {
        Dictionary(grouping: reviews, by: \.rating).mapValues(\.count)
    }

    // MARK: - Fallback Data

    static let fallbackReviews: [Review] = {
        let cal = Calendar.current
        let now = Date()
        func daysAgo(_ n: Int) -> Date {
            cal.date(byAdding: .day, value: -n, to: now)!
        }
        return [
            Review(id: UUID(), authorName: "Sarah M.", text: "Absolutely fantastic experience! The staff was incredibly attentive and the food was outstanding. We'll definitely be back.", rating: 5, platform: .google, date: daysAgo(1), response: "Thank you so much, Sarah! We're thrilled you enjoyed your visit.", status: .published),
            Review(id: UUID(), authorName: "Mike R.", text: "Good food but the wait was too long. Over 45 minutes for a table even with a reservation.", rating: 3, platform: .yelp, date: daysAgo(2), response: nil, status: .pending),
            Review(id: UUID(), authorName: "Jessica L.", text: "The worst dining experience I've ever had. Cold food, rude server, and they got my order wrong twice.", rating: 1, platform: .google, date: daysAgo(3), response: nil, status: .pending),
            Review(id: UUID(), authorName: "David K.", text: "Great ambiance and decent menu. The pasta was a bit overcooked but the dessert made up for it.", rating: 4, platform: .tripAdvisor, date: daysAgo(4), response: "Thanks David! We'll pass along the pasta feedback to our kitchen team.", status: .approved),
            Review(id: UUID(), authorName: "Emily W.", text: "Perfect brunch spot! The avocado toast is to die for and the mimosas are bottomless. 10/10 would recommend.", rating: 5, platform: .yelp, date: daysAgo(5), response: nil, status: .pending),
            Review(id: UUID(), authorName: "Tom H.", text: "Mediocre at best. Nothing special about the food or the service. Overpriced for what you get.", rating: 2, platform: .google, date: daysAgo(6), response: nil, status: .pending),
            Review(id: UUID(), authorName: "Amanda C.", text: "We celebrated our anniversary here and it was magical. The special tasting menu was incredible.", rating: 5, platform: .tripAdvisor, date: daysAgo(7), response: "Happy anniversary, Amanda! So glad we could be part of your celebration.", status: .published),
            Review(id: UUID(), authorName: "Chris P.", text: "Solid lunch option. Quick service, fresh ingredients, fair prices. The turkey club is my go-to.", rating: 4, platform: .yelp, date: daysAgo(8), response: nil, status: .pending),
            Review(id: UUID(), authorName: "Rachel N.", text: "Found a hair in my soup. Manager apologized and comped the meal, but still left a bad taste (literally).", rating: 2, platform: .google, date: daysAgo(9), response: "We sincerely apologize, Rachel. We've addressed this with our kitchen staff.", status: .drafted),
            Review(id: UUID(), authorName: "James B.", text: "The new seasonal menu is a hit! Loved the butternut squash risotto. Chef really outdid themselves.", rating: 5, platform: .tripAdvisor, date: daysAgo(10), response: nil, status: .pending),
            Review(id: UUID(), authorName: "Lisa T.", text: "Nice place but not worth the hype. The portions are small and the noise level is way too high.", rating: 3, platform: .yelp, date: daysAgo(11), response: nil, status: .pending),
            Review(id: UUID(), authorName: "Kevin O.", text: "Brought my family here for Sunday dinner. Kids loved the mac and cheese, adults loved the steaks. Everyone happy!", rating: 5, platform: .google, date: daysAgo(12), response: "Thanks Kevin! We love hosting families. See you next Sunday!", status: .published),
            Review(id: UUID(), authorName: "Priya S.", text: "Vegetarian options are limited but what they have is delicious. The mushroom risotto is a standout.", rating: 4, platform: .tripAdvisor, date: daysAgo(13), response: nil, status: .pending),
            Review(id: UUID(), authorName: "Mark D.", text: "Terrible. Waited 20 minutes just to be seated, another 30 for food. And they charged for bread. Never again.", rating: 1, platform: .yelp, date: daysAgo(14), response: nil, status: .pending),
            Review(id: UUID(), authorName: "Natalie F.", text: "The cocktail program here is seriously impressive. The bartender made a custom drink based on my preferences. So cool!", rating: 5, platform: .google, date: daysAgo(15), response: nil, status: .pending),
            Review(id: UUID(), authorName: "Alex G.", text: "Decent enough for a quick bite. Nothing memorable but nothing offensive either. Standard fare.", rating: 3, platform: .tripAdvisor, date: daysAgo(16), response: "Thanks for stopping by, Alex! We hope to wow you next time.", status: .approved),
        ]
    }()
}
