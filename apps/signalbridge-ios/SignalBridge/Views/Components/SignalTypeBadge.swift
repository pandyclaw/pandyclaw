import SwiftUI

struct SignalTypeBadge: View {
    let type: SignalType

    private var color: Color {
        switch type {
        case .convergence: Theme.emerald
        case .prediction: Theme.low
        case .technical: Theme.medium
        }
    }

    var body: some View {
        Label(type.label, systemImage: type.icon)
            .font(.system(size: 10, weight: .semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(color.opacity(0.15))
            .clipShape(Capsule())
    }
}
