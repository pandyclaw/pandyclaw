"use client";

import { useState, useEffect, useCallback, useRef } from "react";

interface Props {
  text: string;
  compact?: boolean; // small icon button mode for cards
}

const SPEED_OPTIONS = [1, 1.5, 2];

export default function AudioPlayer({ text, compact = false }: Props) {
  const [isPlaying, setIsPlaying] = useState(false);
  const [progress, setProgress] = useState(0);
  const [speed, setSpeed] = useState(() => {
    if (typeof window === "undefined") return 1;
    const saved = localStorage.getItem("pulse-tts-speed");
    return saved ? Number(saved) : 1;
  });
  const utteranceRef = useRef<SpeechSynthesisUtterance | null>(null);
  const intervalRef = useRef<ReturnType<typeof setInterval> | null>(null);
  const startTimeRef = useRef(0);
  const estimatedDurationRef = useRef(0);

  // Estimate duration: ~150 words/min at 1x speed
  const wordCount = text.split(/\s+/).length;
  const baseDuration = (wordCount / 150) * 60; // seconds

  const stopSpeech = useCallback(() => {
    window.speechSynthesis.cancel();
    setIsPlaying(false);
    setProgress(0);
    if (intervalRef.current) {
      clearInterval(intervalRef.current);
      intervalRef.current = null;
    }
  }, []);

  // Cleanup on unmount
  useEffect(() => {
    return () => {
      window.speechSynthesis.cancel();
      if (intervalRef.current) clearInterval(intervalRef.current);
    };
  }, []);

  // Stop if text changes
  useEffect(() => {
    stopSpeech();
  }, [text, stopSpeech]);

  function startSpeech() {
    if (!("speechSynthesis" in window)) return;

    window.speechSynthesis.cancel();

    const utterance = new SpeechSynthesisUtterance(text);
    utterance.rate = speed;

    // Try to pick a good voice
    const voices = window.speechSynthesis.getVoices();
    const preferred = voices.find(
      (v) => v.lang.startsWith("en") && (v.name.includes("Samantha") || v.name.includes("Google") || v.name.includes("Natural"))
    );
    if (preferred) utterance.voice = preferred;

    utteranceRef.current = utterance;
    estimatedDurationRef.current = baseDuration / speed;
    startTimeRef.current = Date.now();

    // Track progress
    intervalRef.current = setInterval(() => {
      const elapsed = (Date.now() - startTimeRef.current) / 1000;
      const pct = Math.min(100, (elapsed / estimatedDurationRef.current) * 100);
      setProgress(pct);
    }, 200);

    utterance.onend = () => {
      setIsPlaying(false);
      setProgress(100);
      if (intervalRef.current) clearInterval(intervalRef.current);
      setTimeout(() => setProgress(0), 1000);
    };

    utterance.onerror = () => {
      setIsPlaying(false);
      setProgress(0);
      if (intervalRef.current) clearInterval(intervalRef.current);
    };

    window.speechSynthesis.speak(utterance);
    setIsPlaying(true);
  }

  function togglePlay() {
    if (isPlaying) {
      stopSpeech();
    } else {
      startSpeech();
    }
  }

  function cycleSpeed() {
    const idx = SPEED_OPTIONS.indexOf(speed);
    const next = SPEED_OPTIONS[(idx + 1) % SPEED_OPTIONS.length];
    setSpeed(next);
    localStorage.setItem("pulse-tts-speed", String(next));
    if (isPlaying) {
      stopSpeech();
    }
  }

  // Compact mode: just a small icon button
  if (compact) {
    return (
      <button
        onClick={(e) => {
          e.stopPropagation();
          e.preventDefault();
          togglePlay();
        }}
        onPointerDown={(e) => e.stopPropagation()}
        className={`w-8 h-8 rounded-full flex items-center justify-center transition-all cursor-pointer ${
          isPlaying
            ? "bg-white/20 text-white animate-pulse"
            : "bg-black/40 backdrop-blur-sm text-zinc-300 hover:bg-black/60 hover:text-white"
        }`}
        title={isPlaying ? "Stop listening" : "Listen to article"}
      >
        {isPlaying ? (
          <svg width="14" height="14" viewBox="0 0 24 24" fill="currentColor">
            <rect x="6" y="4" width="4" height="16" rx="1" />
            <rect x="14" y="4" width="4" height="16" rx="1" />
          </svg>
        ) : (
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2">
            <path d="M11 5L6 9H2v6h4l5 4V5z" />
            <path d="M15.54 8.46a5 5 0 010 7.07" />
            <path d="M19.07 4.93a10 10 0 010 14.14" />
          </svg>
        )}
      </button>
    );
  }

  // Full audio player bar
  return (
    <div className="fixed bottom-[72px] left-0 right-0 z-50 px-4 pb-2">
      <div className="max-w-2xl mx-auto bg-zinc-900/90 backdrop-blur-xl border border-zinc-700/50 rounded-2xl px-4 py-3 flex items-center gap-3 shadow-xl shadow-black/40">
        {/* Play/pause */}
        <button
          onClick={togglePlay}
          className="w-10 h-10 rounded-full bg-white/10 hover:bg-white/20 flex items-center justify-center text-white transition-all cursor-pointer shrink-0"
        >
          {isPlaying ? (
            <svg width="16" height="16" viewBox="0 0 24 24" fill="currentColor">
              <rect x="6" y="4" width="4" height="16" rx="1" />
              <rect x="14" y="4" width="4" height="16" rx="1" />
            </svg>
          ) : (
            <svg width="16" height="16" viewBox="0 0 24 24" fill="currentColor">
              <path d="M8 5v14l11-7z" />
            </svg>
          )}
        </button>

        {/* Progress bar */}
        <div className="flex-1 min-w-0">
          <div className="flex items-center justify-between mb-1">
            <span className="text-[10px] text-zinc-400">
              {isPlaying ? "Listening..." : "Listen to article"}
            </span>
            <span className="text-[10px] text-zinc-500">
              ~{Math.ceil(baseDuration / speed)}s
            </span>
          </div>
          <div className="w-full h-1 bg-zinc-700 rounded-full overflow-hidden">
            <div
              className="h-full bg-white/60 rounded-full transition-all duration-200"
              style={{ width: `${progress}%` }}
            />
          </div>
        </div>

        {/* Speed control */}
        <button
          onClick={cycleSpeed}
          className="text-[11px] font-bold text-zinc-400 hover:text-white bg-white/5 hover:bg-white/10 px-2.5 py-1.5 rounded-lg transition-all cursor-pointer shrink-0"
        >
          {speed}x
        </button>
      </div>
    </div>
  );
}
