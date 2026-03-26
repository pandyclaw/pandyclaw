import { execSync } from 'child_process';
import * as fs from 'fs';
import * as path from 'path';

const EDGE_TTS = 'python3 -m edge_tts';

export const VOICES: Record<string, string> = {
  narrator_male: 'en-US-GuyNeural', narrator_female: 'en-US-JennyNeural',
  dramatic_male: 'en-US-DavisNeural', dramatic_female: 'en-US-AriaNeural',
  news_male: 'en-US-ChristopherNeural', news_female: 'en-US-SaraNeural',
};

export interface AudioSegment { id: string; text: string; voice: string; path: string; durationSec: number }

export async function generateVoice(id: string, text: string, voice: string, outputDir: string): Promise<AudioSegment> {
  const dir = path.join(outputDir, 'audio');
  fs.mkdirSync(dir, { recursive: true });
  const outPath = path.join(dir, id + '.mp3');
  const clean = text.replace(/"/g, '\\"').replace(/\n/g, ' ').slice(0, 2000);
  try {
    execSync(EDGE_TTS + ' --voice "' + voice + '" --text "' + clean + '" --write-media "' + outPath + '"', { timeout: 30000, stdio: 'pipe' });
    return { id, text, voice, path: outPath, durationSec: Math.max(3, Math.ceil(clean.length / 750 * 60)) };
  } catch { return { id, text, voice, path: '', durationSec: Math.ceil(clean.length / 15) }; }
}

export async function generateVoiceBatch(segments: { id: string; text: string; voice: string }[], outputDir: string): Promise<AudioSegment[]> {
  const results: AudioSegment[] = [];
  for (const s of segments) { results.push(await generateVoice(s.id, s.text, s.voice, outputDir)); console.log('  voice: ' + s.id); }
  return results;
}
