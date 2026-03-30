import SwiftUI

struct SavedView: View {
    @StateObject private var prefs = PreferencesService.shared
    @Environment(AuthViewModel.self) private var auth
    @State private var allCards: [NewsCard] = []
    @State private var navigateToCard: NewsCard? = nil
    @State private var showPaywall = false

    private var savedCards: [NewsCard] {
        allCards.filter { prefs.savedCardIds.contains($0.id) }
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
                    Text("Saved")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)
                }
                Spacer()
                if !savedCards.isEmpty {
                    Text("\(savedCards.count)")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.black)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color("Emerald"))
                        .clipShape(Capsule())
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
            .padding(.bottom, 16)

            if !auth.isPro {
                Spacer()
                VStack(spacing: 16) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(Color(hex: "#52525b"))
                    Text("Saving articles is a Pro feature")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.white)
                    Text("Upgrade to save and revisit your favorite stories")
                        .font(.subheadline)
                        .foregroundStyle(.gray)
                        .multilineTextAlignment(.center)
                    Button {
                        showPaywall = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "crown.fill")
                            Text("Go Pro")
                                .font(.subheadline.weight(.semibold))
                        }
                        .foregroundStyle(.black)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color("Emerald"))
                        )
                    }
                    .buttonStyle(.plain)
                }
                Spacer()
            } else if savedCards.isEmpty {
                Spacer()
                VStack(spacing: 16) {
                    Image(systemName: "bookmark")
                        .font(.system(size: 48))
                        .foregroundStyle(Color(hex: "#52525b"))
                    Text("No saved articles yet")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.white)
                    Text("Swipe right on stories you find interesting")
                        .font(.subheadline)
                        .foregroundStyle(.gray)
                }
                Spacer()
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(savedCards) { card in
                            SavedCardRow(card: card) {
                                navigateToCard = card
                            } onRemove: {
                                withAnimation {
                                    prefs.unsaveCard(card.id)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
        .background(Color(hex: "#0a0a0a"))
        .navigationDestination(item: $navigateToCard) { card in
            ArticleDetailView(card: card)
        }
        .sheet(isPresented: $showPaywall) {
            PaywallView()
        }
        .task {
            allCards = (try? await BundledFeedService.shared.fetchCards()) ?? []
        }
    }
}

// MARK: - Saved Card Row

struct SavedCardRow: View {
    let card: NewsCard
    let onTap: () -> Void
    let onRemove: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                // Color stripe
                RoundedRectangle(cornerRadius: 4)
                    .fill(card.topic?.color ?? .gray)
                    .frame(width: 4, height: 60)

                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        Text(card.topic?.emoji ?? "")
                            .font(.caption)
                        Text(card.category)
                            .font(.caption.weight(.medium))
                            .foregroundStyle(card.topic?.color ?? .gray)
                    }

                    Text(card.headline)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)

                    HStack(spacing: 4) {
                        Text(card.source)
                            .font(.caption2)
                            .foregroundStyle(Color(hex: "#71717a"))
                        Text("·")
                            .foregroundStyle(Color(hex: "#52525b"))
                        Text(card.timeAgo)
                            .font(.caption2)
                            .foregroundStyle(Color(hex: "#71717a"))
                    }
                }

                Spacer()

                Button(action: onRemove) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color(hex: "#52525b"))
                }
                .accessibilityLabel("Remove from saved")
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(hex: "#18181b"))
            )
        }
        .buttonStyle(.plain)
    }
}
