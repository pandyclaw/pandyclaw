"use client";

import { useState, useEffect } from "react";
import { useRouter } from "next/navigation";
import BottomNav from "@/app/components/bottom-nav";
import { TOPICS } from "@/app/lib/data";

export default function ProfilePage() {
  const router = useRouter();
  const [selectedTopics, setSelectedTopics] = useState<Set<string>>(new Set());
  const [email, setEmail] = useState("");
  const [emailSaved, setEmailSaved] = useState(false);
  const [mounted, setMounted] = useState(false);

  useEffect(() => {
    setMounted(true);
    const raw = localStorage.getItem("pulse-topics");
    if (raw) setSelectedTopics(new Set(JSON.parse(raw)));
    const savedEmail = localStorage.getItem("pulse-email") || "";
    setEmail(savedEmail);
  }, []);

  function toggleTopic(id: string) {
    setSelectedTopics((prev) => {
      const next = new Set(prev);
      if (next.has(id)) {
        if (next.size <= 2) return prev; // Keep minimum 2
        next.delete(id);
      } else {
        next.add(id);
      }
      localStorage.setItem("pulse-topics", JSON.stringify([...next]));
      return next;
    });
  }

  function handleEmailSave() {
    localStorage.setItem("pulse-email", email);
    setEmailSaved(true);
    setTimeout(() => setEmailSaved(false), 2000);
  }

  function handleReset() {
    localStorage.removeItem("pulse-onboarded");
    localStorage.removeItem("pulse-topics");
    localStorage.removeItem("pulse-saved");
    localStorage.removeItem("pulse-email");
    router.push("/onboard");
  }

  if (!mounted) return null;

  const savedCount = (() => {
    const raw = localStorage.getItem("pulse-saved") || "[]";
    return (JSON.parse(raw) as number[]).length;
  })();

  return (
    <div className="min-h-screen flex flex-col pb-20">
      {/* Header */}
      <div className="sticky top-0 z-40 bg-zinc-950/90 backdrop-blur-xl border-b border-zinc-800/40">
        <div className="px-5 py-4 max-w-2xl mx-auto">
          <h1 className="text-xl font-bold">Profile</h1>
        </div>
      </div>

      <div className="max-w-2xl mx-auto w-full px-5 py-6 space-y-8">
        {/* Stats */}
        <div className="grid grid-cols-2 gap-3 animate-fade-in-up">
          <div className="p-4 rounded-2xl border border-zinc-800 bg-zinc-900/50">
            <div className="text-2xl font-bold">{selectedTopics.size}</div>
            <div className="text-xs text-zinc-500 mt-0.5">Topics followed</div>
          </div>
          <div className="p-4 rounded-2xl border border-zinc-800 bg-zinc-900/50">
            <div className="text-2xl font-bold">{savedCount}</div>
            <div className="text-xs text-zinc-500 mt-0.5">Cards saved</div>
          </div>
        </div>

        {/* Topic Preferences */}
        <div className="animate-fade-in-up delay-100">
          <h2 className="text-sm font-semibold uppercase tracking-wider text-zinc-400 mb-4">Your Topics</h2>
          <div className="grid grid-cols-2 gap-2">
            {TOPICS.map((topic) => {
              const isSelected = selectedTopics.has(topic.id);
              return (
                <button
                  key={topic.id}
                  onClick={() => toggleTopic(topic.id)}
                  className={`flex items-center gap-2.5 p-3.5 rounded-xl border transition-all cursor-pointer active:scale-95 ${
                    isSelected
                      ? `${topic.borderClass} ${topic.bgClass}`
                      : "border-zinc-800 bg-zinc-900/30 hover:border-zinc-700"
                  }`}
                >
                  <span className="text-xl">{topic.emoji}</span>
                  <span className={`text-xs font-medium ${isSelected ? topic.textClass : "text-zinc-400"}`}>
                    {topic.label}
                  </span>
                </button>
              );
            })}
          </div>
          <p className="text-[10px] text-zinc-600 mt-2">Minimum 2 topics required. Changes apply to your next feed.</p>
        </div>

        {/* Email notifications */}
        <div className="animate-fade-in-up delay-200">
          <h2 className="text-sm font-semibold uppercase tracking-wider text-zinc-400 mb-4">Daily Digest</h2>
          <div className="flex gap-2">
            <input
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              placeholder="your@email.com"
              className="flex-1 bg-zinc-900 border border-zinc-800 rounded-xl px-4 py-3 text-sm text-white placeholder:text-zinc-600 focus:outline-none focus:border-zinc-600 transition-colors"
            />
            <button
              onClick={handleEmailSave}
              className={`px-5 rounded-xl font-medium text-sm transition-all cursor-pointer ${
                emailSaved
                  ? "bg-emerald-500/20 text-emerald-400 border border-emerald-500/30"
                  : "bg-red-500 hover:bg-red-600 text-white active:scale-95"
              }`}
            >
              {emailSaved ? "Saved!" : "Save"}
            </button>
          </div>
          <p className="text-[10px] text-zinc-600 mt-2">Get your personalized Pulse delivered every morning at 7 AM.</p>
        </div>

        {/* Danger zone */}
        <div className="pt-4 border-t border-zinc-800/50 animate-fade-in-up delay-300">
          <button
            onClick={handleReset}
            className="text-sm text-zinc-600 hover:text-red-400 transition-colors cursor-pointer"
          >
            Reset all preferences &amp; data
          </button>
        </div>
      </div>

      <BottomNav />
    </div>
  );
}
