import { execSync } from 'child_process';
import * as fs from 'fs';
import * as path from 'path';

const FFMPEG = '/opt/homebrew/bin/ffmpeg';

export async function assembleVideo(opts: {
  images: { path: string }[]; audio: { path: string; durationSec: number }[];
  width: number; height: number; fps: number; outputPath: string;
}): Promise<string> {
  const { images, audio, width, height, fps, outputPath } = opts;
  fs.mkdirSync(path.dirname(outputPath), { recursive: true });
  const dir = path.dirname(outputPath);
  const cf = path.join(dir, '_concat.txt');
  const af = path.join(dir, '_audio.txt');
  const ma = path.join(dir, '_merged.mp3');
  const imgLines = images.map((img, i) => {
    const dur = audio[i]?.durationSec ?? 5;
    return 'file \'' + img.path + '\'\nduration ' + dur;
  }).join('\n');
  if (images.length) fs.writeFileSync(cf, imgLines + '\nfile \'' + images[images.length-1].path + '\'');
  const audioLines = audio.filter(a => a.path).map(a => 'file \'' + a.path + '\'').join('\n');
  if (audioLines) fs.writeFileSync(af, audioLines);
  try {
    if (audioLines) execSync(FFMPEG + ' -y -f concat -safe 0 -i "' + af + '" -c copy "' + ma + '"', { timeout: 60000, stdio: 'pipe' });
    const ai = fs.existsSync(ma) ? ' -i "' + ma + '"' : '';
    execSync(FFMPEG + ' -y -f concat -safe 0 -i "' + cf + '"' + ai + ' -vf "scale=' + width + ':' + height + ':force_original_aspect_ratio=decrease,pad=' + width + ':' + height + ':(ow-iw)/2:(oh-ih)/2" -r ' + fps + ' -c:v libx264 -pix_fmt yuv420p -shortest "' + outputPath + '"', { timeout: 120000, stdio: 'pipe' });
    console.log('  video: ' + outputPath + ' (' + Math.round(fs.statSync(outputPath).size / 1024 / 1024 * 10) / 10 + 'MB)');
    return outputPath;
  } catch (e) { console.error('  video failed: ' + (e instanceof Error ? e.message.slice(0, 80) : '')); return ''; }
  finally { for (const f of [cf, af, ma]) try { fs.unlinkSync(f); } catch {} }
}
