import type { Metadata } from "next";
import Link from "next/link";

export const metadata: Metadata = {
  title: "MCP Security Guide — MCPGuard",
  description:
    "Learn how to secure your Model Context Protocol servers. Best practices, common vulnerabilities, and step-by-step setup guides.",
};

/* ── Content Data ──────────────────────────────────────────────────── */

const vulnerabilities = [
  {
    title: "Unauthenticated Access",
    severity: "Critical",
    description:
      "Many MCP servers ship with no authentication, allowing any client to invoke tools and read resources. This is the #1 vulnerability in production deployments.",
    fix: "Implement Bearer token or OAuth 2.0 authentication on every endpoint. Reject all unauthenticated requests with HTTP 401.",
  },
  {
    title: "Missing TLS Encryption",
    severity: "Critical",
    description:
      "MCP servers running over plain HTTP expose all traffic — including API keys, prompts, and tool outputs — to network interception.",
    fix: "Always serve over HTTPS. Use Let's Encrypt for free certificates. Configure HSTS headers to prevent protocol downgrade attacks.",
  },
  {
    title: "Unrestricted Tool Capabilities",
    severity: "High",
    description:
      "Servers that expose all tools to all clients allow privilege escalation. A compromised client can invoke admin-level operations like file deletion or system commands.",
    fix: "Use MCP's capability negotiation to scope tool access by client role. Apply the principle of least privilege.",
  },
  {
    title: "No Rate Limiting",
    severity: "High",
    description:
      "Without rate limiting, a single client can exhaust server resources or make thousands of tool calls per second, enabling denial-of-service and data exfiltration.",
    fix: "Implement per-IP and per-token rate limits. Use a token bucket algorithm. Return HTTP 429 with Retry-After headers.",
  },
  {
    title: "Input Validation Gaps",
    severity: "High",
    description:
      "Tools that accept free-form string inputs without validation are vulnerable to injection attacks — including prompt injection, path traversal, and command injection.",
    fix: "Define JSON Schema for every tool input. Validate server-side. Reject inputs that exceed size limits or contain unexpected characters.",
  },
  {
    title: "Verbose Error Messages",
    severity: "Medium",
    description:
      "Stack traces and internal paths in error responses reveal server architecture, dependency versions, and file system layout to potential attackers.",
    fix: "Return generic error messages in production. Log detailed errors server-side only. Never expose internal paths or versions.",
  },
  {
    title: "Missing Security Headers",
    severity: "Medium",
    description:
      "Absence of headers like CSP, X-Frame-Options, and HSTS reduces defense-in-depth and exposes the server to clickjacking, MIME sniffing, and protocol downgrade attacks.",
    fix: "Add Content-Security-Policy, X-Frame-Options: DENY, X-Content-Type-Options: nosniff, and Strict-Transport-Security headers to all responses.",
  },
  {
    title: "Stale Protocol Version",
    severity: "Low",
    description:
      "Running an outdated MCP protocol version means missing security patches and improvements from the latest specification revisions.",
    fix: "Keep your MCP SDK up to date. Subscribe to MCP specification release notes. Test upgrades in staging before deploying.",
  },
];

const bestPractices = [
  {
    title: "Authentication & Authorization",
    items: [
      "Use OAuth 2.0 or API key authentication on all endpoints",
      "Rotate credentials regularly (at least every 90 days)",
      "Implement role-based access control (RBAC) for tool permissions",
      "Never embed credentials in client-side code",
      "Use short-lived tokens with refresh rotation",
    ],
  },
  {
    title: "Transport Security",
    items: [
      "Always use HTTPS with TLS 1.2 or higher",
      "Enable HSTS with a minimum max-age of 1 year",
      "Use strong cipher suites (ECDHE + AES-GCM)",
      "Redirect HTTP to HTTPS automatically",
      "Pin certificates in high-security environments",
    ],
  },
  {
    title: "Input & Output Safety",
    items: [
      "Validate all tool inputs with JSON Schema",
      "Sanitize tool outputs before returning to clients",
      "Enforce maximum payload sizes (recommended: 1MB)",
      "Reject unexpected content types",
      "Log suspicious input patterns for security review",
    ],
  },
  {
    title: "Operational Security",
    items: [
      "Monitor access logs for anomalous patterns",
      "Set up alerting on authentication failures",
      "Run security scans weekly (use MCPGuard!)",
      "Keep all dependencies up to date",
      "Conduct periodic security reviews of tool implementations",
    ],
  },
];

const setupGuides = [
  {
    title: "Adding Authentication to Your MCP Server",
    steps: [
      "Install an auth middleware compatible with your MCP SDK (e.g., passport-bearer for Node.js)",
      "Generate API keys or configure OAuth 2.0 client credentials",
      "Add the middleware before your MCP route handlers",
      "Return HTTP 401 for missing/invalid tokens",
      "Test with MCPGuard to verify authentication is enforced",
    ],
  },
  {
    title: "Enabling TLS / HTTPS",
    steps: [
      "Obtain a TLS certificate (Let's Encrypt is free and automated)",
      "Configure your server or reverse proxy (Nginx, Caddy) with the certificate",
      "Redirect all HTTP traffic to HTTPS",
      "Add HSTS header: Strict-Transport-Security: max-age=31536000; includeSubDomains",
      "Verify with MCPGuard that TLS is detected and HSTS is present",
    ],
  },
  {
    title: "Implementing Rate Limiting",
    steps: [
      "Choose a rate limiting strategy: token bucket (recommended) or sliding window",
      "Set limits per IP (e.g., 60 req/min) and per API key (e.g., 1000 req/min)",
      "Return HTTP 429 Too Many Requests with a Retry-After header",
      "Consider using Redis for distributed rate limiting across multiple instances",
      "Monitor rate limit hits to detect abuse patterns",
    ],
  },
  {
    title: "Scoping Tool Capabilities",
    steps: [
      "Define roles (admin, user, readonly) with corresponding tool access lists",
      "Use MCP's capability negotiation during handshake to declare available tools per client",
      "Implement server-side enforcement — never trust client-reported capabilities",
      "Log all tool invocations with caller identity for audit trails",
      "Periodically review tool permissions against the principle of least privilege",
    ],
  },
];

