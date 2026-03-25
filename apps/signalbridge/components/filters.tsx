"use client";

import { sectors, signalTypes } from "@/lib/mock-data";

type Filters = {
  sector: string;
  type: string;
  minStrength: number;
  direction: string;
};

type Props = {
  filters: Filters;
  onChange: (f: Filters) => void;
};

const selectorCls =
  "bg-white/5 border border-white/10 rounded-lg px-3 py-1.5 text-xs text-gray-300 focus:outline-none focus:border-emerald-500/40 cursor-pointer";

export function Filters({ filters, onChange }: Props) {
  return (
    <div className="flex flex-wrap items-center gap-3">
      <select
        value={filters.sector}
        onChange={(e) => onChange({ ...filters, sector: e.target.value })}
        className={selectorCls}
      >
        <option value="">All Sectors</option>
        {sectors.map((s) => (
          <option key={s} value={s}>
            {s}
          </option>
        ))}
      </select>

      <select
        value={filters.type}
        onChange={(e) => onChange({ ...filters, type: e.target.value })}
        className={selectorCls}
      >
        <option value="">All Types</option>
        {signalTypes.map((t) => (
          <option key={t} value={t} className="capitalize">
            {t}
          </option>
        ))}
      </select>

      <select
        value={filters.direction}
        onChange={(e) => onChange({ ...filters, direction: e.target.value })}
        className={selectorCls}
      >
        <option value="">All Directions</option>
        <option value="bullish">Bullish</option>
        <option value="bearish">Bearish</option>
        <option value="neutral">Neutral</option>
      </select>

      <select
        value={filters.minStrength}
        onChange={(e) =>
          onChange({ ...filters, minStrength: parseInt(e.target.value, 10) })
        }
        className={selectorCls}
      >
        <option value={0}>Any Strength</option>
        <option value={50}>50+</option>
        <option value={70}>70+</option>
        <option value={80}>80+</option>
        <option value={90}>90+</option>
      </select>
    </div>
  );
}
