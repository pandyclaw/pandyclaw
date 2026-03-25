import type { GenerateOptions } from "../types";
import { generate as edgeGenerate } from "../engines/edge-tts";

/**
 * Server-side function: text → MP3 file.
 * CLI-friendly for batch audio generation (YouTube, podcasts, offline use).
 *
 * @example
 * ```ts
 * import { generate } from "@pandyclaw/voice";
 *
 * // Single file
 * await generate("Hello world", "en-US-AriaNeural", "./hello.mp3");
 *
 * // Batch
 * const scripts = ["Intro text", "Chapter 1", "Outro"];
 * for (const [i, text] of scripts.entries()) {
 *   await generate(text, "en-US-GuyNeural", `./part-${i}.mp3`);
 * }
 * ```
 */
export async function generate(
  text: string,
  voice: string = "en-US-AriaNeural",
  outputPath: string,
  rate: number = 1.0,
): Promise<string> {
  const options: GenerateOptions = { text, voice, rate, outputPath };
  return edgeGenerate(options);
}
