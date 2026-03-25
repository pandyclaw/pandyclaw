import SwiftUI

struct TemplateCard: View {
    let template: LanguageTemplate

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: template.icon)
                .font(.title2)
                .foregroundStyle(Theme.emerald)
                .frame(width: 40, height: 40)
                .background(Theme.emerald.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 4) {
                Text(template.name)
                    .font(.headline)
                    .foregroundStyle(Theme.zinc100)
                Text(template.filePatterns.prefix(2).joined(separator: ", "))
                    .font(.caption)
                    .foregroundStyle(Theme.zinc500)
                    .lineLimit(1)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text(template.language)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(Theme.emerald)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Theme.emerald.opacity(0.12))
                    .clipShape(Capsule())

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(Theme.zinc600)
            }
        }
        .padding(14)
        .background(Theme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Theme.cardBorder, lineWidth: 1)
        )
    }
}
