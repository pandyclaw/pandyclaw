/**
 * Thumbnail generator — 1280x720 YouTube-optimized thumbnails using sharp.
 */
import sharp from 'sharp';
import * as path from 'path';

interface ThumbStyle {
  bg_gradient: [string, string];
  accent: string;
  font_color: string;
}

function hexToRGB(hex: string): string {
  const h = hex.replace('#', '');
  return `rgb(${parseInt(h.slice(0,2),16)},${parseInt(h.slice(2,4),16)},${parseInt(h.slice(4,6),16)})`;
}

function escapeXml(s: string): string {
  return s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
}

export async function generateThumbnail(
  title: string,
  outputDir: string,
  style: ThumbStyle,
  channelName: string,
): Promise<string> {
  const W = 1280, H = 720;
  const bg1 = hexToRGB(style.bg_gradient[0]);
  const bg2 = hexToRGB(style.bg_gradient[1]);
  const accent = style.accent;

  // Title: max 4 words per line, BIG text
  const words = title.toUpperCase().split(' ');
  const lines: string[] = [];
  let line = '';
  for (const w of words) {
    if ((line + ' ' + w).trim().split(' ').length > 3) {
      if (line) lines.push(line.trim());
      line = w;
    } else {
      line = (line + ' ' + w).trim();
    }
  }
  if (line) lines.push(line.trim());

  const fontSize = lines.length <= 2 ? 72 : 56;
  const startY = H * 0.3;
  const titleSvg = lines.map((l, i) =>
    `<text x="80" y="${startY + i * (fontSize + 12)}" fill="${style.font_color}" font-family="Arial Black,Impact,Helvetica" font-size="${fontSize}" font-weight="900" letter-spacing="2">${escapeXml(l)}</text>`
  ).join('\n');

  const svg = `<svg width="${W}" height="${H}" xmlns="http://www.w3.org/2000/svg">
    <defs>
      <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
        <stop offset="0%" stop-color="${bg1}"/>
        <stop offset="100%" stop-color="${bg2}"/>
      </linearGradient>
    </defs>
    <rect width="${W}" height="${H}" fill="url(#bg)"/>
    <rect x="0" y="0" width="8" height="${H}" fill="${accent}"/>
    <rect x="0" y="${H - 8}" width="${W}" height="8" fill="${accent}"/>
    ${titleSvg}
    <text x="${W - 40}" y="${H - 30}" text-anchor="end" fill="${accent}" font-family="Arial,Helvetica" font-size="22" font-weight="700">${escapeXml(channelName)}</text>
  </svg>`;

  const outPath = path.join(outputDir, 'thumbnail.png');
  await sharp(Buffer.from(svg)).png().toFile(outPath);
  console.log(`  thumbnail: ${outPath}`);
  return outPath;
}

// CLI mode
if (require.main === module) {
  const args = process.argv.slice(2);
  const titleIdx = args.indexOf('--title');
  const title = titleIdx >= 0 ? args[titleIdx + 1] : 'GOLD EXPLODES';
  const { CHANNELS } = require('../templates/channels');
  const channelIdx = args.indexOf('--channel');
  const channel = channelIdx >= 0 ? args[channelIdx + 1] : 'market-pulse';
  const tpl = CHANNELS[channel];
  generateThumbnail(title, process.cwd(), tpl.visual_style, tpl.name);
}
