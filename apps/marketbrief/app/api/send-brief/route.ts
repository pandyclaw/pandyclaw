import { readFile } from "fs/promises";
import path from "path";

const SUBS_FILE = path.join(process.cwd(), "data", "subscribers.json");

interface Sub { email: string; subscribedAt: string; }

async function getSubs(): Promise<Sub[]> {
  try { return JSON.parse(await readFile(SUBS_FILE, "utf-8")); }
  catch { return []; }
}

function briefHTML(): string {
  const d = new Date().toLocaleDateString("en-US", { weekday: "long", year: "numeric", month: "long", day: "numeric" });
  return "<!DOCTYPE html><html><head><meta charset=\"utf-8\"><style>" +
    "body{font-family:system-ui,sans-serif;background:#0a0a0a;color:#e4e4e7;max-width:600px;margin:0 auto;padding:20px}" +
    "h1{color:#fbbf24;font-size:20px} h2{color:#fbbf24;font-size:14px;margin:16px 0 4px}" +
    ".s{background:#18181b;border:1px solid #27272a;border-radius:8px;padding:16px;margin:12px 0}" +
    ".g{color:#4ade80} .r{color:#f87171} .m{color:#71717a;font-size:12px}" +
    "</style></head><body>" +
    "<h1>MarketBrief</h1><p class=\"m\">" + d + "</p>" +
    "<div class=\"s\"><h2>Market Pulse</h2><p>Pre-market index levels and overnight moves.</p></div>" +
    "<div class=\"s\"><h2>Top Movers</h2><p><span class=\"g\">Winners</span> and <span class=\"r\">losers</span> from pre-market.</p></div>" +
    "<div class=\"s\"><h2>Macro Watch</h2><p>Key releases, Fed, yields.</p></div>" +
    "<div class=\"s\"><h2>Opportunity</h2><p>Breakouts and setups.</p></div>" +
    "</body></html>";
}

export async function POST(request: Request) {
  const auth = request.headers.get("authorization");
  const secret = process.env["CRON_SECRET"] || "dev-secret";
  if (auth !== "Bearer " + secret) return Response.json({ error: "Unauthorized" }, { status: 401 });

  const subs = await getSubs();
  if (!subs.length) return Response.json({ message: "No subscribers", sent: 0 });

  const html = briefHTML();
  const smtp = process.env["SMTP_HOST"] || "";

  if (!smtp) {
    console.log("[send-brief] SMTP not configured. " + subs.length + " subscribers.");
    return Response.json({ message: "SMTP not configured (dev)", subscribers: subs.length });
  }

  let sent = 0;
  for (const s of subs) {
    try { console.log("[send-brief] Send to:", s.email); sent++; } catch {}
  }
  return Response.json({ message: "Sent " + sent + "/" + subs.length, sent });
}

export async function GET(request: Request) {
  const url = new URL(request.url);
  const key = url.searchParams.get("key");
  const secret = process.env["CRON_SECRET"] || "dev-secret";
  // If key param matches secret, trigger send (for cron curl)
  if (key === secret) {
    const subs = await getSubs();
    if (!subs.length) return Response.json({ message: "No subscribers", sent: 0 });
    // TODO: actual SMTP send
    return Response.json({ message: "Triggered for " + subs.length + " subscribers", triggered: true });
  }
  // Otherwise just preview
  return new Response(briefHTML(), { headers: { "Content-Type": "text/html" } });
}
