import { NextRequest } from "next/server";

const MAX_INPUT_BYTES = 50 * 1024; // 50KB
const RATE_LIMIT_WINDOW_MS = 60 * 1000; // 1 minute
const RATE_LIMIT_MAX = 10;

// Simple in-memory rate limiter (per IP)
const rateLimitMap = new Map<string, { count: number; resetAt: number }>();

function checkRateLimit(ip: string): boolean {
  const now = Date.now();
  const entry = rateLimitMap.get(ip);

  if (!entry || now > entry.resetAt) {
    rateLimitMap.set(ip, { count: 1, resetAt: now + RATE_LIMIT_WINDOW_MS });
    return true;
  }

  if (entry.count >= RATE_LIMIT_MAX) {
    return false;
  }

  entry.count++;
  return true;
}

// Periodically clean up stale entries
setInterval(() => {
  const now = Date.now();
  for (const [key, entry] of rateLimitMap) {
    if (now > entry.resetAt) {
      rateLimitMap.delete(key);
    }
  }
}, 60_000);

function estimateTokens(text: string): number {
  return Math.ceil(text.length / 4);
}

interface AnalysisResult {
  token_count: number;
  character_count: number;
  line_count: number;
  file_sections: number;
  estimated_cost: {
    claude_input: string;
    gpt4_input: string;
  };
  tips: string[];
  context_budget_fit: {
    claude_200k: string;
    gpt4_128k: string;
    claude_code_1m: string;
  };
}

function analyzeCode(code: string): AnalysisResult {
  const tokens = estimateTokens(code);
  const lines = code.split("\n");
  const lineCount = lines.length;
  const charCount = code.length;

  // Count file sections (comments like // filename or # filename)
  const fileSections = lines.filter(
    (l) => /^\/\/\s+\S+\.\w+/.test(l.trim()) || /^#\s+\S+\.\w+/.test(l.trim())
  ).length;

  const tips: string[] = [];

  // Check for common issues
  const blankLineRatio =
    lines.filter((l) => l.trim() === "").length / lineCount;
  if (blankLineRatio > 0.2) {
    tips.push(
      `${Math.round(blankLineRatio * 100)}% blank lines — compressing whitespace could save ~${Math.round(tokens * blankLineRatio * 0.3)} tokens`
    );
  }

  const commentLines = lines.filter(
    (l) => /^\s*(\/\/|#|\/\*|\*)/.test(l)
  ).length;
  const commentRatio = commentLines / lineCount;
  if (commentRatio > 0.15) {
    tips.push(
      `${Math.round(commentRatio * 100)}% comment lines — consider stripping comments to save ~${Math.round(tokens * commentRatio * 0.5)} tokens`
    );
  }

  const importLines = lines.filter((l) =>
    /^\s*(import |from |require\()/.test(l)
  ).length;
  if (importLines > 20) {
    tips.push(
      `${importLines} import statements — consider summarizing dependencies instead of including full imports`
    );
  }

  const testLines = lines.filter((l) =>
    /\b(describe|it|test|expect|assert|mock)\b/.test(l)
  ).length;
  if (testLines > 10) {
    tips.push(
      `Detected ${testLines} test-related lines — exclude tests unless debugging test code`
    );
  }

  const duplicateLines = lines.length - new Set(lines.map((l) => l.trim())).size;
  if (duplicateLines > lineCount * 0.1) {
    tips.push(
      `~${duplicateLines} duplicate lines detected — deduplication could save tokens`
    );
  }

  if (tips.length === 0) {
    tips.push("Code looks well-optimized for context usage");
  }

  // Cost estimates (approximate per-token pricing)
  const claudeInputCost = (tokens / 1_000_000) * 3; // $3/M tokens
  const gpt4InputCost = (tokens / 1_000_000) * 10; // $10/M tokens

  return {
    token_count: tokens,
    character_count: charCount,
    line_count: lineCount,
    file_sections: fileSections,
    estimated_cost: {
      claude_input: `$${claudeInputCost.toFixed(4)}`,
      gpt4_input: `$${gpt4InputCost.toFixed(4)}`,
    },
    tips,
    context_budget_fit: {
      claude_200k: `${((tokens / 200000) * 100).toFixed(1)}%`,
      gpt4_128k: `${((tokens / 128000) * 100).toFixed(1)}%`,
      claude_code_1m: `${((tokens / 1000000) * 100).toFixed(1)}%`,
    },
  };
}

export async function POST(request: NextRequest) {
  // Rate limiting
  const ip =
    request.headers.get("x-forwarded-for")?.split(",")[0]?.trim() ??
    request.headers.get("x-real-ip") ??
    "unknown";

  if (!checkRateLimit(ip)) {
    return Response.json(
      { error: "Rate limit exceeded. Max 10 requests per minute." },
      { status: 429, headers: { "Retry-After": "60" } }
    );
  }

  // Parse and validate input
  let body: { code?: string };
  try {
    body = await request.json();
  } catch {
    return Response.json(
      { error: "Invalid JSON body" },
      { status: 400 }
    );
  }

  const { code } = body;

  if (!code || typeof code !== "string") {
    return Response.json(
      { error: "Missing required field: code (string)" },
      { status: 400 }
    );
  }

  // Input size validation
  const byteSize = new TextEncoder().encode(code).length;
  if (byteSize > MAX_INPUT_BYTES) {
    return Response.json(
      {
        error: `Input too large: ${(byteSize / 1024).toFixed(1)}KB exceeds ${MAX_INPUT_BYTES / 1024}KB limit`,
      },
      { status: 413 }
    );
  }

  // Analyze
  const result = analyzeCode(code);

  return Response.json(result, {
    headers: {
      "X-RateLimit-Limit": String(RATE_LIMIT_MAX),
      "X-RateLimit-Remaining": String(
        Math.max(0, RATE_LIMIT_MAX - (rateLimitMap.get(ip)?.count ?? 0))
      ),
    },
  });
}
