"use client";

import { useState } from "react";

const sections = [
  {
    id: "getting-started",
    title: "Getting Started",
    content: `## Getting Started

### Installation

\`\`\`bash
pip install contextkit
\`\`\`

### Quick Start

Run ContextKit on your project:

\`\`\`bash
# Analyze your codebase
contextkit analyze ./src

# Pack context with a token budget
contextkit pack --budget 32000

# Generate a context file for your AI assistant
contextkit export --format clipboard
\`\`\`

### How It Works

1. **Scan** — ContextKit walks your project tree, respecting .gitignore
2. **Analyze** — Builds a dependency graph and identifies entry points, hot paths, and type definitions
3. **Rank** — Scores each file by relevance using git history, import frequency, and file type
4. **Pack** — Fits the highest-value context into your token budget using bin-packing
5. **Export** — Outputs optimized context to clipboard, file, or stdout`,
  },
  {
    id: "cli",
    title: "CLI Commands",
    content: `## CLI Commands

### \`contextkit analyze <path>\`

Scans a directory and reports token counts and file statistics.

| Flag | Description | Default |
|------|-------------|---------|
| \`--format\` | Output format: \`table\`, \`json\`, \`summary\` | \`table\` |
| \`--max-depth\` | Max directory depth to scan | unlimited |
| \`--include\` | Glob patterns to include | \`*\` |
| \`--exclude\` | Glob patterns to exclude | — |

### \`contextkit pack\`

Packs optimized context within a token budget.

| Flag | Description | Default |
|------|-------------|---------|
| \`--budget\` | Max tokens in output | \`32000\` |
| \`--strategy\` | \`full\`, \`summary\`, \`smart-pack\` | \`smart-pack\` |
| \`--model\` | Tokenizer: \`claude\`, \`gpt4\`, \`generic\` | \`claude\` |
| \`--priority\` | Comma-separated priority files | — |

### \`contextkit export\`

Exports the packed context.

| Flag | Description | Default |
|------|-------------|---------|
| \`--format\` | \`clipboard\`, \`file\`, \`stdout\` | \`clipboard\` |
| \`--output\` | Output file path (with \`--format file\`) | \`context.txt\` |
| \`--wrap\` | Wrap in XML tags for AI consumption | \`true\` |

### \`contextkit init\`

Creates a \`.contextkit.yml\` config file in your project root.

\`\`\`bash
contextkit init          # interactive setup
contextkit init --quick  # sensible defaults
\`\`\``,
  },
  {
    id: "config",
    title: "Configuration",
    content: `## .contextkit.yml

Place a \`.contextkit.yml\` file in your project root to configure ContextKit per-project.

\`\`\`yaml
# .contextkit.yml
version: 1

# Token budget for context packing
budget: 32000

# Context strategy: full | summary | smart-pack
strategy: smart-pack

# Tokenizer model
model: claude

# File inclusion/exclusion
include:
  - "src/**/*.ts"
  - "src/**/*.tsx"
  - "*.md"

exclude:
  - "**/*.test.ts"
  - "**/*.spec.ts"
  - "node_modules/**"
  - "dist/**"
  - ".next/**"

# Priority files (always included first)
priority:
  - "src/index.ts"
  - "src/types.ts"
  - "README.md"

# File type weights (higher = more likely to include)
weights:
  entry_points: 10
  type_definitions: 8
  core_logic: 7
  utilities: 4
  tests: 1
  docs: 3

# Output settings
output:
  format: clipboard
  wrap_xml: true
  include_tree: true
\`\`\`

### Config Resolution

ContextKit looks for config in this order:

1. CLI flags (highest priority)
2. \`.contextkit.yml\` in current directory
3. \`.contextkit.yml\` in parent directories (up to git root)
4. \`~/.config/contextkit/config.yml\` (global defaults)`,
  },
  {
    id: "integrations",
    title: "Integrations",
    content: `## Integration Guides

### Claude / Claude Code

ContextKit works natively with Claude's context window:

\`\`\`bash
# Pack for Claude's 200K window
contextkit pack --budget 180000 --model claude

# Export with XML wrapping (Claude-optimized)
contextkit export --wrap --format clipboard
\`\`\`

Add to your CLAUDE.md:
\`\`\`markdown
# Context
Run \\\`contextkit pack\\\` before asking about this codebase.
\`\`\`

### ChatGPT

\`\`\`bash
# Pack for GPT-4's 128K window
contextkit pack --budget 120000 --model gpt4

# Export to file for upload
contextkit export --format file --output context.txt
\`\`\`

### GitHub Copilot

Copilot uses file-level context automatically. Use ContextKit to generate a summary file:

\`\`\`bash
# Generate an architecture summary for Copilot
contextkit pack --strategy summary --output .copilot-context.md
\`\`\`

### Cursor

Cursor supports \`.cursorrules\` files. Generate one from your codebase:

\`\`\`bash
# Pack context optimized for Cursor's format
contextkit pack --budget 8000 --strategy summary

# Or export directly as .cursorrules
contextkit export --format file --output .cursorrules --wrap
\`\`\`

### Custom / API

Use ContextKit as a Python library:

\`\`\`python
from contextkit import ContextPacker

packer = ContextPacker(
    path="./src",
    budget=32000,
    strategy="smart-pack"
)

result = packer.pack()
print(f"Tokens: {result.token_count}")
print(result.context)
\`\`\``,
  },
];

