import SwiftUI

struct GettingStartedView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Overview
                VStack(alignment: .leading, spacing: 8) {
                    SectionHeader(title: "What is ContextKit?", icon: "info.circle.fill")
                    Text("ContextKit optimizes your codebase context for AI coding assistants. Instead of dumping entire files into your prompt, ContextKit intelligently selects and compresses the most relevant code — saving tokens while preserving the context AI needs to help you effectively.")
                        .font(.subheadline)
                        .foregroundStyle(Theme.zinc300)
                }

                // Install
                VStack(alignment: .leading, spacing: 8) {
                    SectionHeader(title: "Installation", icon: "arrow.down.circle.fill")
                    CodeBlock(code: """
                    # npm
                    npm install -g contextkit

                    # homebrew
                    brew install contextkit

                    # cargo
                    cargo install contextkit
                    """, language: "Shell")
                }

                // Quick start
                VStack(alignment: .leading, spacing: 8) {
                    SectionHeader(title: "Quick Start", icon: "play.circle.fill")

                    step(number: 1, title: "Initialize in your project",
                         description: "Creates a .contextkit.json config file")
                    CodeBlock(code: "contextkit init", language: "Shell")

                    step(number: 2, title: "Pack your context",
                         description: "Generates optimized context output")
                    CodeBlock(code: "contextkit pack --strategy smart-pack --budget 128000", language: "Shell")

                    step(number: 3, title: "Copy to clipboard",
                         description: "Ready to paste into your AI assistant")
                    CodeBlock(code: "contextkit pack --copy", language: "Shell")
                }

                // Config
                VStack(alignment: .leading, spacing: 8) {
                    SectionHeader(title: "Configuration", icon: "gearshape.fill")
                    Text("ContextKit uses a .contextkit.json file in your project root:")
                        .font(.subheadline)
                        .foregroundStyle(Theme.zinc300)
                    CodeBlock(code: """
                    {
                      "strategy": "smart-pack",
                      "tokenBudget": 128000,
                      "include": ["src/**/*.ts", "src/**/*.tsx"],
                      "exclude": ["node_modules", "**/*.test.*"],
                      "priority": ["src/lib/**", "src/app/layout.tsx"]
                    }
                    """, language: "JSON")
                }
            }
            .padding()
        }
        .background(Theme.background)
        .navigationTitle("Getting Started")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func step(number: Int, title: String, description: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.caption.weight(.bold))
                .foregroundStyle(Theme.zinc950)
                .frame(width: 24, height: 24)
                .background(Theme.emerald)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Theme.zinc100)
                Text(description)
                    .font(.caption)
                    .foregroundStyle(Theme.zinc500)
            }
        }
        .padding(.top, 4)
    }
}
