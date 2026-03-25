"use client";

import { useState } from "react";
import { PieChart, Pie, Cell, ResponsiveContainer, Tooltip } from "recharts";

const sentimentData = [
  { name: "Positive", value: 64, color: "#34d399" },
  { name: "Neutral", value: 18, color: "#facc15" },
  { name: "Negative", value: 12, color: "#f87171" },
  { name: "Mixed", value: 6, color: "#a78bfa" },
];

const mockReviews = [
  {
    id: 1,
    platform: "Google",
    author: "Sarah M.",
    rating: 5,
    text: "Best coffee in town! The baristas are so friendly and remember my order every time.",
    response: "Thank you so much, Sarah! It means the world that our team has made such an impression. Your usual oat milk latte will be waiting for you!",
    status: "sent" as const,
    date: "2h ago",
    quality: 96,
  },
  {
    id: 2,
    platform: "Yelp",
    author: "Mike D.",
    rating: 2,
    text: "Coffee was cold and they got my order wrong. Had to wait 20 minutes for a remake. Not great.",
    response: "Mike, we sincerely apologize for the wait and the mix-up with your order. That's not the standard we hold ourselves to. We'd love to make it right — your next drink is on us. Please ask for the manager next time you visit.",
    status: "sent" as const,
    date: "4h ago",
    quality: 92,
  },
  {
    id: 3,
    platform: "Google",
    author: "Lisa T.",
    rating: 4,
    text: "Great atmosphere and good coffee. Only thing is the seating area is a bit cramped during peak hours.",
    response: "Thanks for the kind words, Lisa! You're right about peak hours — we're actually working on expanding our seating area next month. Hope to see you there with more elbow room!",
    status: "sent" as const,
    date: "1d ago",
    quality: 94,
  },
  {
    id: 4,
    platform: "Facebook",
    author: "James K.",
    rating: 1,
    text: "Found a hair in my latte. Absolutely disgusting. Will never come back.",
    response: "",
    status: "pending" as const,
    date: "5m ago",
    quality: 0,
  },
  {
    id: 5,
    platform: "Google",
    author: "Priya S.",
    rating: 5,
    text: "The new seasonal pumpkin spice blend is incredible! Also appreciate the vegan pastry options.",
    response: "Priya, so glad you're loving the pumpkin spice! Our chef will be thrilled to hear about the vegan pastries too. We've got more seasonal items coming next week!",
    status: "sent" as const,
    date: "1d ago",
    quality: 95,
  },
];

const stats = {
  totalReviews: 147,
  avgResponseTime: "4 min",
  responseRate: "98%",
  avgQuality: 94,
};

function PlatformBadge({ platform }: { platform: string }) {
  const colors: Record<string, string> = {
    Google: "bg-blue-500/10 text-blue-400",
    Yelp: "bg-red-500/10 text-red-400",
    Facebook: "bg-indigo-500/10 text-indigo-400",
  };
  return (
    <span className={`rounded-full px-2 py-0.5 text-xs font-medium ${colors[platform] || "bg-zinc-800 text-zinc-400"}`}>
      {platform}
    </span>
  );
}

function Stars({ count }: { count: number }) {
  return (
    <span className="text-sm">
      {Array.from({ length: 5 }, (_, i) => (
        <span key={i} className={i < count ? "text-yellow-400" : "text-zinc-700"}>★</span>
      ))}
    </span>
  );
}

