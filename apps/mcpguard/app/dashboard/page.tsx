"use client";

import Link from "next/link";
import {
  LineChart,
  Line,
  XAxis,
  YAxis,
  CartesianGrid,
  Tooltip,
  ResponsiveContainer,
} from "recharts";

/* ── Mock Data ─────────────────────────────────────────────────────── */

const recentScans = [
  { id: 1, url: "https://api.acme.io/mcp", score: 82, grade: "A", date: "2026-03-25" },
  { id: 2, url: "https://mcp.internal.dev", score: 54, grade: "C", date: "2026-03-24" },
  { id: 3, url: "https://tools.corp.net/v2", score: 71, grade: "B", date: "2026-03-23" },
  { id: 4, url: "http://staging-mcp.local:8080", score: 28, grade: "D", date: "2026-03-22" },
  { id: 5, url: "https://prod.mcp-server.com", score: 91, grade: "A", date: "2026-03-21" },
  { id: 6, url: "https://beta.mcp-tools.io", score: 63, grade: "B", date: "2026-03-20" },
];

const trendData = [
  { date: "Mar 13", score: 42 },
  { date: "Mar 15", score: 48 },
  { date: "Mar 17", score: 55 },
  { date: "Mar 19", score: 61 },
  { date: "Mar 21", score: 67 },
  { date: "Mar 23", score: 71 },
  { date: "Mar 25", score: 78 },
];

const gradeColors: Record<string, string> = {
  A: "text-emerald-400",
  B: "text-blue-400",
  C: "text-yellow-400",
  D: "text-orange-400",
  F: "text-red-400",
};

/* ── Page ──────────────────────────────────────────────────────────── */

export default function DashboardPage() {
  const totalScans = recentScans.length;
  const avgScore = Math.round(
    recentScans.reduce((s, r) => s + r.score, 0) / totalScans
  );
  const criticalFindings = recentScans.filter((s) => s.score < 40).length;

  return (
    <div className="min-h-screen bg-gray-950 text-white">
      <div className="mx-auto max-w-6xl px-4 py-12 sm:px-6 sm:py-16">
        {/* Header */}
        <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <h1 className="text-3xl font-extrabold tracking-tight sm:text-4xl">
              Dashboard
            </h1>
            <p className="mt-1 text-gray-400">
              Monitor your MCP server security over time.
            </p>
          </div>
          <Link
            href="/scan"
            className="inline-block rounded-lg bg-emerald-500 px-6 py-3 text-center font-semibold text-white shadow-lg shadow-emerald-500/30 transition hover:bg-emerald-400"
          >
            New Scan
          </Link>
        </div>

        {/* Quick Stats */}
        <div className="mt-10 grid grid-cols-1 gap-4 sm:grid-cols-3">
          {[
            { label: "Total Scans", value: totalScans.toString() },
            { label: "Avg. Score", value: avgScore.toString() },
            { label: "Critical Findings", value: criticalFindings.toString() },
          ].map((stat) => (
            <div
              key={stat.label}
              className="rounded-xl border border-gray-800 bg-gray-900/50 p-6"
            >
              <p className="text-sm text-gray-400">{stat.label}</p>
              <p className="mt-1 text-3xl font-extrabold text-white">
                {stat.value}
              </p>
            </div>
          ))}
        </div>

        {/* Trend Chart */}
        <div className="mt-10 rounded-xl border border-gray-800 bg-gray-900/50 p-6">
          <h2 className="mb-6 text-lg font-semibold">Score Trend</h2>
          <div className="h-64">
            <ResponsiveContainer width="100%" height="100%">
              <LineChart data={trendData}>
                <CartesianGrid strokeDasharray="3 3" stroke="#1f2937" />
                <XAxis
                  dataKey="date"
                  stroke="#6b7280"
                  tick={{ fill: "#9ca3af", fontSize: 12 }}
                />
                <YAxis
                  domain={[0, 100]}
                  stroke="#6b7280"
                  tick={{ fill: "#9ca3af", fontSize: 12 }}
                />
                <Tooltip
                  contentStyle={{
                    backgroundColor: "#111827",
                    border: "1px solid #374151",
                    borderRadius: "8px",
                    color: "#fff",
                  }}
                />
                <Line
                  type="monotone"
                  dataKey="score"
                  stroke="#10b981"
                  strokeWidth={2}
                  dot={{ fill: "#10b981", r: 4 }}
                  activeDot={{ r: 6 }}
                />
              </LineChart>
            </ResponsiveContainer>
          </div>
        </div>

        {/* Recent Scans */}
        <div className="mt-10 rounded-xl border border-gray-800 bg-gray-900/50">
          <div className="flex items-center justify-between border-b border-gray-800 px-6 py-4">
            <h2 className="text-lg font-semibold">Recent Scans</h2>
          </div>
          <div className="divide-y divide-gray-800">
            {recentScans.map((scan) => (
              <div
                key={scan.id}
                className="flex items-center justify-between px-6 py-4"
              >
                <div className="min-w-0 flex-1">
                  <p className="truncate text-sm font-medium text-white">
                    {scan.url}
                  </p>
                  <p className="mt-0.5 text-xs text-gray-500">{scan.date}</p>
                </div>
                <div className="ml-4 flex items-center gap-3">
                  <span className="text-sm font-semibold tabular-nums text-gray-300">
                    {scan.score}/100
                  </span>
                  <span
                    className={`text-lg font-black ${gradeColors[scan.grade] ?? "text-white"}`}
                  >
                    {scan.grade}
                  </span>
                </div>
              </div>
            ))}
          </div>
        </div>

        {/* Schedule CTA */}
        <div className="mt-10 rounded-xl border border-dashed border-gray-700 bg-gray-900/30 p-8 text-center">
          <p className="text-lg font-semibold">Schedule Recurring Scans</p>
          <p className="mt-2 text-sm text-gray-400">
            Automatically scan your servers daily or weekly. Get alerts when scores drop.
          </p>
          <button className="mt-4 rounded-lg bg-emerald-500 px-6 py-3 font-semibold text-white shadow-lg shadow-emerald-500/30 transition hover:bg-emerald-400">
            Upgrade to Pro — $19/mo
          </button>
        </div>
      </div>
    </div>
  );
}
