import sharp from "sharp";
import * as fs from "fs";
import * as path from "path";

const S = 1024; // icon size

interface IconDef {
  name: string;
  iosDir: string;    // iOS Assets path
  webApp: string;    // web app name
  svg: string;       // SVG content
}

// ── Pulse News: EKG pulse on blue-purple gradient ──
const pulseNewsSVG = `<svg width="${S}" height="${S}" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#1e3a8a"/>
      <stop offset="50%" stop-color="#3b0764"/>
      <stop offset="100%" stop-color="#581c87"/>
    </linearGradient>
    <filter id="glow"><feGaussianBlur stdDeviation="8" result="g"/>
      <feMerge><feMergeNode in="g"/><feMergeNode in="SourceGraphic"/></feMerge>
    </filter>
  </defs>
  <rect width="${S}" height="${S}" fill="url(#bg)"/>
  <polyline points="80,512 200,512 280,512 340,380 400,650 460,300 520,700 580,350 640,512 720,512 800,512 860,480 920,540 950,512"
    fill="none" stroke="white" stroke-width="28" stroke-linecap="round" stroke-linejoin="round" filter="url(#glow)" opacity="0.95"/>
  <polyline points="80,512 200,512 280,512 340,380 400,650 460,300 520,700 580,350 640,512 720,512 800,512 860,480 920,540 950,512"
    fill="none" stroke="#93c5fd" stroke-width="12" stroke-linecap="round" stroke-linejoin="round" opacity="0.5"/>
  <circle cx="460" cy="300" r="8" fill="white" opacity="0.9"/>
  <circle cx="520" cy="700" r="8" fill="white" opacity="0.9"/>
</svg>`;

// ── ReviewBot: Chat bubble with star on orange gradient ──
const reviewBotSVG = `<svg width="${S}" height="${S}" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#f97316"/>
      <stop offset="100%" stop-color="#d97706"/>
    </linearGradient>
  </defs>
  <rect width="${S}" height="${S}" fill="url(#bg)"/>
  <!-- Chat bubble -->
  <rect x="180" y="200" width="664" height="440" rx="60" fill="white" opacity="0.95"/>
  <polygon points="340,640 400,740 460,640" fill="white" opacity="0.95"/>
  <!-- Star inside bubble -->
  <polygon points="512,320 545,410 640,410 562,465 590,560 512,505 434,560 462,465 384,410 479,410"
    fill="#f97316" opacity="0.9"/>
  <!-- Small dots suggesting text lines -->
  <rect x="280" y="490" width="200" height="16" rx="8" fill="#fed7aa" opacity="0.6"/>
  <rect x="280" y="530" width="140" height="16" rx="8" fill="#fed7aa" opacity="0.4"/>
</svg>`;

// ── MCPGuard: Shield with lock on red gradient ──
const mcpGuardSVG = `<svg width="${S}" height="${S}" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="0.5" y2="1">
      <stop offset="0%" stop-color="#dc2626"/>
      <stop offset="100%" stop-color="#7f1d1d"/>
    </linearGradient>
  </defs>
  <rect width="${S}" height="${S}" fill="url(#bg)"/>
  <!-- Shield -->
  <path d="M512,140 L820,280 L820,520 Q820,780 512,900 Q204,780 204,520 L204,280 Z"
    fill="white" fill-opacity="0.15" stroke="white" stroke-width="6" stroke-opacity="0.3"/>
  <path d="M512,200 L760,320 L760,520 Q760,740 512,840 Q264,740 264,520 L264,320 Z"
    fill="none" stroke="white" stroke-width="8" opacity="0.8"/>
  <!-- Lock icon inside shield -->
  <rect x="432" y="460" width="160" height="130" rx="16" fill="white" opacity="0.9"/>
  <path d="M462,460 L462,400 Q462,340 512,340 Q562,340 562,400 L562,460"
    fill="none" stroke="white" stroke-width="14" stroke-linecap="round" opacity="0.9"/>
  <circle cx="512" cy="520" r="18" fill="#dc2626"/>
  <rect x="506" y="520" width="12" height="30" rx="4" fill="#dc2626"/>
</svg>`;

