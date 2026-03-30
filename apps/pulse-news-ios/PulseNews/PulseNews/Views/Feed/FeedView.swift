import SwiftUI

struct FeedView: View {
    @StateObject private var prefs = PreferencesService.shared
    @Environment(AuthViewModel.self) private var auth
    @State private var allCards: [NewsCard] = []
    @State private var selectedTopic: String? = nil
    @State private var navigateToCard: NewsCard? = nil
    @State private var isLoading = true

    private var filteredCards: [NewsCard] {
        guard let topic = selectedTopic else { return allCards }
        return allCards.filter { $0.topicId == topic }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("PULSE")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundStyle(.red)
                        .tracking(3)
                    Text("Your Feed")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)
                }
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 12)

            // Usage indicator
            UsageIndicator(feature: "articles", limit: 10, isPro: auth.isPro, icon: "newspaper.fill")
                .padding(.horizontal, 20)
                .padding(.bottom, 4)

            // Topic filter tabs
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    FilterChip(label: "All", isSelected: selectedTopic == nil) {
                        withAnimation { selectedTopic = nil }
                    }
                    ForEach(Topic.all.filter { prefs.selectedTopics.contains($0.id) }) { topic in
                        FilterChip(
                            label: "\(topic.emoji) \(topic.label)",
                            isSelected: selectedTopic == topic.id,
                            color: topic.color
                        ) {
                            withAnimation {
                                selectedTopic = selectedTopic == topic.id ? nil : topic.id
                            }
                        }
                    }
                }
                .padding(.horizontal, 20)
            }
            .padding(.bottom, 16)

            // Card Stack
            if isLoading {
                Spacer()
                ProgressView()
                    .tint(.gray)
                Spacer()
            } else {
                SwipeCardStack(
                    cards: filteredCards,
                    isPro: auth.isPro,
                    onSwipeRight: { card in
                        prefs.saveCard(card.id)
                    },
                    onSwipeLeft: { _ in },
                    onTap: { card in
                        navigateToCard = card
                    }
                )
            }
        }
        .background(Color(hex: "#0a0a0a"))
        .navigationDestination(item: $navigateToCard) { card in
            ArticleDetailView(card: card)
        }
        .refreshable {
            do {
                allCards = try await BundledFeedService.shared.fetchCards()
                if !prefs.selectedTopics.isEmpty {
                    allCards = allCards.filter { prefs.selectedTopics.contains($0.topicId) }
                }
            } catch { }
        }
        .task {
            do {
                allCards = try await BundledFeedService.shared.fetchCards()
                // Filter to selected topics
                if !prefs.selectedTopics.isEmpty {
                    allCards = allCards.filter { prefs.selectedTopics.contains($0.topicId) }
                }
                isLoading = false
            } catch {
                isLoading = false
            }
        }
    }
}

// MARK: - Filter Chip

struct FilterChip: View {
    let label: String
    let isSelected: Bool
    var color: Color = .white
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.caption.weight(.medium))
                .foregroundStyle(isSelected ? .black : .white.opacity(0.7))
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(isSelected ? color : Color.white.opacity(0.08))
                )
        }
        .buttonStyle(.plain)
    }
}

// Make NewsCard Hashable for navigationDestination
extension NewsCard: Hashable {
    static func == (lhs: NewsCard, rhs: NewsCard) -> Bool {
        lhs.id == rhs.id
    }
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

#Preview {
    NavigationStack {
        FeedView()
    }
    .preferredColorScheme(.dark)
}
