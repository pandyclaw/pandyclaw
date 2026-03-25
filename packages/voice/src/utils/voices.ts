import type { Voice } from "../types";

/** Curated list of high-quality Edge TTS voices */
export const EDGE_VOICES: Voice[] = [
  { id: "en-US-AriaNeural", name: "Aria", language: "en-US", gender: "female", engine: "edge-tts" },
  { id: "en-US-GuyNeural", name: "Guy", language: "en-US", gender: "male", engine: "edge-tts" },
  { id: "en-US-JennyNeural", name: "Jenny", language: "en-US", gender: "female", engine: "edge-tts" },
  { id: "en-US-DavisNeural", name: "Davis", language: "en-US", gender: "male", engine: "edge-tts" },
  { id: "en-US-AmberNeural", name: "Amber", language: "en-US", gender: "female", engine: "edge-tts" },
  { id: "en-US-AndrewNeural", name: "Andrew", language: "en-US", gender: "male", engine: "edge-tts" },
  { id: "en-US-EmmaNeural", name: "Emma", language: "en-US", gender: "female", engine: "edge-tts" },
  { id: "en-US-BrianNeural", name: "Brian", language: "en-US", gender: "male", engine: "edge-tts" },
  { id: "en-GB-SoniaNeural", name: "Sonia", language: "en-GB", gender: "female", engine: "edge-tts" },
  { id: "en-GB-RyanNeural", name: "Ryan", language: "en-GB", gender: "male", engine: "edge-tts" },
  { id: "en-AU-NatashaNeural", name: "Natasha", language: "en-AU", gender: "female", engine: "edge-tts" },
  { id: "en-AU-WilliamNeural", name: "William", language: "en-AU", gender: "male", engine: "edge-tts" },
];

/** Default voice per engine */
export const DEFAULT_VOICE = {
  browser: "default",
  "edge-tts": "en-US-AriaNeural",
} as const;

/** Get voices filtered by engine */
export function getVoices(engine: "browser" | "edge-tts"): Voice[] {
  if (engine === "edge-tts") return EDGE_VOICES;

  // Browser voices are dynamic — return empty; use getBrowserVoices() at runtime
  return [];
}

/** Get available browser voices (must be called in browser context) */
export function getBrowserVoices(): Voice[] {
  if (typeof window === "undefined" || !window.speechSynthesis) return [];

  return window.speechSynthesis.getVoices().map((v) => ({
    id: v.voiceURI,
    name: v.name,
    language: v.lang,
    gender: "neutral" as const,
    engine: "browser" as const,
  }));
}
