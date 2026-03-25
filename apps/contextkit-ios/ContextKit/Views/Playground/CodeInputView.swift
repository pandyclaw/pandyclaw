import SwiftUI

struct CodeInputView: View {
    @Environment(PlaygroundState.self) private var state

    var body: some View {
        @Bindable var state = state

        VStack(alignment: .leading, spacing: 8) {
            HStack {
                SectionHeader(title: "Code Input", icon: "chevron.left.forwardslash.chevron.right")
                Spacer()
                if !state.codeText.isEmpty {
                    Button {
                        state.clear()
                    } label: {
                        Label("Clear", systemImage: "xmark.circle.fill")
                            .font(.caption)
                            .foregroundStyle(Theme.zinc400)
                    }
                }
            }

            ZStack(alignment: .topLeading) {
                TextEditor(text: $state.codeText)
                    .font(.system(.body, design: .monospaced))
                    .foregroundStyle(Theme.zinc100)
                    .scrollContentBackground(.hidden)
                    .padding(8)

                if state.codeText.isEmpty {
                    Text("Paste your code here...")
                        .font(.system(.body, design: .monospaced))
                        .foregroundStyle(Theme.zinc600)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 16)
                        .allowsHitTesting(false)
                }
            }
            .frame(minHeight: 200)
            .background(Theme.zinc900)
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Theme.cardBorder, lineWidth: 1)
            )

            HStack {
                Text("\(state.codeText.count) characters")
                    .font(.caption)
                    .foregroundStyle(Theme.zinc500)
                Spacer()
                Button {
                    if let clip = UIPasteboard.general.string {
                        state.codeText = clip
                    }
                } label: {
                    Label("Paste", systemImage: "doc.on.clipboard")
                        .font(.caption)
                        .foregroundStyle(Theme.emerald)
                }
            }
        }
    }
}
