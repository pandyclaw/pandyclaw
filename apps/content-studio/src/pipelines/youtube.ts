import * as fs from 'fs';
import * as path from 'path';
import { generateVoiceBatch, VOICES } from '../engines/voice';
import { createCard } from '../engines/image';
import { assembleVideo } from '../engines/video';
import { generateScript } from '../engines/script';

async function run() {
  const args = process.argv.slice(2);
  const topicIdx = args.indexOf('--topic');
  const topic = topicIdx >= 0 ? args[topicIdx + 1] : 'Gold hits new highs';
  const outDir = path.join(process.cwd(), 'outputs', 'youtube-' + new Date().toISOString().slice(0,10));
  fs.mkdirSync(outDir, { recursive: true });
  console.log('YouTube pipeline: ' + topic);
  console.log('[1] Script...');
  const segments = await generateScript('Create a 3-minute YouTube market recap about: ' + topic);
  console.log('  ' + segments.length + ' segments');
  console.log('[2] Voice...');
  const audio = await generateVoiceBatch(segments.map(s => ({ id: s.id, text: s.text, voice: VOICES.narrator_male })), outDir);
  console.log('[3] Visuals...');
  const images = [];
  for (const s of segments) {
    images.push(await createCard({ id: s.id, width: 1920, height: 1080, title: s.text.slice(0,60), bg: ['#0D1B2A','#1B2838'], accent: '#00B4D8', outputDir: outDir }));
  }
  console.log('[4] Video...');
  const videoPath = path.join(outDir, 'video.mp4');
  await assembleVideo({ images, audio, width: 1920, height: 1080, fps: 30, outputPath: videoPath });
  console.log('Done: ' + outDir);
}
run().catch(e => { console.error(e.message); process.exit(1); });
