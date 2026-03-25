"use client";

import { useParams, useRouter } from "next/navigation";
import { useEffect, useState } from "react";
import Link from "next/link";
import BottomNav from "@/app/components/bottom-nav";
import VisualRenderer from "@/app/components/visuals/VisualRenderer";
import AudioPlayer from "@/app/components/AudioPlayer";
import {
  getCardById,
  CATEGORY_COLORS,
  getSentimentBadge,
  type NewsCard,
} from "@/app/lib/data";

export default function ArticlePage() {
  const params = useParams();
  const router = useRouter();
  const [card, setCard] = useState<NewsCard | null>(null);
  const [relatedCards, setRelatedCards] = useState<NewsCard[]>([]);
  const [shared, setShared] = useState(false);

  useEffect(() => {
    const id = Number(params.id);
    const found = getCardById(id);
    if (!found) {
      router.push("/feed");
      return;
    }
    setCard(found);
    setRelatedCards(
      found.relatedIds.map((rid) => getCardById(rid)).filter(Boolean) as NewsCard[]
    );
  }, [params.id, router]);

  if (!card) return null;

  const colors = CATEGORY_COLORS[card.topicId];
  const sentiment = getSentimentBadge(card.sentiment);

  async function handleShare() {
    if (!card) return;
    try {
      if (navigator.share) {
        await navigator.share({
          title: card.headline,
          text: card.summary,
        });
      } else {
        await navigator.clipboard.writeText(card.headline + "\n\n" + card.summary);
        setShared(true);
        setTimeout(() => setShared(false), 2000);
      }
    } catch {
      // User cancelled share
    }
  }

  function handleSave() {
    if (!card) return;
    const savedRaw = localStorage.getItem("pulse-saved") || "[]";
    const saved = JSON.parse(savedRaw) as number[];
    if (!saved.includes(card.id)) {
      saved.push(card.id);
      localStorage.setItem("pulse-saved", JSON.stringify(saved));
    }
    router.push("/feed");
  }

  return (
    <div className="min-h-screen flex flex-col pb-20">
      {/* Header */}
      <div className="sticky top-0 z-40 bg-zinc-950/90 backdrop-blur-xl border-b border-zinc-800/40">
        <div className="flex items-center justify-between px-4 py-3 max-w-2xl mx-auto">
          <button
            onClick={() => router.back()}
            className="flex items-center gap-1.5 text-zinc-400 hover:text-white transition-colors cursor-pointer"
          >
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
              <path d="M15 18l-6-6 6-6" />
            </svg>
            <span className="text-sm">Back</span>
          </button>
          <div className="flex items-center gap-3">
            <button
              onClick={handleShare}
              className="p-2 rounded-full hover:bg-zinc-800 text-zinc-400 hover:text-white transition-all cursor-pointer"
            >
              {shared ? (
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" className="text-emerald-400">
                  <path d="M20 6L9 17l-5-5" />
                </svg>
              ) : (
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                  <path d="M4 12v8a2 2 0 002 2h12a2 2 0 002-2v-8" />
                  <polyline points="16 6 12 2 8 6" />
                  <line x1="12" y1="2" x2="12" y2="15" />
                </svg>
              )}
            </button>
            <button
              onClick={handleSave}
              className="p-2 rounded-full hover:bg-zinc-800 text-zinc-400 hover:text-white transition-all cursor-pointer"
            >
              <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
                <path d="M19 21l-7-5-7 5V5a2 2 0 012-2h10a2 2 0 012 2z" />
              </svg>
            </button>
          </div>
        </div>
      </div>

      {/* Hero visual */}
      <div className="relative w-full overflow-hidden" style={{ minHeight: card.visual ? undefined : "14rem" }}>
        {card.visual ? (
          <div className="w-full bg-zinc-950 border-b border-zinc-800/30">
            <div className="max-w-2xl mx-auto">
              <VisualRenderer visual={card.visual} interactive />
            </div>
          </div>
        ) : (
          <>
            <div className={`absolute inset-0 bg-gradient-to-br ${colors?.gradient || "from-zinc-800"} to-zinc-900`} />
            <div className="absolute inset-0 bg-gradient-to-b from-transparent via-transparent to-zinc-950" />
          </>
        )}
      </div>

      {/* Article */}
      <article className="max-w-2xl mx-auto w-full px-5 pt-6 pb-8 animate-fade-in-up -mt-8 relative z-10">
        {/* Category + sentiment */}
        <div className="flex items-center gap-2 mb-5">
          <span className={`text-xs font-semibold px-3.5 py-1.5 rounded-full border ${colors?.badge || "bg-zinc-800 text-zinc-400"}`}>
            {card.category}
          </span>
          {sentiment && (
            <span className={`text-xs font-medium px-3 py-1.5 rounded-full border ${sentiment.className}`}>
              {sentiment.label}
            </span>
          )}
        </div>

        {/* Headline */}
        <h1 className="text-2xl sm:text-3xl font-bold leading-snug mb-4">
          {card.headline}
        </h1>

        {/* Meta */}
        <div className="flex items-center gap-2 text-xs text-zinc-500 mb-8">
          <span className="text-zinc-400">{card.source}</span>
          <span>&middot;</span>
          <span>{card.timeAgo}</span>
        </div>

        {/* Summary highlight */}
        <div className={`border-l-2 ${colors?.badge.split(" ")[1] || "border-zinc-700"} pl-4 mb-8`}>
          <p className="text-zinc-300 text-base leading-relaxed italic">
            {card.summary}
          </p>
        </div>

        {/* Full article */}
        <div className="text-zinc-300 text-base leading-relaxed mb-10 space-y-4">
          {card.fullArticle.split(". ").reduce((paragraphs: string[], sentence, i, arr) => {
            const pIdx = Math.floor(i / Math.ceil(arr.length / 3));
            if (!paragraphs[pIdx]) paragraphs[pIdx] = "";
            paragraphs[pIdx] += sentence + (i < arr.length - 1 ? ". " : "");
            return paragraphs;
          }, []).map((p, i) => (
            <p key={i}>{p}</p>
          ))}
        </div>

        {/* Why it matters */}
        <div className={`rounded-2xl border border-zinc-800 bg-gradient-to-br ${colors?.gradient || "from-zinc-800/50"} to-zinc-900 p-6 mb-10`}>
          <h3 className="text-sm font-semibold uppercase tracking-wider text-zinc-400 mb-3">Why it matters</h3>
          <p className="text-zinc-200 leading-relaxed">{card.whyItMatters}</p>
        </div>

        {/* Related cards */}
        {relatedCards.length > 0 && (
          <div className="mb-8">
            <h3 className="text-sm font-semibold uppercase tracking-wider text-zinc-500 mb-4">Related</h3>
            <div className="space-y-3">
              {relatedCards.map((rc) => {
                const rcColors = CATEGORY_COLORS[rc.topicId];
                return (
                  <Link
                    key={rc.id}
                    href={`/feed/${rc.id}`}
                    className="block p-4 rounded-xl border border-zinc-800 bg-zinc-900/50 hover:bg-zinc-800/50 hover:border-zinc-700 transition-all"
                  >
                    <span className={`text-[10px] font-semibold px-2 py-0.5 rounded-full ${rcColors?.badge || "bg-zinc-800 text-zinc-400"}`}>
                      {rc.category}
                    </span>
                    <h4 className="text-sm font-medium mt-2 line-clamp-2">{rc.headline}</h4>
                    <p className="text-xs text-zinc-500 mt-1">{rc.source} &middot; {rc.timeAgo}</p>
                  </Link>
                );
              })}
            </div>
          </div>
        )}

        {/* Back to feed */}
        <div className="text-center pt-4">
          <button
            onClick={() => router.push("/feed")}
            className="text-sm text-zinc-400 hover:text-white transition-colors cursor-pointer"
          >
            &larr; Back to feed
          </button>
        </div>
      </article>

      {/* TTS Audio Player */}
      <AudioPlayer text={card.fullArticle} />

      <BottomNav />
    </div>
  );
}
