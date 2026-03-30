import SwiftUI

struct ResponseEditorView: View {
    @EnvironmentObject var reviewService: ReviewService
    @Environment(\.dismiss) private var dismiss
    let review: Review

    @State private var responseText: String = ""
    @State private var selectedTone: ResponseTone = .professional

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Original Review
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text(review.authorName)
                                .font(.headline)
                                .foregroundStyle(.white)
                            Spacer()
                            StarRating(rating: review.rating, size: 12)
                        }
                        Text(review.text)
                            .font(.subheadline)
                            .foregroundStyle(Color(UIColor.systemGray2))
                    }
                    .padding(14)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color(UIColor.secondarySystemBackground)))

                    // Tone Selector
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Response Tone")
                            .font(.headline)
                            .foregroundStyle(.white)

                        HStack(spacing: 8) {
                            ForEach(ResponseTone.allCases) { tone in
                                TonePill(
                                    tone: tone,
                                    isSelected: selectedTone == tone,
                                    action: {
                                        selectedTone = tone
                                        regenerate()
                                    }
                                )
                            }
                        }
                    }

                    // Response Editor
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Response")
                                .font(.headline)
                                .foregroundStyle(.white)
                            Spacer()
                            Button {
                                regenerate()
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                            } label: {
                                Label("Regenerate", systemImage: "arrow.clockwise")
                                    .font(.caption)
                            }
                            .tint(Color("Emerald"))
                        }

                        TextEditor(text: $responseText)
                            .font(.body)
                            .foregroundStyle(.white)
                            .scrollContentBackground(.hidden)
                            .frame(minHeight: 180)
                            .padding(10)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(Color(UIColor.tertiarySystemBackground))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .strokeBorder(Color(UIColor.systemGray4), lineWidth: 0.5)
                            )

                        Text("\(responseText.count) characters")
                            .font(.caption2)
                            .foregroundStyle(Color(UIColor.systemGray))
                    }
                }
                .padding()
            }
            .background(Color(UIColor.systemBackground))
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Edit Response")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        reviewService.updateResponse(for: review.id, response: responseText)
                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .tint(Color("Emerald"))
                    .disabled(responseText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear {
                selectedTone = reviewService.businessProfile.preferredTone
                responseText = review.response ?? ResponseGenerator.generate(
                    for: review.text,
                    rating: review.rating,
                    tone: selectedTone,
                    businessName: reviewService.businessProfile.name
                )
            }
        }
    }

    private func regenerate() {
        responseText = ResponseGenerator.generate(
            for: review.text,
            rating: review.rating,
            tone: selectedTone,
            businessName: reviewService.businessProfile.name
        )
    }
}

struct TonePill: View {
    let tone: ResponseTone
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: tone.icon)
                    .font(.system(size: 16))
                Text(tone.rawValue)
                    .font(.system(size: 10, weight: .medium))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(isSelected ? Color("Emerald").opacity(0.2) : Color(UIColor.tertiarySystemBackground))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(isSelected ? Color("Emerald") : .clear, lineWidth: 1.5)
            )
            .foregroundStyle(isSelected ? Color("Emerald") : Color(UIColor.systemGray))
        }
    }
}

#Preview {
    ResponseEditorView(review: ReviewService.fallbackReviews[1])
        .environmentObject(ReviewService())
        .preferredColorScheme(.dark)
}
