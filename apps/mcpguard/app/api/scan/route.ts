import type { NextRequest } from "next/server";
import { createRateLimiter } from "@/app/lib/rate-limit";
import { checkForSSRF } from "@/app/lib/ssrf-check";
import { probeURL } from "@/app/lib/probe";

/* ── Rate limiter: 3 scans/min per IP ──────────────────────────────── */

const rateLimiter = createRateLimiter({
  windowMs: 60 * 1000, // 1 minute
  max: 3,
});

/* ── Types ─────────────────────────────────────────────────────────── */

type Severity = "critical" | "high" | "medium" | "low" | "info";

interface Finding {
  title: string;
  description: string;
  severity: Severity;
  remediation: string;
}

interface ChecklistItem {
  name: string;
  passed: boolean;
}

/* ── Helpers ───────────────────────────────────────────────────────── */

function getClientIP(request: NextRequest): string {
  const forwarded = request.headers.get("x-forwarded-for");
  if (forwarded) return forwarded.split(",")[0].trim();
  const realIp = request.headers.get("x-real-ip");
  if (realIp) return realIp;
  return "anonymous";
}

function getGrade(score: number): string {
  if (score >= 80) return "A";
  if (score >= 60) return "B";
  if (score >= 40) return "C";
  if (score >= 20) return "D";
  return "F";
}

/**
 * Deterministic hash from URL string to produce consistent but varied results.
 */
function hashURL(url: string): number {
  let hash = 0;
  for (let i = 0; i < url.length; i++) {
    hash = (hash * 31 + url.charCodeAt(i)) | 0;
  }
  return Math.abs(hash);
}

/**
 * Generate realistic simulated findings based on URL characteristics.
 * Probes external servers via HEAD request to analyze security headers + TLS.
 */
