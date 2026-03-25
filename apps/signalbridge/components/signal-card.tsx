import Link from "next/link";
import type { Signal } from "@/lib/mock-data";

function Badge({ children, color }: { children: React.ReactNode; color: string }) {
  return (
    <span className={`inline-flex items-center px-2 py-0.5 rounded text-xs font-medium ${color}`}>
      {children}
    </span>
  );
}

function dirColor(d: string) {
  if (d === "bullish") return "text-emerald-400 bg-emerald-500/10";
  if (d === "bearish") return "text-red-400 bg-red-500/10";
  return "text-gray-400 bg-gray-500/10";
}

function signalColor(s: string) {
  if (s === "buy") return "text-emerald-400";
  if (s === "sell") return "text-red-400";
  return "text-yellow-400";
}

function trendArrow(t: string) {
  if (t === "up") return "↑";
  if (t === "down") return "↓";
  return "→";
}

function trendColor(t: string) {
  if (t === "up") return "text-emerald-400";
  if (t === "down") return "text-red-400";
  return "text-gray-400";
}

export function SignalCard({ signal }: { signal: Signal }) {
  const pm = signal.predictionMarket;
  const st = signal.stock;

  return (
    <Link
      href={`/signal/${signal.id}`}
      className="block rounded-xl border border-white/5 bg-white/[0.02] p-5 hover:border-emerald-500/20 hover:bg-white/[0.04] transition group"
    >
      <div className="flex items-start justify-between gap-3 mb-3">
        <h3 className="text-sm font-semibold text-white leading-snug group-hover:text-emerald-400 transition line-clamp-2">
          {signal.title}
        </h3>
        <Badge color={dirColor(signal.direction)}>
          {signal.direction}
        </Badge>
      </div>

      <div className="flex items-center gap-3 text-xs text-gray-500 mb-4">
        <span>{signal.sector}</span>
        <span className="w-1 h-1 rounded-full bg-gray-600" />
        <span className="capitalize">{signal.type}</span>
        <span className="w-1 h-1 rounded-full bg-gray-600" />
        <span>Strength: {signal.strength}%</span>
      </div>

      {/* Prediction market row */}
      <div className="bg-white/[0.02] rounded-lg p-3 mb-3 text-xs">
        <div className="text-gray-500 mb-1.5 truncate">{pm.question}</div>
        <div className="flex items-center gap-4">
          <span className="text-emerald-400 font-mono font-semibold">YES {pm.yesOdds}%</span>
          <span className="text-red-400 font-mono font-semibold">NO {pm.noOdds}%</span>
          <span className={`font-medium ${trendColor(pm.trend)}`}>
            {trendArrow(pm.trend)} {pm.trend}
          </span>
          <span className="text-gray-500 ml-auto">${(pm.volume / 1e6).toFixed(1)}M vol</span>
        </div>
      </div>

      {/* Stock row */}
      <div className="flex items-center justify-between text-xs">
        <div className="flex items-center gap-3">
          <span className="font-mono font-semibold text-white">{st.ticker}</span>
          <span className="text-gray-400">${st.price.toFixed(2)}</span>
          <span className={st.change >= 0 ? "text-emerald-400" : "text-red-400"}>
            {st.change >= 0 ? "+" : ""}
            {st.changePercent.toFixed(2)}%
          </span>
        </div>
        <span className={`font-semibold uppercase ${signalColor(st.signal)}`}>
          {st.signal}
        </span>
      </div>

      {/* Confidence bar */}
      <div className="mt-3">
        <div className="flex justify-between text-[10px] text-gray-500 mb-1">
          <span>Confidence</span>
          <span>{signal.confidence}%</span>
        </div>
        <div className="h-1 bg-white/5 rounded-full overflow-hidden">
          <div
            className="h-full bg-gradient-to-r from-emerald-500 to-blue-500 rounded-full"
            style={{ width: `${signal.confidence}%` }}
          />
        </div>
      </div>
    </Link>
  );
}

export function ConvergenceAlert({ signal }: { signal: Signal }) {
  return (
    <div className="flex items-center gap-3 px-4 py-3 rounded-lg border border-emerald-500/20 bg-emerald-500/5 text-xs">
      <span className="w-2 h-2 rounded-full bg-emerald-400 animate-pulse shrink-0" />
      <div className="min-w-0">
        <span className="text-emerald-400 font-semibold">Convergence: </span>
        <span className="text-gray-300">{signal.title}</span>
      </div>
      <span className="text-emerald-400 font-mono ml-auto shrink-0">{signal.confidence}%</span>
    </div>
  );
}
