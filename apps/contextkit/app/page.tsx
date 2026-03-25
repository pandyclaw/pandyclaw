"use client";

import { useState, useEffect } from "react";

const beforeCode = `# Naive approach: dump everything
$ cat src/**/*.ts | wc -c
→ 847,291 chars (212K tokens)
→ Exceeds 128K context window
→ AI gets confused, hallucinates`;

const afterCode = `# ContextKit: smart packing
$ contextkit pack --budget 32k
→ 31,847 tokens (15% of codebase)
→ Entry points + hot paths + types
→ AI gets exactly what it needs`;

const demoLines = [
  "$ contextkit analyze ./src",
  "Scanning 247 files...",
  "├── Entry points: 12 files (8.2K tokens)",
  "├── Hot paths:    34 files (14.1K tokens)",
  "├── Type defs:    18 files (6.3K tokens)",
  "├── Tests:        skip (not relevant)",
  "└── Docs:         3 files (3.2K tokens)",
  "",
  "Total: 31,847 tokens (budget: 32,000)",
  "Strategy: smart-pack ✓",
  "",
  "Copied to clipboard!",
];

function AnimatedDemo() {
  const [visibleLines, setVisibleLines] = useState(0);

  useEffect(() => {
    if (visibleLines < demoLines.length) {
      const delay = visibleLines === 0 ? 600 : visibleLines === 1 ? 800 : 200;
      const timer = setTimeout(() => setVisibleLines((v) => v + 1), delay);
      return () => clearTimeout(timer);
    }
    // Reset after a pause
    const reset = setTimeout(() => setVisibleLines(0), 4000);
    return () => clearTimeout(reset);
  }, [visibleLines]);

  return (
    <div className="rounded-xl border border-zinc-800 bg-zinc-950 p-6 font-mono text-sm text-left overflow-hidden">
      <div className="flex items-center gap-2 mb-4">
        <span className="h-3 w-3 rounded-full bg-red-500/80" />
        <span className="h-3 w-3 rounded-full bg-yellow-500/80" />
        <span className="h-3 w-3 rounded-full bg-green-500/80" />
        <span className="ml-3 text-xs text-zinc-500">terminal</span>
      </div>
      <div className="space-y-1 min-h-[280px]">
        {demoLines.slice(0, visibleLines).map((line, i) => (
          <div
            key={i}
            className={
              line.startsWith("$")
                ? "text-emerald-400"
                : line.includes("✓")
                  ? "text-cyan-400"
                  : line.startsWith("├") || line.startsWith("└")
                    ? "text-zinc-300"
                    : "text-zinc-500"
            }
          >
            {line || "\u00A0"}
          </div>
        ))}
        {visibleLines < demoLines.length && (
          <span className="inline-block w-2 h-4 bg-emerald-400 animate-pulse" />
        )}
      </div>
    </div>
  );
}

const stats = [
  { label: "GitHub Stars", value: "2.4K" },
  { label: "Weekly Downloads", value: "18K" },
  { label: "Contributors", value: "47" },
  { label: "Avg Token Savings", value: "73%" },
];

const pricingPlans = [
  {
    name: "Free",
    badge: "OSS",
    price: "$0",
    period: "forever",
    features: [
      "CLI tool (full features)",
      "All context strategies",
      "Local-only processing",
      ".contextkit.yml config",
      "Community support",
    ],
    cta: "Install CLI",
    highlight: false,
  },
  {
    name: "Pro",
    badge: "Popular",
    price: "$12",
    period: "/mo",
    features: [
      "Everything in Free",
      "Cloud context sync",
      "Team shared configs",
      "Usage analytics dashboard",
      "Priority support",
    ],
    cta: "Start Free Trial",
    highlight: true,
  },
  {
    name: "Enterprise",
    badge: null,
    price: "Custom",
    period: "",
    features: [
      "Everything in Pro",
      "SSO / SAML",
      "Self-hosted option",
      "Custom integrations",
      "Dedicated support",
    ],
    cta: "Contact Sales",
    highlight: false,
  },
];