export default function DashboardPage() {
  const [tab, setTab] = useState<"all" | "pending" | "sent">("all");

  const filtered = mockReviews.filter((r) => {
    if (tab === "all") return true;
    return r.status === tab;
  });

  return (
    <div className="min-h-screen bg-zinc-950 text-white">
      {/* Nav */}
      <nav className="flex items-center justify-between px-8 py-6 max-w-7xl mx-auto">
        <a href="/" className="text-xl font-bold tracking-tight hover:text-emerald-400 transition">
          ReviewBot
        </a>
        <div className="flex items-center gap-4">
          <a href="/demo" className="text-sm text-zinc-400 hover:text-white transition">
            Demo
          </a>
          <a href="/settings" className="text-sm text-zinc-400 hover:text-white transition">
            Settings
          </a>
          <span className="rounded-full bg-emerald-500/10 px-3 py-1.5 text-xs font-semibold text-emerald-400">
            Pro Plan
          </span>
        </div>
      </nav>

      <div className="max-w-7xl mx-auto px-6 pb-16">
        <div className="mb-8">
          <h1 className="text-3xl font-bold">Dashboard</h1>
          <p className="mt-1 text-zinc-400">Bean & Brew Coffee Co. — March 2026</p>
        </div>

        {/* Stats */}
        <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4 mb-8">
          {[
            { label: "Total Reviews", value: stats.totalReviews.toString(), sub: "This month" },
            { label: "Avg Response Time", value: stats.avgResponseTime, sub: "AI-generated" },
            { label: "Response Rate", value: stats.responseRate, sub: "147 of 150 reviews" },
            { label: "Quality Score", value: `${stats.avgQuality}/100`, sub: "Avg across all" },
          ].map((s) => (
            <div key={s.label} className="rounded-2xl border border-zinc-800 bg-zinc-900 p-6">
              <p className="text-sm text-zinc-400">{s.label}</p>
              <p className="mt-2 text-3xl font-bold">{s.value}</p>
              <p className="mt-1 text-xs text-zinc-500">{s.sub}</p>
            </div>
          ))}
        </div>

        <div className="grid gap-8 lg:grid-cols-3">
          {/* Sentiment chart */}
          <div className="rounded-2xl border border-zinc-800 bg-zinc-900 p-6">
            <h2 className="text-lg font-semibold mb-4">Review Sentiment</h2>
            <div className="h-48">
              <ResponsiveContainer width="100%" height="100%">
                <PieChart>
                  <Pie
                    data={sentimentData}
                    cx="50%"
                    cy="50%"
                    innerRadius={45}
                    outerRadius={75}
                    dataKey="value"
                    strokeWidth={0}
                  >
                    {sentimentData.map((entry) => (
                      <Cell key={entry.name} fill={entry.color} />
                    ))}
                  </Pie>
                  <Tooltip
                    contentStyle={{
                      backgroundColor: "#18181b",
                      border: "1px solid #3f3f46",
                      borderRadius: "8px",
                      color: "#fff",
                      fontSize: "12px",
                    }}
                    formatter={(value) => [`${value}%`, ""]}
                  />
                </PieChart>
              </ResponsiveContainer>
            </div>
            <div className="flex flex-wrap gap-3 mt-2">
              {sentimentData.map((s) => (
                <div key={s.name} className="flex items-center gap-1.5 text-xs text-zinc-400">
                  <span className="w-2 h-2 rounded-full" style={{ backgroundColor: s.color }} />
                  {s.name} {s.value}%
                </div>
              ))}
            </div>
          </div>

          {/* Connect platforms */}
          <div className="lg:col-span-2 rounded-2xl border border-zinc-800 bg-zinc-900 p-6">
            <h2 className="text-lg font-semibold mb-4">Connected Platforms</h2>
            <div className="grid gap-3 sm:grid-cols-3">
              {[
                { name: "Google Business", connected: true, reviews: 89 },
                { name: "Yelp", connected: true, reviews: 43 },
                { name: "Facebook", connected: false, reviews: 0 },
              ].map((p) => (
                <div
                  key={p.name}
                  className={`rounded-xl border p-4 ${
                    p.connected
                      ? "border-emerald-500/30 bg-emerald-500/5"
                      : "border-zinc-700 bg-zinc-800/50"
                  }`}
                >
                  <div className="flex items-center justify-between mb-2">
                    <span className="text-sm font-medium">{p.name}</span>
                    {p.connected ? (
                      <span className="text-xs text-emerald-400">Connected</span>
                    ) : (
                      <span className="text-xs text-zinc-500">Not connected</span>
                    )}
                  </div>
                  {p.connected ? (
                    <p className="text-xs text-zinc-400">{p.reviews} reviews this month</p>
                  ) : (
                    <button className="text-xs text-emerald-400 hover:text-emerald-300 transition">
                      Connect {p.name} &rarr;
                    </button>
                  )}
                </div>
              ))}
            </div>
          </div>
        </div>

        {/* Reviews list */}
        <div className="mt-8">
          <div className="flex items-center justify-between mb-4">
            <h2 className="text-lg font-semibold">Recent Reviews</h2>
            <div className="flex gap-1 rounded-full border border-zinc-700 p-0.5">
              {(["all", "pending", "sent"] as const).map((t) => (
                <button
                  key={t}
                  onClick={() => setTab(t)}
                  className={`rounded-full px-3 py-1 text-xs font-medium transition ${
                    tab === t
                      ? "bg-emerald-500 text-black"
                      : "text-zinc-400 hover:text-white"
                  }`}
                >
                  {t.charAt(0).toUpperCase() + t.slice(1)}
                  {t === "pending" && (
                    <span className="ml-1 text-[10px]">
                      ({mockReviews.filter((r) => r.status === "pending").length})
                    </span>
                  )}
                </button>
              ))}
            </div>
          </div>

          <div className="space-y-3">
            {filtered.map((review) => (
              <div
                key={review.id}
                className={`rounded-xl border p-5 ${
                  review.status === "pending"
                    ? "border-yellow-500/30 bg-yellow-500/5"
                    : "border-zinc-800 bg-zinc-900"
                }`}
              >
                <div className="flex items-center justify-between mb-3">
                  <div className="flex items-center gap-3">
                    <PlatformBadge platform={review.platform} />
                    <span className="text-sm font-medium">{review.author}</span>
                    <Stars count={review.rating} />
                  </div>
                  <div className="flex items-center gap-3">
                    {review.quality > 0 && (
                      <span className="text-xs text-zinc-500">
                        Quality: <span className="text-emerald-400 font-medium">{review.quality}</span>
                      </span>
                    )}
                    <span className="text-xs text-zinc-600">{review.date}</span>
                  </div>
                </div>

                <p className="text-sm text-zinc-300 mb-3">&ldquo;{review.text}&rdquo;</p>

                {review.response ? (
                  <div className="rounded-lg bg-zinc-800/60 border border-zinc-700/50 p-3">
                    <p className="text-xs text-emerald-400 font-medium mb-1">AI Response (sent)</p>
                    <p className="text-sm text-zinc-300">{review.response}</p>
                  </div>
                ) : (
                  <div className="flex items-center gap-3">
                    <button className="rounded-full bg-emerald-500 px-4 py-1.5 text-xs font-semibold text-black hover:bg-emerald-400 transition">
                      Generate Response
                    </button>
                    <span className="text-xs text-yellow-400">Needs attention</span>
                  </div>
                )}
              </div>
            ))}
          </div>
        </div>

        {/* Upsell banner */}
        <div className="mt-10 rounded-2xl border border-emerald-500/20 bg-gradient-to-r from-emerald-500/5 to-transparent p-8 text-center">
          <p className="text-lg font-semibold">This is a preview dashboard with mock data.</p>
          <p className="mt-2 text-sm text-zinc-400">
            Sign up for ReviewBot Pro to connect your real Google Business and Yelp accounts.
          </p>
          <a
            href="/#pricing"
            className="mt-4 inline-flex items-center rounded-full bg-emerald-500 px-6 py-2.5 text-sm font-semibold text-black transition hover:bg-emerald-400"
          >
            Get Started
          </a>
        </div>
      </div>
    </div>
  );
}
