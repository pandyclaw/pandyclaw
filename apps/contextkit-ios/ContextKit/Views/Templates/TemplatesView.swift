import SwiftUI

struct TemplatesView: View {
    @Environment(TemplateStore.self) private var store

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: 12) {
                    ForEach(store.templates) { template in
                        NavigationLink(value: template.id) {
                            TemplateCard(template: template)
                        }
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
