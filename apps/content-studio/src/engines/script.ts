import * as fs from 'fs';
import * as path from 'path';
import * as os from 'os';

function getKey(): string {
  if (process.env['ANTHROPIC_API_KEY']) return process.env['ANTHROPIC_API_KEY'];
  try { const s = JSON.parse(fs.readFileSync(path.join(os.homedir(), '.openclaw', 'secrets.json'), 'utf-8')); return s?.anthropic?.token ?? ''; }
  catch { return ''; }
}

export interface ScriptSegment { id: string; type: string; character?: string; text: string; durationSec: number; visualNote?: string }

export async function generateScript(prompt: string): Promise<ScriptSegment[]> {
  const key = getKey();
  if (!key) { console.log('  script: no API key, using prompt as text'); return [{ id: 'seg1', type: 'narration', text: prompt, durationSec: 30 }]; }
  try {
    const res = await fetch('https://api.anthropic.com/v1/messages', { method: 'POST',
      headers: { 'Content-Type': 'application/json', 'x-api-key': key, 'anthropic-version': '2023-06-01' },
      body: JSON.stringify({ model: 'claude-sonnet-4-20250514', max_tokens: 2000, messages: [{ role: 'user', content: prompt + '\n\nReturn ONLY JSON array: [{"id":"seg1","type":"narration","text":"...","durationSec":10}]' }] }) });
    if (!res.ok) throw new Error('API ' + res.status);
    const d = await res.json() as { content?: { text?: string }[] };
    const t = d.content?.[0]?.text ?? '[]';
    const m = t.match(/\[[\s\S]*\]/);
    return m ? JSON.parse(m[0]) : [{ id: 'seg1', type: 'narration', text: prompt, durationSec: 30 }];
  } catch { return [{ id: 'seg1', type: 'narration', text: prompt, durationSec: 30 }]; }
}
