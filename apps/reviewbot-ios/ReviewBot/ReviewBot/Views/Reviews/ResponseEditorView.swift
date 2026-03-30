import SwiftUI

struct ResponseEditorView: View {
    @EnvironmentObject var reviewService: ReviewService
    @Environment(AuthViewModel.self) private var auth
    @Environment(\.dismiss) private var dismiss
    let review: Review

    @State private var responseText: String = ""
    @State private var selectedTone: ResponseTone = .professional
    @State private var showLimitAlert = false
    @State private var showPaywall = false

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
                                let isLocked = !auth.isPro && tone != .professional
                                TonePill(
                                    tone: tone,
                                    isSelected: selectedTone == tone,
                                    isLocked: isLocked,
                                    action: {
                                        if isLocked {
                                            showPaywall = true
                                        } else {
                                            selectedTone = tone
                                            regenerate()
                                        }
                                    }
                                )
                            }
                        }
                    }

                    // Usage indicator
                    UsageIndicator(feature: "response", limit: 3, isPro: auth.isPro, icon: "bubble.left.fill")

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
            .alert("Daily Limit Reached", isPresented: $showLimitAlert) {
                Button("Upgrade to Pro") { showPaywall = true }
                Button("OK", role: .cancel) {}
            } message: {
                Text("Free plan allows 3 responses per day. Upgrade to Pro for unlimited responses.")
            }
            .sheet(isPresented: $showPaywall) { PaywallView() }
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
                if let existing = review.response {
                    responseText = existing
                } else if UsageLimits.shared.canUse("response", limit: 3, isPro: auth.isPro) {
                    responseText = ResponseGenerator.generate(
                        for: review.text,
                        rating: review.rating,
                        tone: selectedTone,
                        businessName: reviewService.businessProfile.name
                    )
                    UsageLimits.shared.increment("response")
                } else {
                    showLimitAlert = true
                }
            }
        }
    }

    private func regenerate() {
        guard UsageLimits.shared.canUse("response", limit: 3, isPro: auth.isPro) else {
            showLimitAlert = true
            return
        }
        responseText = ResponseGenerator.generate(
            for: review.text,
            rating: review.rating,
            tone: selectedTone,
            businessName: reviewService.businessProfile.name
        )
        UsageLimits.shared.increment("response")
    }
}

struct TonePill: View {
    let tone: ResponseTone
    let isSelected: Bool
    var isLocked: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                ZStack {
                    Image(systemName: tone.icon)
                        .font(.system(size: 16))
                    if isLocked {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 8))
                            .offset(x: 10, y: -8)
                    }
                }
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
            .opacity(isLocked ? 0.5 : 1.0)
        }
    }
}

#Preview {
    ResponseEditorView(review: ReviewService.fallbackReviews[1])
        .environmentObject(ReviewService())
        .preferredColorScheme(.dark)
}