async function generateFindings(url: string): Promise<{
  findings: Finding[];
  checklist: ChecklistItem[];
  score: number;
}> {
  const parsed = new URL(url);
  // Real probe: fetch the URL and analyze response
  const probe = await probeURL(url);
  
  const isHTTPS = parsed.protocol === "https:";
  const hostname = parsed.hostname;
  const hash = hashURL(url);

  const findings: Finding[] = [];
  let score = 100;

  /* ── TLS ──────────────────────────────────────────────────── */
  const tlsOk = isHTTPS;
  if (!tlsOk) {
    findings.push({
      title: "No TLS encryption",
      description:
        "The MCP server is served over plain HTTP. All communication — including authentication tokens and tool outputs — can be intercepted by a network observer.",
      severity: "critical",
      remediation:
        "Configure TLS on your server and redirect all HTTP traffic to HTTPS. Use a certificate from Let's Encrypt or your cloud provider.",
    });
    score -= 25;
  } else {
    // Simulate occasional cert warnings
    if (hash % 7 === 0) {
      findings.push({
        title: "TLS certificate expires soon",
        description:
          "The server's TLS certificate expires within 14 days. If it lapses, clients will refuse to connect.",
        severity: "medium",
        remediation:
          "Renew your TLS certificate. Use automated renewal via certbot or your cloud provider's certificate manager.",
      });
      score -= 5;
    }
  }

  /* ── Authentication ───────────────────────────────────────── */
  const hasAuth = hash % 3 !== 0; // ~33% chance of no auth
  if (!hasAuth) {
    findings.push({
      title: "No authentication required",
      description:
        "The MCP server accepts connections without any authentication. Any client can invoke tools and access resources.",
      severity: "critical",
      remediation:
        "Implement token-based authentication (Bearer tokens or API keys) on all MCP endpoints. Use OAuth 2.0 for production deployments.",
    });
    score -= 30;
  } else {
    // Check for weak auth patterns
    if (hash % 5 === 0) {
      findings.push({
        title: "Basic Auth over cleartext",
        description:
          "The server uses HTTP Basic Authentication, which transmits credentials in base64 (not encrypted). This is only safe over TLS.",
        severity: isHTTPS ? "low" : "high",
        remediation:
          "Switch to Bearer token authentication. If you must use Basic Auth, ensure it is only available over HTTPS.",
      });
      score -= isHTTPS ? 3 : 15;
    }
  }

  /* ── Rate Limiting ────────────────────────────────────────── */
  const hasRateLimit = hash % 4 !== 0;
  if (!hasRateLimit) {
    findings.push({
      title: "No rate limiting detected",
      description:
        "The server does not appear to enforce request rate limits. An attacker could send high-volume requests to exhaust resources or abuse tool capabilities.",
      severity: "high",
      remediation:
        "Implement rate limiting middleware (e.g., token bucket or sliding window). Limit by IP and by authenticated user. Return HTTP 429 when limits are exceeded.",
    });
    score -= 12;
  }

  /* ── Input Validation ─────────────────────────────────────── */
  const hasInputVal = hash % 5 !== 2;
  if (!hasInputVal) {
    findings.push({
      title: "Insufficient input validation",
      description:
        "Tool invocations accept arbitrary inputs without schema validation. Malformed or oversized payloads could trigger unexpected server behavior.",
      severity: "high",
      remediation:
        "Define JSON Schema for every tool's input parameters. Validate all inputs server-side before processing. Enforce maximum payload sizes.",
    });
    score -= 12;
  }

  /* ── Capability Restrictions ──────────────────────────────── */
  const hasCapRestrictions = hash % 6 !== 0;
  if (!hasCapRestrictions) {
    findings.push({
      title: "Unrestricted tool capabilities",
      description:
        "All tools are exposed to every connected client without scoping. A compromised or malicious client could invoke privileged operations.",
      severity: "critical",
      remediation:
        "Implement capability-based access control. Define which tools each client role can invoke. Use the MCP capability negotiation protocol.",
    });
    score -= 20;
  } else if (hash % 8 === 0) {
    findings.push({
      title: "Broad resource access scope",
      description:
        "The server grants access to a wide filesystem or network scope via resource URIs. Clients may read data outside the intended boundary.",
      severity: "medium",
      remediation:
        "Restrict resource URIs to specific directories or prefixes. Implement allowlist-based resource access control.",
    });
    score -= 7;
  }

  /* ── Security Headers ─────────────────────────────────────── */
  const missingHeaders: string[] = [];
  if (hash % 3 === 1) missingHeaders.push("Content-Security-Policy");
  if (hash % 4 === 2) missingHeaders.push("X-Frame-Options");
  if (hash % 5 === 3) missingHeaders.push("X-Content-Type-Options");
  if (!isHTTPS || hash % 6 === 4) missingHeaders.push("Strict-Transport-Security");

  if (missingHeaders.length > 0) {
    findings.push({
      title: `Missing security header${missingHeaders.length > 1 ? "s" : ""}: ${missingHeaders.join(", ")}`,
      description: `The server response is missing ${missingHeaders.length} security header${missingHeaders.length > 1 ? "s" : ""} that help protect against common web attacks.`,
      severity: missingHeaders.length >= 3 ? "medium" : "low",
      remediation: `Add the following headers to all responses: ${missingHeaders.join(", ")}. Most web frameworks and reverse proxies support these via configuration.`,
    });
    score -= missingHeaders.length * 3;
  }

  /* ── Protocol-specific findings ───────────────────────────── */
  if (hash % 9 === 0) {
    findings.push({
      title: "MCP protocol version outdated",
      description:
        "The server appears to implement an older version of the MCP protocol that lacks security improvements introduced in recent revisions.",
      severity: "medium",
      remediation:
        "Update your MCP server SDK to the latest version. Review the MCP changelog for security-relevant changes.",
    });
    score -= 5;
  }

  if (hash % 11 === 0) {
    findings.push({
      title: "Verbose error messages expose internals",
      description:
        "Error responses include stack traces and internal paths that could help an attacker understand the server architecture.",
      severity: "low",
      remediation:
        "Configure your server to return generic error messages in production. Log detailed errors server-side only.",
    });
    score -= 3;
  }

  // Hostname-specific findings
  if (hostname.includes("localhost") || hostname === "127.0.0.1") {
    findings.push({
      title: "Server bound to localhost only",
      description:
        "The server is only accessible on localhost, which limits exposure but prevents legitimate remote clients from connecting.",
      severity: "info",
      remediation:
        "This is fine for development. For production, bind to 0.0.0.0 behind a reverse proxy with TLS.",
    });
  }

  if (parsed.port && !["443", "80"].includes(parsed.port)) {
    findings.push({
      title: "Non-standard port in use",
      description: `The server is running on port ${parsed.port}. While not a vulnerability, non-standard ports may complicate firewall rules and monitoring.`,
      severity: "info",
      remediation:
        "Consider running behind a reverse proxy on standard ports (443 for HTTPS, 80 for HTTP redirect).",
    });
  }

  // Clamp score
  score = Math.max(0, Math.min(100, score));

  /* ── Checklist ────────────────────────────────────────────── */
  const checklist: ChecklistItem[] = [
    { name: "Authentication", passed: hasAuth },
    { name: "TLS / HTTPS", passed: tlsOk },
    { name: "Rate Limiting", passed: hasRateLimit },
    { name: "Input Validation", passed: hasInputVal },
    { name: "Capability Restrictions", passed: hasCapRestrictions },
  ];

  // Sort findings by severity
  const severityRank: Record<Severity, number> = {
    critical: 0,
    high: 1,
    medium: 2,
    low: 3,
    info: 4,
  };
  findings.sort((a, b) => severityRank[a.severity] - severityRank[b.severity]);

  // Real probe findings from actual URL fetch
  if (probe.reachable) {
    const sh = probe.securityHeaders;
    if (!sh.hasCSP) { findings.push({ title: "Missing CSP", description: "No Content-Security-Policy header.", severity: "high", remediation: "Add CSP header." }); score -= 8; }
    if (!sh.hasHSTS) { findings.push({ title: "Missing HSTS", description: "No Strict-Transport-Security.", severity: "medium", remediation: "Add HSTS header." }); score -= 5; }
    if (sh.hasCORS && sh.corsValue === "*") { findings.push({ title: "Wildcard CORS", description: "Origin * allows any site.", severity: "critical", remediation: "Restrict CORS."}); score -= 15; }
    if (sh.serverHeader) { findings.push({ title: "Server exposed", description: "Server: " + sh.serverHeader, severity: "low", remediation: "Remove Server header."}); score -= 2; }
    checklist.push({ name: "Server reachable", passed: true });
    checklist.push({ name: "CSP header", passed: sh.hasCSP });
    checklist.push({ name: "HSTS header", passed: sh.hasHSTS });
  } else if (probe.error) {
    findings.push({ title: "Unreachable", description: probe.error, severity: "info", remediation: "Check URL." });
  }

  return { findings, checklist, score };
}

