import SwiftUI
import Charts

struct DashboardView: View {
    @EnvironmentObject var reviewService: ReviewService

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("ReviewBot")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundStyle(.white)
                        Text("AI Review Manager")
                            .font(.subheadline)
                            .foregroundStyle(Color(UIColor.systemGray))
                    }
                    Spacer()
                    Image(systemName: "sparkles")
                        .font(.title)
                        .foregroundStyle(Color("Emerald"))
                        .accessibilityLabel("AI powered")
                }
                .padding(.horizontal)

                // Stats Grid
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 12) {
                    StatCard(
                        title: "Total Reviews",
                        value: "\(reviewService.totalReviews)",
                        icon: "star.bubble.fill",
                        color: .blue
                    )
                    StatCard(
                        title: "Avg Rating",
                        value: String(format: "%.1f", reviewService.averageRating),
                        icon: "star.fill",
                        color: .yellow,
                        subtitle: ratingStars
                    )
                    StatCard(
                        title: "Response Rate",
                        value: String(format: "%.0f%%", reviewService.responseRate),
                        icon: "bubble.left.and.bubble.right.fill",
                        color: Color("Emerald")
                    )
                    StatCard(
                        title: "Pending",
                        value: "\(reviewService.pendingCount)",
                        icon: "clock.fill",
                        color: .orange
                    )
                }
                .padding(.horizontal)

                // Rating Distribution Chart
                VStack(alignment: .leading, spacing: 12) {
                    Text("Rating Distribution")
                        .font(.headline)
                        .foregroundStyle(.white)

                    Chart {
                        ForEach(1...5, id: \.self) { rating in
                            BarMark(
                                x: .value("Rating", "\(rating)★"),
                                y: .value("Count", reviewService.ratingDistribution[rating] ?? 0)
                            )
                            .foregroundStyle(barColor(for: rating))
                            .cornerRadius(4)
                        }
                    }
                    .frame(height: 160)
                    .chartYAxis {
                        AxisMarks(position: .leading) { _ in
                            AxisGridLine(stroke: StrokeStyle(lineWidth: 0.3))
                                .foregroundStyle(Color(UIColor.systemGray4))
                            AxisValueLabel()
                                .foregroundStyle(Color(UIColor.systemGray))
                        }
                    }
                    .chartXAxis {
                        AxisMarks { _ in
                            AxisValueLabel()
                                .foregroundStyle(Color(UIColor.systemGray))
                        }
                    }
                }
                .padding(16)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(UIColor.secondarySystemBackground)))
                .padding(.horizontal)

                // Platform Breakdown
                VStack(alignment: .leading, spacing: 12) {
                    Text("By Platform")
                        .font(.headline)
                        .foregroundStyle(.white)

                    ForEach(Platform.allCases) { platform in
                        let count = reviewService.reviewsByPlatform[platform] ?? 0
                        let pct = reviewService.totalReviews > 0 ? Double(count) / Double(reviewService.totalReviews) : 0

                        HStack(spacing: 12) {
                            PlatformBadge(platform: platform)
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(Color(UIColor.systemGray5))
                                        .frame(height: 8)
                                    RoundedRectangle(cornerRadius: 4)
                                        .fill(platformColor(platform))
                                        .frame(width: geo.size.width * pct, height: 8)
                                }
                                .frame(maxHeight: .infinity, alignment: .center)
                            }
                            .frame(height: 24)
                            Text("\(count)")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                                .foregroundStyle(.white)
                                .frame(width: 30, alignment: .trailing)
                        }
                    }
                }
                .padding(16)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(UIColor.secondarySystemBackground)))
                .padding(.horizontal)

                // Recent Reviews
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text("Recent Reviews")
                            .font(.headline)
                            .foregroundStyle(.white)
                        Spacer()
                        NavigationLink {
                            ReviewsListView()
                        } label: {
                            Text("See All")
                                .font(.caption)
                                .foregroundStyle(Color("Emerald"))
                        }
                    }

                    ForEach(reviewService.reviews.prefix(3)) { review in
                        NavigationLink(destination: ReviewDetailView(review: review)) {
                            ReviewCard(review: review)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal)

                Spacer(minLength: 20)
            }
            .padding(.top, 8)
        }
        .refreshable {
            await reviewService.refreshReviews()
        }
        .background(Color(UIColor.systemBackground))
        .navigationBarHidden(true)
    }

    private var ratingStars: String {
        let full = Int(reviewService.averageRating)
        return String(repeating: "★", count: full) + String(repeating: "☆", count: 5 - full)
    }

    private func barColor(for rating: Int) -> Color {
        switch rating {
        case 5: return Color("Emerald")
        case 4: return .green.opacity(0.7)
        case 3: return .yellow
        case 2: return .orange
        case 1: return .red
        default: return .gray
        }
    }

    private func platformColor(_ platform: Platform) -> Color {
        switch platform {
        case .google: return .blue
        case .yelp: return .red
        case .tripAdvisor: return .green
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundStyle(color)
                Spacer()
            }
            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            // Reserve space for subtitle on ALL cards so height stays uniform
            Group {
                if let subtitle = subtitle {
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.yellow)
                } else {
                    Text(" ")        // invisible placeholder — same height as subtitle
                        .font(.caption)
                }
            }
            Text(title)
                .font(.caption)
                .foregroundStyle(Color(UIColor.systemGray))
        }
        .padding(14)
        // Fixed minimum height ensures all cards are the same size
        .frame(maxWidth: .infinity, minHeight: 110, alignment: .topLeading)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color(UIColor.secondarySystemBackground)))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(Color(UIColor.systemGray5), lineWidth: 0.5)
        )
    }
}

#Preview {
    NavigationStack {
        DashboardView()
            .environmentObject(ReviewService())
    }
    .preferredColorScheme(.dark)
}
