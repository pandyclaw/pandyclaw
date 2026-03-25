import * as fs from "fs";
import * as path from "path";

const TEMPLATES_DIR = path.join(__dirname, "..", "templates");
const DATE = new Date().toISOString().slice(0, 10);

interface AppConfig {
  name: string;
  url: string;
  description: string;
  specific_data: string;
  specific_third_party: string;
  specific_disclaimer: string;
}

const APPS: Record<string, AppConfig> = {
  marketbrief: {
    name: "MarketBrief",
    url: "https://marketbrief.vercel.app",
    description: "AI-curated daily market intelligence brief delivered to your inbox.",
    specific_data: "- Market preferences and reading history",
    specific_third_party: "- Email delivery service for brief distribution",
    specific_disclaimer: "**MarketBrief provides information for educational purposes only. It is NOT financial advice. Do not make investment decisions based solely on this content. Past performance does not guarantee future results. Always consult a licensed financial advisor.**",
  },
  signalbridge: {
    name: "SignalBridge",
    url: "https://signalbridge.vercel.app",
    description: "Real-time trading signal aggregator consolidating alerts from multiple sources.",
    specific_data: "- Signal preferences and alert configurations",
    specific_third_party: "- Market data providers for signal aggregation",
    specific_disclaimer: "**SignalBridge provides information for educational purposes only. It is NOT financial advice. Trading involves substantial risk of loss. Past performance does not guarantee future results.**",
  },
  mcpguard: {
    name: "MCPGuard",
    url: "https://mcpguard.vercel.app",
    description: "Security scanner for MCP (Model Context Protocol) server endpoints.",
    specific_data: "- URLs submitted for scanning\n- Scan results and history",
    specific_third_party: "",
    specific_disclaimer: "**Security scans are informational only. MCPGuard does not guarantee the security of any server. Results should be verified by qualified security professionals.**",
  },
  reviewbot: {
    name: "ReviewBot",
    url: "https://reviewbot.vercel.app",
    description: "AI-powered business review response generator.",
    specific_data: "- Review text submitted for response generation\n- Business name and tone preferences",
    specific_third_party: "- Anthropic Claude API for AI response generation",
    specific_disclaimer: "**AI-generated responses should always be reviewed and edited before posting. ReviewBot is a drafting tool, not a substitute for genuine customer engagement.**",
  },
  contextkit: {
    name: "ContextKit",
    url: "https://contextkit.vercel.app",
    description: "AI context engineering toolkit for analyzing and optimizing LLM prompts.",
    specific_data: "- Code and text submitted for analysis",
    specific_third_party: "",
    specific_disclaimer: "**ContextKit analysis is approximate. Token counts and optimization suggestions are estimates.**",
  },
  "pulse-news": {
    name: "Pulse News",
    url: "https://pulse-news.vercel.app",
    description: "AI-powered news briefings with swipe-based feed and audio narration.",
    specific_data: "- News category preferences\n- Reading history",
    specific_third_party: "- News aggregation APIs",
    specific_disclaimer: "**News content is aggregated from third-party sources. Pulse News does not guarantee accuracy of news reports.**",
  },
};

function fillTemplate(template: string, app: AppConfig): string {
  return template
    .replace(/\{\{APP_NAME\}\}/g, app.name)
    .replace(/\{\{APP_URL\}\}/g, app.url)
    .replace(/\{\{APP_DESCRIPTION\}\}/g, app.description)
    .replace(/\{\{APP_SPECIFIC_DATA\}\}/g, app.specific_data)
    .replace(/\{\{APP_SPECIFIC_THIRD_PARTY\}\}/g, app.specific_third_party)
    .replace(/\{\{APP_SPECIFIC_DISCLAIMER\}\}/g, app.specific_disclaimer)
    .replace(/\{\{DATE\}\}/g, DATE);
}

// Generate for all apps
const templates = ["privacy-policy.md", "terms-of-service.md", "cookie-policy.md", "eula.md"];
for (const [appId, app] of Object.entries(APPS)) {
  const outDir = path.join(__dirname, "..", "generated", appId);
  fs.mkdirSync(outDir, { recursive: true });
  for (const tpl of templates) {
    const template = fs.readFileSync(path.join(TEMPLATES_DIR, tpl), "utf-8");
    const filled = fillTemplate(template, app);
    fs.writeFileSync(path.join(outDir, tpl), filled);
  }
  console.log("Generated:", appId);
}
console.log("Done — all legal docs generated");
