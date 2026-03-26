import * as fs from 'fs';
import * as path from 'path';
import * as os from 'os';

export function getAnthropicKey(): string {
  if (process.env['ANTHROPIC_API_KEY']) return process.env['ANTHROPIC_API_KEY'];
  try {
    const s = JSON.parse(fs.readFileSync(path.join(os.homedir(), '.openclaw', 'secrets.json'), 'utf-8'));
    return s?.anthropic?.token ?? s?.anthropic?.api_key ?? '';
  } catch { return ''; }
}

export const EDGE_TTS = 'python3 -m edge_tts';
export const FFMPEG = '/opt/homebrew/bin/ffmpeg';
export const CONVERT = '/opt/homebrew/bin/convert';
export const OUTPUT_DIR = path.join(process.cwd(), 'outputs');
export const ASSETS_DIR = path.join(process.cwd(), 'assets');
