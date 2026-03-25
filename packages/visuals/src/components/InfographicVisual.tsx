"use client";

import type { InfographicConfig, VisualComponentProps } from "../types";

export default function InfographicVisual({
  config,
  interactive = false,
  className,
}: VisualComponentProps<InfographicConfig>) {
  const { layout, title, items, accentColor = "#3b82f6" } = config;

  if (layout === "comparison") {
    return (
      <div className={`w-full ${interactive ? "px-2" : "px-1"} ${className || ""}`}>
        {title && (
          <p className="text-[11px] font-semibold uppercase tracking-wider text-zinc-500 mb-3 text-center">
            {title}
          </p>
        )}
        <div className="space-y-2">
          {items.map((item, i) => {
            const isHighlight = item.highlight;
            return (
              <div
                key={i}
                className={`flex items-center gap-3 rounded-xl px-3 py-2.5 transition-all ${
                  isHighlight
                    ? "border-2 ring-1 ring-opacity-30"
                    : "border border-zinc-800/60 bg-zinc-900/40"
                }`}
                style={
                  isHighlight
                    ? {
                        borderColor: accentColor,
                        backgroundColor: `${accentColor}15`,
                        boxShadow: `0 0 20px ${accentColor}20`,
                      }
                    : undefined
                }
              >
                <span className="text-lg shrink-0">{item.icon}</span>
                <div className="flex-1 min-w-0">
                  <p className={`text-xs ${isHighlight ? "text-white font-semibold" : "text-zinc-400"}`}>
                    {item.label}
                  </p>
                </div>
                <span
                  className={`text-xs font-bold shrink-0 ${isHighlight ? "text-white" : "text-zinc-300"}`}
                  style={isHighlight ? { color: accentColor } : undefined}
                >
                  {item.value}
                </span>
              </div>
            );
          })}
        </div>
      </div>
    );
  }

  if (layout === "timeline") {
    return (
      <div className={`w-full ${interactive ? "px-2" : "px-1"} ${className || ""}`}>
        {title && (
          <p className="text-[11px] font-semibold uppercase tracking-wider text-zinc-500 mb-3 text-center">
            {title}
          </p>
        )}
        <div className="relative pl-6 space-y-3">
          <div
            className="absolute left-2 top-1 bottom-1 w-0.5 rounded-full"
            style={{ backgroundColor: `${accentColor}40` }}
          />
          {items.map((item, i) => (
            <div key={i} className="relative">
              <div
                className="absolute -left-[18px] top-1.5 w-2.5 h-2.5 rounded-full border-2"
                style={{
                  backgroundColor: item.highlight ? accentColor : "#27272a",
                  borderColor: accentColor,
                }}
              />
              <div className="rounded-xl border border-zinc-800/60 bg-zinc-900/40 px-3 py-2">
                <p className="text-[11px] font-semibold text-white">{item.label}</p>
                <p className="text-[10px] text-zinc-400 leading-snug mt-0.5">{item.value}</p>
              </div>
            </div>
          ))}
        </div>
      </div>
    );
  }

  // features layout
  return (
    <div className={`w-full ${interactive ? "px-2" : "px-1"} ${className || ""}`}>
      {title && (
        <p className="text-[11px] font-semibold uppercase tracking-wider text-zinc-500 mb-3 text-center">
          {title}
        </p>
      )}
      <div className="grid grid-cols-2 gap-2">
        {items.map((item, i) => (
          <div
            key={i}
            className="rounded-xl border border-zinc-800/60 bg-zinc-900/40 p-3 flex flex-col gap-1.5"
          >
            <span className="text-lg">{item.icon}</span>
            <p className="text-[11px] font-semibold text-white">{item.label}</p>
            <p className="text-[10px] text-zinc-400 leading-snug">{item.value}</p>
          </div>
        ))}
      </div>
    </div>
  );
}
