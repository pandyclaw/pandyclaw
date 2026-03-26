import sharp from "sharp";
import * as fs from "fs";
import * as path from "path";

const APPS_DIR = path.resolve(__dirname, "..", "apps");
const S = 1024;

const SCREENSHOTS = {
  "pulse-news": {
    "ios": "pulse-news-ios",
    "bg": [
      "#1e3a8a",
      "#581c87"
    ],
    "screens": [
      [
        "Swipe to Discover",
        "Your daily news, simplified"
      ],
      [
        "AI Audio Briefings",
        "Listen on the go"
      ],
      [
        "Smart Categories",
        "Markets, AI, Crypto & more"
      ],
      [
        "Save for Later",
        "Bookmark what matters"
      ],
      [
        "Personalized Feed",
        "Tailored to your interests"
      ]
    ]
  },
  "reviewbot": {
    "ios": "reviewbot-ios",
    "bg": [
      "#ea580c",
      "#d97706"
    ],
    "screens": [
      [
        "AI-Powered Replies",
        "Draft responses in seconds"
      ],
      [
        "One-Tap Responses",
        "Generate with a single tap"
      ],
      [
        "Match Your Tone",
        "Professional, friendly, or casual"
      ],
      [
        "Dashboard",
        "Track all your reviews"
      ],
      [
        "Works with Google",
        "Google Business integration"
      ]
    ]
  },
  "mcpguard": {
    "ios": "mcpguard-ios",
    "bg": [
      "#dc2626",
      "#7f1d1d"
    ],
    "screens": [
      [
        "Scan Any Server",
        "Enter URL and scan"
      ],
      [
        "Security Score",
        "A-F grade at a glance"
      ],
      [
        "Detailed Findings",
        "Every vulnerability listed"
      ],
      [
        "Security Checklist",
        "Pass or fail, clearly"
      ],
      [
        "Fix Recommendations",
        "Actionable remediation"
      ]
    ]
  },
  "signalbridge": {
    "ios": "signalbridge-ios",
    "bg": [
      "#059669",
      "#0d9488"
    ],
    "screens": [
      [
        "Real-Time Signals",
        "Live trading alerts"
      ],
      [
        "Prediction Markets",
        "Odds and probabilities"
      ],
      [
        "Quant Overlays",
        "Technical indicators"
      ],
      [
        "Smart Alerts",
        "Never miss a signal"
      ],
      [
        "Your Watchlist",
        "Track what matters"
      ]
    ]
  },
  "contextkit": {
    "ios": "contextkit-ios",
    "bg": [
      "#7c3aed",
      "#4338ca"
    ],
    "screens": [
      [
        "Analyze Codebases",
        "Instant token analysis"
      ],
      [
        "Smart Token Packing",
        "Optimize your budget"
      ],
      [
        "Playground",
        "Build prompts interactively"
      ],
      [
        "Templates",
        "Start from proven patterns"
      ],
      [
        "Optimize Context",
        "Before and after comparison"
      ]
    ]
  }
} as const;

const ICONS = {
  "pulse-news": {
    "ios": "pulse-news-ios",
    "bg": "#3B82F6",
    "svg": "<polyline points=\"200,512 320,512 400,350 480,680 560,280 640,720 720,380 800,512 920,512\" fill=\"none\" stroke=\"white\" stroke-width=\"36\" stroke-linecap=\"round\" stroke-linejoin=\"round\"/>"
  },
  "reviewbot": {
    "ios": "reviewbot-ios",
    "bg": "#F59E0B",
    "svg": "<rect x=\"250\" y=\"280\" width=\"524\" height=\"340\" rx=\"50\" fill=\"none\" stroke=\"white\" stroke-width=\"32\"/><polygon points=\"380,620 430,720 480,620\" fill=\"none\" stroke=\"white\" stroke-width=\"32\" stroke-linejoin=\"round\"/><polygon points=\"512,370 535,430 600,430 548,468 568,530 512,492 456,530 476,468 424,430 489,430\" fill=\"white\"/>"
  },
  "mcpguard": {
    "ios": "mcpguard-ios",
    "bg": "#EF4444",
    "svg": "<path d=\"M512,180 L800,310 L800,530 Q800,770 512,880 Q224,770 224,530 L224,310 Z\" fill=\"none\" stroke=\"white\" stroke-width=\"36\" stroke-linejoin=\"round\"/>"
  },
  "signalbridge": {
    "ios": "signalbridge-ios",
    "bg": "#10B981",
    "svg": "<path d=\"M200,700 Q400,200 512,500 Q624,200 824,700\" fill=\"none\" stroke=\"white\" stroke-width=\"36\" stroke-linecap=\"round\"/><circle cx=\"512\" cy=\"500\" r=\"20\" fill=\"white\"/>"
  },
  "contextkit": {
    "ios": "contextkit-ios",
    "bg": "#8B5CF6",
    "svg": "<path d=\"M380,260 Q300,260 300,360 L300,460 Q300,512 240,512 Q300,512 300,564 L300,664 Q300,764 380,764\" fill=\"none\" stroke=\"white\" stroke-width=\"36\" stroke-linecap=\"round\"/><path d=\"M644,260 Q724,260 724,360 L724,460 Q724,512 784,512 Q724,512 724,564 L724,664 Q724,764 644,764\" fill=\"none\" stroke=\"white\" stroke-width=\"36\" stroke-linecap=\"round\"/>"
  }
} as const;

