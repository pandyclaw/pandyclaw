import SwiftUI

struct IntegrationsView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // VS Code
                integrationSection(
                    name: "VS Code",
                    icon: "rectangle.split.3x1.fill",
                    description: "Install the ContextKit extension from the VS Code marketplace. It adds a sidebar panel and keybinding to pack context on demand.",
                    config: """
                    // .vscode/settings.json
                    {
                      "contextkit.strategy": "smart-pack",
                      "contextkit.tokenBudget": 128000,
                      "contextkit.autoPackOnSave": true,
                      "contextkit.outputFormat": "xml"
                    }
                    """
                )

                // Cursor
                integrationSection(
                    name: "Cursor",
                    icon: "cursorarrow.rays",
                    description: "ContextKit integrates with Cursor's @-mention system. Configure it as a context provider to automatically optimize what gets sent to the AI.",
                    config: """
                    // .cursor/contextkit.json
                    {
                      "provider": "contextkit",
                      "autoAttach": true,
                      "strategy": "smart-pack",
                      "maxTokens": 100000,
                      "priorityFiles": [
                        "src/lib/**",
                        "src/app/layout.tsx"
                      ]
                    }
                    """
                )

                // Windsurf
                integrationSection(
                    name: "Windsurf",
                    icon: "wind",
                    description: "Use ContextKit as a pre-processor for Windsurf's Cascade feature. It ensures the most relevant code is included in each AI interaction.",
                    config: """
                    // .windsurf/contextkit.yml
                    strategy: smart-pack
                    budget: 120000
                    cascade:
                      preProcess: true
                      includeDeps: true
                    """
                )

                // CI/CD
                integrationSection(
                    name: "CI/CD Pipelines",
                    icon: "arrow.triangle.2.circlepath.circle.fill",
                    description: "Run ContextKit in CI to generate context snapshots for PR reviews. The diff command is especially useful here — it packs only changed files.",
                    config: """
                    # .github/workflows/contextkit.yml
                    - name: Generate PR Context
                      run: |
                        npx contextkit diff \\
                          --base ${{ github.base_ref }} \\
                          --format markdown \\
                          --output context.md

                    - name: Comment on PR
                      uses: actions/github-script@v7
                      with:
                        script: |
                          const context = fs.readFileSync('context.md', 'utf8');
                          github.rest.issues.createComment({
                            issue_number: context.issue.number,
                            body: context
                          });
                    """
                )
            }
            .padding()
        }
        .background(Theme.background)
        .navigationTitle("Integrations")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func integrationSection(name: String, icon: String, description: String, config: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundStyle(Theme.emerald)
                    .frame(width: 40, height: 40)
                    .background(Theme.emerald.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 8))

                Text(name)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Theme.zinc100)
            }

            Text(description)
                .font(.subheadline)
                .foregroundStyle(Theme.zinc300)

            CodeBlock(code: config, language: "Config")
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
