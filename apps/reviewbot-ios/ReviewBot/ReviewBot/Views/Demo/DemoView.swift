import SwiftUI

struct DemoView: View {
    @State private var reviewText: String = ""
    @State private var selectedRating: Int = 3
    @State private var selectedTone: ResponseTone = .professional
    @State private var generatedResponse: String = ""
    @State private var isGenerating: Bool = false
    @State private var showResponse: Bool = false

    private let sampleReviews = [
        "The food was absolutely incredible! Best meal I've had in months.",
        "Service was okay but nothing special. Average experience overall.",
        "Terrible experience. The staff was rude and the food was cold.",
        "Great atmosphere and friendly staff. Will come back!",
        "Not worth the price. Very disappointing quality for what we paid."
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 4) {
                    Text("Try It Out")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundStyle(.white)
                    Text("Paste a review and see an AI response generated instantly")
                        .font(.subheadline)
                        .foregroundStyle(Color(UIColor.systemGray))
                }

                // Quick Fill
                VStack(alignment: .leading, spacing: 8) {
                    Text("Quick Examples")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundStyle(Color(UIColor.systemGray))

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Array(sampleReviews.enumerated()), id: \.offset) { _, sample in
                                Button {
                                    reviewText = sample
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                } label: {
                                    Text(sample.prefix(40) + "...")
                                        .font(.caption2)
                                        .lineLimit(1)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 6)
                                        .background(Capsule().fill(Color(UIColor.tertiarySystemBackground)))
                                        .foregroundStyle(Color(UIColor.systemGray))
                                }
                            }
                        }
                    }
                }

                // Review Input
                VStack(alignment: .leading, spacing: 8) {
                    Text("Review Text")
                        .font(.headline)
                        .foregroundStyle(.white)

                    TextEditor(text: $reviewText)
                        .font(.body)
                        .foregroundStyle(.white)
                        .scrollContentBackground(.hidden)
                        .frame(minHeight: 100)
                        .padding(10)
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color(UIColor.tertiarySystemBackground))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .strokeBorder(Color(UIColor.systemGray4), lineWidth: 0.5)
                        )
                        .overlay(
                            Group {
                                if reviewText.isEmpty {
                                    Text("Paste a customer review here...")
                                        .foregroundStyle(Color(UIColor.systemGray3))
                                        .padding(.leading, 14)
                                        .padding(.top, 18)
                                        .allowsHitTesting(false)
                                }
                            },
                            alignment: .topLeading
                        )
                }

                // Rating
                VStack(alignment: .leading, spacing: 8) {
                    Text("Star Rating")
                        .font(.headline)
                        .foregroundStyle(.white)
                    InteractiveStarRating(rating: $selectedRating, size: 32)
                }

                // Tone
                VStack(alignment: .leading, spacing: 8) {
                    Text("Response Tone")
                        .font(.headline)
                        .foregroundStyle(.white)

                    HStack(spacing: 8) {
                        ForEach(ResponseTone.allCases) { tone in
                            TonePill(
                                tone: tone,
                                isSelected: selectedTone == tone,
                                action: { selectedTone = tone }
                            )
                        }
                    }
                }

                // Generate Button
                Button {
                    UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                    generate()
                } label: {
                    HStack {
                        if isGenerating {
                            ProgressView()
                                .tint(.black)
                        }
                        Image(systemName: "sparkles")
                        Text(isGenerating ? "Generating..." : "Generate Response")
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(Color("Emerald"))
                .disabled(reviewText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isGenerating)

                // Response
                if showResponse && !generatedResponse.isEmpty {
                    ResponsePreview(fullText: generatedResponse, animated: true)
                        .transition(.move(edge: .bottom).combined(with: .opacity))

                    // Copy button
                    Button {
                        UIPasteboard.general.string = generatedResponse
                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                    } label: {
                        Label("Copy Response", systemImage: "doc.on.doc")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                    }
                    .buttonStyle(.bordered)
                    .tint(Color(UIColor.systemGray))
                }

                Spacer(minLength: 40)
            }
            .padding()
        }
        .background(Color(UIColor.systemBackground))
        .dismissKeyboardOnTap()
        .navigationTitle("Demo")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func generate() {
        isGenerating = true
        showResponse = false

        // Simulate generation delay for UX
        Task {
            try? await Task.sleep(nanoseconds: 600_000_000)
            await MainActor.run {
                generatedResponse = ResponseGenerator.generate(
                    for: reviewText,
                    rating: selectedRating,
                    tone: selectedTone
                )
                UINotificationFeedbackGenerator().notificationOccurred(.success)
                withAnimation(.spring(response: 0.4)) {
                    showResponse = true
                }
                isGenerating = false
            }
        }
    }
}

#Preview {
    NavigationStack {
        DemoView()
    }
    .preferredColorScheme(.dark)
}
