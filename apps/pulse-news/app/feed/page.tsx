"use client";

import { useState, useRef, useCallback, useEffect } from "react";
import { useRouter } from "next/navigation";
import BottomNav from "@/app/components/bottom-nav";
import VisualRenderer from "@/app/components/visuals/VisualRenderer";
import AudioPlayer from "@/app/components/AudioPlayer";
import {
  SAMPLE_CARDS,
  CATEGORY_COLORS,
  getSentimentBadge,
  getCardsByTopics,
  type NewsCard,
} from "@/app/lib/data";

const SWIPE_THRESHOLD = 80;
const MAX_ROTATION = 12;

export default function FeedPage() {
  const router = useRouter();
  const [cards, setCards] = useState<NewsCard[]>([]);
  const [currentIndex, setCurrentIndex] = useState(0);
  const [swipeDirection, setSwipeDirection] = useState<"left" | "right" | null>(null);
  const [dragX, setDragX] = useState(0);
  const [isDragging, setIsDragging] = useState(false);
  const [isAnimating, setIsAnimating] = useState(false);
  const [activeFilter, setActiveFilter] = useState<string | null>(null);
  const [mounted, setMounted] = useState(false);

  const startX = useRef(0);
  const startY = useRef(0);
  const isHorizontalSwipe = useRef<boolean | null>(null);
  const tapStart = useRef<{ x: number; y: number; time: number } | null>(null);

  // Load cards based on user topics
  useEffect(() => {
    setMounted(true);
    const onboarded = localStorage.getItem("pulse-onboarded");
    if (!onboarded) {
      router.push("/onboard");
      return;
    }
    const topicsRaw = localStorage.getItem("pulse-topics");
    if (topicsRaw) {
      const topicIds = JSON.parse(topicsRaw) as string[];
      const filtered = getCardsByTopics(topicIds);
      setCards(filtered.length > 0 ? filtered : SAMPLE_CARDS);
    } else {
      setCards(SAMPLE_CARDS);
    }
  }, [router]);

  const filteredCards = activeFilter
    ? cards.filter((c) => c.topicId === activeFilter)
    : cards;

  const done = currentIndex >= filteredCards.length;
  const card = done ? null : filteredCards[currentIndex];

  const handleSwipe = useCallback(
    (direction: "left" | "right") => {
      if (isAnimating || done || !card) return;
      setIsAnimating(true);
      setSwipeDirection(direction);

      // Save to localStorage if swiped right
      if (direction === "right") {
        const savedRaw = localStorage.getItem("pulse-saved") || "[]";
        const saved = JSON.parse(savedRaw) as number[];
        if (!saved.includes(card.id)) {
          saved.push(card.id);
          localStorage.setItem("pulse-saved", JSON.stringify(saved));
        }
      }

      setTimeout(() => {
        setCurrentIndex((i) => i + 1);
        setSwipeDirection(null);
        setDragX(0);
        setIsAnimating(false);
      }, 400);
    },
    [isAnimating, done, card]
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
    tapStart.current = { x: e.clientX, y: e.clientY, time: Date.now() };
    (e.target as HTMLElement).setPointerCapture(e.pointerId);
  }

  function handlePointerMove(e: React.PointerEvent) {
    if (!isDragging) return;
    const dx = e.clientX - startX.current;
    const dy = e.clientY - startY.current;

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

    // Detect tap (small movement + short duration)
    if (tapStart.current && card) {
      const elapsed = Date.now() - tapStart.current.time;
      if (Math.abs(dragX) < 10 && elapsed < 300) {
        tapStart.current = null;
        setDragX(0);
        router.push(`/feed/${card.id}`);
        return;
      }
    }
    tapStart.current = null;

    if (Math.abs(dragX) > SWIPE_THRESHOLD) {
      handleSwipe(dragX > 0 ? "right" : "left");
    } else {
      setDragX(0);
    }
  }

  // Reset index when filter changes
  useEffect(() => {
    setCurrentIndex(0);
  }, [activeFilter]);

  const rotation = Math.min(MAX_ROTATION, Math.max(-MAX_ROTATION, dragX * 0.1));
  const opacity = Math.max(0.5, 1 - Math.abs(dragX) / 400);

  // Get unique topic filters from loaded cards
  const topicFilters = [...new Set(cards.map((c) => c.topicId))];

  if (!mounted) return null;

  const colors = card ? CATEGORY_COLORS[card.topicId] : null;
  const sentiment = card ? getSentimentBadge(card.sentiment) : null;

  return (
    <div className="min-h-screen flex flex-col pb-20">
      {/* Top bar */}
      <div className="sticky top-0 z-40 bg-zinc-950/90 backdrop-blur-xl border-b border-zinc-800/40">
        {/* Header */}
        <div className="flex items-center justify-between px-4 pt-3 pb-2">
          <div className="flex items-center gap-2">
            <div className="w-2.5 h-2.5 rounded-full bg-red-500" />
            <span className="text-lg font-bold">Pulse</span>
          </div>
          {!done && (
            <div className="flex items-center gap-1.5">
              {filteredCards.map((_, i) => (
                <div
                  key={i}
                  className={`w-1.5 h-1.5 rounded-full transition-all ${
                    i === currentIndex
                      ? "bg-red-500 w-3"
                      : i < currentIndex
                        ? "bg-zinc-600"
                        : "bg-zinc-800"
                  }`}
                />
              ))}
            </div>
          )}
        </div>

        {/* Category filter tabs */}
        <div className="flex gap-2 px-4 pb-3 overflow-x-auto no-scrollbar">
          <button
            onClick={() => setActiveFilter(null)}
            className={`shrink-0 px-3 py-1 rounded-full text-xs font-medium transition-all cursor-pointer ${
              activeFilter === null
                ? "bg-white text-black"
                : "bg-zinc-800 text-zinc-400 hover:bg-zinc-700"
            }`}
          >
            All
          </button>
          {topicFilters.map((topicId) => {
            const colors = CATEGORY_COLORS[topicId];
            return (
              <button
                key={topicId}
                onClick={() => setActiveFilter(topicId === activeFilter ? null : topicId)}
                className={`shrink-0 px-3 py-1 rounded-full text-xs font-medium border transition-all cursor-pointer ${
                  activeFilter === topicId
                    ? colors?.badge || "bg-zinc-700 text-white"
                    : "bg-zinc-900 text-zinc-500 border-zinc-800 hover:border-zinc-600"
                }`}
              >
                {topicId.charAt(0).toUpperCase() + topicId.slice(1)}
              </button>
            );
          })}
        </div>
      </div>

      {/* Card area */}
      <div className="flex-1 flex flex-col items-center justify-center px-4 py-4 max-w-lg mx-auto w-full">
        {done ? (
          <CaughtUpScreen onReset={() => setCurrentIndex(0)} />
        ) : card ? (
          <>
            {/* Card stack */}
            <div className="relative w-full flex-1 max-h-[calc(100dvh-240px)] min-h-[400px]">
              {/* Background cards for depth */}
              {currentIndex + 2 < filteredCards.length && (
                <div className="absolute inset-x-3 top-3 bottom-0 rounded-2xl bg-zinc-900/30 border border-zinc-800/20" />
              )}
              {currentIndex + 1 < filteredCards.length && (
                <div className="absolute inset-x-1.5 top-1.5 bottom-0 rounded-2xl bg-zinc-900/50 border border-zinc-800/30" />
              )}

              {/* Active card */}
              <div
                onPointerDown={handlePointerDown}
                onPointerMove={handlePointerMove}
                onPointerUp={handlePointerUp}
                onPointerCancel={handlePointerUp}
                className={`absolute inset-0 rounded-2xl border border-zinc-800 overflow-hidden cursor-grab active:cursor-grabbing select-none touch-pan-y ${
                  swipeDirection === "right"
                    ? "animate-card-exit-right"
                    : swipeDirection === "left"
                      ? "animate-card-exit-left"
                      : !isDragging && dragX === 0
                        ? "animate-card-enter"
                        : ""
                }`}
                style={
                  isDragging || (!swipeDirection && dragX !== 0)
                    ? {
                        transform: `translateX(${dragX}px) rotate(${rotation}deg)`,
                        opacity,
                        transition: isDragging ? "none" : "all 0.3s cubic-bezier(0.22, 1, 0.36, 1)",
                      }
                    : undefined
                }
              >
                {/* Card visual — top 55% */}
                <div className="absolute inset-0 bottom-[45%]">
                  {card.visual ? (
                    <VisualRenderer visual={card.visual} />
                  ) : (
                    <div className={`absolute inset-0 bg-gradient-to-br ${colors?.gradient || "from-zinc-800"} to-zinc-900`} />
                  )}
                </div>

                {/* Dark gradient overlay — covers full card for text readability */}
                <div className="absolute inset-0 bg-gradient-to-b from-transparent via-black/30 to-zinc-950" />

                {/* Swipe overlays */}
                <div
                  className="absolute inset-0 rounded-2xl border-3 border-emerald-400 bg-emerald-500/10 flex items-center justify-center pointer-events-none z-20"
                  style={{ opacity: Math.max(0, (dragX - 30) / 120) }}
                >
                  <span className="text-emerald-400 font-black text-3xl -rotate-12 tracking-wider">
                    INTERESTED
                  </span>
                </div>
                <div
                  className="absolute inset-0 rounded-2xl border-3 border-zinc-500 bg-zinc-500/10 flex items-center justify-center pointer-events-none z-20"
                  style={{ opacity: Math.max(0, (-dragX - 30) / 120) }}
                >
                  <span className="text-zinc-400 font-black text-3xl rotate-12 tracking-wider">
                    SKIP
                  </span>
                </div>

                {/* Card content */}
                <div className="relative z-10 flex flex-col h-full p-6 sm:p-8">
                  {/* Category badge + listen button */}
                  <div className="mb-auto flex items-start justify-between">
                    <span
                      className={`inline-block text-xs font-semibold px-3.5 py-1.5 rounded-full border backdrop-blur-sm ${colors?.badge || "bg-zinc-800 text-zinc-400"}`}
                    >
                      {card.category}
                    </span>
                    <AudioPlayer text={card.summary} compact />
                  </div>

                  {/* Headline + summary in lower portion */}
                  <div className="mt-auto pt-6">
                    <h2 className="text-xl sm:text-2xl font-bold leading-snug mb-3 line-clamp-3 drop-shadow-lg">
                      {card.headline}
                    </h2>
                    <p className="text-zinc-300 text-sm sm:text-base leading-relaxed line-clamp-3">
                      {card.summary}
                    </p>
                  </div>

                  {/* Footer */}
                  <div className="mt-4 flex items-end justify-between gap-3">
                    <div className="text-xs text-zinc-400">
                      <span className="text-zinc-300">{card.source}</span>
                      <span className="mx-1.5">&middot;</span>
                      <span>{card.timeAgo}</span>
                    </div>
                    {sentiment && (
                      <span className={`text-xs font-medium px-3 py-1.5 rounded-full border shrink-0 backdrop-blur-sm ${sentiment.className}`}>
                        {sentiment.label}
                      </span>
                    )}
                  </div>

                  {/* Tap hint */}
                  <div className="mt-3 text-center">
                    <span className="text-[10px] text-zinc-500">Tap to read more &middot; Swipe to continue</span>
                  </div>
                </div>
              </div>
            </div>

            {/* Action buttons */}
            <div className="flex items-center gap-6 mt-5 mb-2">
              <button
                onClick={() => handleSwipe("left")}
                disabled={isAnimating}
                className="w-14 h-14 rounded-full border border-zinc-700 hover:border-zinc-500 bg-zinc-900 flex items-center justify-center text-zinc-400 hover:text-white transition-all hover:scale-110 active:scale-90 cursor-pointer disabled:opacity-50"
              >
                <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                  <path d="M18 6L6 18M6 6l12 12" />
                </svg>
              </button>
              <button
                onClick={() => handleSwipe("right")}
                disabled={isAnimating}
                className="w-14 h-14 rounded-full border border-emerald-500/30 hover:border-emerald-500 bg-emerald-500/10 flex items-center justify-center text-emerald-400 hover:text-emerald-300 transition-all hover:scale-110 active:scale-90 cursor-pointer disabled:opacity-50"
              >
                <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                  <path d="M20 6L9 17l-5-5" />
                </svg>
              </button>
            </div>
          </>
        ) : null}
      </div>

      <BottomNav />
    </div>
  );
}

function CaughtUpScreen({ onReset }: { onReset: () => void }) {
  return (
    <div className="text-center animate-fade-in-up max-w-sm px-4">
      <div className="text-6xl mb-6">{"\u2728"}</div>
      <h2 className="text-2xl sm:text-3xl font-bold mb-3">You&apos;re all caught up!</h2>
      <p className="text-zinc-400 mb-2">Come back tomorrow for fresh intelligence.</p>
      <p className="text-zinc-500 text-sm mb-10">
        Your swipes help us learn what matters to you. Tomorrow&apos;s feed will be even better.
      </p>

      <div className="flex flex-col gap-3">
        <button
          onClick={onReset}
          className="bg-red-500 hover:bg-red-600 text-white font-semibold px-8 py-3.5 rounded-full transition-all shadow-lg shadow-red-500/20 cursor-pointer active:scale-95"
        >
          Read again
        </button>
        <a
          href="/#subscribe"
          className="text-zinc-400 hover:text-white text-sm transition-colors"
        >
          Get Pulse in your inbox &rarr;
        </a>
      </div>
    </div>
  );
}
