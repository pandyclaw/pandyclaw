"use client";

import { useState, useCallback } from "react";

/* ── Types ─────────────────────────────────────────────────────────── */

type Severity = "critical" | "high" | "medium" | "low" | "info";

interface Finding {
  title: string;
  description: string;
  severity: Severity;
  remediation: string;
}

interface ChecklistItem {
  name: string;
  passed: boolean;
}

interface ScanResult {
  score: number;
  grade: string;
  findings: Finding[];
  checklist: ChecklistItem[];
  scannedAt: string;
  url: string;
}

/* ── Severity styling ──────────────────────────────────────────────── */

const severityConfig: Record<Severity, { label: string; bg: string; text: string; border: string }> = {
  critical: { label: "Critical", bg: "bg-red-500/20", text: "text-red-400", border: "border-red-500/30" },
  high:     { label: "High",     bg: "bg-orange-500/20", text: "text-orange-400", border: "border-orange-500/30" },
  medium:   { label: "Medium",   bg: "bg-yellow-500/20", text: "text-yellow-400", border: "border-yellow-500/30" },
  low:      { label: "Low",      bg: "bg-blue-500/20", text: "text-blue-400", border: "border-blue-500/30" },
  info:     { label: "Info",     bg: "bg-gray-500/20", text: "text-gray-400", border: "border-gray-500/30" },
};

const gradeColors: Record<string, string> = {
  A: "text-emerald-400",
  B: "text-blue-400",
  C: "text-yellow-400",
  D: "text-orange-400",
  F: "text-red-400",
};

/* ── Scan steps ────────────────────────────────────────────────────── */

const scanSteps = [
  "DNS Resolve",
  "Port Check",
  "Protocol Handshake",
  "Auth Probe",
  "Capability Audit",
];

/* ── Score Circle SVG ──────────────────────────────────────────────── */

function ScoreCircle({ score, grade }: { score: number; grade: string }) {
  const radius = 45;
  const circumference = 2 * Math.PI * radius;
  const offset = circumference - (score / 100) * circumference;

  let strokeColor = "#ef4444";
  if (score >= 80) strokeColor = "#10b981";
  else if (score >= 60) strokeColor = "#3b82f6";
  else if (score >= 40) strokeColor = "#eab308";
  else if (score >= 20) strokeColor = "#f97316";

  return (
    <div className="relative flex flex-col items-center">
      <svg width="140" height="140" viewBox="0 0 100 100">
        <circle cx="50" cy="50" r={radius} fill="none" stroke="#1f2937" strokeWidth="8" />
        <circle
          cx="50"
          cy="50"
          r={radius}
          fill="none"
          stroke={strokeColor}
          strokeWidth="8"
          strokeLinecap="round"
          strokeDasharray={circumference}
          strokeDashoffset={offset}
          transform="rotate(-90 50 50)"
          style={{ animation: "score-fill 1s ease-out both" }}
        />
      </svg>
      <div className="absolute inset-0 flex flex-col items-center justify-center">
        <span className={`text-3xl font-extrabold ${gradeColors[grade] ?? "text-white"}`}>
          {grade}
        </span>
        <span className="text-sm text-gray-400">{score}/100</span>
      </div>
    </div>
  );
}

/* ── Main Page ─────────────────────────────────────────────────────── */

