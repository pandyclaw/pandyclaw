"use client";

import { useState, useEffect } from "react";
import Link from "next/link";
import BottomNav from "@/app/components/bottom-nav";
import { getCardById, CATEGORY_COLORS, getSentimentBadge, type NewsCard } from "@/app/lib/data";

export default function SavedPage() {
  const [savedCards, setSavedCards] = useState<NewsCard[]>([]);
  const [mounted, setMounted] = useState(false);

  useEffect(() => {
    setMounted(true);
    loadSaved();
  }, []);

  function loadSaved() {
    const raw = localStorage.getItem("pulse-saved") || "[]";
    const ids = JSON.parse(raw) as number[];
    const cards = ids.map((id) => getCardById(id)).filter(Boolean) as NewsCard[];
    setSavedCards(cards);
  }

  function removeSaved(id: number) {
    const raw = localStorage.getItem("pulse-saved") || "[]";
    const ids = (JSON.parse(raw) as number[]).filter((sid) => sid !== id);
    localStorage.setItem("pulse-saved", JSON.stringify(ids));
    setSavedCards((prev) => prev.filter((c) => c.id !== id));
  }

  if (!mounted) return null;

  return (
    <div className="min-h-screen flex flex-col pb-20">
      {/* Header */}
      <div className="sticky top-0 z-40 bg-zinc-950/90 backdrop-blur-xl border-b border-zinc-800/40">
        <div className="flex items-center justify-between px-5 py-4 max-w-2xl mx-auto">
          <h1 className="text-xl font-bold">Saved</h1>
          {savedCards.length > 0 && (
            <span className="text-xs text-zinc-500 bg-zinc-800 px-2.5 py-1 rounded-full">
              {savedCards.length} card{savedCards.length !== 1 ? "s" : ""}
            </span>
          )}
        </div>
      </div>

      <div className="max-w-2xl mx-auto w-full px-5 py-6">
        {savedCards.length === 0 ? (
          <div className="text-center py-20 animate-fade-in-up">
            <div className="text-5xl mb-4">{"\u{1F516}"}</div>
            <h2 className="text-xl font-bold mb-2">No saved cards yet</h2>
            <p className="text-zinc-500 text-sm mb-8">
              Swipe right on cards in your feed to save them here.
            </p>
            <Link
              href="/feed"
              className="inline-block bg-red-500 hover:bg-red-600 text-white font-semibold px-6 py-3 rounded-full transition-all"
            >
              Go to Feed
            </Link>
          </div>
        ) : (
          <div className="space-y-3">
            {savedCards.map((card, i) => {
              const colors = CATEGORY_COLORS[card.topicId];
              const sentiment = getSentimentBadge(card.sentiment);
              return (
                <div
                  key={card.id}
                  className="relative group rounded-2xl border border-zinc-800 bg-zinc-900/50 hover:bg-zinc-800/50 hover:border-zinc-700 transition-all animate-fade-in-up overflow-hidden"
                  style={{ animationDelay: `${i * 0.05}s` }}
                >
                  <Link href={`/feed/${card.id}`} className="block p-5">
                    <div className="flex items-center gap-2 mb-3">
                      <span className={`text-[10px] font-semibold px-2.5 py-0.5 rounded-full border ${colors?.badge || "bg-zinc-800 text-zinc-400"}`}>
                        {card.category}
                      </span>
                      {sentiment && (
                        <span className={`text-[10px] font-medium px-2 py-0.5 rounded-full border ${sentiment.className}`}>
                          {sentiment.label}
                        </span>
                      )}
                    </div>
                    <h3 className="text-base font-semibold leading-snug mb-2 line-clamp-2">
                      {card.headline}
                    </h3>
                    <p className="text-zinc-400 text-sm line-clamp-2">{card.summary}</p>
                    <div className="flex items-center gap-2 mt-3 text-xs text-zinc-500">
                      <span>{card.source}</span>
                      <span>&middot;</span>
                      <span>{card.timeAgo}</span>
                    </div>
                  </Link>
                  <button
                    onClick={(e) => {
                      e.preventDefault();
                      removeSaved(card.id);
                    }}
                    className="absolute top-4 right-4 p-1.5 rounded-full bg-zinc-800/80 hover:bg-zinc-700 text-zinc-500 hover:text-white opacity-0 group-hover:opacity-100 transition-all cursor-pointer"
                  >
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                      <path d="M18 6L6 18M6 6l12 12" />
                    </svg>
                  </button>
                </div>
              );
            })}
          </div>
        )}
      </div>

      <BottomNav />
    </div>
  );
}
