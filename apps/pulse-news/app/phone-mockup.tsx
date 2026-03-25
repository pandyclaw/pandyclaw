"use client";

import { useEffect, useState } from "react";

const mockCards = [
  {
    tag: "Markets",
    tagColor: "bg-emerald-500/20 text-emerald-400",
    headline: "Gold drops 2.5% as tensions ease",
    source: "Reuters",
  },
  {
    tag: "AI",
    tagColor: "bg-violet-500/20 text-violet-400",
    headline: "OpenClaw v2026.3 ships plugin SDK",
    source: "TechCrunch",
  },
  {
    tag: "Security",
    tagColor: "bg-red-500/20 text-red-400",
    headline: "1,862 MCP servers found unauth'd",
    source: "Bleeping Computer",
  },
  {
    tag: "Trade",
    tagColor: "bg-amber-500/20 text-amber-400",
    headline: "SSO pullback: 78% WR buy setup",
    source: "Bloomberg",
  },
];

export function PhoneMockup() {
  const [activeIndex, setActiveIndex] = useState(0);

  useEffect(() => {
    const interval = setInterval(() => {
      setActiveIndex((i) => (i + 1) % mockCards.length);
    }, 2500);
    return () => clearInterval(interval);
  }, []);

  return (
    <div className="phone-frame animate-float">
      {/* Status bar */}
      <div className="flex items-center justify-between px-5 pt-8 pb-2">
        <span className="text-[10px] text-zinc-500">9:41</span>
        <div className="flex gap-1">
          <div className="w-3.5 h-1.5 rounded-sm bg-zinc-700" />
          <div className="w-1.5 h-1.5 rounded-full bg-zinc-700" />
        </div>
      </div>

      {/* App header */}
      <div className="flex items-center gap-1.5 px-4 py-2">
        <div className="w-2 h-2 rounded-full bg-red-500" />
        <span className="text-xs font-bold">Pulse</span>
        <span className="text-[9px] text-zinc-600 ml-auto">Mar 25</span>
      </div>

      {/* Card stack */}
      <div className="relative mx-3 h-[280px]">
        {mockCards.map((card, i) => {
          const offset = (i - activeIndex + mockCards.length) % mockCards.length;
          const isActive = offset === 0;
          return (
            <div
              key={card.headline}
              className="absolute inset-0 rounded-xl border border-zinc-800 bg-zinc-900 p-4 transition-all duration-500 ease-out"
              style={{
                transform: `translateY(${offset * 10}px) scale(${1 - offset * 0.04})`,
                opacity: offset > 2 ? 0 : 1 - offset * 0.25,
                zIndex: mockCards.length - offset,
              }}
            >
              <div className="flex items-center justify-between mb-3">
                <span
                  className={`text-[9px] font-medium px-2 py-0.5 rounded-full ${card.tagColor}`}
                >
                  {card.tag}
                </span>
                <span className="text-[9px] text-zinc-600">{card.source}</span>
              </div>
              <h4 className="text-sm font-semibold leading-snug mb-2">
                {card.headline}
              </h4>
              <div className="h-1.5 w-3/4 bg-zinc-800 rounded-full mb-1.5" />
              <div className="h-1.5 w-1/2 bg-zinc-800 rounded-full" />
              {isActive && (
                <div className="absolute bottom-3 inset-x-4 flex justify-between">
                  <div className="w-8 h-8 rounded-full border border-zinc-700 flex items-center justify-center text-zinc-600 text-xs">
                    ←
                  </div>
                  <div className="w-8 h-8 rounded-full border border-emerald-500/30 bg-emerald-500/10 flex items-center justify-center text-emerald-400 text-xs">
                    →
                  </div>
                </div>
              )}
            </div>
          );
        })}
      </div>

      {/* Bottom dots */}
      <div className="flex justify-center gap-1.5 mt-3">
        {mockCards.map((_, i) => (
          <div
            key={i}
            className={`w-1.5 h-1.5 rounded-full transition-colors duration-300 ${
              i === activeIndex ? "bg-red-500" : "bg-zinc-700"
            }`}
          />
        ))}
      </div>
    </div>
  );
}