const SIZES = [
  { label: "iPhone67", w: 1290, h: 2796 },
  { label: "iPhone65", w: 1284, h: 2778 },
  { label: "iPhone55", w: 1242, h: 2208 },
];

function esc(s: string): string { return s.replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;"); }

async function genScreenshot(w: number, h: number, bg: readonly [string, string], headline: string, subtitle: string, outPath: string) {
  const fs2 = w > 1260 ? 72 : 60;
  const svg = '<svg width="' + w + '" height="' + h + '" xmlns="http://www.w3.org/2000/svg">' +
    '<defs><linearGradient id="bg" x1="0" y1="0" x2="0" y2="1"><stop offset="0%" stop-color="' + bg[0] + '"/><stop offset="100%" stop-color="' + bg[1] + '"/></linearGradient></defs>' +
    '<rect width="' + w + '" height="' + h + '" fill="url(#bg)"/>' +
    '<text x="' + w/2 + '" y="' + Math.round(h*0.12) + '" text-anchor="middle" fill="white" font-family="Helvetica" font-size="' + fs2 + '" font-weight="900">' + esc(headline) + '</text>' +
    '<text x="' + w/2 + '" y="' + Math.round(h*0.16) + '" text-anchor="middle" fill="white" fill-opacity="0.7" font-family="Helvetica" font-size="' + Math.round(fs2*0.45) + '">' + esc(subtitle) + '</text>' +
    '<rect x="' + Math.round(w*0.12) + '" y="' + Math.round(h*0.22) + '" width="' + Math.round(w*0.76) + '" height="' + Math.round(h*0.7) + '" rx="24" fill="white" fill-opacity="0.08"/>' +
    '<rect x="' + Math.round(w*0.14) + '" y="' + Math.round(h*0.24) + '" width="' + Math.round(w*0.72) + '" height="' + Math.round(h*0.66) + '" rx="16" fill="#111"/>' +
    '</svg>';
  await sharp(Buffer.from(svg)).png().toFile(outPath);
}

async function genIcon(bg: string, innerSvg: string, outPath: string, size = 1024) {
  const svg = '<svg width="' + size + '" height="' + size + '" xmlns="http://www.w3.org/2000/svg">' +
    '<rect width="' + size + '" height="' + size + '" fill="' + bg + '"/>' +
    innerSvg + '</svg>';
  await sharp(Buffer.from(svg)).resize(size, size).png().toFile(outPath);
}

async function main() {
  let total = 0;
  console.log("Generating screenshots...");
  for (const [webApp, cfg] of Object.entries(SCREENSHOTS)) {
    const iosApp = (cfg as any).ios;
    const bg = (cfg as any).bg;
    const screens = (cfg as any).screens;
    const ssDir = path.join(APPS_DIR, iosApp, "fastlane", "screenshots", "en-US");
    fs.mkdirSync(ssDir, { recursive: true });
    for (const size of SIZES) {
      for (let i = 0; i < screens.length; i++) {
        const fn = size.label + "_" + (i+1) + ".png";
        await genScreenshot(size.w, size.h, bg, screens[i][0], screens[i][1], path.join(ssDir, fn));
        total++;
      }
    }
    console.log("  " + webApp + ": " + (screens.length * SIZES.length) + " screenshots");
  }
  console.log("Total screenshots: " + total);

  console.log("\nGenerating icons...");
  for (const [webApp, cfg] of Object.entries(ICONS)) {
    const iosApp = (cfg as any).ios;
    const bg = (cfg as any).bg;
    const innerSvg = (cfg as any).svg;
    // iOS icon
    const iosIconDirs: Record<string, string> = {
      "pulse-news-ios": "PulseNews/PulseNews", "reviewbot-ios": "ReviewBot/ReviewBot",
      "mcpguard-ios": "MCPGuard/MCPGuard", "signalbridge-ios": "SignalBridge", "contextkit-ios": "ContextKit",
    };
    const iosSubdir = iosIconDirs[iosApp] || iosApp;
    const iosPath = path.join(APPS_DIR, iosApp, iosSubdir, "Assets.xcassets", "AppIcon.appiconset", "AppIcon-1024.png");
    fs.mkdirSync(path.dirname(iosPath), { recursive: true });
    await genIcon(bg, innerSvg, iosPath, 1024);
    // Web icons
    const webIcon = path.join(APPS_DIR, webApp, "app", "icon.png");
    if (fs.existsSync(path.dirname(webIcon))) await genIcon(bg, innerSvg, webIcon, 512);
    const pubIcon = path.join(APPS_DIR, webApp, "public", "icon-512.png");
    if (fs.existsSync(path.dirname(pubIcon))) await genIcon(bg, innerSvg, pubIcon, 512);
    console.log("  " + webApp + ": icon generated");
  }
  console.log("\nDone!");
}

main().catch(e => { console.error(e); process.exit(1); });
