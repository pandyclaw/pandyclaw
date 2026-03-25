import SwiftUI

struct CategoryBadge: View {
    let card: NewsCard

    var body: some View {
        HStack(spacing: 5) {
            Text(card.topic?.emoji ?? "")
                .font(.caption)
            Text(card.category)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(card.topic?.color ?? .gray)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(
            Capsule()
                .fill((card.topic?.color ?? .gray).opacity(0.15))
        )
    }
}
