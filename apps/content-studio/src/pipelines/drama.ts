import * as fs from 'fs';
import * as path from 'path';
import { generateScript } from '../engines/script';
import { generateVoiceBatch, VOICES } from '../engines/voice';
import { createCard } from '../engines/image';

async function run() {
  const args = process.argv.slice(2);
  const storyIdx = args.indexOf('--story');
  const story = storyIdx >= 0 ? args[storyIdx + 1] : 'AI takes over Wall Street';
  const episodes = parseInt(args[args.indexOf('--episodes')+1] || '3');
  const outDir = path.join(process.cwd(), 'outputs', 'drama-' + new Date().toISOString().slice(0,10));
  console.log('Drama pipeline: ' + story + ' (' + episodes + ' episodes)');
  for (let ep = 1; ep <= episodes; ep++) {
    const epDir = path.join(outDir, 'ep' + ep);
    fs.mkdirSync(epDir, { recursive: true });
    console.log('  Episode ' + ep + '...');
    const segments = await generateScript('Write episode ' + ep + ' of ' + episodes + ' for a short drama: ' + story + '. Include dialogue between characters.');
    const audio = await generateVoiceBatch(segments.map(s => ({ id: s.id, text: s.text, voice: s.character === 'female' ? VOICES.dramatic_female : VOICES.dramatic_male })), epDir);
    for (const s of segments) {
      await createCard({ id: s.id, width: 1080, height: 1920, title: s.text.slice(0,50), bg: ['#000','#1a1a1a'], accent: '#FF6B6B', outputDir: epDir });
    }
    console.log('    Done: ' + epDir);
  }
  console.log('Drama complete: ' + outDir);
}
run().catch(e => { console.error(e.message); process.exit(1); });