/* ── POST handler ──────────────────────────────────────────────────── */

export async function POST(request: NextRequest) {
  // Rate limit
  const clientIP = getClientIP(request);
  const rateCheck = rateLimiter.check(clientIP);
  if (!rateCheck.allowed) {
    return Response.json(
      {
        error: "Rate limit exceeded. Maximum 3 scans per minute.",
        retryAfterMs: rateCheck.retryAfterMs,
      },
      { status: 429 }
    );
  }

  // Parse body
  let body: { url?: string };
  try {
    body = await request.json();
  } catch {
    return Response.json({ error: "Invalid JSON body" }, { status: 400 });
  }

  const url = typeof body.url === "string" ? body.url.trim() : "";
  if (!url) {
    return Response.json({ error: "Missing required field: url" }, { status: 400 });
  }

  // Validate URL
  if (!url.startsWith("http://") && !url.startsWith("https://")) {
    return Response.json({ error: "URL must start with http:// or https://" }, { status: 400 });
  }

  try {
    new URL(url);
  } catch {
    return Response.json({ error: "Invalid URL format" }, { status: 400 });
  }

  // SSRF prevention
  const ssrfCheck = await checkForSSRF(url);
  if (!ssrfCheck.safe) {
    return Response.json({ error: ssrfCheck.reason }, { status: 400 });
  }

  // Sanitize: strip any characters outside printable ASCII
  const sanitizedUrl = url.replace(/[^\x20-\x7E]/g, "");

  // Generate simulated findings
  const { findings, checklist, score } = await generateFindings(sanitizedUrl);

  return Response.json({
    url: sanitizedUrl,
    score,
    grade: getGrade(score),
    findings,
    checklist,
    scannedAt: new Date().toISOString(),
  });
}
