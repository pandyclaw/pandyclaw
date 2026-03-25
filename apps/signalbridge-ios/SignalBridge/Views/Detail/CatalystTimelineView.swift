import SwiftUI

struct CatalystTimelineView: View {
    let catalysts: [Catalyst]

    private var sorted: [Catalyst] {
        catalysts.sorted { $0.date < $1.date }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(sorted.enumerated()), id: \.element.id) { index, catalyst in
                HStack(alignment: .top, spacing: 12) {
                    // Timeline line + dot
                    VStack(spacing: 0) {
                        Circle()
                            .fill(Theme.impactColor(catalyst.impact))
                            .frame(width: 10, height: 10)

                        if index < sorted.count - 1 {
                            Rectangle()
                                .fill(Theme.zinc700)
                                .frame(width: 1)
                                .frame(maxHeight: .infinity)
                        }
                    }
                    .frame(width: 10)

                    // Content
                    VStack(alignment: .leading, spacing: 3) {
                        HStack {
                            Text(catalyst.formattedDate)
                                .font(.system(size: 11, weight: .medium, design: .monospaced))
                                .foregroundStyle(Theme.zinc400)

                            Text(catalyst.impact.label)
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(Theme.impactColor(catalyst.impact))
                                .padding(.horizontal, 5)
                                .padding(.vertical, 1)
                                .background(Theme.impactColor(catalyst.impact).opacity(0.15))
                                .clipShape(Capsule())
                        }

                        Text(catalyst.event)
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.white)
                    }
                    .padding(.bottom, index < sorted.count - 1 ? 16 : 0)
                }
            }
        }
    }
}
