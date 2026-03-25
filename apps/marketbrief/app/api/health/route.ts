import { readFile } from "fs/promises";
import path from "path";

const SUBS = path.join(process.cwd(), "data", "subscribers.json");

export async function GET() {
  let count = 0;
  try { count = JSON.parse(await readFile(SUBS, "utf-8")).length; } catch {}
  return Response.json({
    status: "ok",
    app: "MarketBrief",
    subscribers: count,
    smtp_configured: !!process.env["SMTP_HOST"],
    timestamp: new Date().toISOString(),
  });
}
