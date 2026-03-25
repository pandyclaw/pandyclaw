"use client";

import { useState, useEffect, useRef } from "react";

type Tone = "professional" | "friendly" | "casual" | "empathetic";

const sampleReviews = [
  {
    text: "The food was amazing and our server Maria was incredibly attentive. Best Italian place in town! Will definitely be coming back with friends.",
    rating: 5,
    label: "5-star positive",
  },
  {
    text: "Waited 45 minutes for a table even though we had a reservation. Food was okay but nothing special for the price. Disappointed.",
    rating: 2,
    label: "2-star negative",
  },
  {
    text: "Decent experience overall. The pasta was good but the dessert was just average. Nice ambiance though.",
    rating: 3,
    label: "3-star neutral",
  },
  {
    text: "Absolutely terrible. The steak was overcooked, the waiter was rude, and they got our order wrong twice. Never coming back.",
    rating: 1,
    label: "1-star angry",
  },
];

const toneDescriptions: Record<Tone, string> = {
  professional: "Polished & business-appropriate",
  friendly: "Warm & personable",
  casual: "Relaxed & conversational",
  empathetic: "Understanding & caring",
};

function TypingAnimation({ text, onComplete }: { text: string; onComplete: () => void }) {
  const [displayed, setDisplayed] = useState("");
  const idx = useRef(0);

  useEffect(() => {
    idx.current = 0;
    setDisplayed("");
    const interval = setInterval(() => {
      if (idx.current < text.length) {
        setDisplayed(text.slice(0, idx.current + 1));
        idx.current++;
      } else {
        clearInterval(interval);
        onComplete();
      }
    }, 12);
    return () => clearInterval(interval);
  }, [text, onComplete]);

  return (
    <>
      {displayed}
      {displayed.length < text.length && (
        <span className="inline-block w-0.5 h-4 bg-emerald-400 animate-pulse ml-0.5 align-text-bottom" />
      )}
    </>
  );
}

function StarRatingContext({ rating }: { rating: number }) {
  const contexts: Record<number, { label: string; color: string }> = {
    1: { label: "Damage Control", color: "text-red-400" },
    2: { label: "Damage Control", color: "text-orange-400" },
    3: { label: "Balanced Response", color: "text-yellow-400" },
    4: { label: "Appreciation", color: "text-emerald-400" },
    5: { label: "Celebration", color: "text-emerald-400" },
  };
  const ctx = contexts[rating];
  return (
    <span className={`text-xs font-medium ${ctx.color}`}>
      AI Mode: {ctx.label}
    </span>
  );
}

