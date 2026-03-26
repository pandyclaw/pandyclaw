import sharp from 'sharp';
import * as fs from 'fs';
import * as path from 'path';

function esc(s: string): string { return s.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;'); }

export interface ImageAsset { id: string; path: string; width: number; height: number; type: string }

export async function createCard(opts: {
  id: string; width: number; height: number; title: string; subtitle?: string;
  bg: [string, string]; accent: string; outputDir: string;
}): Promise<ImageAsset> {
  const { id, width: w, height: h, title, subtitle, bg, accent, outputDir } = opts;
  const dir = path.join(outputDir, 'visuals');
  fs.mkdirSync(dir, { recursive: true });
  const outPath = path.join(dir, id + '.png');
  const maxC = Math.floor(w / 24);
  const words = title.split(' ');
  const lines: string[] = []; let line = '';
  for (const word of words) {
    if ((line + ' ' + word).trim().length > maxC) { if (line) lines.push(line); line = word; }
    else line = (line + ' ' + word).trim();
  }
  if (line) lines.push(line);
  const fs2 = lines.length <= 2 ? 64 : 48;
  const ty = subtitle ? h * 0.35 : h * 0.45;
  const tsvg = lines.map((l, i) => '<text x="' + w/2 + '" y="' + (ty + i * (fs2+10)) + '" text-anchor="middle" fill="white" font-family="Helvetica" font-size="' + fs2 + '" font-weight="900">' + esc(l) + '</text>').join('');
  const ssvg = subtitle ? '<text x="' + w/2 + '" y="' + (ty + lines.length*(fs2+10) + 30) + '" text-anchor="middle" fill="' + accent + '" font-family="Helvetica" font-size="28">' + esc(subtitle) + '</text>' : '';
  const svg = '<svg width="' + w + '" height="' + h + '" xmlns="http://www.w3.org/2000/svg"><defs><linearGradient id="bg" x1="0" y1="0" x2="1" y2="1"><stop offset="0%" stop-color="' + bg[0] + '"/><stop offset="100%" stop-color="' + bg[1] + '"/></linearGradient></defs><rect width="' + w + '" height="' + h + '" fill="url(#bg)"/><rect x="0" y="' + (h-6) + '" width="' + w + '" height="6" fill="' + accent + '"/>' + tsvg + ssvg + '</svg>';
  await sharp(Buffer.from(svg)).png().toFile(outPath);
  return { id, path: outPath, width: w, height: h, type: 'card' };
}

export async function createScreenshot(opts: {
  id: string; width: number; height: number;
  headline: string; sub: string; bg: [string, string]; accent: string;
  feature?: string; outputDir: string;
}): Promise<ImageAsset> {
  const { id, width: w, height: h, headline, sub, bg, accent, outputDir } = opts;
  const dir = path.join(outputDir, 'screenshots');
  fs.mkdirSync(dir, { recursive: true });
  const outPath = path.join(dir, id + '.png');
  const svg = '<svg width="' + w + '" height="' + h + '" xmlns="http://www.w3.org/2000/svg"><defs><linearGradient id="bg" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="' + bg[0] + '"/><stop offset="100%" stop-color="' + bg[1] + '"/></linearGradient></defs><rect width="' + w + '" height="' + h + '" fill="url(#bg)"/><text x="' + w/2 + '" y="' + h*0.12 + '" text-anchor="middle" fill="white" font-family="Helvetica" font-size="72" font-weight="900">' + esc(headline) + '</text><text x="' + w/2 + '" y="' + h*0.17 + '" text-anchor="middle" fill="' + accent + '" font-family="Helvetica" font-size="36">' + esc(sub) + '</text><rect x="' + w*0.15 + '" y="' + h*0.22 + '" width="' + w*0.7 + '" height="' + h*0.7 + '" rx="40" fill="white" fill-opacity="0.1" stroke="white" stroke-width="4" stroke-opacity="0.3"/><rect x="' + w*0.17 + '" y="' + h*0.24 + '" width="' + w*0.66 + '" height="' + h*0.66 + '" rx="30" fill="#111"/>' + (opts.feature ? '<text x="' + w/2 + '" y="' + h*0.95 + '" text-anchor="middle" fill="white" fill-opacity="0.7" font-family="Helvetica" font-size="28">' + esc(opts.feature) + '</text>' : '') + '</svg>';
  await sharp(Buffer.from(svg)).png().toFile(outPath);
  return { id, path: outPath, width: w, height: h, type: 'screenshot' };
}
