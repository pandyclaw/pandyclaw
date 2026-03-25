"use client";

import { useState, useEffect, useCallback } from "react";
import { Nav } from "@/components/nav";
import { SignalCard } from "@/components/signal-card";
import { signals, type Signal } from "@/lib/mock-data";

type Alert = {
  signalId: string;
  priceTarget: number | null;
  oddsThreshold: number | null;
};

const STORAGE_KEY = "signalbridge_watchlist";
const ALERTS_KEY = "signalbridge_alerts";

function useLocalStorage<T>(key: string, initial: T): [T, (v: T | ((prev: T) => T)) => void] {
  const [value, setValue] = useState<T>(initial);

  useEffect(() => {
    try {
      const stored = localStorage.getItem(key);
      if (stored) setValue(JSON.parse(stored));
    } catch {
      // ignore
    }
  }, [key]);

  const setAndPersist = useCallback(
    (v: T | ((prev: T) => T)) => {
      setValue((prev) => {
        const next = typeof v === "function" ? (v as (prev: T) => T)(prev) : v;
        localStorage.setItem(key, JSON.stringify(next));
        return next;
      });
    },
    [key]
  );

  return [value, setAndPersist];
}

export default function WatchlistPage() {
  const [watchedIds, setWatchedIds] = useLocalStorage<string[]>(STORAGE_KEY, []);
  const [alerts, setAlerts] = useLocalStorage<Alert[]>(ALERTS_KEY, []);
  const [addMode, setAddMode] = useState(false);

  const watched = watchedIds
    .map((id) => signals.find((s) => s.id === id))
    .filter(Boolean) as Signal[];

  const unwatched = signals.filter((s) => !watchedIds.includes(s.id));

  function removeFromWatchlist(id: string) {
    setWatchedIds((prev) => prev.filter((x) => x !== id));
    setAlerts((prev) => prev.filter((a) => a.signalId !== id));
  }

  function addToWatchlist(id: string) {
    setWatchedIds((prev) => (prev.includes(id) ? prev : [...prev, id]));
    setAddMode(false);
  }

  function getAlert(id: string): Alert | undefined {
    return alerts.find((a) => a.signalId === id);
  }

  function updateAlert(id: string, field: "priceTarget" | "oddsThreshold", value: string) {
    const num = value === "" ? null : parseFloat(value);
    if (num !== null && isNaN(num)) return;

    setAlerts((prev) => {
      const existing = prev.find((a) => a.signalId === id);
      if (existing) {
        return prev.map((a) => (a.signalId === id ? { ...a, [field]: num } : a));
      }
      return [
        ...prev,
        { signalId: id, priceTarget: null, oddsThreshold: null, [field]: num },
      ];
    });
  }

  // Compute sector correlation
  const sectorCounts = watched.reduce(
    (acc, s) => {
      acc[s.sector] = (acc[s.sector] || 0) + 1;
      return acc;
    },
    {} as Record<string, number>
  );

  const directionCounts = watched.reduce(
    (acc, s) => {
      acc[s.direction] = (acc[s.direction] || 0) + 1;
      return acc;
    },
    {} as Record<string, number>
  );

  return (
    <div className="min-h-screen bg-[#0a0e17] text-white">
      <Nav />

      <div className="max-w-6xl mx-auto px-6 py-6">
        <div className="flex items-center justify-between mb-6">
          <div>
            <h1 className="text-2xl font-bold">Watchlist</h1>
            <p className="text-sm text-gray-500 mt-1">
              {watched.length} signals tracked
            </p>
          </div>
          <button
            onClick={() => setAddMode(!addMode)}
            className="px-4 py-2 rounded-lg text-sm font-medium transition bg-emerald-500/10 text-emerald-400 border border-emerald-500/20 hover:bg-emerald-500/20"
          >
            {addMode ? "Cancel" : "+ Add Signal"}
          </button>
        </div>

        {/* Add mode */}
        {addMode && (
          <div className="mb-8 rounded-xl border border-emerald-500/20 bg-emerald-500/5 p-5">
            <h3 className="text-sm font-semibold text-emerald-400 mb-3">
              Select a signal to add
            </h3>
            {unwatched.length === 0 ? (
              <p className="text-xs text-gray-500">All signals already in watchlist</p>
            ) : (
              <div className="grid grid-cols-1 md:grid-cols-2 gap-3">
                {unwatched.map((s) => (
                  <button
                    key={s.id}
                    onClick={() => addToWatchlist(s.id)}
                    className="text-left p-3 rounded-lg border border-white/5 bg-white/[0.02] hover:border-emerald-500/30 hover:bg-white/[0.04] transition"
                  >
                    <div className="text-sm font-medium text-white">{s.stock.ticker}</div>
                    <div className="text-xs text-gray-500 truncate">{s.title}</div>
                  </button>
                ))}
              </div>
            )}
          </div>
        )}

        {/* Portfolio correlation */}
        {watched.length > 0 && (
          <div className="grid grid-cols-1 md:grid-cols-2 gap-6 mb-8">
            <div className="rounded-xl border border-white/5 bg-white/[0.02] p-5">
              <h3 className="text-sm font-semibold text-gray-300 mb-3">
                Sector Exposure
              </h3>
              <div className="space-y-2">
                {Object.entries(sectorCounts)
                  .sort((a, b) => b[1] - a[1])
                  .map(([sector, count]) => (
                    <div key={sector} className="flex items-center gap-3">
                      <span className="text-xs text-gray-400 w-28 truncate">{sector}</span>
                      <div className="flex-1 h-2 bg-white/5 rounded-full overflow-hidden">
                        <div
                          className="h-full bg-emerald-500 rounded-full"
                          style={{
                            width: `${(count / watched.length) * 100}%`,
                          }}
                        />
                      </div>
                      <span className="text-xs text-gray-500 w-8 text-right">{count}</span>
                    </div>
                  ))}
              </div>
            </div>

            <div className="rounded-xl border border-white/5 bg-white/[0.02] p-5">
              <h3 className="text-sm font-semibold text-gray-300 mb-3">
                Direction Bias
              </h3>
              <div className="flex items-center gap-6">
                {Object.entries(directionCounts).map(([dir, count]) => (
                  <div key={dir} className="text-center">
                    <div
                      className={`text-2xl font-bold ${
                        dir === "bullish"
                          ? "text-emerald-400"
                          : dir === "bearish"
                            ? "text-red-400"
                            : "text-gray-400"
                      }`}
                    >
                      {count}
                    </div>
                    <div className="text-xs text-gray-500 capitalize">{dir}</div>
                  </div>
                ))}
              </div>
              {directionCounts["bullish"] &&
                directionCounts["bearish"] &&
                directionCounts["bullish"] > 2 * (directionCounts["bearish"] || 0) && (
                  <div className="mt-3 text-xs text-yellow-400 bg-yellow-500/10 px-3 py-2 rounded-lg">
                    High bullish concentration — consider hedging
                  </div>
                )}
            </div>
          </div>
        )}

        {/* Watched signals with alert config */}
        {watched.length === 0 ? (
          <div className="text-center py-20">
            <div className="text-4xl mb-4 opacity-30">&#128269;</div>
            <h2 className="text-lg font-semibold text-gray-400 mb-2">No signals tracked</h2>
            <p className="text-sm text-gray-600 mb-6">
              Add signals from the dashboard to start building your watchlist.
            </p>
            <a
              href="/dashboard"
              className="inline-block px-6 py-2.5 rounded-lg bg-emerald-500/10 text-emerald-400 border border-emerald-500/20 text-sm font-medium hover:bg-emerald-500/20 transition"
            >
              Go to Dashboard
            </a>
          </div>
        ) : (
          <div className="space-y-6">
            {watched.map((s) => {
              const alert = getAlert(s.id);
              return (
                <div key={s.id} className="flex flex-col md:flex-row gap-4">
                  <div className="flex-1">
                    <SignalCard signal={s} />
                  </div>
                  <div className="md:w-64 rounded-xl border border-white/5 bg-white/[0.02] p-4 flex flex-col justify-between">
                    <div>
                      <h4 className="text-xs font-semibold text-gray-400 mb-3 uppercase tracking-wider">
                        Alert Config
                      </h4>
                      <div className="space-y-3">
                        <div>
                          <label className="text-[10px] text-gray-500 block mb-1">
                            Price Target ($)
                          </label>
                          <input
                            type="number"
                            step="0.01"
                            placeholder={s.stock.price.toFixed(2)}
                            value={alert?.priceTarget ?? ""}
                            onChange={(e) =>
                              updateAlert(s.id, "priceTarget", e.target.value)
                            }
                            className="w-full bg-white/5 border border-white/10 rounded-lg px-3 py-1.5 text-xs text-white placeholder-gray-600 focus:outline-none focus:border-emerald-500/40"
                          />
                        </div>
                        <div>
                          <label className="text-[10px] text-gray-500 block mb-1">
                            Odds Threshold (%)
                          </label>
                          <input
                            type="number"
                            min="0"
                            max="100"
                            placeholder={String(s.predictionMarket.yesOdds)}
                            value={alert?.oddsThreshold ?? ""}
                            onChange={(e) =>
                              updateAlert(s.id, "oddsThreshold", e.target.value)
                            }
                            className="w-full bg-white/5 border border-white/10 rounded-lg px-3 py-1.5 text-xs text-white placeholder-gray-600 focus:outline-none focus:border-emerald-500/40"
                          />
                        </div>
                      </div>
                    </div>
                    <button
                      onClick={() => removeFromWatchlist(s.id)}
                      className="mt-4 w-full text-xs text-red-400 hover:text-red-300 hover:bg-red-500/10 rounded-lg py-1.5 transition"
                    >
                      Remove
                    </button>
                  </div>
                </div>
              );
            })}
          </div>
        )}
      </div>
    </div>
  );
}