export default function DemoPage() {
  const [reviewText, setReviewText] = useState("");
  const [rating, setRating] = useState(5);
  const [businessName, setBusinessName] = useState("");
  const [tone, setTone] = useState<Tone>("professional");
  const [response, setResponse] = useState("");
  const [loading, setLoading] = useState(false);
  const [copied, setCopied] = useState(false);
  const [error, setError] = useState("");
  const [isTyping, setIsTyping] = useState(false);
  const [showComparison, setShowComparison] = useState(false);

  async function handleGenerate() {
    if (!reviewText.trim() || !businessName.trim()) {
      setError("Please enter both a review and your business name.");
      return;
    }

    setError("");
    setLoading(true);
    setResponse("");
    setCopied(false);
    setShowComparison(false);

    try {
      const res = await fetch("/api/generate-response", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          review_text: reviewText,
          rating,
          business_name: businessName,
          tone,
        }),
      });

      const data = await res.json();

      if (!res.ok) {
        setError(data.error || "Something went wrong.");
        return;
      }

      setIsTyping(true);
      setResponse(data.response);
    } catch {
      setError("Failed to generate response. Please try again.");
    } finally {
      setLoading(false);
    }
  }

  function handleCopy() {
    navigator.clipboard.writeText(response);
    setCopied(true);
    setTimeout(() => setCopied(false), 2000);
  }

  function loadSample(idx: number) {
    const sample = sampleReviews[idx];
    setReviewText(sample.text);
    setRating(sample.rating);
    if (!businessName) setBusinessName("Mario's Italian Kitchen");
    setResponse("");
    setError("");
    setIsTyping(false);
    setShowComparison(false);
  }

  const genericResponse =
    rating >= 4
      ? "Thank you for your review."
      : rating === 3
        ? "Thanks for the feedback."
        : "We're sorry about your experience.";

  return (
    <div className="min-h-screen bg-zinc-950 text-white">
      {/* Nav */}
      <nav className="flex items-center justify-between px-8 py-6 max-w-6xl mx-auto">
        <a href="/" className="text-xl font-bold tracking-tight hover:text-emerald-400 transition">
          ReviewBot
        </a>
        <div className="flex items-center gap-4">
          <a href="/dashboard" className="text-sm text-zinc-400 hover:text-white transition">
            Dashboard
          </a>
          <a
            href="/#pricing"
            className="rounded-full bg-emerald-500 px-5 py-2 text-sm font-semibold text-black transition hover:bg-emerald-400"
          >
            Start Free
          </a>
        </div>
      </nav>

      <div className="max-w-5xl mx-auto px-6 py-12">
        <div className="text-center mb-12">
          <h1 className="text-4xl sm:text-5xl font-extrabold tracking-tight">
            Try ReviewBot Now
          </h1>
          <p className="mt-4 text-lg text-zinc-400">
            Paste a real review, pick your tone, and see the magic. No signup needed.
          </p>
        </div>

        {/* Sample reviews */}
        <div className="mb-8">
          <p className="text-sm text-zinc-500 mb-3">Try a sample review:</p>
          <div className="flex flex-wrap gap-2">
            {sampleReviews.map((sample, i) => (
              <button
                key={sample.label}
                onClick={() => loadSample(i)}
                className="rounded-full border border-zinc-700 px-4 py-1.5 text-sm text-zinc-300 transition hover:border-emerald-500 hover:text-emerald-400"
              >
                {sample.label}
              </button>
            ))}
          </div>
        </div>

        <div className="grid gap-8 lg:grid-cols-2">
          {/* Input side */}
          <div className="space-y-5">
            <div>
              <label className="block text-sm font-medium text-zinc-300 mb-2">
                Business Name
              </label>
              <input
                type="text"
                value={businessName}
                onChange={(e) => setBusinessName(e.target.value)}
                placeholder="e.g. Mario's Italian Kitchen"
                maxLength={100}
                className="w-full rounded-xl border border-zinc-700 bg-zinc-900 px-4 py-3 text-sm text-white placeholder:text-zinc-500 focus:border-emerald-500 focus:outline-none focus:ring-1 focus:ring-emerald-500"
              />
            </div>

            <div>
              <label className="block text-sm font-medium text-zinc-300 mb-2">
                Customer Review
              </label>
              <textarea
                value={reviewText}
                onChange={(e) => setReviewText(e.target.value)}
                placeholder="Paste a customer review here..."
                rows={5}
                maxLength={2000}
                className="w-full rounded-xl border border-zinc-700 bg-zinc-900 px-4 py-3 text-sm text-white placeholder:text-zinc-500 focus:border-emerald-500 focus:outline-none focus:ring-1 focus:ring-emerald-500 resize-none"
              />
              <p className="mt-1 text-xs text-zinc-600">{reviewText.length}/2000</p>
            </div>

            <div className="flex gap-6">
              {/* Rating */}
              <div>
                <label className="block text-sm font-medium text-zinc-300 mb-2">Rating</label>
                <div className="flex gap-1">
                  {[1, 2, 3, 4, 5].map((star) => (
                    <button
                      key={star}
                      onClick={() => setRating(star)}
                      className={`text-2xl transition ${
                        star <= rating ? "text-yellow-400" : "text-zinc-700"
                      } hover:text-yellow-300`}
                    >
                      ★
                    </button>
                  ))}
                </div>
                <div className="mt-1">
                  <StarRatingContext rating={rating} />
                </div>
              </div>

              {/* Tone */}
              <div className="flex-1">
                <label className="block text-sm font-medium text-zinc-300 mb-2">Tone</label>
                <div className="flex flex-wrap gap-2">
                  {(["professional", "friendly", "casual", "empathetic"] as const).map((t) => (
                    <button
                      key={t}
                      onClick={() => setTone(t)}
                      className={`rounded-full px-3 py-1.5 text-xs font-medium transition ${
                        tone === t
                          ? "bg-emerald-500 text-black"
                          : "border border-zinc-700 text-zinc-400 hover:border-zinc-500"
                      }`}
                      title={toneDescriptions[t]}
                    >
                      {t.charAt(0).toUpperCase() + t.slice(1)}
                    </button>
                  ))}
                </div>
              </div>
            </div>

            {error && <p className="text-sm text-red-400">{error}</p>}

            <button
              onClick={handleGenerate}
              disabled={loading}
              className="w-full rounded-full bg-emerald-500 py-3.5 text-sm font-semibold text-black transition hover:bg-emerald-400 disabled:opacity-50 disabled:cursor-not-allowed"
            >
              {loading ? "Generating..." : "Generate Response"}
            </button>
          </div>

          {/* Output side */}
          <div>
            <label className="block text-sm font-medium text-zinc-300 mb-2">
              AI-Generated Response
            </label>
            <div
              className={`rounded-xl border bg-zinc-900 px-5 py-4 min-h-[220px] text-sm leading-relaxed ${
                response ? "border-emerald-500/40 text-zinc-200" : "border-zinc-700 text-zinc-500"
              }`}
            >
              {loading ? (
                <div className="flex items-center gap-2 text-zinc-400">
                  <svg className="w-4 h-4 animate-spin" viewBox="0 0 24 24" fill="none">
                    <circle cx="12" cy="12" r="10" stroke="currentColor" strokeWidth="3" className="opacity-25" />
                    <path d="M4 12a8 8 0 018-8" stroke="currentColor" strokeWidth="3" strokeLinecap="round" className="opacity-75" />
                  </svg>
                  Crafting the perfect response...
                </div>
              ) : response ? (
                isTyping ? (
                  <TypingAnimation
                    text={response}
                    onComplete={() => setIsTyping(false)}
                  />
                ) : (
                  response
                )
              ) : (
                "Your AI-generated response will appear here..."
              )}
            </div>

            {response && !isTyping && (
              <div className="mt-3 flex items-center gap-3">
                <button
                  onClick={handleCopy}
                  className="flex items-center gap-2 rounded-full border border-zinc-700 px-4 py-2 text-sm text-zinc-300 transition hover:border-emerald-500 hover:text-emerald-400"
                >
                  {copied ? (
                    <>
                      <svg className="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" strokeWidth={2}>
                        <path strokeLinecap="round" strokeLinejoin="round" d="M5 13l4 4L19 7" />
                      </svg>
                      Copied!
                    </>
                  ) : (
                    <>
                      <svg className="w-4 h-4" fill="none" viewBox="0 0 24 24" stroke="currentColor" strokeWidth={2}>
                        <path strokeLinecap="round" strokeLinejoin="round" d="M8 16H6a2 2 0 01-2-2V6a2 2 0 012-2h8a2 2 0 012 2v2m-6 12h8a2 2 0 002-2v-8a2 2 0 00-2-2h-8a2 2 0 00-2 2v8a2 2 0 002 2z" />
                      </svg>
                      Copy
                    </>
                  )}
                </button>
                <button
                  onClick={() => setShowComparison(!showComparison)}
                  className="flex items-center gap-2 rounded-full border border-zinc-700 px-4 py-2 text-sm text-zinc-300 transition hover:border-emerald-500 hover:text-emerald-400"
                >
                  {showComparison ? "Hide" : "Show"} Comparison
                </button>
              </div>
            )}

            {/* Before/After comparison */}
            {showComparison && response && (
              <div className="mt-4 grid gap-3">
                <div className="rounded-xl border border-red-500/20 bg-red-500/5 p-4">
                  <p className="text-xs font-semibold text-red-400 mb-2">Without ReviewBot</p>
                  <p className="text-sm text-zinc-400 italic">&ldquo;{genericResponse}&rdquo;</p>
                </div>
                <div className="rounded-xl border border-emerald-500/20 bg-emerald-500/5 p-4">
                  <p className="text-xs font-semibold text-emerald-400 mb-2">With ReviewBot</p>
                  <p className="text-sm text-zinc-200">&ldquo;{response}&rdquo;</p>
                </div>
              </div>
            )}
          </div>
        </div>

        {/* CTA */}
        <div className="mt-16 text-center rounded-2xl border border-zinc-800 bg-zinc-900 p-10">
          <h2 className="text-2xl font-bold">Ready to automate this?</h2>
          <p className="mt-3 text-zinc-400">
            Connect your Google & Yelp accounts. ReviewBot responds to every review automatically.
          </p>
          <a
            href="/#pricing"
            className="mt-6 inline-flex items-center rounded-full bg-emerald-500 px-8 py-3.5 text-sm font-semibold text-black transition hover:bg-emerald-400"
          >
            Start Free — No Credit Card
          </a>
        </div>
      </div>
    </div>
  );
}
