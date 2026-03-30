import SwiftUI

struct TemplateDetailView: View {
    let template: LanguageTemplate
    @Environment(AuthViewModel.self) private var auth

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                HStack(spacing: 14) {
                    Image(systemName: template.icon)
                        .font(.title)
                        .foregroundStyle(Theme.emerald)
                        .frame(width: 48, height: 48)
                        .background(Theme.emerald.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 10))

                    VStack(alignment: .leading, spacing: 4) {
                        Text(template.name)
                            .font(.title2.weight(.bold))
                            .foregroundStyle(Theme.zinc100)
                        Text(template.language)
                            .font(.subheadline)
                            .foregroundStyle(Theme.zinc400)
                    }
                }

                // File patterns
                VStack(alignment: .leading, spacing: 8) {
                    SectionHeader(title: "File Patterns", icon: "folder.fill")
                    FlowLayout(spacing: 6) {
                        ForEach(template.filePatterns, id: \.self) { pattern in
                            Text(pattern)
                                .font(.caption.weight(.medium))
                                .foregroundStyle(Theme.zinc300)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Theme.zinc800)
                                .clipShape(Capsule())
                        }
                    }
                }

                // Config
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        SectionHeader(title: "Configuration", icon: "doc.text.fill")
                        Spacer()
                        CopyButton(text: template.sampleConfig, label: "Copy Config")
                            .proGate("Export Config", isLocked: !auth.isPro)
                    }
                    CodeBlock(code: template.sampleConfig, language: "JSON")
                }

                // Sample code
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        SectionHeader(title: "Sample Code", icon: "chevron.left.forwardslash.chevron.right")
                        Spacer()
                        CopyButton(text: template.sampleCode, label: "Copy Code")
                            .proGate("Export Code", isLocked: !auth.isPro)
                    }
                    CodeBlock(code: template.sampleCode, language: template.language)
                }
            }
            .padding()
        }
        .background(Theme.background)
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = arrange(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y),
                                  proposal: .unspecified)
        }
    }

    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> (positions: [CGPoint], size: CGSize) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var maxX: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
            maxX = max(maxX, x)
        }

        return (positions, CGSize(width: maxX, height: y + rowHeight))
    }
}
