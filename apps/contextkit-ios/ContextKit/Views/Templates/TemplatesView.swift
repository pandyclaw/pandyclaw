import SwiftUI

struct TemplatesView: View {
    @Environment(TemplateStore.self) private var store
    @Environment(AuthViewModel.self) private var auth

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(Array(store.templates.enumerated()), id: \.element.id) { index, template in
                        NavigationLink(value: template.id) {
                            TemplateCard(template: template)
                        }
                        .proGate("Premium Templates", isLocked: !auth.isPro && index >= 3)
                    }
                }
                .padding()
            }
            .background(Theme.background)
            .navigationTitle("Templates")
            .navigationDestination(for: String.self) { id in
                if let template = store.templates.first(where: { $0.id == id }) {
                    TemplateDetailView(template: template)
                }
            }
        }
    }
}
