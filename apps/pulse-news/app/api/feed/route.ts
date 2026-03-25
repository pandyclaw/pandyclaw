import { type NextRequest } from "next/server";
import { readFile } from "fs/promises";
import path from "path";
import { createRateLimiter } from "../../lib/rate-limit";
import { getClientIp } from "../../lib/client-ip";

const CARDS_FILE = path.join(process.cwd(), "data", "cards.json");
const VALID_CATEGORIES = new Set([
  "markets", "crypto", "ai", "business", "world", "health", "realestate", "sidehustles",
]);
const MAX_TOPICS = 8; // Can't request more topics than exist

// 100 requests/minute per IP
const feedLimiter = createRateLimiter({ windowMs: 60_000, max: 100 });

interface Card {
  id: string;
  category: string;
  headline: string;
  summary: string;
  full_text: string;
  source: string;
  time: string;
  sentiment: string;
  url: string;
}

export async function GET(request: NextRequest) {
  // Rate limit check
  const ip = getClientIp(request);
  const { allowed, remaining } = feedLimiter.check(ip);

  if (!allowed) {
    return Response.json(
      { error: "Too many requests. Please try again later." },
      {
        status: 429,
        headers: { "X-RateLimit-Remaining": String(remaining) },
      }
    );
  }

  // Read and validate topics param
  const topicsParam = request.nextUrl.searchParams.get("topics") ?? "";

  // Sanitize: only allow alphanumeric characters and commas
  if (topicsParam && !/^[a-zA-Z0-9,]+$/.test(topicsParam)) {
    return Response.json(
      { error: "Invalid topics parameter. Only alphanumeric characters and commas are allowed." },
      { status: 400 }
    );
  }

  const topics = topicsParam
    ? topicsParam
        .split(",")
        .map((t) => t.trim().toLowerCase())
        .filter(Boolean)
        .slice(0, MAX_TOPICS)
    : [];

  // Validate each topic against known categories
  for (const topic of topics) {
    if (!VALID_CATEGORIES.has(topic)) {
      return Response.json(
        { error: `Unknown topic: ${topic}` },
        { status: 400 }
      );
    }
  }

  try {
    const raw = await readFile(CARDS_FILE, "utf-8");
    const allCards: Card[] = JSON.parse(raw);

    // Filter by selected topics (return all if no topics specified)
    let filtered: Card[];
    if (topics.length > 0) {
      filtered = allCards.filter((card) => topics.includes(card.category));
    } else {
      filtered = allCards;
    }

    // Shuffle for variety, then take 10-15 cards
    const shuffled = filtered.sort(() => Math.random() - 0.5);
    const count = Math.min(
      shuffled.length,
      Math.floor(Math.random() * 6) + 10 // 10-15
    );
    const cards = shuffled.slice(0, count);

    return Response.json(
      { cards },
      {
        status: 200,
        headers: { "X-RateLimit-Remaining": String(remaining) },
      }
    );
  } catch {
    return Response.json(
      { error: "Failed to load news feed." },
      { status: 500 }
    );
  }
}
