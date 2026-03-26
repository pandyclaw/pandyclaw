import { NextRequest, NextResponse } from "next/server";

const DISCORD_WEBHOOK_URL = process.env.DISCORD_SUPPORT_WEBHOOK_URL || "";

export async function POST(req: NextRequest) {
  try {
    const { email, subject, message, userId, appVersion, deviceInfo } = await req.json();
    
    if (!email || !message) {
      return NextResponse.json({ error: "Email and message required" }, { status: 400 });
    }

    // Send to Discord webhook for auto-investigation
    if (DISCORD_WEBHOOK_URL) {
      await fetch(DISCORD_WEBHOOK_URL, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          content: `🎫 **Support Ticket** — ${req.nextUrl.hostname}\n**From:** ${email}\n**Subject:** ${subject || "No subject"}\n**User ID:** ${userId || "anonymous"}\n**App Version:** ${appVersion || "unknown"}\n**Device:** ${deviceInfo || "unknown"}\n\n${message}`,
        }),
      });
    }

    return NextResponse.json({ success: true, message: "Your message has been received. We'll get back to you shortly." });
  } catch {
    return NextResponse.json({ error: "Failed to submit" }, { status: 500 });
  }
}
