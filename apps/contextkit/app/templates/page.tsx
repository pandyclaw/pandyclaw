"use client";

import { useState } from "react";

interface Template {
  id: string;
  name: string;
  language: string;
  description: string;
  budget: number;
  priority: string[];
  include: string[];
  exclude: string[];
  strategy: string;
  weights: Record<string, number>;
}

const templates: Template[] = [
  {
    id: "react-nextjs",
    name: "React / Next.js",
    language: "TypeScript",
    description:
      "Optimized for React and Next.js projects. Prioritizes components, hooks, types, and route handlers. Excludes build artifacts and test files.",
    budget: 32000,
    priority: [
      "src/app/layout.tsx",
      "src/app/page.tsx",
      "src/types/index.ts",
      "next.config.ts",
    ],
    include: ["src/**/*.tsx", "src/**/*.ts", "*.config.ts", "*.md"],
    exclude: [
      "**/*.test.tsx",
      "**/*.spec.ts",
      ".next/**",
      "node_modules/**",
      "dist/**",
    ],
    strategy: "smart-pack",
    weights: {
      entry_points: 10,
      components: 8,
      hooks: 7,
      types: 8,
      utils: 4,
      tests: 1,
    },
  },
  {
    id: "python-fastapi",
    name: "Python / FastAPI",
    language: "Python",
    description:
      "Tailored for FastAPI backends. Prioritizes route handlers, models, and database schemas. Includes Pydantic models and dependency injection.",
    budget: 24000,
    priority: ["app/main.py", "app/models.py", "app/database.py", "pyproject.toml"],
    include: ["app/**/*.py", "*.toml", "*.cfg", "*.md"],
    exclude: [
      "tests/**",
      "**/__pycache__/**",
      ".venv/**",
      "*.pyc",
      "htmlcov/**",
    ],
    strategy: "smart-pack",
    weights: {
      routes: 10,
      models: 9,
      schemas: 8,
      services: 7,
      utils: 4,
      tests: 1,
    },
  },
  {
    id: "node-express",
    name: "Node / Express",
    language: "TypeScript",
    description:
      "Built for Express.js APIs. Focuses on routes, middleware, and data models. Includes config and environment setup.",
    budget: 28000,
    priority: [
      "src/index.ts",
      "src/routes/index.ts",
      "src/middleware/auth.ts",
      "package.json",
    ],
    include: ["src/**/*.ts", "*.json", "*.md"],
    exclude: [
      "**/*.test.ts",
      "**/*.spec.ts",
      "node_modules/**",
      "dist/**",
      "coverage/**",
    ],
    strategy: "smart-pack",
    weights: {
      entry_points: 10,
      routes: 9,
      middleware: 8,
      models: 7,
      utils: 4,
      tests: 1,
    },
  },
  {
    id: "rust",
    name: "Rust",
    language: "Rust",
    description:
      "Optimized for Rust projects. Prioritizes lib.rs, main.rs, and mod.rs files. Includes Cargo.toml and type definitions.",
    budget: 24000,
    priority: ["src/main.rs", "src/lib.rs", "Cargo.toml"],
    include: ["src/**/*.rs", "Cargo.toml", "*.md"],
    exclude: ["target/**", "tests/**", "benches/**", "examples/**"],
    strategy: "smart-pack",
    weights: {
      entry_points: 10,
      modules: 8,
      types: 9,
      impls: 7,
      utils: 4,
      tests: 1,
    },
  },
  {
    id: "go",
    name: "Go",
    language: "Go",
    description:
      "Designed for Go projects. Prioritizes main.go, handler files, and interface definitions. Includes go.mod for dependency context.",
    budget: 24000,
    priority: ["main.go", "cmd/main.go", "go.mod"],
    include: ["**/*.go", "go.mod", "go.sum", "*.md"],
    exclude: ["vendor/**", "**/*_test.go", "testdata/**"],
    strategy: "smart-pack",
    weights: {
      entry_points: 10,
      handlers: 9,
      interfaces: 8,
      models: 7,
      utils: 4,
      tests: 1,
    },
  },
];