/* ── Severity colors ───────────────────────────────────────────────── */

const sevColors: Record<string, string> = {
  Critical: "bg-red-500/20 text-red-400",
  High: "bg-orange-500/20 text-orange-400",
  Medium: "bg-yellow-500/20 text-yellow-400",
  Low: "bg-blue-500/20 text-blue-400",
};

/* ── Page ──────────────────────────────────────────────────────────── */

export default function LearnPage() {
  return (
    <div className="min-h-screen bg-gray-950 text-white">
      <div className="mx-auto max-w-4xl px-4 py-12 sm:px-6 sm:py-16">
        {/* Hero */}
        <div className="text-center">
          <h1 className="text-4xl font-extrabold tracking-tight sm:text-5xl">
            MCP Security Guide
          </h1>
          <p className="mt-4 text-lg text-gray-400">
            Everything you need to know about securing Model Context Protocol
            servers — from common vulnerabilities to step-by-step hardening
            guides.
          </p>
          <Link
            href="/scan"
            className="mt-6 inline-block rounded-lg bg-emerald-500 px-6 py-3 font-semibold text-white shadow-lg shadow-emerald-500/30 transition hover:bg-emerald-400"
          >
            Scan Your Server Now
          </Link>
        </div>

        {/* Common Vulnerabilities */}
        <section className="mt-16">
          <h2 className="text-2xl font-bold sm:text-3xl">
            Common Vulnerabilities
          </h2>
          <p className="mt-2 text-gray-400">
            The most frequently discovered security issues in MCP server
            deployments.
          </p>
          <div className="mt-8 space-y-4">
            {vulnerabilities.map((v) => (
              <div
                key={v.title}
                className="rounded-xl border border-gray-800 bg-gray-900/50 p-6"
              >
                <div className="flex items-center gap-3">
                  <span
                    className={`rounded px-2 py-0.5 text-xs font-semibold ${sevColors[v.severity]}`}
                  >
                    {v.severity}
                  </span>
                  <h3 className="text-lg font-semibold">{v.title}</h3>
                </div>
                <p className="mt-3 text-sm leading-relaxed text-gray-400">
                  {v.description}
                </p>
                <div className="mt-3 rounded-lg bg-gray-800/50 p-3">
                  <p className="text-xs font-semibold uppercase tracking-wider text-emerald-400">
                    Fix
                  </p>
                  <p className="mt-1 text-sm text-gray-300">{v.fix}</p>
                </div>
              </div>
            ))}
          </div>
        </section>

        {/* Best Practices */}
        <section className="mt-16">
          <h2 className="text-2xl font-bold sm:text-3xl">
            Security Best Practices
          </h2>
          <p className="mt-2 text-gray-400">
            Follow these guidelines to maintain a strong security posture.
          </p>
          <div className="mt-8 grid gap-6 sm:grid-cols-2">
            {bestPractices.map((bp) => (
              <div
                key={bp.title}
                className="rounded-xl border border-gray-800 bg-gray-900/50 p-6"
              >
                <h3 className="text-lg font-semibold">{bp.title}</h3>
                <ul className="mt-4 space-y-2">
                  {bp.items.map((item) => (
                    <li
                      key={item}
                      className="flex items-start gap-2 text-sm text-gray-400"
                    >
                      <span className="mt-0.5 text-emerald-400">•</span>
                      {item}
                    </li>
                  ))}
                </ul>
              </div>
            ))}
          </div>
        </section>

        {/* Setup Guides */}
        <section className="mt-16">
          <h2 className="text-2xl font-bold sm:text-3xl">
            Setup Guides
          </h2>
          <p className="mt-2 text-gray-400">
            Step-by-step instructions for securing your MCP server.
          </p>
          <div className="mt-8 space-y-6">
            {setupGuides.map((guide) => (
              <div
                key={guide.title}
                className="rounded-xl border border-gray-800 bg-gray-900/50 p-6"
              >
                <h3 className="text-lg font-semibold">{guide.title}</h3>
                <ol className="mt-4 space-y-3">
                  {guide.steps.map((step, i) => (
                    <li key={i} className="flex items-start gap-3 text-sm">
                      <span className="flex h-6 w-6 shrink-0 items-center justify-center rounded-full bg-emerald-500/20 text-xs font-bold text-emerald-400">
                        {i + 1}
                      </span>
                      <span className="text-gray-300">{step}</span>
                    </li>
                  ))}
                </ol>
              </div>
            ))}
          </div>
        </section>

        {/* CTA */}
        <section className="mt-16 rounded-2xl border border-emerald-500/30 bg-emerald-500/5 p-8 text-center">
          <h2 className="text-2xl font-bold">Ready to Secure Your Server?</h2>
          <p className="mt-2 text-gray-400">
            Run a free security scan and get actionable findings in seconds.
          </p>
          <Link
            href="/scan"
            className="mt-6 inline-block rounded-lg bg-emerald-500 px-8 py-4 text-lg font-semibold text-white shadow-lg shadow-emerald-500/30 transition hover:bg-emerald-400"
          >
            Scan Now — Free
          </Link>
        </section>
      </div>
    </div>
  );
}
