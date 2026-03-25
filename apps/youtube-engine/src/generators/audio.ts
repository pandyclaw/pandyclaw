/**
 * Audio generator — edge-tts for TTS, ElevenLabs stub for future.
 */
import { execSync } from 'child_process';
import * as fs from 'fs';
import * as path from 'path';
import { ScriptSection, AudioFile } from '../types';
import { EDGE_TTS_CMD, DEFAULT_VOICE } from '../config';

export async function generateAudio(
  sections: ScriptSection[],
  outputDir: string,
  voice: string = DEFAULT_VOICE,
): Promise<AudioFile[]> {
  const audioDir = path.join(outputDir, 'audio');
  fs.mkdirSync(audioDir, { recursive: true });
  const files: AudioFile[] = [];

  for (const sec of sections) {
    const outPath = path.join(audioDir, `${sec.id}.mp3`);
    const text = sec.content.replace(/"/g, '\\"').replace(/\n/g, ' ');

    try {
      execSync(
        `${EDGE_TTS_CMD} --voice "${voice}" --text "${text}" --write-media "${outPath}"`,
        { timeout: 30_000, stdio: 'pipe' }
      );
      const stat = fs.statSync(outPath);
      // Rough duration estimate: ~150 words/min, 5 chars/word avg
      const estDuration = Math.max(sec.duration_estimate_sec, Math.ceil(text.length / 5 / 150 * 60));
      files.push({ section_id: sec.id, path: outPath, duration_sec: estDuration });
      console.log(`  audio: ${sec.id} (${(stat.size / 1024).toFixed(0)}K)`);
    } catch (err) {
      console.error(`  audio FAILED: ${sec.id} — ${(err as Error).message.slice(0, 100)}`);
      files.push({ section_id: sec.id, path: '', duration_sec: sec.duration_estimate_sec });
    }
  }

  return files;
}

// ElevenLabs stub
export async function generateAudioElevenLabs(
  _sections: ScriptSection[],
  _outputDir: string,
  _voiceId?: string,
): Promise<AudioFile[]> {
  throw new Error('ElevenLabs integration not implemented yet. Set ELEVENLABS_API_KEY when ready.');
}
