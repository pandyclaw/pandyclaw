import * as fs from 'fs';
import * as path from 'path';
import * as os from 'os';

export function getAnthropicKey(): string {
  if (process.env['ANTHROPIC_API_KEY']) return process.env['ANTHROPIC_API_KEY'];
  try {
    const s = JSON.parse(fs.readFileSync(path.join(os.homedir(), '.openclaw', 'secrets.json'), 'utf-8'));
    return s?.anthropic?.token ?? s?.anthropic?.api_key ?? s?.api?.ANTHROPIC_API ?? '';
  } catch { return ''; }
}

export const OUTPUT_DIR = path.join(process.cwd(), 'output');
export const EDGE_TTS_CMD = 'python3 -m edge_tts';
export const DEFAULT_VOICE = 'en-US-GuyNeural';
