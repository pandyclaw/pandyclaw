import { type NextRequest } from "next/server";
import { filterSignals, getSignalById, signals } from "@/lib/mock-data";

// Simple in-memory rate limiter
const rateMap = new Map<string, { count: number; reset: number }>();
const RATE_LIMIT = 60;
const WINDOW_MS = 60_000;

function checkRate(ip: string): boolean {
  const now = Date.now();
  const entry = rateMap.get(ip);
  if (!entry || now > entry.reset) {
    rateMap.set(ip, { count: 1, reset: now + WINDOW_MS });
    return true;
  }
  entry.count++;
  return entry.count <= RATE_LIMIT;
}

export async function GET(request: NextRequest) {
  const ip = request.headers.get("x-forwarded-for") ?? "127.0.0.1";
  if (!checkRate(ip)) {
    return Response.json(
      { error: "Rate limit exceeded. Try again later." },
      { status: 429, headers: { "Retry-After": "60" } }
    );
  }

  const { searchParams } = request.nextUrl;
  const id = searchParams.get("id");

  if (id) {
    const signal = getSignalById(id);
    if (!signal) {
      return Response.json({ error: "Signal not found" }, { status: 404 });
    }
    return Response.json({ signal });
  }

  const sector = searchParams.get("sector") ?? undefined;
  const type = searchParams.get("type") ?? undefined;
  const direction = searchParams.get("direction") ?? undefined;
  const minStrengthRaw = searchParams.get("minStrength");
  const minStrength = minStrengthRaw ? parseInt(minStrengthRaw, 10) : undefined;

  if (minStrength !== undefined && (isNaN(minStrength) || minStrength < 0 || minStrength > 100)) {
    return Response.json({ error: "minStrength must be 0-100" }, { status: 400 });
  }

  const filtered = filterSignals({ sector, type, minStrength, direction });

  return Response.json({
    signals: filtered,
    total: filtered.length,
    allTotal: signals.length,
    filters: { sector, type, minStrength, direction },
  });
}
