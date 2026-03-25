import SwiftUI

struct ConvergenceAlertBanner: View {
    let signals: [Signal]
    @State private var isPulsing = false

    var body: some View {
        VStack(spacing: 8) {
            ForEach(signals) { signal in
                HStack(spacing: 10) {
                    Image(systemName: "arrow.triangle.merge")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Theme.emerald)
                        .scaleEffect(isPulsing ? 1.15 : 1.0)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("CONVERGENCE ALERT")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .foregroundStyle(Theme.emerald400)

                        Text(signal.title)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                    }

                    Spacer()

                    Text("\(signal.strength)")
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundStyle(Theme.emerald)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(Theme.emerald.opacity(0.08))
                        .overlay(
                            RoundedRectangle(cornerRadius: 10)
                                .stroke(Theme.emerald.opacity(isPulsing ? 0.4 : 0.2), lineWidth: 1)
                        )
                )
            }
        }
        .padding(.horizontal)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                isPulsing = true
            }
        }
    }
}
