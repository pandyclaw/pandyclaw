import SwiftUI

struct SwipeCardStack: View {
    let cards: [NewsCard]
    let isPro: Bool
    let onSwipeRight: (NewsCard) -> Void
    let onSwipeLeft: (NewsCard) -> Void
    let onTap: (NewsCard) -> Void

    @State private var currentIndex = 0
    @State private var dragOffset: CGSize = .zero
    @State private var swipeDirection: SwipeDirection? = nil
    @State private var showPaywall = false
    @State private var articleLimitReached = false

    enum SwipeDirection {
        case left, right
    }

    private let swipeThreshold: CGFloat = 80

    var body: some View {
        ZStack {
            if articleLimitReached {
                // Free user hit daily limit
                VStack(spacing: 16) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 48))
                        .foregroundStyle(Color(hex: "#71717a"))
                    Text("Daily limit reached")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)
                    Text("Upgrade to Pro for unlimited stories")
                        .font(.subheadline)
                        .foregroundStyle(.gray)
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
                .sheet(isPresented: $showPaywall) { PaywallView() }
            } else if currentIndex < cards.count {
                // Show up to 3 stacked cards
                ForEach(visibleRange.reversed(), id: \.self) { index in
                    let offset = index - currentIndex
                    let card = cards[index]

                    CardView(card: card, isPro: isPro) {
                        onTap(card)
                    }
                    .scaleEffect(scaleFor(offset: offset))
                    .offset(y: yOffsetFor(offset: offset))
                    .opacity(opacityFor(offset: offset))
                    .zIndex(Double(cards.count - index))
                    .allowsHitTesting(index == currentIndex)
                    .overlay {
                        if index == currentIndex {
                            swipeOverlay
                        }
                    }
                    .offset(x: index == currentIndex ? dragOffset.width : 0)
                    .rotationEffect(
                        index == currentIndex
                            ? .degrees(Double(dragOffset.width) / 25)
                            : .zero
                    )
                    .gesture(
                        index == currentIndex ? dragGesture : nil
                    )
                    // No passive animation on dragOffset — gesture is driven directly
                }
            } else {
                // All cards swiped
                VStack(spacing: 16) {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 48))
                        .foregroundStyle(Color("Emerald"))
                    Text("You're all caught up!")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)
                    Text("Check back later for new stories")
                        .font(.subheadline)
                        .foregroundStyle(.gray)
                }
            }
        }
        .padding(.horizontal, 16)
    }

    // MARK: - Visible range

    private var visibleRange: Range<Int> {
        let end = min(currentIndex + 3, cards.count)
        return currentIndex..<end
    }

    // MARK: - Stack offsets

    private func scaleFor(offset: Int) -> CGFloat {
        1.0 - CGFloat(offset) * 0.04
    }

    private func yOffsetFor(offset: Int) -> CGFloat {
        CGFloat(offset) * 8
    }

    private func opacityFor(offset: Int) -> Double {
        offset <= 2 ? 1.0 - Double(offset) * 0.15 : 0
    }

    // MARK: - Swipe overlay

    @ViewBuilder
    private var swipeOverlay: some View {
        ZStack {
            // Interested label (right)
            Text("INTERESTED")
                .font(.system(size: 28, weight: .black))
                .foregroundStyle(Color("Emerald"))
                .padding(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color("Emerald"), lineWidth: 3)
                )
                .rotationEffect(.degrees(-15))
                .opacity(rightOverlayOpacity)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .padding(30)

            // Skip label (left)
            Text("SKIP")
                .font(.system(size: 28, weight: .black))
                .foregroundStyle(Color(hex: "#71717a"))
                .padding(8)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color(hex: "#71717a"), lineWidth: 3)
                )
                .rotationEffect(.degrees(15))
                .opacity(leftOverlayOpacity)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .padding(30)
        }
    }

    private var rightOverlayOpacity: Double {
        min(Double(dragOffset.width) / swipeThreshold, 1.0)
    }

    private var leftOverlayOpacity: Double {
        min(Double(-dragOffset.width) / swipeThreshold, 1.0)
    }

    // MARK: - Drag gesture

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 15, coordinateSpace: .local)
            .onChanged { value in
                // Only track horizontal drags — ignore near-vertical gestures
                // to avoid conflicts with system swipe-back and ScrollView
                let dx = abs(value.translation.width)
                let dy = abs(value.translation.height)
                guard dx > dy else { return }   // must be more horizontal than vertical
                dragOffset = value.translation
            }
            .onEnded { value in
                let width = value.translation.width

                if width > swipeThreshold {
                    // Swipe right — interested
                    swipeAway(direction: .right)
                } else if width < -swipeThreshold {
                    // Swipe left — skip
                    swipeAway(direction: .left)
                } else {
                    // Snap back
                    withAnimation(.spring(response: 0.3)) {
                        dragOffset = .zero
                    }
                }
            }
    }

    private func swipeAway(direction: SwipeDirection) {
        let card = cards[currentIndex]

        // Haptic feedback
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()

        withAnimation(.easeOut(duration: 0.35)) {
            dragOffset = CGSize(
                width: direction == .right ? 500 : -500,
                height: 0
            )
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
            dragOffset = .zero
            currentIndex += 1

            UsageLimits.shared.increment("articles")
            if !UsageLimits.shared.canUse("articles", limit: 10, isPro: isPro) {
                articleLimitReached = true
            }

            switch direction {
            case .right: onSwipeRight(card)
            case .left: onSwipeLeft(card)
            }
        }
    }
}
