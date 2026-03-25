import SwiftUI

struct ResponsePreview: View {
    let fullText: String
    var animated: Bool = false
    @State private var displayedText: String = ""
    @State private var isAnimating: Bool = false
    @State private var animationTask: Task<Void, Never>?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "sparkles")
                    .foregroundStyle(Color("Emerald"))
                Text("AI Response")
                    .font(.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(Color("Emerald"))
                Spacer()
                if isAnimating {
                    ProgressView()
                        .scaleEffect(0.7)
                }
            }

            Text(animated ? displayedText : fullText)
                .font(.subheadline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .leading)

            if isAnimating {
                HStack(spacing: 4) {
                    ForEach(0..<3) { i in
                        Circle()
                            .fill(Color("Emerald"))
                            .frame(width: 4, height: 4)
                            .opacity(isAnimating ? 1 : 0.3)
                            .animation(
                                .easeInOut(duration: 0.5)
                                .repeatForever()
                                .delay(Double(i) * 0.15),
                                value: isAnimating
                            )
                    }
                }
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(Color("Emerald").opacity(0.08))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(Color("Emerald").opacity(0.2), lineWidth: 1)
        )
        .onChange(of: fullText) {
            if animated {
                startAnimation()
            }
        }
        .onAppear {
            if animated && !fullText.isEmpty {
                startAnimation()
            } else if !animated {
                displayedText = fullText
            }
        }
        .onDisappear {
            animationTask?.cancel()
        }
    }

    private func startAnimation() {
        animationTask?.cancel()
        displayedText = ""
        isAnimating = true

        animationTask = Task {
            for char in fullText {
                guard !Task.isCancelled else { return }
                try? await Task.sleep(nanoseconds: 15_000_000) // 15ms per char
                await MainActor.run {
                    displayedText.append(char)
                }
            }
            await MainActor.run {
                isAnimating = false
            }
        }
    }
}

#Preview {
    VStack {
        ResponsePreview(
            fullText: "Thank you for your wonderful review! We're so glad you enjoyed your experience with us.",
            animated: true
        )
    }
    .padding()
    .preferredColorScheme(.dark)
}
