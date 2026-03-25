import type { GenerateOptions } from "../types";

/**
 * Generate an MP3 file from text using Edge TTS (server-side only).
 * Uses the edge-tts npm package which communicates with Microsoft Edge's TTS service.
 *
 * @example
 * ```ts
 * await generate({
 *   text: "Hello world",
 *   voice: "en-US-AriaNeural",
 *   outputPath: "./output.mp3",
 * });
 * ```
 */
export async function generate(options: GenerateOptions): Promise<string> {
  const { text, voice = "en-US-AriaNeural", rate = 1.0, outputPath } = options;

  // Dynamic import to keep this server-only
  const EdgeTTS = await import("edge-tts");

  const tts = new EdgeTTS.default();

  // Convert rate multiplier to Edge TTS percentage format
  const ratePercent = Math.round((rate - 1) * 100);
  const rateStr = ratePercent >= 0 ? `+${ratePercent}%` : `${ratePercent}%`;

  await tts.synthesize(text, voice, {
    rate: rateStr,
    outputFile: outputPath,
  });

  return outputPath;
}

/**
 * Generate speech and return as a Buffer (server-side, useful for streaming).
 */
export async function generateBuffer(
  text: string,
  voice: string = "en-US-AriaNeural",
  rate: number = 1.0,
): Promise<Buffer> {
  const { readFileSync, unlinkSync } = await import("fs");
  const { join } = await import("path");
  const { tmpdir } = await import("os");

  const tmpPath = join(tmpdir(), `pandyclaw-tts-${Date.now()}.mp3`);

  await generate({ text, voice, rate, outputPath: tmpPath });

  const buffer = readFileSync(tmpPath);
  unlinkSync(tmpPath);

  return buffer;
}
