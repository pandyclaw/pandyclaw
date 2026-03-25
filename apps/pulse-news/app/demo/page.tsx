"use client";

import { useState, useRef, useCallback, useEffect } from "react";
import Link from "next/link";

interface Card {
  id: number;
  category: string;
  categoryColor: string;
  headline: string;
  summary: string;
  source: string;
  sentiment: string;
  sentimentColor: string;
}

const sampleCards: Card[] = [
  {
    id: 1,
    category: "Commodities",
    categoryColor: "bg-amber-500/20 text-amber-400",
    headline: "Gold drops 2.5% as Iran tensions ease — silver diverges",
    summary:
      "Gold-silver ratio hits 90:1 as safe-haven unwinds. Silver holds on industrial demand. Historically bullish divergence signal for silver longs.",
    source: "Reuters",
    sentiment: "Bullish Signal",
    sentimentColor: "bg-emerald-500/20 text-emerald-400 border-emerald-500/30",
  },
  {
    id: 2,
    category: "AI & Tech",
    categoryColor: "bg-violet-500/20 text-violet-400",
    headline: "OpenClaw ships v2026.3.23 — plugin SDK overhaul breaks backward compat",
    summary:
      "Major SDK refactor drops legacy plugin API. Migration guide published. 340+ plugins need updates. Community response mixed but forward-looking.",
    source: "TechCrunch",
    sentiment: "Breaking Change",
    sentimentColor: "bg-orange-500/20 text-orange-400 border-orange-500/30",
  },
  {
    id: 3,
    category: "Security",
    categoryColor: "bg-red-500/20 text-red-400",
    headline: "MCPGuard opportunity: 1,862 MCP servers found with zero authentication",
    summary:
      "Security audit reveals massive exposure across model context protocol deployments. Enterprise market gap wide open. First-mover advantage window: ~6 months.",
    source: "Bleeping Computer",
    sentiment: "Opportunity",
    sentimentColor: "bg-cyan-500/20 text-cyan-400 border-cyan-500/30",
  },
  {
    id: 4,
    category: "Markets",
    categoryColor: "bg-emerald-500/20 text-emerald-400",
    headline: "SSO (2x S&P) pullback buy setup: 78% WR over 2 years",
    summary:
      "Leveraged ETF hits 20-day MA support with RSI at 38. Backtested setup shows 78% win rate, 2.1R avg winner. Size appropriately — 2x leverage.",
    source: "Bloomberg",
    sentiment: "Bullish",
    sentimentColor: "bg-emerald-500/20 text-emerald-400 border-emerald-500/30",
  },
  {
    id: 5,
    category: "Business",
    categoryColor: "bg-amber-500/20 text-amber-400",
    headline: "Pilates grip socks: $0.50 wholesale → $18 retail, TikTok trending",
    summary:
      "3,600% markup on a trending product with zero brand loyalty. TikTok #pilatesgripsocks at 47M views. Low barrier, high margin, time-sensitive window.",
    source: "Trend Analysis",
    sentiment: "Hot Opportunity",
    sentimentColor: "bg-rose-500/20 text-rose-400 border-rose-500/30",
  },
];

const SWIPE_THRESHOLD = 80;

