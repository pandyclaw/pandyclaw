/**
 * Visual generator — creates title cards, section headers, stat cards using sharp.
 */
import sharp from 'sharp';
import * as fs from 'fs';
import * as path from 'path';
import { ScriptSection, VisualFile } from '../types';

interface VisualStyle {
  bg_gradient: [string, string];
  accent: string;
  font_color: string;
}

function hexToRGB(hex: string): { r: number; g: number; b: number } {
  const h = hex.replace('#', '');
  return { r: parseInt(h.slice(0, 2), 16), g: parseInt(h.slice(2, 4), 16), b: parseInt(h.slice(4, 6), 16) };
}

function createSVG(width: number, height: number, style: VisualStyle, title: string, subtitle?: string): string {
  const bg1 = hexToRGB(style.bg_gradient[0]);
  const bg2 = hexToRGB(style.bg_gradient[1]);
  const accent = style.accent;
  const fc = style.font_color;

  // Word-wrap title
  const maxCharsPerLine = Math.floor(width / 28);
  const words = title.split(' ');
  const lines: string[] = [];
  let line = '';
  for (const w of words) {
    if ((line + ' ' + w).trim().length > maxCharsPerLine) {
      if (line) lines.push(line);
      line = w;
    } else {
      line = (line + ' ' + w).trim();
    }
  }
  if (line) lines.push(line);

  const titleY = subtitle ? height * 0.35 : height * 0.45;
  const titleLines = lines.map((l, i) =>
    `<text x="${width/2}" y="${titleY + i * 60}" text-anchor="middle" fill="${fc}" font-family="Arial Black,Helvetica" font-size="48" font-weight="900">${escapeXml(l)}</text>`
  ).join('\n');

  const subtitleSvg = subtitle
    ? `<text x="${width/2}" y="${titleY + lines.length * 60 + 30}" text-anchor="middle" fill="${accent}" font-family="Arial,Helvetica" font-size="24">${escapeXml(subtitle)}</text>`
    : '';

  return `<svg width="${width}" height="${height}" xmlns="http://www.w3.org/2000/svg">
    <defs>
      <linearGradient id="bg" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0%" stop-color="rgb(${bg1.r},${bg1.g},${bg1.b})"/>
        <stop offset="100%" stop-color="rgb(${bg2.r},${bg2.g},${bg2.b})"/>
      </linearGradient>
    </defs>
    <rect width="${width}" height="${height}" fill="url(#bg)"/>
    <rect x="0" y="${height - 6}" width="${width}" height="6" fill="${accent}"/>
    ${titleLines}
    ${subtitleSvg}
  </svg>`;
}

function escapeXml(s: string): string {
  return s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
}

export async function generateVisuals(
  sections: ScriptSection[],
  outputDir: string,
  style: VisualStyle,
  channelName: string,
): Promise<VisualFile[]> {
  const visDir = path.join(outputDir, 'visuals');
  fs.mkdirSync(visDir, { recursive: true });
  const files: VisualFile[] = [];

  for (const sec of sections) {
    const outPath = path.join(visDir, `${sec.id}.png`);
    let type: VisualFile['type'] = 'header';
    let subtitle = channelName;

    if (sec.type === 'hook' || sec.type === 'intro') { type = 'title'; subtitle = channelName; }
    else if (sec.type === 'stat') { type = 'stat'; subtitle = sec.visual_note ?? 'Key Data'; }
    else if (sec.type === 'cta' || sec.type === 'outro') { type = 'header'; subtitle = ''; }

    const svg = createSVG(1920, 1080, style, sec.title, subtitle);
    await sharp(Buffer.from(svg)).png().toFile(outPath);
    files.push({ section_id: sec.id, path: outPath, type });
    console.log(`  visual: ${sec.id} (${type})`);
  }

  return files;
}
