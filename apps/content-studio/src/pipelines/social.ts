import * as fs from 'fs';
import * as path from 'path';
import { createCard } from '../engines/image';

async function run() {
  const args = process.argv.slice(2);
  const topicIdx = args.indexOf('--topic');
  const topic = topicIdx >= 0 ? args[topicIdx + 1] : 'Top 3 AI tools this week';
  const outDir = path.join(process.cwd(), 'outputs', 'social-' + new Date().toISOString().slice(0,10));
  console.log('Social post: ' + topic);
  await createCard({ id: 'post', width: 1080, height: 1080, title: topic, subtitle: 'Follow for more', bg: ['#1A1A2E','#16213E'], accent: '#84CC16', outputDir: outDir });
  fs.writeFileSync(path.join(outDir, 'visuals', 'caption.txt'), topic + '\n\n#ai #tech #tools #automation');
  console.log('Done: ' + outDir);
}
run().catch(e => { console.error(e.message); process.exit(1); });