export default function DemoPage() {
  const [currentIndex, setCurrentIndex] = useState(0);
  const [swipeDirection, setSwipeDirection] = useState<"left" | "right" | null>(null);
  const [dragX, setDragX] = useState(0);
  const [isDragging, setIsDragging] = useState(false);
  const [results, setResults] = useState<{ id: number; action: "interested" | "skip" }[]>([]);
  const [isAnimating, setIsAnimating] = useState(false);

  const startX = useRef(0);
  const startY = useRef(0);
  const cardRef = useRef<HTMLDivElement>(null);
  const isHorizontalSwipe = useRef<boolean | null>(null);

  const done = currentIndex >= sampleCards.length;
  const card = done ? null : sampleCards[currentIndex];

  const handleSwipe = useCallback(
    (direction: "left" | "right") => {
      if (isAnimating || done) return;
      setIsAnimating(true);
      setSwipeDirection(direction);

      setResults((prev) => [
        ...prev,
        {
          id: sampleCards[currentIndex].id,
          action: direction === "right" ? "interested" : "skip",
        },
      ]);

      setTimeout(() => {
        setCurrentIndex((i) => i + 1);
        setSwipeDirection(null);
        setDragX(0);
        setIsAnimating(false);
      }, 400);
    },
    [currentIndex, isAnimating, done]
  );

  // Keyboard support
  useEffect(() => {
    function onKey(e: KeyboardEvent) {
      if (e.key === "ArrowLeft") handleSwipe("left");
      if (e.key === "ArrowRight") handleSwipe("right");
    }
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [handleSwipe]);

  function handlePointerDown(e: React.PointerEvent) {
    if (isAnimating || done) return;
    setIsDragging(true);
    startX.current = e.clientX;
    startY.current = e.clientY;
    isHorizontalSwipe.current = null;
    (e.target as HTMLElement).setPointerCapture(e.pointerId);
  }

  function handlePointerMove(e: React.PointerEvent) {
    if (!isDragging) return;

    const dx = e.clientX - startX.current;
    const dy = e.clientY - startY.current;

    // Determine swipe direction on first significant movement
    if (isHorizontalSwipe.current === null) {
      if (Math.abs(dx) > 5 || Math.abs(dy) > 5) {
        isHorizontalSwipe.current = Math.abs(dx) > Math.abs(dy);
      }
      return;
    }

    if (!isHorizontalSwipe.current) return;

    e.preventDefault();
    setDragX(dx);
  }

  function handlePointerUp() {
    if (!isDragging) return;
    setIsDragging(false);
    isHorizontalSwipe.current = null;

    if (Math.abs(dragX) > SWIPE_THRESHOLD) {
      handleSwipe(dragX > 0 ? "right" : "left");
    } else {
      setDragX(0);
    }
  }

  const rotation = dragX * 0.08;
  const opacity = Math.max(0.5, 1 - Math.abs(dragX) / 300);

  return (
    <div className="min-h-screen flex flex-col">
      {/* Header */}
      <nav className="flex items-center justify-between px-5 py-4 border-b border-zinc-800/50">
        <Link href="/" className="flex items-center gap-2">
          <div className="w-2.5 h-2.5 rounded-full bg-red-500" />
          <span className="text-lg font-bold">Pulse</span>
        </Link>
        <div className="flex items-center gap-3 text-sm text-zinc-500">
          {!done && (
            <span>
              {currentIndex + 1}/{sampleCards.length}
            </span>
          )}
          <Link
            href="/"
            className="text-zinc-400 hover:text-white transition-colors"
          >
            Back
          </Link>
        </div>
      </nav>

      {/* Progress bar */}
      {!done && (
        <div className="h-0.5 bg-zinc-900">
          <div
            className="h-full bg-red-500 transition-all duration-300"
            style={{
              width: `${((currentIndex + 1) / sampleCards.length) * 100}%`,
            }}
          />
        </div>
      )}

      {/* Card area */}
      <div className="flex-1 flex flex-col items-center justify-center px-5 py-8 max-w-lg mx-auto w-full">
        {done ? (
          <CompletionScreen results={results} />
        ) : (
          <>
            {/* Swipe indicators */}
            <div className="w-full flex justify-between mb-6 px-2">
              <div
                className={`text-sm font-medium transition-all duration-200 ${
                  dragX < -30
                    ? "text-zinc-400 opacity-100 scale-110"
                    : "text-zinc-700 opacity-50"
                }`}
              >
                ← Skip
              </div>
              <div
                className={`text-sm font-medium transition-all duration-200 ${
                  dragX > 30
                    ? "text-emerald-400 opacity-100 scale-110"
                    : "text-zinc-700 opacity-50"
                }`}
              >
                Interested →
              </div>
            </div>

            {/* Card stack */}
            <div className="relative w-full aspect-[3/4] max-h-[480px]">
              {/* Next card preview */}
              {currentIndex + 1 < sampleCards.length && (
                <div className="absolute inset-0 rounded-2xl border border-zinc-800/50 bg-zinc-900/50 transform scale-[0.95] translate-y-3 pointer-events-none" />
              )}

              {/* Active card */}
              {card && (
                <div
                  ref={cardRef}
                  onPointerDown={handlePointerDown}
                  onPointerMove={handlePointerMove}
                  onPointerUp={handlePointerUp}
                  onPointerCancel={handlePointerUp}
                  className={`absolute inset-0 rounded-2xl border border-zinc-800 bg-zinc-900 p-6 sm:p-8 cursor-grab active:cursor-grabbing select-none touch-pan-y ${
                    swipeDirection === "right"
                      ? "animate-card-exit-right"
                      : swipeDirection === "left"
                        ? "animate-card-exit-left"
                        : !isDragging
                          ? "animate-card-enter"
                          : ""
                  }`}
                  style={
                    isDragging || (!swipeDirection && dragX !== 0)
                      ? {
                          transform: `translateX(${dragX}px) rotate(${rotation}deg)`,
                          opacity,
                          transition: isDragging ? "none" : "all 0.3s ease",
                        }
                      : undefined
                  }
                >
                  {/* Swipe overlay indicators */}
                  <div
                    className="absolute inset-0 rounded-2xl border-2 border-emerald-500 bg-emerald-500/5 flex items-center justify-center transition-opacity pointer-events-none"
                    style={{ opacity: Math.max(0, dragX - 30) / 100 }}
                  >
                    <span className="text-emerald-400 font-bold text-2xl rotate-[-12deg]">
                      INTERESTED
                    </span>
                  </div>
                  <div
                    className="absolute inset-0 rounded-2xl border-2 border-zinc-500 bg-zinc-500/5 flex items-center justify-center transition-opacity pointer-events-none"
                    style={{ opacity: Math.max(0, -dragX - 30) / 100 }}
                  >
                    <span className="text-zinc-400 font-bold text-2xl rotate-[12deg]">
                      SKIP
                    </span>
                  </div>

                  {/* Card content */}
                  <div className="relative z-10 flex flex-col h-full">
                    <div className="flex items-center justify-between mb-5">
                      <span
                        className={`text-xs font-medium px-3 py-1 rounded-full ${card.categoryColor}`}
                      >
                        {card.category}
                      </span>
                      <span className="text-xs text-zinc-600">
                        {card.source}
                      </span>
                    </div>

                    <h2 className="text-xl sm:text-2xl font-bold leading-snug mb-4">
                      {card.headline}
                    </h2>

                    <p className="text-zinc-400 leading-relaxed text-sm sm:text-base flex-1">
                      {card.summary}
                    </p>

                    <div className="mt-auto pt-5 flex items-center justify-between">
                      <span
                        className={`text-xs font-medium px-3 py-1.5 rounded-full border ${card.sentimentColor}`}
                      >
                        {card.sentiment}
                      </span>
                      <span className="text-xs text-zinc-600">
                        Swipe or use ← → keys
                      </span>
                    </div>
                  </div>
                </div>
              )}
            </div>

            {/* Button controls */}
            <div className="flex items-center gap-6 mt-8">
              <button
                onClick={() => handleSwipe("left")}
                disabled={isAnimating}
                className="w-14 h-14 rounded-full border border-zinc-700 hover:border-zinc-500 bg-zinc-900 flex items-center justify-center text-zinc-400 hover:text-white transition-all hover:scale-110 active:scale-95 cursor-pointer disabled:opacity-50"
              >
                <svg
                  width="20"
                  height="20"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="2"
                >
                  <path d="M18 6L6 18M6 6l12 12" />
                </svg>
              </button>
              <button
                onClick={() => handleSwipe("right")}
                disabled={isAnimating}
                className="w-14 h-14 rounded-full border border-emerald-500/30 hover:border-emerald-500 bg-emerald-500/10 flex items-center justify-center text-emerald-400 hover:text-emerald-300 transition-all hover:scale-110 active:scale-95 cursor-pointer disabled:opacity-50"
              >
                <svg
                  width="20"
                  height="20"
                  viewBox="0 0 24 24"
                  fill="none"
                  stroke="currentColor"
                  strokeWidth="2"
                >
                  <path d="M20 6L9 17l-5-5" />
                </svg>
              </button>
            </div>
          </>
        )}
      </div>
    </div>
  );
}

function CompletionScreen({
  results,
}: {
  results: { id: number; action: "interested" | "skip" }[];
}) {
  const interested = results.filter((r) => r.action === "interested").length;

  return (
    <div className="text-center animate-fade-in-up max-w-sm">
      <div className="text-5xl mb-6">⚡</div>
      <h2 className="text-2xl sm:text-3xl font-bold mb-3">
        That&apos;s your daily Pulse
      </h2>
      <p className="text-zinc-400 mb-2">
        You marked {interested} of {results.length} cards as interesting.
      </p>
      <p className="text-zinc-500 text-sm mb-10">
        In the full app, your swipes train the AI to personalize tomorrow&apos;s
        cards. Every day gets smarter.
      </p>

      <div className="space-y-3 mb-10">
        {results.map((r) => {
          const card = sampleCards.find((c) => c.id === r.id)!;
          return (
            <div
              key={r.id}
              className={`flex items-center gap-3 text-left px-4 py-3 rounded-xl border ${
                r.action === "interested"
                  ? "border-emerald-500/20 bg-emerald-500/5"
                  : "border-zinc-800 bg-zinc-900/50"
              }`}
            >
              <span
                className={`text-xs shrink-0 ${
                  r.action === "interested"
                    ? "text-emerald-400"
                    : "text-zinc-600"
                }`}
              >
                {r.action === "interested" ? "✓" : "✕"}
              </span>
              <span
                className={`text-sm truncate ${
                  r.action === "interested" ? "text-zinc-200" : "text-zinc-500"
                }`}
              >
                {card.headline}
              </span>
            </div>
          );
        })}
      </div>

      <div className="flex flex-col gap-3">
        <a
          href="/#subscribe"
          className="bg-red-500 hover:bg-red-600 text-white font-semibold px-8 py-3.5 rounded-full transition-all shadow-lg shadow-red-500/20 inline-block"
        >
          Subscribe for daily Pulse
        </a>
        <button
          onClick={() => window.location.reload()}
          className="text-zinc-500 hover:text-zinc-300 text-sm transition-colors cursor-pointer"
        >
          Try again
        </button>
      </div>
    </div>
  );
}
