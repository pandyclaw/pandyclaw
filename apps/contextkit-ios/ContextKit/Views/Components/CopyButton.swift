import SwiftUI

struct CopyButton: View {
    let text: String
    var label: String = "Copy"

    @State private var copied = false

    var body: some View {
        Button {
            UIPasteboard.general.string = text
            copied = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                copied = false
            }
        } label: {
            Label(copied ? "Copied!" : label,
                  systemImage: copied ? "checkmark.circle.fill" : "doc.on.doc")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(copied ? Theme.emerald : Theme.zinc300)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(copied ? Theme.emerald.opacity(0.15) : Theme.zinc800)
                .clipShape(Capsule())
        }
    }
}
