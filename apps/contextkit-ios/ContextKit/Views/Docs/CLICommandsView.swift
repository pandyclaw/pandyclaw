import SwiftUI

struct CLICommandsView: View {
    private let commands: [(name: String, usage: String, description: String)] = [
        ("init", "contextkit init [--template <name>]",
         "Initialize ContextKit in current directory. Creates .contextkit.json config. Use --template to start from a preset (react, python, node, rust, go)."),
        ("pack", "contextkit pack [options]",
         "Pack codebase context using the configured strategy.\n\nOptions:\n  --strategy <name>   Override strategy (full|summary|smart-pack)\n  --budget <tokens>   Override token budget\n  --output <file>     Write to file instead of stdout\n  --copy              Copy result to clipboard\n  --format <fmt>      Output format (text|xml|markdown)"),
        ("analyze", "contextkit analyze [path]",
         "Analyze a file or directory and show token count breakdown per file. Displays which files consume the most tokens."),
        ("diff", "contextkit diff [--base <branch>]",
         "Pack only the changed files since the base branch. Great for PR reviews — gives the AI focused context on what changed."),
        ("config", "contextkit config <get|set|list>",
         "View or modify .contextkit.json settings.\n\nExamples:\n  contextkit config list\n  contextkit config get strategy\n  contextkit config set tokenBudget 100000"),
        ("templates", "contextkit templates [list|apply <name>]",
         "Browse or apply built-in templates. Templates provide pre-configured include/exclude patterns for popular frameworks."),
        ("watch", "contextkit watch [--interval <ms>]",
         "Watch for file changes and re-pack automatically. Useful during development with AI assistants that support live context updates."),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                ForEach(commands, id: \.name) { cmd in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(cmd.name)
                            .font(.headline.weight(.bold))
                            .foregroundStyle(Theme.emerald)

                        CodeBlock(code: cmd.usage, language: "Shell")

                        Text(cmd.description)
                            .font(.subheadline)
                            .foregroundStyle(Theme.zinc300)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.cardBackground)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Theme.cardBorder, lineWidth: 1)
                    )
                }
            }
            .padding()
        }
        .background(Theme.background)
        .navigationTitle("CLI Commands")
        .navigationBarTitleDisplayMode(.inline)
    }
}
