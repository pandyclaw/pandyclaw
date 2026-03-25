import SwiftUI

struct StrengthGauge: View {
    let value: Int
    let label: String
    var size: CGFloat = 56

    var body: some View {
        ZStack {
            Circle()
                .stroke(Theme.zinc800, lineWidth: 4)

            Circle()
                .trim(from: 0, to: CGFloat(value) / 100)
                .stroke(
                    Theme.scoreColor(value),
                    style: StrokeStyle(lineWidth: 4, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))

            VStack(spacing: 1) {
                Text("\(value)")
                    .font(.system(size: size * 0.3, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text(label)
                    .font(.system(size: size * 0.14))
                    .foregroundStyle(Theme.zinc400)
            }
        }
        .frame(width: size, height: size)
    }
}
