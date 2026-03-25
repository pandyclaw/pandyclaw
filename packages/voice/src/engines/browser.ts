import type { TTSConfig } from "../types";

let currentUtterance: SpeechSynthesisUtterance | null = null;

/**
 * Speak text using the Web Speech API (browser-only, zero cost).
 * Returns a promise that resolves when speech ends.
 */
export function speak(text: string, config: Partial<TTSConfig> = {}): Promise<void> {
  return new Promise((resolve, reject) => {
    if (typeof window === "undefined" || !window.speechSynthesis) {
      reject(new Error("Web Speech API not available"));
      return;
    }

    // Cancel any ongoing speech
    stop();

    const utterance = new SpeechSynthesisUtterance(text);
    currentUtterance = utterance;

    // Apply config
    utterance.rate = config.rate ?? 1;
    utterance.pitch = config.pitch ? 1 + config.pitch / 50 : 1;
    utterance.volume = config.volume ?? 1;

    // Set voice if specified
    if (config.voice && config.voice !== "default") {
      const voices = window.speechSynthesis.getVoices();
      const match = voices.find((v) => v.voiceURI === config.voice || v.name === config.voice);
      if (match) utterance.voice = match;
    }

    utterance.onend = () => {
      currentUtterance = null;
      resolve();
    };
    utterance.onerror = (e) => {
      currentUtterance = null;
      if (e.error === "canceled" || e.error === "interrupted") {
        resolve();
      } else {
        reject(new Error(`Speech error: ${e.error}`));
      }
    };

    window.speechSynthesis.speak(utterance);
  });
}

/** Stop any ongoing speech */
export function stop(): void {
  if (typeof window === "undefined") return;
  window.speechSynthesis.cancel();
  currentUtterance = null;
}

/** Check if currently speaking */
export function isSpeaking(): boolean {
  if (typeof window === "undefined") return false;
  return window.speechSynthesis.speaking;
}

/** Pause speech */
export function pause(): void {
  if (typeof window === "undefined") return;
  window.speechSynthesis.pause();
}

/** Resume speech */
export function resume(): void {
  if (typeof window === "undefined") return;
  window.speechSynthesis.resume();
}
