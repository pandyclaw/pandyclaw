/**
 * Pipeline orchestrator — generates a complete YouTube content package.
 */
import * as fs from 'fs';
import * as path from 'path';
import { ChannelType, ContentPackage, TimelineEntry } from '../types';
import { CHANNELS } from '../templates/channels';
import { generateScript } from '../generators/script';
import { generateAudio } from '../generators/audio';
import { generateVisuals } from '../generators/visuals';
import { generateThumbnail } from '../generators/thumbnail';
import { generateMetadata } from '../generators/metadata';
import { OUTPUT_DIR } from '../config';

function slugify(text: string): string {
  return text.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '').slice(0, 50);
}

export async function generateContentPackage(
  channel: ChannelType,
  topic: string,
): Promise<ContentPackage> {
  const date = new Date().toISOString().slice(0, 10);
  const slug = slugify(topic);
  const id = `${date}-${slug}`;
  const outputDir = path.join(OUTPUT_DIR, id);
  fs.mkdirSync(outputDir, { recursive: true });

  const tpl = CHANNELS[channel];
  console.log(`\n${'='.repeat(60)}`);
  console.log(`  YouTube Engine — ${tpl.name}`);
  console.log(`  Topic: ${topic}`);
  console.log(`${'='.repeat(60)}\n`);

  // 1. Script
  console.log('[1/5] Generating script...');
  const script = await generateScript(channel, topic);
  fs.writeFileSync(path.join(outputDir, 'script.json'), JSON.stringify(script, null, 2));
  const md = script.sections.map(s =>
    `## ${s.title} (${s.type}, ~${s.duration_estimate_sec}s)\n\n${s.content}\n`
  ).join('\n');
  fs.writeFileSync(path.join(outputDir, 'script.md'), `# ${script.title}\n\n${md}`);
  console.log(`  Script: ${script.sections.length} sections, ~${script.total_duration_sec}s`);

  // 2. Audio
  console.log('[2/5] Generating audio...');
  const audioFiles = await generateAudio(script.sections, outputDir, tpl.voice);

  // 3. Visuals
  console.log('[3/5] Generating visuals...');
  const visualFiles = await generateVisuals(script.sections, outputDir, tpl.visual_style, tpl.name);

  // 4. Thumbnail
  console.log('[4/5] Generating thumbnail...');
  const metadata = generateMetadata(script);
  const thumbnail = await generateThumbnail(metadata.thumbnail_text, outputDir, tpl.visual_style, tpl.name);

  // 5. Metadata + Timeline
  console.log('[5/5] Generating metadata + timeline...');
  fs.writeFileSync(path.join(outputDir, 'metadata.json'), JSON.stringify(metadata, null, 2));

  let currentTime = 0;
  const timeline: TimelineEntry[] = script.sections.map((sec, i) => {
    const audio = audioFiles.find(a => a.section_id === sec.id);
    const visual = visualFiles.find(v => v.section_id === sec.id);
    const duration = audio?.duration_sec ?? sec.duration_estimate_sec;
    const entry: TimelineEntry = {
      start_sec: currentTime,
      end_sec: currentTime + duration,
      section_id: sec.id,
      audio_file: audio?.path ?? null,
      visual_file: visual?.path ?? null,
    };
    currentTime += duration;
    return entry;
  });
  fs.writeFileSync(path.join(outputDir, 'timeline.json'), JSON.stringify(timeline, null, 2));

  const pkg: ContentPackage = {
    id, created: new Date().toISOString(), channel, topic,
    script, metadata, audio_files: audioFiles, visual_files: visualFiles,
    thumbnail, timeline, output_dir: outputDir,
  };

  console.log(`\nDone! Output: ${outputDir}`);
  console.log(`  Script: ${script.sections.length} sections`);
  console.log(`  Audio: ${audioFiles.filter(a => a.path).length} files`);
  console.log(`  Visuals: ${visualFiles.length} files`);
  console.log(`  Thumbnail: ${thumbnail}`);
  console.log(`  Duration: ~${Math.ceil(currentTime / 60)} min`);

  return pkg;
}

// CLI
if (require.main === module) {
  const args = process.argv.slice(2);
  const channelIdx = args.indexOf('--channel');
  const topicIdx = args.indexOf('--topic');
  const channel = (channelIdx >= 0 ? args[channelIdx + 1] : 'market-pulse') as ChannelType;
  const topic = topicIdx >= 0 ? args[topicIdx + 1] : 'Gold hits new all-time highs — what it means for your portfolio';
  generateContentPackage(channel, topic).catch(e => {
    console.error('Pipeline error:', e.message);
    process.exit(1);
  });
}