export default function ScanPage() {
  const [url, setUrl] = useState("");
  const [loading, setLoading] = useState(false);
  const [currentStep, setCurrentStep] = useState(0);
  const [result, setResult] = useState<ScanResult | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [expandedFinding, setExpandedFinding] = useState<number | null>(null);

  const handleScan = useCallback(async () => {
    setError(null);
    setResult(null);
    setExpandedFinding(null);

    const trimmed = url.trim();
    if (!trimmed) {
      setError("Please enter a URL.");
      return;
    }

    try {
      new URL(trimmed);
    } catch {
      setError("Please enter a valid URL (e.g. https://your-mcp-server.com).");
      return;
    }

    if (!trimmed.startsWith("http://") && !trimmed.startsWith("https://")) {
      setError("URL must start with http:// or https://");
      return;
    }

    setLoading(true);
    setCurrentStep(0);

    // Animate through scan steps
    const stepInterval = setInterval(() => {
      setCurrentStep((prev) => {
        if (prev < scanSteps.length - 1) return prev + 1;
        return prev;
      });
    }, 800);

    try {
      const res = await fetch("/api/scan", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ url: trimmed }),
      });

      const data = await res.json();

      if (!res.ok) {
        setError(data.error || `Scan failed (HTTP ${res.status})`);
        return;
      }

      setResult(data as ScanResult);
    } catch {
      setError("Network error — could not reach scanner.");
    } finally {
      clearInterval(stepInterval);
      setLoading(false);
    }
  }, [url]);

  function exportJSON() {
    if (!result) return;
    const blob = new Blob([JSON.stringify(result, null, 2)], { type: "application/json" });
    const a = document.createElement("a");
    a.href = URL.createObjectURL(blob);
    a.download = `mcpguard-scan-${Date.now()}.json`;
    a.click();
    URL.revokeObjectURL(a.href);
  }

  const severityOrder: Severity[] = ["critical", "high", "medium", "low", "info"];

  return (
    <div className="min-h-screen bg-gray-950 text-white">
      <div className="mx-auto max-w-3xl px-4 py-12 sm:px-6 sm:py-16">
        {/* Header */}
        <div className="text-center">
          <h1 className="text-4xl font-extrabold tracking-tight sm:text-5xl">
            <span className="text-emerald-400">MCP</span>Guard Scanner
          </h1>
          <p className="mt-3 text-gray-400">
            Check your MCP server&apos;s security posture in seconds.
          </p>
        </div>

        {/* Input */}
        <div className="mt-10 flex flex-col gap-3 sm:flex-row">
          <input
            type="url"
            value={url}
            onChange={(e) => setUrl(e.target.value)}
            onKeyDown={(e) => {
              if (e.key === "Enter" && !loading) handleScan();
            }}
            placeholder="https://your-mcp-server.com"
            className="flex-1 rounded-lg border border-gray-700 bg-gray-900 px-4 py-3 text-white placeholder-gray-500 outline-none transition focus:border-emerald-500 focus:ring-1 focus:ring-emerald-500"
          />
          <button
            onClick={handleScan}
            disabled={loading}
            className="rounded-lg bg-emerald-500 px-6 py-3 font-semibold text-white shadow-lg shadow-emerald-500/30 transition hover:bg-emerald-400 disabled:cursor-not-allowed disabled:opacity-50"
          >
            {loading ? "Scanning..." : "Scan"}
          </button>
        </div>

        {/* Error */}
        {error && (
          <div className="mt-6 rounded-lg border border-red-500/30 bg-red-500/10 px-4 py-3 text-red-300">
            {error}
          </div>
        )}

        {/* Scan Progress */}
        {loading && (
          <div className="mt-10 rounded-xl border border-gray-800 bg-gray-900/50 p-6">
            <p className="mb-4 text-sm font-medium text-gray-400">Scanning...</p>
            <div className="space-y-3">
              {scanSteps.map((step, i) => (
                <div key={step} className="flex items-center gap-3">
                  <div className={`h-2.5 w-2.5 rounded-full transition-all ${
                    i < currentStep
                      ? "bg-emerald-400"
                      : i === currentStep
                        ? "bg-emerald-400 animate-pulse-dot"
                        : "bg-gray-700"
                  }`} />
                  <span className={`text-sm ${
                    i <= currentStep ? "text-white" : "text-gray-600"
                  }`}>
                    {step}
                    {i < currentStep && <span className="ml-2 text-emerald-400">✓</span>}
                    {i === currentStep && <span className="ml-2 text-gray-500">...</span>}
                  </span>
                </div>
              ))}
            </div>
          </div>
        )}

        {/* Results */}
        {result && !loading && (
          <div className="mt-10 space-y-8 animate-fade-in-up">
            {/* Score + Actions */}
            <div className="flex flex-col items-center gap-6 sm:flex-row sm:justify-between">
              <ScoreCircle score={result.score} grade={result.grade} />
              <div className="flex gap-3">
                <button
                  onClick={exportJSON}
                  className="rounded-lg border border-gray-700 px-4 py-2 text-sm font-medium text-gray-300 transition hover:border-gray-500 hover:text-white"
                >
                  Export JSON
                </button>
                <button
                  onClick={handleScan}
                  className="rounded-lg bg-emerald-500/20 px-4 py-2 text-sm font-medium text-emerald-400 transition hover:bg-emerald-500/30"
                >
                  Rescan
                </button>
              </div>
            </div>

            {/* Pass/Fail Checklist */}
            <div className="rounded-xl border border-gray-800 bg-gray-900/50 p-6">
              <h3 className="mb-4 text-sm font-semibold uppercase tracking-wider text-gray-400">
                Security Checklist
              </h3>
              <div className="grid gap-2 sm:grid-cols-2">
                {result.checklist.map((item) => (
                  <div key={item.name} className="flex items-center gap-2 text-sm">
                    <span className={item.passed ? "text-emerald-400" : "text-red-400"}>
                      {item.passed ? "✓" : "✗"}
                    </span>
                    <span className={item.passed ? "text-gray-300" : "text-gray-400"}>
                      {item.name}
                    </span>
                  </div>
                ))}
              </div>
            </div>

            {/* Findings by Severity */}
            <div>
              <h3 className="mb-4 text-sm font-semibold uppercase tracking-wider text-gray-400">
                Findings ({result.findings.length})
              </h3>
              {severityOrder.map((sev) => {
                const items = result.findings.filter((f) => f.severity === sev);
                if (items.length === 0) return null;
                const cfg = severityConfig[sev];
                return (
                  <div key={sev} className="mb-4">
                    <div className="mb-2 flex items-center gap-2">
                      <span className={`rounded px-2 py-0.5 text-xs font-semibold ${cfg.bg} ${cfg.text}`}>
                        {cfg.label}
                      </span>
                      <span className="text-xs text-gray-500">{items.length} finding{items.length !== 1 ? "s" : ""}</span>
                    </div>
                    <div className="space-y-2">
                      {items.map((finding, idx) => {
                        const globalIdx = result.findings.indexOf(finding);
                        const expanded = expandedFinding === globalIdx;
                        return (
                          <div
                            key={idx}
                            className={`rounded-lg border ${cfg.border} bg-gray-900/50 transition`}
                          >
                            <button
                              onClick={() => setExpandedFinding(expanded ? null : globalIdx)}
                              className="flex w-full items-center justify-between px-4 py-3 text-left"
                            >
                              <span className="text-sm font-medium text-white">{finding.title}</span>
                              <span className="ml-2 text-gray-500">{expanded ? "−" : "+"}</span>
                            </button>
                            {expanded && (
                              <div className="border-t border-gray-800 px-4 py-3">
                                <p className="text-sm text-gray-400">{finding.description}</p>
                                <div className="mt-3 rounded-lg bg-gray-800/50 p-3">
                                  <p className="text-xs font-semibold uppercase tracking-wider text-emerald-400">
                                    Remediation
                                  </p>
                                  <p className="mt-1 text-sm text-gray-300">{finding.remediation}</p>
                                </div>
                              </div>
                            )}
                          </div>
                        );
                      })}
                    </div>
                  </div>
                );
              })}
            </div>

            {/* Industry Comparison */}
            <div className="rounded-xl border border-gray-800 bg-gray-900/50 p-6">
              <h3 className="mb-4 text-sm font-semibold uppercase tracking-wider text-gray-400">
                vs. Industry Average
              </h3>
              <div className="space-y-3">
                {[
                  { label: "Your Score", value: result.score, color: "bg-emerald-500" },
                  { label: "Industry Average", value: 54, color: "bg-gray-600" },
                ].map((bar) => (
                  <div key={bar.label}>
                    <div className="mb-1 flex justify-between text-sm">
                      <span className="text-gray-400">{bar.label}</span>
                      <span className="font-semibold text-white">{bar.value}</span>
                    </div>
                    <div className="h-2 overflow-hidden rounded-full bg-gray-800">
                      <div
                        className={`h-full rounded-full ${bar.color} transition-all duration-700`}
                        style={{ width: `${bar.value}%` }}
                      />
                    </div>
                  </div>
                ))}
              </div>
            </div>

            {/* Pro CTA */}
            <div className="rounded-xl border border-gray-800 bg-gray-900/50 p-6 text-center">
              <p className="text-lg font-semibold text-white">Get continuous monitoring</p>
              <p className="mt-1 text-sm text-gray-400">
                Automated daily scans, alerts, and compliance reports.
              </p>
              <button className="mt-4 rounded-lg bg-emerald-500 px-8 py-3 font-semibold text-white shadow-lg shadow-emerald-500/30 transition hover:bg-emerald-400 hover:shadow-emerald-400/40">
                Pro — $19/mo
              </button>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
