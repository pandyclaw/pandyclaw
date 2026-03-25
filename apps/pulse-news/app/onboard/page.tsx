"use client";

import { useState } from "react";
import { useRouter } from "next/navigation";
import { TOPICS } from "@/app/lib/data";

export default function OnboardPage() {
  const [selected, setSelected] = useState<Set<string>>(new Set());
  const router = useRouter();

  function toggle(id: string) {
    setSelected((prev) => {
      const next = new Set(prev);
      if (next.has(id)) next.delete(id);
      else next.add(id);
      return next;
    });
  }

  function handleStart() {
    if (selected.size < 2) return;
    localStorage.setItem("pulse-topics", JSON.stringify([...selected]));
    localStorage.setItem("pulse-onboarded", "true");
    router.push("/feed");
  }

  return (
    <div className="min-h-screen flex flex-col items-center justify-center px-5 py-12">
      {/* Logo */}
      <div className="flex items-center gap-2.5 mb-10 animate-fade-in-up">
        <div className="w-3 h-3 rounded-full bg-red-500 animate-pulse-glow" />
        <span className="text-2xl font-bold tracking-tight">Pulse</span>
      </div>

      {/* Heading */}
      <div className="text-center mb-10 animate-fade-in-up delay-100">
        <h1 className="text-3xl sm:text-4xl font-bold mb-3">What interests you?</h1>
        <p className="text-zinc-400 text-base">Pick at least 2 topics to personalize your feed.</p>
      </div>

      {/* Topic grid */}
      <div className="grid grid-cols-2 gap-3 w-full max-w-md mb-10">
        {TOPICS.map((topic, i) => {
          const isSelected = selected.has(topic.id);
          return (
            <button
              key={topic.id}
              onClick={() => toggle(topic.id)}
              className={`relative flex flex-col items-center justify-center gap-2 p-5 rounded-2xl border-2 transition-all duration-200 cursor-pointer active:scale-95 animate-fade-in-up ${
                isSelected
                  ? `${topic.borderClass} ${topic.bgClass} shadow-lg`
                  : "border-zinc-800 bg-zinc-900/50 hover:border-zinc-700 hover:bg-zinc-900"
              }`}
              style={{ animationDelay: `${0.05 * i}s` }}
            >
              <span className="text-3xl">{topic.emoji}</span>
              <span className={`text-sm font-medium text-center leading-tight ${isSelected ? topic.textClass : "text-zinc-300"}`}>
                {topic.label}
              </span>
              {isSelected && (
                <div className="absolute top-2.5 right-2.5">
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.5" className={topic.textClass}>
                    <path d="M20 6L9 17l-5-5" />
                  </svg>
                </div>
              )}
            </button>
          );
        })}
      </div>

      {/* Start button */}
      <button
        onClick={handleStart}
        disabled={selected.size < 2}
        className={`w-full max-w-md py-4 rounded-2xl font-semibold text-lg transition-all duration-200 cursor-pointer ${
          selected.size >= 2
            ? "bg-red-500 hover:bg-red-600 text-white shadow-lg shadow-red-500/25 active:scale-[0.98]"
            : "bg-zinc-800 text-zinc-500 cursor-not-allowed"
        }`}
      >
        {selected.size < 2
          ? `Select ${2 - selected.size} more topic${2 - selected.size > 1 ? "s" : ""}`
          : "Start Reading \u2192"}
      </button>
    </div>
  );
}
