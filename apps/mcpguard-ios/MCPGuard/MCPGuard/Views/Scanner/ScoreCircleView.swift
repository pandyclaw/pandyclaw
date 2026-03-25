import SwiftUI

struct ScoreCircleView: View {
    let score: Int
    let grade: String
    var size: CGFloat = 140

    @State private var animatedProgress: CGFloat = 0

    private var strokeColor: Color { Theme.scoreColor(score) }

    var body: some View {
        ZStack {
            // Background ring
            Circle()
                .stroke(Theme.zinc800, lineWidth: 8)
                .frame(width: size, height: size)

            // Score ring
            Circle()
                .trim(from: 0, to: animatedProgress)
                .stroke(strokeColor, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                .frame(width: size, height: size)
                .rotationEffect(.degrees(-90))

            // Labels
            VStack(spacing: 2) {
                Text(grade)
                    .font(.system(size: size * 0.24, weight: .black))
                    .foregroundStyle(Theme.gradeColor(grade))

                Text("\(score)/100")
                    .font(.system(size: size * 0.1))
                    .foregroundStyle(Theme.zinc400)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.0)) {
                animatedProgress = CGFloat(score) / 100.0
            }
        }
        .onChange(of: score) { _, newValue in
            withAnimation(.easeOut(duration: 1.0)) {
                animatedProgress = CGFloat(newValue) / 100.0
            }
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        ScoreCircleView(score: 91, grade: "A")
        ScoreCircleView(score: 54, grade: "C")
        ScoreCircleView(score: 28, grade: "D")
    }
    .padding()
    .background(Theme.background)
    .preferredColorScheme(.dark)
}