// ── SignalBridge: Crossing signal arcs on green gradient ──
const signalBridgeSVG = `<svg width="${S}" height="${S}" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#059669"/>
      <stop offset="100%" stop-color="#0d9488"/>
    </linearGradient>
    <filter id="glow"><feGaussianBlur stdDeviation="6" result="g"/>
      <feMerge><feMergeNode in="g"/><feMergeNode in="SourceGraphic"/></feMerge>
    </filter>
  </defs>
  <rect width="${S}" height="${S}" fill="url(#bg)"/>
  <!-- Bridge arcs from left -->
  <path d="M120,700 Q320,200 512,500" fill="none" stroke="white" stroke-width="20" stroke-linecap="round" filter="url(#glow)" opacity="0.9"/>
  <path d="M120,700 Q350,300 512,500" fill="none" stroke="white" stroke-width="10" opacity="0.4"/>
  <!-- Bridge arcs from right -->
  <path d="M904,700 Q704,200 512,500" fill="none" stroke="white" stroke-width="20" stroke-linecap="round" filter="url(#glow)" opacity="0.9"/>
  <path d="M904,700 Q674,300 512,500" fill="none" stroke="white" stroke-width="10" opacity="0.4"/>
  <!-- Connection point -->
  <circle cx="512" cy="500" r="24" fill="white" opacity="0.95"/>
  <circle cx="512" cy="500" r="10" fill="#059669"/>
  <!-- Signal dots -->
  <circle cx="300" cy="420" r="8" fill="white" opacity="0.6"/>
  <circle cx="724" cy="420" r="8" fill="white" opacity="0.6"/>
  <circle cx="200" cy="560" r="6" fill="white" opacity="0.4"/>
  <circle cx="824" cy="560" r="6" fill="white" opacity="0.4"/>
</svg>`;

// ── ContextKit: Brackets {} with diamond on purple gradient ──
const contextKitSVG = `<svg width="${S}" height="${S}" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="bg" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#7c3aed"/>
      <stop offset="100%" stop-color="#4338ca"/>
    </linearGradient>
    <filter id="glow"><feGaussianBlur stdDeviation="6" result="g"/>
      <feMerge><feMergeNode in="g"/><feMergeNode in="SourceGraphic"/></feMerge>
    </filter>
  </defs>
  <rect width="${S}" height="${S}" fill="url(#bg)"/>
  <!-- Left bracket { -->
  <path d="M340,240 Q280,240 280,320 L280,440 Q280,512 220,512 Q280,512 280,584 L280,704 Q280,784 340,784"
    fill="none" stroke="white" stroke-width="24" stroke-linecap="round" opacity="0.9" filter="url(#glow)"/>
  <!-- Right bracket } -->
  <path d="M684,240 Q744,240 744,320 L744,440 Q744,512 804,512 Q744,512 744,584 L744,704 Q744,784 684,784"
    fill="none" stroke="white" stroke-width="24" stroke-linecap="round" opacity="0.9" filter="url(#glow)"/>
  <!-- Diamond/gem in center -->
  <polygon points="512,400 572,512 512,624 452,512"
    fill="white" fill-opacity="0.2" stroke="white" stroke-width="6" stroke-opacity="0.8"/>
  <polygon points="512,430 554,512 512,594 470,512"
    fill="white" opacity="0.15"/>
  <circle cx="512" cy="512" r="12" fill="white" opacity="0.95"/>
</svg>`;

const ICONS: IconDef[] = [
  { name: "PulseNews", iosDir: "pulse-news-ios/PulseNews/PulseNews", webApp: "pulse-news", svg: pulseNewsSVG },
  { name: "ReviewBot", iosDir: "reviewbot-ios/ReviewBot/ReviewBot", webApp: "reviewbot", svg: reviewBotSVG },
  { name: "MCPGuard", iosDir: "mcpguard-ios/MCPGuard/MCPGuard", webApp: "mcpguard", svg: mcpGuardSVG },
  { name: "SignalBridge", iosDir: "signalbridge-ios/SignalBridge", webApp: "signalbridge", svg: signalBridgeSVG },
  { name: "ContextKit", iosDir: "contextkit-ios/ContextKit", webApp: "contextkit", svg: contextKitSVG },
];

async function main() {
  const appsDir = path.resolve(__dirname, "..", "apps");

  for (const icon of ICONS) {
    console.log(`Generating ${icon.name}...`);
    const buf = Buffer.from(icon.svg);

    // 1. iOS icon (1024x1024)
    const iosPath = path.join(appsDir, icon.iosDir, "Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png");
    fs.mkdirSync(path.dirname(iosPath), { recursive: true });
    await sharp(buf).resize(1024, 1024).png().toFile(iosPath);
    const iosSize = fs.statSync(iosPath).size;
    console.log(`  iOS: ${iosPath} (${Math.round(iosSize / 1024)}K)`);

    // 2. Web icon (app/icon.png — used by Next.js)
    const webIconPath = path.join(appsDir, icon.webApp, "app/icon.png");
    if (fs.existsSync(path.dirname(webIconPath))) {
      await sharp(buf).resize(512, 512).png().toFile(webIconPath);
      console.log(`  Web icon: ${webIconPath}`);
    }

    // 3. Public icon (512x512)
    const publicDir = path.join(appsDir, icon.webApp, "public");
    if (fs.existsSync(publicDir)) {
      const pubPath = path.join(publicDir, "icon-512.png");
      await sharp(buf).resize(512, 512).png().toFile(pubPath);
      console.log(`  Public: ${pubPath}`);
    }
  }

  console.log("\nAll icons generated!");
}

main().catch((e) => { console.error(e); process.exit(1); });
