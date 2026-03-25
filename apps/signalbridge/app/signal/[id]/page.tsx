"use client";

import { use, useMemo } from "react";
import Link from "next/link";
import { Nav } from "@/components/nav";
import { OddsChart, DualAxisChart, ConfidencePie } from "@/components/charts";
import { SignalCard } from "@/components/signal-card";
import { signals, getSignalById } from "@/lib/mock-data";

function Badge({ children, color }: { children: React.ReactNode; color: string }) {
  return (
    <span className={`inline-flex items-center px-2.5 py-1 rounded-lg text-xs font-medium ${color}`}>
      {children}
    </span>
  );
}

export default function SignalDetailPage({
  params,
}: {
  params: Promise<{ id: string }>;
}) {
  const { id } = use(params);
  const signal = useMemo(() => getSignalById(id), [id]);

  if (!signal) {
    return (
      <div className="min-h-screen bg-[#0a0e17] text-white">
        <Nav />
        <div className="flex flex-col items-center justify-center py-32">
          <h1 className="text-xl font-bold mb-2">Signal Not Found</h1>
          <p className="text-gray-500 text-sm mb-6">The signal &quot;{id}&quot; doesn&apos;t exist.</p>
          <Link href="/dashboard" className="text-emerald-400 text-sm hover:underline">
            Back to Dashboard
          </Link>
        </div>
      </div>
    );
  }

  const related = signal.relatedSignalIds
    .map((rid) => signals.find((s) => s.id === rid))
    .filter(Boolean) as typeof signals;

  const pm = signal.predictionMarket;
  const st = signal.stock;

  return (
    <div className="min-h-screen bg-[#0a0e17] text-white">
      <Nav />

      <div className="max-w-6xl mx-auto px-6 py-6">
        {/* Breadcrumb */}
        <div className="flex items-center gap-2 text-xs text-gray-500 mb-6">
          <Link href="/dashboard" className="hover:text-gray-300">
            Dashboard
          </Link>
          <span>/</span>
          <span className="text-gray-300">{signal.stock.ticker}</span>
        </div>

        {/* Header */}
        <div className="flex flex-col md:flex-row md:items-start justify-between gap-4 mb-8">
          <div>
            <h1 className="text-2xl font-bold mb-2">{signal.title}</h1>
            <div className="flex flex-wrap items-center gap-2">
              <Badge
                color={
                  signal.direction === "bullish"
                    ? "text-emerald-400 bg-emerald-500/10"
                    : signal.direction === "bearish"
                      ? "text-red-400 bg-red-500/10"
                      : "text-gray-400 bg-gray-500/10"
                }
              >
                {signal.direction}
              </Badge>
              <Badge color="text-blue-400 bg-blue-500/10">{signal.sector}</Badge>
              <Badge color="text-purple-400 bg-purple-500/10 capitalize">{signal.type}</Badge>
              <span className="text-xs text-gray-600">
                Updated {new Date(signal.timestamp).toLocaleString()}
              </span>
            </div>
          </div>
          <div className="flex items-center gap-3">
            <div className="text-right">
              <div className="text-xs text-gray-500">Signal Strength</div>
              <div className="text-2xl font-bold text-emerald-400">{signal.strength}%</div>
            </div>
            <div className="w-px h-10 bg-white/10" />
            <div className="text-right">
              <div className="text-xs text-gray-500">Confidence</div>
              <div className="text-2xl font-bold text-blue-400">{signal.confidence}%</div>
            </div>
          </div>
        </div>

        {/* Key metrics */}
        <div className="grid grid-cols-2 md:grid-cols-4 gap-4 mb-8">
          <div className="rounded-xl border border-white/5 bg-white/[0.02] p-4">
            <div className="text-xs text-gray-500 mb-1">Market Odds (YES)</div>
            <div className="text-xl font-bold text-emerald-400">{pm.yesOdds}%</div>
            <div className="text-xs text-gray-600">{pm.source}</div>
          </div>
          <div className="rounded-xl border border-white/5 bg-white/[0.02] p-4">
            <div className="text-xs text-gray-500 mb-1">Volume</div>
            <div className="text-xl font-bold text-white">${(pm.volume / 1e6).toFixed(1)}M</div>
            <div className={`text-xs ${pm.trend === "up" ? "text-emerald-400" : "text-red-400"}`}>
              Trend: {pm.trend}
            </div>
          </div>
          <div className="rounded-xl border border-white/5 bg-white/[0.02] p-4">
            <div className="text-xs text-gray-500 mb-1">{st.ticker} Price</div>
            <div className="text-xl font-bold text-white">${st.price.toFixed(2)}</div>
            <div className={`text-xs ${st.change >= 0 ? "text-emerald-400" : "text-red-400"}`}>
              {st.change >= 0 ? "+" : ""}
              {st.changePercent.toFixed(2)}%
            </div>
          </div>
          <div className="rounded-xl border border-white/5 bg-white/[0.02] p-4">
            <div className="text-xs text-gray-500 mb-1">Technical Score</div>
            <div className="text-xl font-bold text-blue-400">{st.technicalScore}/100</div>
            <div
              className={`text-xs font-semibold uppercase ${
                st.signal === "buy"
                  ? "text-emerald-400"
                  : st.signal === "sell"
                    ? "text-red-400"
                    : "text-yellow-400"
              }`}
            >
              {st.signal}
            </div>
          </div>
        </div>

        {/* Charts */}
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6 mb-8">
          <div className="rounded-xl border border-white/5 bg-white/[0.02] p-5">
            <h3 className="text-sm font-semibold text-gray-300 mb-4">
              Prediction Market Odds (30D)
            </h3>
            <OddsChart data={signal.oddsHistory} />
          </div>
          <div className="rounded-xl border border-white/5 bg-white/[0.02] p-5">
            <h3 className="text-sm font-semibold text-gray-300 mb-4">
              Odds vs Price (Dual Axis)
            </h3>
            <DualAxisChart data={signal.oddsHistory} />
          </div>
        </div>

        {/* Confidence breakdown + Catalysts */}
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6 mb-8">
          <div className="rounded-xl border border-white/5 bg-white/[0.02] p-5">
            <h3 className="text-sm font-semibold text-gray-300 mb-4">
              Confidence Breakdown
            </h3>
            <ConfidencePie
              predictionMarket={signal.confidenceBreakdown.predictionMarket}
              technical={signal.confidenceBreakdown.technical}
            />
            <p className="text-xs text-gray-500 mt-4 leading-relaxed">
              This signal&apos;s confidence is derived {signal.confidenceBreakdown.predictionMarket}%
              from prediction market data and {signal.confidenceBreakdown.technical}% from
              technical analysis indicators.
            </p>
          </div>

          <div className="rounded-xl border border-white/5 bg-white/[0.02] p-5">
            <h3 className="text-sm font-semibold text-gray-300 mb-4">
              Key Catalysts Timeline
            </h3>
            <div className="space-y-3">
              {signal.catalysts.map((c, i) => (
                <div key={i} className="flex items-start gap-3">
                  <div className="flex flex-col items-center">
                    <div
                      className={`w-2.5 h-2.5 rounded-full ${
                        c.impact === "high"
                          ? "bg-red-400"
                          : c.impact === "medium"
                            ? "bg-yellow-400"
                            : "bg-gray-500"
                      }`}
                    />
                    {i < signal.catalysts.length - 1 && (
                      <div className="w-px h-6 bg-white/10 mt-1" />
                    )}
                  </div>
                  <div>
                    <div className="text-xs font-medium text-white">{c.event}</div>
                    <div className="text-[10px] text-gray-500">
                      {c.date} &middot;{" "}
                      <span
                        className={
                          c.impact === "high"
                            ? "text-red-400"
                            : c.impact === "medium"
                              ? "text-yellow-400"
                              : "text-gray-500"
                        }
                      >
                        {c.impact} impact
                      </span>
                    </div>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </div>

        {/* Prediction market detail */}
        <div className="rounded-xl border border-white/5 bg-white/[0.02] p-5 mb-8">
          <h3 className="text-sm font-semibold text-gray-300 mb-3">
            Prediction Market Detail
          </h3>
          <p className="text-sm text-gray-400 mb-4">{pm.question}</p>
          <div className="flex items-center gap-6 text-sm">
            <div>
              <span className="text-gray-500">YES: </span>
              <span className="text-emerald-400 font-mono font-bold">{pm.yesOdds}%</span>
            </div>
            <div>
              <span className="text-gray-500">NO: </span>
              <span className="text-red-400 font-mono font-bold">{pm.noOdds}%</span>
            </div>
            <div>
              <span className="text-gray-500">Volume: </span>
              <span className="text-white font-mono">${(pm.volume / 1e6).toFixed(1)}M</span>
            </div>
            <div>
              <span className="text-gray-500">Source: </span>
              <span className="text-white">{pm.source}</span>
            </div>
          </div>
        </div>

        {/* Related signals */}
        {related.length > 0 && (
          <div>
            <h3 className="text-sm font-semibold text-gray-300 mb-4">
              Related Signals
            </h3>
            <div className="grid grid-cols-1 md:grid-cols-2 gap-4">
              {related.map((s) => (
                <SignalCard key={s.id} signal={s} />
              ))}
            </div>
          </div>
        )}
      </div>
    </div>
  );
}