function generateYaml(t: Template): string {
  return `# .contextkit.yml — ${t.name} template
version: 1

budget: ${t.budget}
strategy: ${t.strategy}
model: claude

include:
${t.include.map((p) => `  - "${p}"`).join("\n")}

exclude:
${t.exclude.map((p) => `  - "${p}"`).join("\n")}

priority:
${t.priority.map((p) => `  - "${p}"`).join("\n")}

weights:
${Object.entries(t.weights)
  .map(([k, v]) => `  ${k}: ${v}`)
  .join("\n")}
`;
}

export default function TemplatesPage() {
  const [copied, setCopied] = useState<string | null>(null);

  const handleCopy = (id: string, yaml: string) => {
    navigator.clipboard.writeText(yaml);
    setCopied(id);
    setTimeout(() => setCopied(null), 2000);
  };

  return (
    <div className="max-w-5xl mx-auto px-6 py-10">
      <div className="mb-10">
        <h1 className="text-3xl font-bold mb-2">Templates</h1>
        <p className="text-zinc-400">
          Pre-built .contextkit.yml configs for popular stacks. Copy one to get
          started instantly.
        </p>
      </div>

      <div className="space-y-6">
        {templates.map((t) => {
          const yaml = generateYaml(t);
          return (
            <div
              key={t.id}
              className="rounded-xl border border-zinc-800 bg-zinc-900/40 overflow-hidden"
            >
              <div className="p-6">
                <div className="flex items-center justify-between mb-3">
                  <div className="flex items-center gap-3">
                    <h2 className="text-xl font-semibold">{t.name}</h2>
                    <span className="text-xs px-2 py-0.5 rounded-full bg-zinc-800 text-zinc-400">
                      {t.language}
                    </span>
                  </div>
                  <button
                    onClick={() => handleCopy(t.id, yaml)}
                    className="text-sm px-4 py-1.5 rounded-lg bg-emerald-600 hover:bg-emerald-500 text-white transition-colors"
                  >
                    {copied === t.id ? "Copied!" : "Copy Config"}
                  </button>
                </div>
                <p className="text-sm text-zinc-400 mb-4">{t.description}</p>

                <div className="grid sm:grid-cols-3 gap-4 mb-4">
                  <div className="rounded-lg bg-zinc-950/50 border border-zinc-800 p-3">
                    <div className="text-xs text-zinc-500 mb-1">
                      Token Budget
                    </div>
                    <div className="text-lg font-mono text-emerald-400">
                      {t.budget.toLocaleString()}
                    </div>
                  </div>
                  <div className="rounded-lg bg-zinc-950/50 border border-zinc-800 p-3">
                    <div className="text-xs text-zinc-500 mb-1">Strategy</div>
                    <div className="text-lg font-mono text-zinc-200">
                      {t.strategy}
                    </div>
                  </div>
                  <div className="rounded-lg bg-zinc-950/50 border border-zinc-800 p-3">
                    <div className="text-xs text-zinc-500 mb-1">
                      Priority Files
                    </div>
                    <div className="text-lg font-mono text-zinc-200">
                      {t.priority.length}
                    </div>
                  </div>
                </div>

                {/* Included files */}
                <div className="flex flex-wrap gap-2 mb-3">
                  <span className="text-xs text-zinc-500">Include:</span>
                  {t.include.map((p) => (
                    <span
                      key={p}
                      className="text-xs font-mono px-2 py-0.5 rounded bg-emerald-950/30 border border-emerald-800/30 text-emerald-400"
                    >
                      {p}
                    </span>
                  ))}
                </div>
                <div className="flex flex-wrap gap-2">
                  <span className="text-xs text-zinc-500">Exclude:</span>
                  {t.exclude.map((p) => (
                    <span
                      key={p}
                      className="text-xs font-mono px-2 py-0.5 rounded bg-red-950/20 border border-red-800/20 text-red-400"
                    >
                      {p}
                    </span>
                  ))}
                </div>
              </div>

              {/* YAML preview */}
              <details className="border-t border-zinc-800">
                <summary className="px-6 py-3 text-sm text-zinc-500 hover:text-zinc-300 cursor-pointer transition-colors">
                  View .contextkit.yml
                </summary>
                <pre className="px-6 pb-4 text-sm text-zinc-400 font-mono whitespace-pre overflow-x-auto">
                  {yaml}
                </pre>
              </details>
            </div>
          );
        })}
      </div>
    </div>
  );
}