export default function Home() {
  return (
    <div className="font-sans">
      {/* Hero */}
      <section className="flex flex-col items-center text-center max-w-4xl mx-auto px-6 pt-20 pb-16">
        <div className="inline-flex items-center gap-2 rounded-full border border-zinc-800 bg-zinc-900 px-4 py-1.5 text-xs text-zinc-400 mb-8">
          <span className="inline-block h-1.5 w-1.5 rounded-full bg-emerald-500" />
          Open source &middot; Python CLI
        </div>

        <h1 className="text-4xl sm:text-5xl md:text-6xl font-bold tracking-tight leading-[1.1] mb-6">
          Context Is AI Coding&apos;s
          <br />
          <span className="text-transparent bg-clip-text bg-gradient-to-r from-emerald-400 to-cyan-400">
            Real Bottleneck
          </span>
        </h1>

        <p className="text-lg sm:text-xl text-zinc-400 max-w-2xl leading-relaxed mb-12">
          AI coding assistants are only as good as the context you feed them.
          ContextKit packs your codebase into optimized context windows so every
          prompt gets the right information.
        </p>

        <div className="flex flex-col sm:flex-row items-center gap-4 w-full sm:w-auto">
          <a
            href="/playground"
            className="inline-flex items-center justify-center h-12 px-8 rounded-lg bg-emerald-600 hover:bg-emerald-500 text-white font-medium text-sm transition-colors w-full sm:w-auto"
          >
            Try the Playground
          </a>
          <div className="flex items-center gap-3 h-12 px-5 rounded-lg bg-zinc-900 border border-zinc-800 font-mono text-sm w-full sm:w-auto">
            <span className="text-zinc-500 select-none">$</span>
            <code className="text-emerald-400">pip install contextkit</code>
          </div>
        </div>

        <div className="flex flex-wrap justify-center gap-3 mt-12 text-sm text-zinc-500">
          {[
            "Smart file selection",
            "Token-aware packing",
            "Git-aware context",
            "Multi-model support",
            "Dependency graphs",
          ].map((feature) => (
            <span
              key={feature}
              className="rounded-full border border-zinc-800 px-4 py-1.5"
            >
              {feature}
            </span>
          ))}
        </div>
      </section>

      {/* Animated Demo */}
      <section className="max-w-3xl mx-auto px-6 pb-20">
        <AnimatedDemo />
      </section>

      {/* Before / After */}
      <section className="max-w-5xl mx-auto px-6 pb-24">
        <h2 className="text-2xl font-bold text-center mb-10">
          Before vs After
        </h2>
        <div className="grid md:grid-cols-2 gap-6">
          <div className="rounded-xl border border-red-900/40 bg-red-950/20 p-6">
            <div className="text-sm font-medium text-red-400 mb-3">
              Without ContextKit
            </div>
            <pre className="text-sm text-zinc-400 font-mono whitespace-pre-wrap">
              {beforeCode}
            </pre>
          </div>
          <div className="rounded-xl border border-emerald-900/40 bg-emerald-950/20 p-6">
            <div className="text-sm font-medium text-emerald-400 mb-3">
              With ContextKit
            </div>
            <pre className="text-sm text-zinc-400 font-mono whitespace-pre-wrap">
              {afterCode}
            </pre>
          </div>
        </div>
      </section>

      {/* GitHub Stats */}
      <section className="border-y border-zinc-800/60 bg-zinc-900/30 py-16">
        <div className="max-w-4xl mx-auto px-6 grid grid-cols-2 md:grid-cols-4 gap-8">
          {stats.map((stat) => (
            <div key={stat.label} className="text-center">
              <div className="text-3xl font-bold text-emerald-400">
                {stat.value}
              </div>
              <div className="text-sm text-zinc-500 mt-1">{stat.label}</div>
            </div>
          ))}
        </div>
      </section>

      {/* Pricing */}
      <section className="max-w-5xl mx-auto px-6 py-24">
        <h2 className="text-2xl font-bold text-center mb-4">Pricing</h2>
        <p className="text-zinc-400 text-center mb-12 max-w-xl mx-auto">
          The CLI is free and open source. Pro adds cloud sync and team
          features.
        </p>
        <div className="grid md:grid-cols-3 gap-6">
          {pricingPlans.map((plan) => (
            <div
              key={plan.name}
              className={`rounded-xl border p-6 flex flex-col ${
                plan.highlight
                  ? "border-emerald-600 bg-emerald-950/20 ring-1 ring-emerald-600/30"
                  : "border-zinc-800 bg-zinc-900/40"
              }`}
            >
              <div className="flex items-center gap-2 mb-4">
                <span className="font-semibold text-lg">{plan.name}</span>
                {plan.badge && (
                  <span
                    className={`text-xs px-2 py-0.5 rounded-full ${
                      plan.highlight
                        ? "bg-emerald-600/20 text-emerald-400"
                        : "bg-zinc-800 text-zinc-400"
                    }`}
                  >
                    {plan.badge}
                  </span>
                )}
              </div>
              <div className="mb-6">
                <span className="text-3xl font-bold">{plan.price}</span>
                <span className="text-zinc-500 text-sm">{plan.period}</span>
              </div>
              <ul className="space-y-2 mb-8 flex-1">
                {plan.features.map((f) => (
                  <li key={f} className="flex items-start gap-2 text-sm">
                    <span className="text-emerald-400 mt-0.5">&#10003;</span>
                    <span className="text-zinc-300">{f}</span>
                  </li>
                ))}
              </ul>
              <button
                className={`w-full h-10 rounded-lg text-sm font-medium transition-colors ${
                  plan.highlight
                    ? "bg-emerald-600 hover:bg-emerald-500 text-white"
                    : "bg-zinc-800 hover:bg-zinc-700 text-zinc-300"
                }`}
              >
                {plan.cta}
              </button>
            </div>
          ))}
        </div>
      </section>
    </div>
  );
}
