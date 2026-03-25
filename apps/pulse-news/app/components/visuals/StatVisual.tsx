"use client";

import type { StatConfig } from "@/app/lib/data";

interface Props {
  config: StatConfig;
  interactive?: boolean;
}

export default function StatVisual({ config, interactive = false }: Props) {
  const { bigNumber, label, sublabel, trend, comparison, accentColor = "#3b82f6" } = config;

  const trendIcon = trend === "up" ? "↑" : trend === "down" ? "↓" : "→";
  const trendColor =
    trend === "up" ? "text-emerald-400" : trend === "down" ? "text-rose-400" : "text-zinc-400";

  return (
    <div className={`w-full flex flex-col items-center justify-center text-center ${interactive ? "py-6" : "py-4"}`}>
      <div
        className={`${interactive ? "text-6xl" : "text-5xl"} font-black tracking-tight mb-2`}
        style={{ color: accentColor }}
      >
        {bigNumber}
      </div>
      <p className={`${interactive ? "text-base" : "text-sm"} font-semibold text-white mb-1`}>
        {label}
      </p>
      {sublabel && (
        <p className="text-xs text-zinc-500 mb-3 max-w-[250px]">{sublabel}</p>
      )}
      <div className="flex items-center gap-2">
        <span className={`text-sm font-bold ${trendColor}`}>{trendIcon}</span>
        {comparison && (
          <span className="text-xs text-zinc-400">{comparison}</span>
        )}
      </div>
    </div>
  );
}
