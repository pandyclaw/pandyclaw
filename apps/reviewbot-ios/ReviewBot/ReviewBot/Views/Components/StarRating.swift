import SwiftUI

struct StarRating: View {
    let rating: Int
    var maxRating: Int = 5
    var size: CGFloat = 16
    var color: Color = .yellow

    var body: some View {
        HStack(spacing: 2) {
            ForEach(1...maxRating, id: \.self) { star in
                Image(systemName: star <= rating ? "star.fill" : "star")
                    .font(.system(size: size))
                    .foregroundStyle(star <= rating ? color : Color(UIColor.systemGray4))
            }
        }
    }
}

struct InteractiveStarRating: View {
    @Binding var rating: Int
    var maxRating: Int = 5
    var size: CGFloat = 28
    var color: Color = .yellow

    var body: some View {
        HStack(spacing: 4) {
            ForEach(1...maxRating, id: \.self) { star in
                Image(systemName: star <= rating ? "star.fill" : "star")
                    .font(.system(size: size))
                    .foregroundStyle(star <= rating ? color : Color(UIColor.systemGray4))
                    .accessibilityLabel("\(star) star\(star == 1 ? "" : "s")")
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.15)) {
                            rating = star
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        }
                    }
            }
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        StarRating(rating: 4)
        StarRating(rating: 2, size: 24, color: .orange)
        InteractiveStarRating(rating: .constant(3))
    }
    .padding()
    .background(Color(UIColor.systemBackground))
    .preferredColorScheme(.dark)
}
