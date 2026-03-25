import SwiftUI

struct DocsView: View {
    private let sections: [DocSection] = [
        DocSection(title: "Getting Started", icon: "rocket.fill", subtitle: "Install, configure, and run your first optimization"),
        DocSection(title: "CLI Commands", icon: "terminal.fill", subtitle: "Complete command reference"),
        DocSection(title: "Integrations", icon: "puzzlepiece.fill", subtitle: "VS Code, Cursor, Windsurf, CI/CD"),
    ]

    var body: some View {
        NavigationStack {
            List(sections) { section in
                NavigationLink {
                    switch section.title {
                    case "Getting Started": GettingStartedView()
                    case "CLI Commands": CLICommandsView()
                    case "Integrations": IntegrationsView()
                    default: EmptyView()
                    }
                } label: {
                    HStack(spacing: 14) {
                        Image(systemName: section.icon)
                            .font(.title3)
                            .foregroundStyle(Theme.emerald)
                            .frame(width: 36, height: 36)
                            .background(Theme.emerald.opacity(0.12))
                            .clipShape(RoundedRectangle(cornerRadius: 8))

                        VStack(alignment: .leading, spacing: 2) {
                            Text(section.title)
                                .font(.headline)
                                .foregroundStyle(Theme.zinc100)
                            Text(section.subtitle)
                                .font(.caption)
                                .foregroundStyle(Theme.zinc500)
                        }
                    }
                    .padding(.vertical, 4)
                }
                .listRowBackground(Theme.cardBackground)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Documentation")
        }
    }
}
