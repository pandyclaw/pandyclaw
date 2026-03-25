import { type NextRequest } from "next/server";
import { readFile, writeFile } from "fs/promises";
import path from "path";
import { createRateLimiter } from "../../lib/rate-limit";
import { getClientIp } from "../../lib/client-ip";

const DATA_FILE = path.join(process.cwd(), "data", "subscribers.json");
const MAX_EMAIL_LENGTH = 254; // RFC 5321 maximum
const MAX_BODY_SIZE = 1024; // 1KB — more than enough for { email, website }
const MAX_SUBSCRIBERS = 50_000; // Safety cap on file size

// 5 signups per IP per hour
const subscribeLimiter = createRateLimiter({ windowMs: 3_600_000, max: 5 });

const DISPOSABLE_DOMAINS = new Set([
  "mailinator.com",
  "tempmail.com",
  "throwaway.email",
  "guerrillamail.com",
  "sharklasers.com",
  "yopmail.com",
  "10minutemail.com",
  "trashmail.com",
  "fakeinbox.com",
  "maildrop.cc",
]);

interface Subscriber {
  email: string;
  subscribedAt: string;
}

// Simple mutex to prevent concurrent file writes
let writeLock: Promise<void> = Promise.resolve();

async function getSubscribers(): Promise<Subscriber[]> {
  try {
    const data = await readFile(DATA_FILE, "utf-8");
    return JSON.parse(data);
  } catch {
    return [];
  }
}

async function saveSubscribers(subscribers: Subscriber[]) {
  await writeFile(DATA_FILE, JSON.stringify(subscribers, null, 2), "utf-8");
}

export async function POST(request: NextRequest) {
  try {
    // Guard against oversized payloads
    const contentLength = request.headers.get("content-length");
    if (contentLength && parseInt(contentLength, 10) > MAX_BODY_SIZE) {
      return Response.json(
        { error: "Request too large." },
        { status: 413 }
      );
    }

    const body = await request.json();

    // Honeypot: if bot fills in hidden 'website' field, silently accept
    if (body.website && typeof body.website === "string" && body.website.trim() !== "") {
      return Response.json(
        { message: "You're in! Watch your inbox for Pulse." },
        { status: 201 }
      );
    }

    // Rate limit check
    const ip = getClientIp(request);
    const { allowed } = subscribeLimiter.check(ip);

    if (!allowed) {
      return Response.json(
        { error: "Too many signup attempts. Please try again later." },
        { status: 429 }
      );
    }

    const { email } = body;

    if (!email || typeof email !== "string") {
      return Response.json(
        { error: "Email is required." },
        { status: 400 }
      );
    }

    const trimmed = email.trim().toLowerCase();

    // Length check
    if (trimmed.length > MAX_EMAIL_LENGTH) {
      return Response.json(
        { error: "Email address is too long." },
        { status: 400 }
      );
    }

    // Basic email validation
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(trimmed)) {
      return Response.json(
        { error: "Invalid email address." },
        { status: 400 }
      );
    }

    // Disposable email domain check
    const domain = trimmed.split("@")[1];
    if (DISPOSABLE_DOMAINS.has(domain)) {
      return Response.json(
        { error: "Please use a permanent email address." },
        { status: 400 }
      );
    }

    // Serialize file access to prevent race conditions
    const result = await new Promise<Response>((resolve) => {
      writeLock = writeLock.then(async () => {
        const subscribers = await getSubscribers();

        // Dedupe
        if (subscribers.some((s) => s.email === trimmed)) {
          resolve(
            Response.json(
              { message: "You're already subscribed! Check your inbox." },
              { status: 200 }
            )
          );
          return;
        }

        // Cap subscriber count
        if (subscribers.length >= MAX_SUBSCRIBERS) {
          resolve(
            Response.json(
              { error: "Subscriber list is full. Please try again later." },
              { status: 503 }
            )
          );
          return;
        }

        subscribers.push({
          email: trimmed,
          subscribedAt: new Date().toISOString(),
        });

        await saveSubscribers(subscribers);

        resolve(
          Response.json(
            { message: "You're in! Watch your inbox for Pulse." },
            { status: 201 }
          )
        );
      });
    });

    return result;
  } catch {
    return Response.json(
      { error: "Something went wrong. Try again." },
      { status: 500 }
    );
  }
}
