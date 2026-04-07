import SwiftUI

struct CardStackView: View {
    @Environment(RecipeStore.self) private var store
    let onTapCard: (Recipe) -> Void
    var onSwipe: (() -> Void)?
    var onSaveBlocked: (() -> Void)?

    @State private var dragOffset: CGSize = .zero
    @State private var dragRotation: Double = 0

    private let swipeThreshold: CGFloat = 120

    var body: some View {
        ZStack {
            // Background cards (peek effect)
            ForEach(Array(store.remainingCards.prefix(3).enumerated().reversed()), id: \.element.id) { index, recipe in
                if index > 0 {
                    RecipeCardView(recipe: recipe)
                        .scaleEffect(1.0 - CGFloat(index) * 0.05)
                        .offset(y: CGFloat(index) * 8)
                        .opacity(1.0 - Double(index) * 0.2)
                        .allowsHitTesting(false)
                }
            }

            // Top card with gesture
            if let topRecipe = store.topCard {
                RecipeCardView(recipe: topRecipe, isTop: true)
                    .offset(x: dragOffset.width, y: dragOffset.height * 0.3)
                    .rotationEffect(.degrees(dragRotation))
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                dragOffset = value.translation
                                dragRotation = Double(value.translation.width / 20)
                            }
                            .onEnded { value in
                                let width = value.translation.width
                                if abs(width) > swipeThreshold {
                                    let saved = width > 0
                                    if saved && !store.canSaveRecipe {
                                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                            dragOffset = .zero
                                            dragRotation = 0
                                        }
                                        onSaveBlocked?()
                                    } else {
                                        swipeAway(direction: width > 0 ? 1 : -1, saved: saved)
                                    }
                                } else {
                                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                                        dragOffset = .zero
                                        dragRotation = 0
                                    }
                                }
                            }
                    )
                    .onTapGesture {
                        onTapCard(topRecipe)
                    }
                    .overlay(alignment: .center) {
                        swipeIndicator
                    }
            }
        }
    }

    @ViewBuilder
    private var swipeIndicator: some View {
        let opacity = min(abs(dragOffset.width) / swipeThreshold, 1.0)

        if dragOffset.width > 30 {
            VStack {
                Image(systemName: "heart.fill")
                    .font(.system(size: 60))
                Text("SAVE")
                    .font(.title2)
                    .fontWeight(.black)
            }
            .foregroundStyle(.green)
            .opacity(opacity)
            .rotationEffect(.degrees(-15))
        } else if dragOffset.width < -30 {
            VStack {
                Image(systemName: "xmark")
                    .font(.system(size: 60, weight: .bold))
                Text("SKIP")
                    .font(.title2)
                    .fontWeight(.black)
            }
            .foregroundStyle(.red)
            .opacity(opacity)
            .rotationEffect(.degrees(15))
        }
    }

    private func swipeAway(direction: CGFloat, saved: Bool) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            dragOffset = CGSize(width: direction * 500, height: 0)
            dragRotation = Double(direction * 25)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            store.advanceCard(saved: saved)
            onSwipe?()
            dragOffset = .zero
            dragRotation = 0
        }
    }
}
