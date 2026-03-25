import { NextRequest } from "next/server";
import { readFileSync, writeFileSync } from "fs";
import { join } from "path";
import { createRateLimiter } from "@/app/lib/rate-limit";
import { stripHtml } from "@/app/lib/sanitize";

interface WaitlistEntry {
  email: string;
  business_name: string;
  signedUpAt: string;
}

const rateLimiter = createRateLimiter({ windowMs: 60 * 60 * 1000, max: 5 });

const DISPOSABLE_DOMAINS = [
  "mailinator.com",
  "tempmail.com",
  "throwaway.email",
  "guerrillamail.com",
  "yopmail.com",
  "10minutemail.com",
  "trashmail.com",
  "maildrop.cc",
];

const EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

const WAITLIST_PATH = join(process.cwd(), "data", "waitlist.json");

function getClientIp(request: NextRequest): string {
  const forwarded = request.headers.get("x-forwarded-for");
  if (forwarded) return forwarded.split(",")[0].trim();
  const realIp = request.headers.get("x-real-ip");
  if (realIp) return realIp.trim();
  return "anonymous";
}

function readWaitlist(): WaitlistEntry[] {
  try {
    const data = readFileSync(WAITLIST_PATH, "utf-8");
    return JSON.parse(data);
  } catch {
    return [];
  }
}

function writeWaitlist(entries: WaitlistEntry[]): void {
  writeFileSync(WAITLIST_PATH, JSON.stringify(entries, null, 2) + "\n", "utf-8");
}

export async function POST(request: NextRequest) {
  try {
    const body = await request.json();

    // Honeypot: if website field has content, silently accept
    if (body.website) {
      return Response.json(
        { message: "Thanks! You're on the waitlist." },
        { status: 201 }
      );
    }

    // Rate limit
    const ip = getClientIp(request);
    const rateCheck = rateLimiter.check(ip);
    if (!rateCheck.allowed) {
      const retryAfter = Math.ceil(rateCheck.retryAfterMs / 1000);
      return Response.json(
        {
          error: "Rate limit exceeded. Please try again later.",
          retry_after: retryAfter,
        },
        { status: 429 }
      );
    }

    const { email, business_name } = body;

    // Validate email
    if (!email || typeof email !== "string") {
      return Response.json(
        { error: "Email is required." },
        { status: 400 }
      );
    }

    const trimmedEmail = email.trim().toLowerCase();
    if (!EMAIL_REGEX.test(trimmedEmail)) {
      return Response.json(
        { error: "Invalid email format." },
        { status: 400 }
      );
    }

    // Check disposable email domains
    const domain = trimmedEmail.split("@")[1];
    if (DISPOSABLE_DOMAINS.includes(domain)) {
      return Response.json(
        { error: "Disposable email addresses are not allowed." },
        { status: 400 }
      );
    }

    // Validate business_name
    if (!business_name || typeof business_name !== "string") {
      return Response.json(
        { error: "Business name is required." },
        { status: 400 }
      );
    }

    const sanitizedBusinessName = stripHtml(business_name);
    if (sanitizedBusinessName.length === 0) {
      return Response.json(
        { error: "Business name is required." },
        { status: 400 }
      );
    }

    if (sanitizedBusinessName.length > 200) {
      return Response.json(
        { error: "Business name must be 200 characters or less." },
        { status: 400 }
      );
    }

    // Read existing waitlist and deduplicate
    const waitlist = readWaitlist();
    const exists = waitlist.some((entry) => entry.email === trimmedEmail);
    if (exists) {
      return Response.json(
        { message: "Thanks! You're on the waitlist." },
        { status: 201 }
      );
    }

    // Add new entry
    waitlist.push({
      email: trimmedEmail,
      business_name: sanitizedBusinessName,
      signedUpAt: new Date().toISOString(),
    });

    writeWaitlist(waitlist);

    return Response.json(
      { message: "Thanks! You're on the waitlist." },
      { status: 201 }
    );
  } catch {
    return Response.json(
      { error: "Invalid request body." },
      { status: 400 }
    );
  }
}
