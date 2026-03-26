import * as fs from 'fs';
import * as path from 'path';
import { createScreenshot } from '../engines/image';

const APPS: Record<string, { name: string; features: string[]; bg: [string, string]; accent: string }> = {
  'pulse-news': { name: 'PulseNews', features: ['Swipe News Feed', 'Audio Narration', 'AI Summaries', 'Category Filters', 'Save for Later'], bg: ['#1e3a8a', '#581c87'], accent: '#93c5fd' },
  reviewbot: { name: 'ReviewBot', features: ['AI Responses', 'Tone Control', 'One-Click Reply', 'Multi-Platform', 'Review Analytics'], bg: ['#ea580c', '#d97706'], accent: '#fde68a' },
  mcpguard: { name: 'MCPGuard', features: ['Security Scan', 'CORS Check', 'TLS Audit', 'Auth Detection', 'Score Report'], bg: ['#dc2626', '#7f1d1d'], accent: '#fca5a5' },
  signalbridge: { name: 'SignalBridge', features: ['Signal Feed', 'Confidence Scores', 'Multi-Source', 'Alert Filters', 'Watchlist'], bg: ['#059669', '#0d9488'], accent: '#6ee7b7' },
  contextkit: { name: 'ContextKit', features: ['Token Counter', 'Code Analysis', 'Prompt Templates', 'Optimization Tips', 'Export'], bg: ['#7c3aed', '#4338ca'], accent: '#c4b5fd' },
};

const SIZES = [
  { label: '6.7', w: 1290, h: 2796 },
  { label: '6.1', w: 1179, h: 2556 },
];

async function run() {
  const args = process.argv.slice(2);
  const appIdx = args.indexOf('--app');
  const appId = appIdx >= 0 ? args[appIdx + 1] : 'pulse-news';
  const app = APPS[appId];
  if (!app) { console.error('Unknown app: ' + appId + '. Available: ' + Object.keys(APPS).join(', ')); process.exit(1); }

  const outDir = path.join(process.cwd(), 'outputs', 'appstore-' + appId);
  console.log('Generating App Store screenshots for ' + app.name + '...');

  for (const size of SIZES) {
    console.log('  Size: ' + size.label + ' inch (' + size.w + 'x' + size.h + ')');
    for (let i = 0; i < app.features.length; i++) {
      const feat = app.features[i];
      await createScreenshot({
        id: appId + '-' + size.label + '-' + (i + 1),
        width: size.w, height: size.h,
        headline: app.name,
        sub: feat,
        bg: app.bg, accent: app.accent,
        feature: feat,
        outputDir: outDir,
      });
      console.log('    ' + (i+1) + '. ' + feat);
    }
  }

  // Copy to fastlane screenshots dir
  const flDir = path.join(process.cwd(), '..', appId + '-ios', 'fastlane', 'screenshots');
  if (fs.existsSync(path.dirname(flDir))) {
    fs.mkdirSync(flDir, { recursive: true });
    const ssDir = path.join(outDir, 'screenshots');
    if (fs.existsSync(ssDir)) {
      for (const f of fs.readdirSync(ssDir)) {
        fs.copyFileSync(path.join(ssDir, f), path.join(flDir, f));
      }
      console.log('  Copied to fastlane: ' + flDir);
    }
  }

  console.log('Done! Output: ' + outDir);
}

run().catch(e => { console.error(e.message); process.exit(1); });
