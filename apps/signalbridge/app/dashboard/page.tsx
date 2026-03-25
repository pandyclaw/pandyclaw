"use client";

import { useState, useMemo } from "react";
import { Nav } from "@/components/nav";
import { SignalCard, ConvergenceAlert } from "@/components/signal-card";
import { Filters } from "@/components/filters";
import { signals, filterSignals } from "@/lib/mock-data";

const timeframes = ["1D", "1W", "1M", "3M"] as const;

export default function DashboardPage() {
  const [filters, setFilters] = useState({
    sector: "",
    type: "",
    minStrength: 0,
    direction: "",
  });
  const [timeframe, setTimeframe] = useState<string>("1W");

  const filtered = useMemo(
    () =>
      filterSignals({
        sector: filters.sector || undefined,
        type: filters.type || undefined,
        minStrength: filters.minStrength || undefined,
        direction: filters.direction || undefined,
      }),
    [filters]
  );

  const predictionSignals = filtered.filter(
    (s) => s.type === "prediction" || s.type === "convergence"
  );
  const stockSignals = [...filtered].sort(
    (a, b) => b.stock.technicalScore - a.stock.technicalScore
  );
  const convergenceAlerts = filtered.filter((s) => s.type === "convergence");

  return (
    <div className="min-h-screen bg-[#0a0e17] text-white">
      <Nav />

      <div className="max-w-[1600px] mx-auto px-6 py-6">
        {/* Header */}
        <div className="flex flex-col sm:flex-row items-start sm:items-center justify-between gap-4 mb-6">
          <div>
            <h1 className="text-2xl font-bold">Signal Dashboard</h1>
            <p className="text-sm text-gray-500 mt-1">
              {filtered.length} active signals across {new Set(filtered.map((s) => s.sector)).size} sectors
            </p>
          </div>
          <div className="flex items-center gap-4">
            <div className="flex items-center bg-white/5 rounded-lg p-0.5">
              {timeframes.map((tf) => (
                <button
                  key={tf}
                  onClick={() => setTimeframe(tf)}
                  className={`px-3 py-1.5 rounded-md text-xs font-medium transition ${
                    timeframe === tf
                      ? "bg-emerald-500/20 text-emerald-400"
                      : "text-gray-500 hover:text-gray-300"
                  }`}
                >
                  {tf}
                </button>
              ))}
            </div>
          </div>
        </div>

        {/* Filters */}
        <div className="mb-6">
          <Filters filters={filters} onChange={setFilters} />
        </div>

        {/* Convergence alerts */}
        {convergenceAlerts.length > 0 && (
          <div className="mb-6 space-y-2">
            <h2 className="text-xs font-semibold text-gray-500 uppercase tracking-wider mb-2">
              Signal Convergence Alerts
            </h2>
            {convergenceAlerts.map((s) => (
              <ConvergenceAlert key={s.id} signal={s} />
            ))}
          </div>
        )}

        {/* Split view */}
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          {/* Left: Prediction Markets */}
          <div>
            <div className="flex items-center justify-between mb-4">
              <h2 className="text-sm font-semibold text-gray-300 uppercase tracking-wider">
                Prediction Markets
              </h2>
              <span className="text-xs text-gray-600">
                {predictionSignals.length} signals
              </span>
            </div>
            <div className="space-y-4">
              {predictionSignals.length === 0 ? (
                <div className="text-center text-gray-600 py-12 text-sm">
                  No matching signals
                </div>
              ) : (
                predictionSignals.map((s) => (
                  <SignalCard key={s.id} signal={s} />
                ))
              )}
            </div>
          </div>

          {/* Right: Stock Signals */}
          <div>
            <div className="flex items-center justify-between mb-4">
              <h2 className="text-sm font-semibold text-gray-300 uppercase tracking-wider">
                Stock Signals
              </h2>
              <span className="text-xs text-gray-600">
                Ranked by technical score
              </span>
            </div>

            {/* Top movers table */}
            <div className="rounded-xl border border-white/5 bg-white/[0.02] overflow-hidden mb-4">
              <table className="w-full text-xs">
                <thead>
                  <tr className="border-b border-white/5 text-gray-500">
                    <th className="text-left px-4 py-3 font-medium">Ticker</th>
                    <th className="text-right px-4 py-3 font-medium">Price</th>
                    <th className="text-right px-4 py-3 font-medium">Change</th>
                    <th className="text-center px-4 py-3 font-medium">Signal</th>
                    <th className="text-right px-4 py-3 font-medium">Tech Score</th>
                    <th className="text-right px-4 py-3 font-medium">Strength</th>
                  </tr>
                </thead>
                <tbody>
                  {stockSignals.map((s) => (
                    <tr
                      key={s.id}
                      className="border-b border-white/[0.03] hover:bg-white/[0.03] transition cursor-pointer"
                      onClick={() => {
                        window.location.href = `/signal/${s.id}`;
                      }}
                    >
                      <td className="px-4 py-3">
                        <div className="font-mono font-semibold text-white">
                          {s.stock.ticker}
                        </div>
                        <div className="text-gray-600 text-[10px]">{s.sector}</div>
                      </td>
                      <td className="text-right px-4 py-3 font-mono text-gray-300">
                        ${s.stock.price.toFixed(2)}
                      </td>
                      <td
                        className={`text-right px-4 py-3 font-mono ${
                          s.stock.change >= 0 ? "text-emerald-400" : "text-red-400"
                        }`}
                      >
                        {s.stock.change >= 0 ? "+" : ""}
                        {s.stock.changePercent.toFixed(2)}%
                      </td>
                      <td className="text-center px-4 py-3">
                        <span
                          className={`inline-block px-2 py-0.5 rounded font-semibold uppercase ${
                            s.stock.signal === "buy"
                              ? "text-emerald-400 bg-emerald-500/10"
                              : s.stock.signal === "sell"
                                ? "text-red-400 bg-red-500/10"
                                : "text-yellow-400 bg-yellow-500/10"
                          }`}
                        >
                          {s.stock.signal}
                        </span>
                      </td>
                      <td className="text-right px-4 py-3">
                        <div className="flex items-center justify-end gap-2">
                          <div className="w-12 h-1 bg-white/5 rounded-full overflow-hidden">
                            <div
                              className="h-full bg-blue-500 rounded-full"
                              style={{ width: `${s.stock.technicalScore}%` }}
                            />
                          </div>
                          <span className="text-gray-400 font-mono w-6 text-right">
                            {s.stock.technicalScore}
                          </span>
                        </div>
                      </td>
                      <td className="text-right px-4 py-3">
                        <div className="flex items-center justify-end gap-2">
                          <div className="w-12 h-1 bg-white/5 rounded-full overflow-hidden">
                            <div
                              className="h-full bg-emerald-500 rounded-full"
                              style={{ width: `${s.strength}%` }}
                            />
                          </div>
                          <span className="text-gray-400 font-mono w-6 text-right">
                            {s.strength}
                          </span>
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>

            {/* Card view for remaining */}
            <div className="space-y-4">
              {stockSignals.slice(0, 3).map((s) => (
                <SignalCard key={s.id} signal={s} />
              ))}
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
