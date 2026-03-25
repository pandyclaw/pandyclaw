/**
 * Script generator — Claude API powered YouTube script creation.
 */
import { VideoScript, ScriptSection, ChannelType } from '../types';
import { CHANNELS } from '../templates/channels';
import { getAnthropicKey } from '../config';

export async function generateScript(channel: ChannelType, topic: string): Promise<VideoScript> {
  const tpl = CHANNELS[channel];
  const key = getAnthropicKey();
  if (!key) throw new Error('ANTHROPIC_API_KEY not set');

  const prompt = `${tpl.prompt_prefix}

Topic: ${topic}
Target duration: ${tpl.target_duration_sec} seconds
Style: ${tpl.style}

Generate a YouTube video script with these sections:
1. HOOK (5-10 sec) — attention-grabbing opening line
2. INTRO (10-15 sec) — set up what the video covers
3. SECTION 1-3 (30-60 sec each) — main content points
4. STAT/QUOTE (10-15 sec) — one compelling data point or quote
5. CTA (10 sec) — subscribe/like call to action
6. OUTRO (5 sec) — sign-off

Return ONLY valid JSON with this schema:
{
  "title": "YouTube title (max 60 chars, click-worthy)",
  "sections": [
    {"id": "hook", "type": "hook", "title": "Hook", "content": "script text...", "duration_estimate_sec": 8, "visual_note": "what to show"},
    ...more sections
  ]
}`;

  const res = await fetch('https://api.anthropic.com/v1/messages', {
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'x-api-key': key,
      'anthropic-version': '2023-06-01',
    },
    body: JSON.stringify({
      model: 'claude-3-5-sonnet-20241022',
      max_tokens: 2000,
      messages: [{ role: 'user', content: prompt }],
    }),
  });

  if (!res.ok) throw new Error(`Claude API error: ${res.status} ${await res.text()}`);
  const data = await res.json() as { content?: { text?: string }[] };
  const text = data.content?.[0]?.text ?? '';

  // Extract JSON from response
  const jsonMatch = text.match(/\{[\s\S]*\}/);
  if (!jsonMatch) throw new Error('No JSON in Claude response');
  const parsed = JSON.parse(jsonMatch[0]) as { title: string; sections: ScriptSection[] };

  const totalDuration = parsed.sections.reduce((s, sec) => s + sec.duration_estimate_sec, 0);
  return {
    channel,
    topic,
    title: parsed.title,
    sections: parsed.sections,
    total_duration_sec: totalDuration,
  };
}

// CLI mode
if (require.main === module) {
  const args = process.argv.slice(2);
  const channelIdx = args.indexOf('--channel');
  const topicIdx = args.indexOf('--topic');
  const channel = (channelIdx >= 0 ? args[channelIdx + 1] : 'market-pulse') as ChannelType;
  const topic = topicIdx >= 0 ? args[topicIdx + 1] : 'Gold hits new all-time highs';
  generateScript(channel, topic).then(s => {
    console.log(JSON.stringify(s, null, 2));
  }).catch(e => { console.error('Error:', e.message); process.exit(1); });
}
