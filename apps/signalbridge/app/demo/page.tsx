"use client";
import { useEffect, useState } from "react";

interface Signal {
  id: string; title: string; direction: string; strength: number;
  confidence: number; stock: { ticker: string; price: number; change: number; signal: string };
  predictionMarket: { question: string; yesOdds: number; source: string };
  timestamp: string;
}

export default function DemoPage() {
  const [signals, setSignals] = useState<Signal[]>([]);
  useEffect(() => {
    fetch("/api/signals").then(r => r.json()).then(d => setSignals(d.signals || []));
  }, []);
  const dirColor = (d: string) => d === "bullish" ? "bg-green-500/15 text-green-400" : d === "bearish" ? "bg-red-500/15 text-red-400" : "bg-zinc-700 text-zinc-300";
  return (
    <div className="min-h-screen bg-zinc-950 text-white p-8">
      <div className="max-w-4xl mx-auto">
        <h1 className="text-3xl font-bold mb-2">SignalBridge <span className="text-orange-400">Demo</span></h1>
        <p className="text-zinc-400 mb-8">Live signal aggregation from prediction markets + technical analysis</p>
        <div className="space-y-4">
          {signals.map(s => (
            <div key={s.id} className="rounded-xl border border-zinc-800 bg-zinc-900 p-5">
              <div className="flex items-start justify-between">
                <div>
                  <div className="flex items-center gap-2 mb-1">
                    <span className={"text-xs px-2 py-0.5 rounded-full font-medium " + dirColor(s.direction)}>{s.direction.toUpperCase()}</span>
                    <span className="text-xs text-zinc-500">{s.stock.ticker}</span>
                  </div>
                  <h3 className="font-semibold">{s.title}</h3>
                  <p className="text-sm text-zinc-400 mt-1">{s.predictionMarket.question}</p>
                </div>
                <div className="text-right">
                  <div className="text-2xl font-bold">{s.confidence}%</div>
                  <div className="text-xs text-zinc-500">confidence</div>
                </div>
              </div>
              <div className="flex gap-4 mt-3 text-xs text-zinc-500">
                <span>Odds: {s.predictionMarket.yesOdds}%</span>
                <span>Strength: {s.strength}/100</span>
                <span>{s.predictionMarket.source}</span>
              </div>
            </div>
          ))}
          {!signals.length && <div className="text-center py-12 text-zinc-500">Loading signals...</div>}
        </div>
      </div>
    </div>
  );
}