function renderMarkdown(md: string) {
  // Minimal markdown rendering for docs
  const lines = md.split("\n");
  const elements: React.ReactNode[] = [];
  let inCode = false;
  let codeBlock: string[] = [];
  let codeLanguage = "";
  let inTable = false;
  let tableRows: string[][] = [];

  const flushTable = () => {
    if (tableRows.length > 0) {
      elements.push(
        <div key={`table-${elements.length}`} className="overflow-x-auto my-4">
          <table className="w-full text-sm border-collapse">
            <thead>
              <tr>
                {tableRows[0].map((cell, j) => (
                  <th
                    key={j}
                    className="text-left py-2 px-3 border-b border-zinc-700 text-zinc-300 font-medium"
                  >
                    {cell}
                  </th>
                ))}
              </tr>
            </thead>
            <tbody>
              {tableRows.slice(2).map((row, i) => (
                <tr key={i}>
                  {row.map((cell, j) => (
                    <td
                      key={j}
                      className="py-2 px-3 border-b border-zinc-800 text-zinc-400"
                    >
                      <code className="text-emerald-400 text-xs">{cell}</code>
                    </td>
                  ))}
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      );
      tableRows = [];
      inTable = false;
    }
  };

  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];

    if (line.startsWith("```")) {
      if (inCode) {
        elements.push(
          <pre
            key={`code-${i}`}
            className="rounded-lg bg-zinc-950 border border-zinc-800 p-4 my-4 overflow-x-auto"
          >
            <code className="text-sm text-zinc-300 font-mono">
              {codeBlock.join("\n")}
            </code>
          </pre>
        );
        codeBlock = [];
        inCode = false;
      } else {
        flushTable();
        inCode = true;
        codeLanguage = line.slice(3).trim();
      }
      continue;
    }

    if (inCode) {
      codeBlock.push(line);
      continue;
    }

    // Table rows
    if (line.startsWith("|")) {
      inTable = true;
      const cells = line
        .split("|")
        .slice(1, -1)
        .map((c) => c.trim());
      tableRows.push(cells);
      continue;
    } else if (inTable) {
      flushTable();
    }

    if (line.startsWith("### ")) {
      elements.push(
        <h3 key={`h3-${i}`} className="text-lg font-semibold text-zinc-200 mt-8 mb-3">
          {line.slice(4).replace(/`([^`]+)`/g, "$1")}
        </h3>
      );
    } else if (line.startsWith("## ")) {
      elements.push(
        <h2 key={`h2-${i}`} className="text-2xl font-bold text-zinc-100 mt-6 mb-4">
          {line.slice(3)}
        </h2>
      );
    } else if (line.match(/^\d+\.\s/)) {
      elements.push(
        <div key={`ol-${i}`} className="flex gap-3 my-1 text-sm text-zinc-400">
          <span className="text-emerald-400 font-mono">
            {line.match(/^(\d+)\./)?.[1]}.
          </span>
          <span>{line.replace(/^\d+\.\s/, "").replace(/\*\*([^*]+)\*\*/g, "$1")}</span>
        </div>
      );
    } else if (line.trim() === "") {
      elements.push(<div key={`sp-${i}`} className="h-2" />);
    } else {
      elements.push(
        <p key={`p-${i}`} className="text-sm text-zinc-400 leading-relaxed my-1">
          {line}
        </p>
      );
    }
  }
  flushTable();
  return elements;
}

export default function DocsPage() {
  const [activeSection, setActiveSection] = useState("getting-started");
  const current = sections.find((s) => s.id === activeSection) ?? sections[0];

  return (
    <div className="max-w-6xl mx-auto px-6 py-10">
      <h1 className="text-3xl font-bold mb-8">Documentation</h1>

      <div className="flex gap-8">
        {/* Sidebar */}
        <nav className="hidden md:block w-56 shrink-0">
          <div className="sticky top-24 space-y-1">
            {sections.map((section) => (
              <button
                key={section.id}
                onClick={() => setActiveSection(section.id)}
                className={`block w-full text-left text-sm px-3 py-2 rounded-lg transition-colors ${
                  activeSection === section.id
                    ? "bg-emerald-950/40 text-emerald-400 border border-emerald-800/40"
                    : "text-zinc-400 hover:text-zinc-200 hover:bg-zinc-900"
                }`}
              >
                {section.title}
              </button>
            ))}
          </div>
        </nav>

        {/* Mobile nav */}
        <div className="md:hidden mb-6 w-full">
          <select
            className="w-full h-9 rounded-lg bg-zinc-900 border border-zinc-800 px-3 text-sm text-zinc-200"
            value={activeSection}
            onChange={(e) => setActiveSection(e.target.value)}
          >
            {sections.map((s) => (
              <option key={s.id} value={s.id}>
                {s.title}
              </option>
            ))}
          </select>
        </div>

        {/* Content */}
        <div className="flex-1 min-w-0">{renderMarkdown(current.content)}</div>
      </div>
    </div>
  );
}
