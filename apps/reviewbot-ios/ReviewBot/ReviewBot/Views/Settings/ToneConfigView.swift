import SwiftUI

struct ToneConfigView: View {
    @EnvironmentObject var reviewService: ReviewService
    @Environment(AuthViewModel.self) private var auth
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTone: ResponseTone = .professional
    @State private var previewText: String = ""
    @State private var showPaywall = false

    private let sampleReview = "The food was great but the service could have been better. We waited a while for our table."

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Tone Selection
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Choose Your Brand Voice")
                            .font(.headline)
                            .foregroundStyle(.white)

                        ForEach(ResponseTone.allCases) { tone in
                            let isLocked = !auth.isPro && tone != .professional
                            Button {
                                if isLocked {
                                    showPaywall = true
                                } else {
                                    selectedTone = tone
                                    updatePreview()
                                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                }
                            } label: {
                                HStack(spacing: 14) {
                                    Image(systemName: tone.icon)
                                        .font(.title3)
                                        .frame(width: 32)
                                        .foregroundStyle(selectedTone == tone ? Color("Emerald") : Color(UIColor.systemGray))

                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(tone.rawValue)
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                            .foregroundStyle(.white)
                                        Text(tone.description)
                                            .font(.caption)
                                            .foregroundStyle(Color(UIColor.systemGray))
                                    }

                                    Spacer()

                                    if isLocked {
                                        Image(systemName: "lock.fill")
                                            .font(.caption)
                                            .foregroundStyle(Color(UIColor.systemGray))
                                    } else if selectedTone == tone {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundStyle(Color("Emerald"))
                                    }
                                }
                                .padding(14)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(selectedTone == tone ? Color("Emerald").opacity(0.08) : Color(UIColor.secondarySystemBackground))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .strokeBorder(selectedTone == tone ? Color("Emerald").opacity(0.3) : .clear, lineWidth: 1)
                                )
                                .opacity(isLocked ? 0.6 : 1.0)
                            }
                        }
                    }

                    // Preview
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Preview")
                            .font(.headline)
                            .foregroundStyle(.white)

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Sample review:")
                                .font(.caption)
                                .foregroundStyle(Color(UIColor.systemGray))
                            Text(sampleReview)
                                .font(.subheadline)
                                .foregroundStyle(Color(UIColor.systemGray2))
                                .italic()
                        }
                        .padding(12)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Color(UIColor.secondarySystemBackground)))

                        ResponsePreview(fullText: previewText, animated: true)
                    }
                }
                .padding()
            }
            .background(Color(UIColor.systemBackground))
            .sheet(isPresented: $showPaywall) { PaywallView() }
            .navigationTitle("Tone Config")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        reviewService.businessProfile.preferredTone = selectedTone
                        UINotificationFeedbackGenerator().notificationOccurred(.success)
                        dismiss()
                    }
                    .fontWeight(.semibold)
                    .tint(Color("Emerald"))
                }
            }
            .onAppear {
                selectedTone = reviewService.businessProfile.preferredTone
                updatePreview()
            }
        }
    }

    private func updatePreview() {
        previewText = ResponseGenerator.generate(
            for: sampleReview,
            rating: 3,
            tone: selectedTone
        )
    }
}

#Preview {
    ToneConfigView()
        .environmentObject(ReviewService())
        .preferredColorScheme(.dark)
}
