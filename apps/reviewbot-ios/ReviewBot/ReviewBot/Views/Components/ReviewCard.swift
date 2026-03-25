import SwiftUI

struct ReviewCard: View {
    let review: Review

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(review.authorName)
                        .font(.headline)
                        .foregroundStyle(.white)
                    StarRating(rating: review.rating, size: 12)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    PlatformBadge(platform: review.platform)
                    Text(review.formattedDate)
                        .font(.caption2)
                        .foregroundStyle(Color(UIColor.systemGray))
                }
            }

            Text(review.text)
                .font(.subheadline)
                .foregroundStyle(Color(UIColor.systemGray2))
                .lineLimit(3)

            HStack {
                StatusBadge(status: review.status)
                Spacer()
                if review.hasResponse {
                    Label("Response", systemImage: "checkmark.bubble.fill")
                        .font(.caption2)
                        .foregroundStyle(Color("Emerald"))
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(UIColor.secondarySystemBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(Color(UIColor.systemGray5), lineWidth: 0.5)
        )
    }
}

struct StatusBadge: View {
    let status: ReviewStatus

    var statusColor: Color {
        switch status {
        case .pending: return .orange
        case .drafted: return .blue
        case .approved: return Color("Emerald")
        case .published: return Color(UIColor.systemGray)
        }
    }

    var body: some View {
        Text(status.rawValue)
            .font(.caption2)
            .fontWeight(.medium)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(statusColor.opacity(0.15))
            .foregroundStyle(statusColor)
            .clipShape(Capsule())
    }
}

#Preview {
    ReviewCard(review: ReviewService.fallbackReviews[0])
        .padding()
        .preferredColorScheme(.dark)
}
