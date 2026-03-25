import SwiftUI

struct ReviewDetailView: View {
    @EnvironmentObject var reviewService: ReviewService
    let review: Review
    @State private var showResponseEditor = false

    private var currentReview: Review {
        reviewService.reviews.first(where: { $0.id == review.id }) ?? review
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Review Header
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(currentReview.authorName)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundStyle(.white)
                            Text(currentReview.formattedDate)
                                .font(.caption)
                                .foregroundStyle(Color(UIColor.systemGray))
                        }
                        Spacer()
                        PlatformBadge(platform: currentReview.platform)
                    }

                    StarRating(rating: currentReview.rating, size: 20)
                    StatusBadge(status: currentReview.status)
                }
                .padding(16)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(UIColor.secondarySystemBackground)))

                // Review Text
                VStack(alignment: .leading, spacing: 8) {
                    Text("Review")
                        .font(.headline)
                        .foregroundStyle(.white)
                    Text(currentReview.text)
                        .font(.body)
                        .foregroundStyle(Color(UIColor.systemGray2))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: 12).fill(Color(UIColor.secondarySystemBackground)))

                // Response Section
                if let response = currentReview.response, !response.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Response")
                                .font(.headline)
                                .foregroundStyle(.white)
                            Spacer()
                            StatusBadge(status: currentReview.status)
                        }
                        ResponsePreview(fullText: response)
                    }
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 12).fill(Color(UIColor.secondarySystemBackground)))
                }

                // Action Buttons
                VStack(spacing: 10) {
                    if !currentReview.hasResponse {
                        Button {
                            let generated = ResponseGenerator.generate(
                                for: currentReview.text,
                                rating: currentReview.rating,
                                tone: reviewService.businessProfile.preferredTone,
                                businessName: reviewService.businessProfile.name
                            )
                            reviewService.updateResponse(for: currentReview.id, response: generated)
                            triggerHaptic(.success)
                            showResponseEditor = true
                        } label: {
                            Label("Generate AI Response", systemImage: "sparkles")
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Color("Emerald"))
                    } else {
                        Button {
                            showResponseEditor = true
                        } label: {
                            Label("Edit Response", systemImage: "pencil")
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Color("Emerald"))

                        if currentReview.status == .drafted {
                            Button {
                                reviewService.approveResponse(for: currentReview.id)
                                triggerHaptic(.success)
                            } label: {
                                Label("Approve Response", systemImage: "checkmark.circle.fill")
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                            }
                            .buttonStyle(.bordered)
                            .tint(.green)
                        }

                        if currentReview.status == .approved {
                            Button {
                                reviewService.publishResponse(for: currentReview.id)
                                triggerHaptic(.success)
                            } label: {
                                Label("Publish Response", systemImage: "paperplane.fill")
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                            }
                            .buttonStyle(.bordered)
                            .tint(.blue)
                        }
                    }
                }
            }
            .padding()
        }
        .background(Color(UIColor.systemBackground))
        .navigationTitle("Review")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showResponseEditor) {
            ResponseEditorView(review: currentReview)
        }
    }

    private func triggerHaptic(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        UINotificationFeedbackGenerator().notificationOccurred(type)
    }
}

#Preview {
    NavigationStack {
        ReviewDetailView(review: ReviewService.fallbackReviews[0])
            .environmentObject(ReviewService())
    }
    .preferredColorScheme(.dark)
}
