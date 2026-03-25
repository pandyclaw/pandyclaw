import SwiftUI

struct DirectionBadge: View {
    let direction: SignalDirection

    var body: some View {
        Label(direction.label, systemImage: direction.icon)
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(Theme.directionColor(direction))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Theme.directionColor(direction).opacity(0.15))
            .clipShape(Capsule())
    }
}
