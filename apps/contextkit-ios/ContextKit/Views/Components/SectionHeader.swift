import SwiftUI

struct SectionHeader: View {
    let title: String
    var icon: String? = nil

    var body: some View {
        HStack(spacing: 8) {
            if let icon {
                Image(systemName: icon)
                    .foregroundStyle(Theme.emerald)
            }
            Text(title)
                .font(.headline.weight(.semibold))
                .foregroundStyle(Theme.zinc100)
        }
    }
}
