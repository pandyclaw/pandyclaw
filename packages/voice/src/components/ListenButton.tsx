"use client";

import { useState, useCallback, useRef } from "react";
import { speak, stop, isSpeaking } from "../engines/browser";
import type { ListenButtonProps } from "../types";

export default function ListenButton({
  text,
  audioUrl,
  voice,
  rate = 1,
  size = 32,
  className,
}: ListenButtonProps) {
  const [active, setActive] = useState(false);
  const audioRef = useRef<HTMLAudioElement | null>(null);

  const handleClick = useCallback(async () => {
    if (active) {
      // Stop
      if (audioUrl && audioRef.current) {
        audioRef.current.pause();
        audioRef.current.currentTime = 0;
      } else {
        stop();
      }
      setActive(false);
      return;
    }

    setActive(true);

    try {
      if (audioUrl) {
        // Play pre-generated audio
        if (!audioRef.current) {
          audioRef.current = new Audio(audioUrl);
        }
        audioRef.current.playbackRate = rate;
        audioRef.current.onended = () => setActive(false);
        await audioRef.current.play();
      } else if (text) {
        // Use browser TTS
        await speak(text, { voice, rate });
        setActive(false);
      }
    } catch {
      setActive(false);
    }
  }, [active, audioUrl, text, voice, rate]);

  return (
    <button
      onClick={handleClick}
      className={`inline-flex items-center justify-center rounded-full transition-colors ${
        active
          ? "bg-blue-500/20 text-blue-400"
          : "bg-zinc-800 text-zinc-400 hover:text-white hover:bg-zinc-700"
      } ${className || ""}`}
      style={{ width: size, height: size }}
      aria-label={active ? "Stop listening" : "Listen"}
    >
      {active ? (
        <svg width={size * 0.4} height={size * 0.4} viewBox="0 0 12 12" fill="currentColor">
          <rect x="1" y="1" width="10" height="10" rx="2" />
        </svg>
      ) : (
        <svg width={size * 0.45} height={size * 0.45} viewBox="0 0 16 16" fill="currentColor">
          <path d="M8 1a3 3 0 0 0-3 3v4a3 3 0 0 0 6 0V4a3 3 0 0 0-3-3zM3 8a1 1 0 0 0-2 0 7 7 0 0 0 6 6.93V16a1 1 0 1 0 2 0v-1.07A7 7 0 0 0 15 8a1 1 0 1 0-2 0 5 5 0 0 1-10 0z" />
        </svg>
      )}
    </button>
  );
}
