import SwiftUI

struct ReviewsListView: View {
    @EnvironmentObject var reviewService: ReviewService
    @State private var selectedPlatform: Platform?
    @State private var selectedRating: Int?
    @State private var selectedStatus: ReviewStatus?
    @State private var searchText: String = ""

    var filteredReviews: [Review] {
        reviewService.reviews.filter { review in
            if let p = selectedPlatform, review.platform != p { return false }
            if let r = selectedRating, review.rating != r { return false }
            if let s = selectedStatus, review.status != s { return false }
            if !searchText.isEmpty {
                let q = searchText.lowercased()
                return review.authorName.lowercased().contains(q) || review.text.lowercased().contains(q)
            }
            return true
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Filters
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    FilterChip(label: "All", isSelected: selectedPlatform == nil && selectedRating == nil && selectedStatus == nil) {
                        selectedPlatform = nil
                        selectedRating = nil
                        selectedStatus = nil
                    }

                    Divider().frame(height: 20)

                    ForEach(Platform.allCases) { platform in
                        FilterChip(label: platform.rawValue, isSelected: selectedPlatform == platform) {
                            selectedPlatform = selectedPlatform == platform ? nil : platform
                        }
                    }

                    Divider().frame(height: 20)

                    ForEach([5, 4, 3, 2, 1], id: \.self) { rating in
                        FilterChip(label: "\(rating)★", isSelected: selectedRating == rating) {
                            selectedRating = selectedRating == rating ? nil : rating
                        }
                    }

                    Divider().frame(height: 20)

                    ForEach(ReviewStatus.allCases) { status in
                        FilterChip(label: status.rawValue, isSelected: selectedStatus == status) {
                            selectedStatus = selectedStatus == status ? nil : status
                        }
                    }
                }
                .padding(.horizontal)
                .padding(.vertical, 10)
            }
            .background(Color(UIColor.secondarySystemBackground).opacity(0.5))

            // Review List
            ScrollView {
                LazyVStack(spacing: 10) {
                    ForEach(filteredReviews) { review in
                        NavigationLink(destination: ReviewDetailView(review: review)) {
                            ReviewCard(review: review)
                        }
                        .buttonStyle(.plain)
                    }

                    if filteredReviews.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "star.slash")
                                .font(.system(size: 40))
                                .foregroundStyle(Color(UIColor.systemGray3))
                            Text("No reviews match your filters")
                                .font(.subheadline)
                                .foregroundStyle(Color(UIColor.systemGray))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 60)
                    }
                }
                .padding(.horizontal)
                .padding(.top, 10)
            }
            .refreshable {
                await reviewService.refreshReviews()
            }
        }
        .searchable(text: $searchText, prompt: "Search reviews...")
        .navigationTitle("Reviews")
        .navigationBarTitleDisplayMode(.large)
    }
}

struct FilterChip: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.caption)
                .fontWeight(.medium)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(isSelected ? Color("Emerald") : Color(UIColor.tertiarySystemBackground))
                )
                .foregroundStyle(isSelected ? .black : Color(UIColor.systemGray))
        }
    }
}

#Preview {
    NavigationStack {
        ReviewsListView()
            .environmentObject(ReviewService())
    }
    .preferredColorScheme(.dark)
}
