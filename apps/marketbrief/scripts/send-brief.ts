/**
 * send-brief.ts — Read today's market brief, convert to HTML, send to all subscribers.
 *
 * Usage:
 *   npx tsx scripts/send-brief.ts [path-to-brief.md]
 *
 * Defaults to data/sample-brief.md if no path given.
 *
 * Env vars (set in .env.local or export):
 *   SMTP_HOST     — SMTP server (default: smtp.gmail.com)
 *   SMTP_PORT     — SMTP port (default: 587)
 *   SMTP_USER     — email address to send from
 *   SMTP_PASS     — app password (Gmail: use App Passwords, not account password)
 *   FROM_NAME     — sender display name (default: MarketBrief)
 */

import { readFileSync } from "fs";
import path from "path";
import nodemailer from "nodemailer";

// --- Config ---
const SMTP_HOST = process.env.SMTP_HOST || "smtp.gmail.com";
const SMTP_PORT = parseInt(process.env.SMTP_PORT || "587", 10);
const SMTP_USER = process.env.SMTP_USER || "";
const SMTP_PASS = process.env.SMTP_PASS || "";
const FROM_NAME = process.env.FROM_NAME || "MarketBrief";

if (!SMTP_USER || !SMTP_PASS) {
  console.error("ERROR: Set SMTP_USER and SMTP_PASS environment variables.");
  process.exit(1);
}

// --- Load brief ---
const briefPath = process.argv[2] || path.join(process.cwd(), "data", "sample-brief.md");
const markdown = readFileSync(briefPath, "utf-8");

// --- Markdown to HTML (simple converter, no deps) ---
function mdToHtml(md: string): string {
  let html = md
    // headings
    .replace(/^### (.+)$/gm, "<h3>$1</h3>")
    .replace(/^## (.+)$/gm, "<h2 style=\"color:#f59e0b;margin-top:24px;\">$1</h2>")
    .replace(/^# (.+)$/gm, "<h1 style=\"color:#f59e0b;\">$1</h1>")
    // bold
    .replace(/\*\*(.+?)\*\*/g, "<strong>$1</strong>")
    // italic
    .replace(/\*(.+?)\*/g, "<em>$1</em>")
    // horizontal rule
    .replace(/^---$/gm, "<hr style=\"border:1px solid #333;margin:20px 0;\">")
    // table rows (simple: | col | col |)
    .replace(/^\|(.+)\|$/gm, (_, row: string) => {
      const cells = row.split("|").map((c: string) => c.trim());
      if (cells.every((c: string) => /^-+$/.test(c))) return ""; // separator row
      const tds = cells.map((c: string) => `<td style="padding:4px 12px;border:1px solid #333;">${c}</td>`).join("");
      return `<tr>${tds}</tr>`;
    })
    // paragraphs (double newline)
    .replace(/\n\n/g, "</p><p>")
    // single newlines to <br>
    .replace(/\n/g, "<br>");

  // wrap tables
  html = html.replace(/(<tr>.*?<\/tr>(?:<br>)?)+/g, (match) => {
    const clean = match.replace(/<br>/g, "").replace(/<\/p><p>/g, "");
    return `<table style="border-collapse:collapse;margin:12px 0;">${clean}</table>`;
  });

  return `
    <div style="max-width:600px;margin:0 auto;font-family:Arial,sans-serif;color:#e5e5e5;background:#0a0a0a;padding:32px;border-radius:12px;">
      <p>${html}</p>
      <div style="margin-top:32px;padding-top:16px;border-top:1px solid #333;text-align:center;font-size:12px;color:#666;">
        <a href="#" style="color:#f59e0b;">Unsubscribe</a> &middot; MarketBrief by PandyClaw
      </div>
    </div>
  `;
}

const htmlBody = mdToHtml(markdown);

// --- Load subscribers ---
const subscribersPath = path.join(process.cwd(), "data", "subscribers.json");
const subscribers: { email: string; subscribedAt: string }[] = JSON.parse(
  readFileSync(subscribersPath, "utf-8")
);

if (subscribers.length === 0) {
  console.log("No subscribers yet. Exiting.");
  process.exit(0);
}

// --- Extract subject from first heading ---
const subjectMatch = markdown.match(/^# (.+)$/m);
const subject = subjectMatch ? subjectMatch[1] : "Your Daily MarketBrief";

// --- Send ---
const transporter = nodemailer.createTransport({
  host: SMTP_HOST,
  port: SMTP_PORT,
  secure: SMTP_PORT === 465,
  auth: { user: SMTP_USER, pass: SMTP_PASS },
});

async function sendAll() {
  console.log(`Sending "${subject}" to ${subscribers.length} subscriber(s)...`);

  let sent = 0;
  let failed = 0;

  for (const sub of subscribers) {
    try {
      await transporter.sendMail({
        from: `"${FROM_NAME}" <${SMTP_USER}>`,
        to: sub.email,
        subject,
        html: htmlBody,
        text: markdown, // plain-text fallback
      });
      console.log(`  OK: ${sub.email}`);
      sent++;
    } catch (err) {
      console.error(`  FAIL: ${sub.email} —`, (err as Error).message);
      failed++;
    }
  }

  console.log(`\nDone. Sent: ${sent}, Failed: ${failed}`);
}

sendAll();
