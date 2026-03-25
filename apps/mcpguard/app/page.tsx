import Link from "next/link";

const stats = [
  { label: "Servers Scanned", value: "12,400+" },
  { label: "Vulnerabilities Found", value: "38,000+" },
  { label: "Critical Fixes Applied", value: "9,200+" },
];

const features = [
  {
    title: "Authentication Audit",
    desc: "Detect servers accepting unauthenticated requests, weak auth schemes, and missing token rotation.",
    icon: "🔐",
  },
  {
    title: "TLS & Encryption",
    desc: "Verify HTTPS enforcement, certificate validity, and cipher suite strength.",
    icon: "🛡️",
  },
  {
    title: "Rate Limiting",
    desc: "Check whether your server enforces request throttling to prevent abuse and DoS.",
    icon: "⏱️",
  },
  {
    title: "Input Validation",
    desc: "Probe for injection vectors, oversized payloads, and malformed protocol messages.",
    icon: "🧪",
  },
  {
    title: "Capability Restrictions",
    desc: "Audit tool permissions, resource access scope, and privilege escalation paths.",
    icon: "🔒",
  },
  {
    title: "Security Headers",
    desc: "Inspect CSP, HSTS, X-Frame-Options, and other defense-in-depth headers.",
    icon: "📋",
  },
];

const steps = [
  { step: "1", title: "Enter URL", desc: "Paste your MCP server endpoint URL." },
  { step: "2", title: "We Scan", desc: "Five-layer security audit runs in seconds." },
  { step: "3", title: "Get Report", desc: "Actionable findings with fix instructions." },
];

const logos = [
  "Anthropic", "OpenAI", "Vercel", "Cloudflare", "AWS",
];

const plans = [
  {
    name: "Free",
    price: "$0",
    period: "forever",
    features: [
      "5 scans per day",
      "Basic security report",
      "Severity ratings",
      "Remediation tips",
    ],
    cta: "Start Free",
    href: "/scan",
    highlight: false,
  },
  {
    name: "Pro",
    price: "$19",
    period: "/mo",
    features: [
      "Unlimited scans",
      "Scheduled monitoring",
      "Slack & email alerts",
      "Detailed compliance report",
      "Scan history & trends",
      "Priority support",
    ],
    cta: "Start Pro Trial",
    href: "/scan",
    highlight: true,
  },
  {
    name: "Team",
    price: "$49",
    period: "/mo",
    features: [
      "Everything in Pro",
      "Up to 10 team members",
      "REST API access",
      "SOC2 & HIPAA reports",
      "Custom scan policies",
      "Dedicated support",
    ],
    cta: "Contact Sales",
    href: "/scan",
    highlight: false,
  },
];

export default function Home() {
  return (
    <div className="bg-gray-950">
      {/* Hero */}
      <section className="relative overflow-hidden px-6 py-24 text-center sm:py-32">
        <div className="absolute inset-0 -z-10 bg-[radial-gradient(ellipse_at_top,_var(--tw-gradient-stops))] from-emerald-900/20 via-gray-950 to-gray-950" />
        <div className="mx-auto max-w-3xl">
          <div className="mb-6 inline-block rounded-full border border-emerald-500/30 bg-emerald-500/10 px-4 py-1.5 text-sm font-medium text-emerald-400">
            Now scanning MCP protocol v2025.1
          </div>
          <h1 className="text-5xl font-extrabold tracking-tight sm:text-7xl">
            <span className="text-emerald-400">MCP</span>Guard
          </h1>
          <p className="mt-6 text-xl leading-relaxed text-gray-300 sm:text-2xl">
            The security scanner built for Model Context Protocol servers.
            <br className="hidden sm:block" />
            Find vulnerabilities before attackers do.
          </p>
          <p className="mt-3 text-lg text-gray-500">
            1,862 exposed servers found with zero auth last month alone.
          </p>
          <div className="mt-10 flex flex-col items-center gap-4 sm:flex-row sm:justify-center">
            <Link
              href="/scan"
              className="rounded-lg bg-emerald-500 px-8 py-4 text-lg font-semibold text-white shadow-lg shadow-emerald-500/30 transition hover:bg-emerald-400 hover:shadow-emerald-400/40"
            >
              Scan Now — Free
            </Link>
            <Link
              href="/learn"
              className="rounded-lg border border-gray-700 px-8 py-4 text-lg font-semibold text-gray-300 transition hover:border-gray-500 hover:text-white"
            >
              Learn More
            </Link>
          </div>
        </div>
      </section>

      {/* Social Proof */}
      <section className="border-y border-gray-800/50 bg-gray-900/30 px-6 py-12">
        <p className="text-center text-sm font-medium uppercase tracking-widest text-gray-500">
          Trusted by teams building with MCP
        </p>
        <div className="mt-6 flex flex-wrap items-center justify-center gap-8 sm:gap-12">
          {logos.map((name) => (
            <span
              key={name}
              className="text-lg font-semibold text-gray-600"
            >
              {name}
            </span>
          ))}
        </div>
      </section>

      {/* Stats */}
      <section className="px-6 py-16">
        <div className="mx-auto grid max-w-4xl grid-cols-1 gap-8 sm:grid-cols-3">
          {stats.map((s) => (
            <div key={s.label} className="text-center">
              <p className="text-4xl font-extrabold text-emerald-400">
                {s.value}
              </p>
              <p className="mt-1 text-sm text-gray-500">{s.label}</p>
            </div>
          ))}
        </div>
      </section>

      {/* Features Grid */}
      <section className="px-6 py-16">
        <div className="mx-auto max-w-5xl">
          <h2 className="text-center text-3xl font-bold sm:text-4xl">
            Comprehensive Security Audit
          </h2>
          <p className="mt-3 text-center text-gray-400">
            Six categories of checks designed specifically for MCP servers.
          </p>
          <div className="mt-12 grid gap-6 sm:grid-cols-2 lg:grid-cols-3">
            {features.map((f) => (
              <div
                key={f.title}
                className="rounded-xl border border-gray-800 bg-gray-900/50 p-6 transition hover:border-emerald-500/30"
              >
                <span className="text-3xl">{f.icon}</span>
                <h3 className="mt-3 text-lg font-semibold">{f.title}</h3>
                <p className="mt-2 text-sm leading-relaxed text-gray-400">
                  {f.desc}
                </p>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* How It Works */}
      <section className="border-t border-gray-800/50 bg-gray-900/30 px-6 py-16">
        <div className="mx-auto max-w-4xl">
          <h2 className="text-center text-3xl font-bold sm:text-4xl">
            How It Works
          </h2>
          <div className="mt-12 grid gap-8 sm:grid-cols-3">
            {steps.map((s) => (
              <div key={s.step} className="text-center">
                <div className="mx-auto flex h-12 w-12 items-center justify-center rounded-full bg-emerald-500/20 text-xl font-bold text-emerald-400">
                  {s.step}
                </div>
                <h3 className="mt-4 text-lg font-semibold">{s.title}</h3>
                <p className="mt-2 text-sm text-gray-400">{s.desc}</p>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* Pricing */}
      <section className="px-6 py-20" id="pricing">
        <div className="mx-auto max-w-5xl">
          <h2 className="text-center text-3xl font-bold sm:text-4xl">
            Simple Pricing
          </h2>
          <p className="mt-3 text-center text-gray-400">
            Start free. Upgrade when you need monitoring and alerts.
          </p>
          <div className="mt-12 grid gap-6 sm:grid-cols-3">
            {plans.map((plan) => (
              <div
                key={plan.name}
                className={`flex flex-col rounded-2xl border p-8 ${
                  plan.highlight
                    ? "border-emerald-500 bg-emerald-500/5 ring-1 ring-emerald-500/20"
                    : "border-gray-800 bg-gray-900/50"
                }`}
              >
                {plan.highlight && (
                  <span className="mb-4 inline-block self-start rounded-full bg-emerald-500/20 px-3 py-1 text-xs font-semibold text-emerald-400">
                    Most Popular
                  </span>
                )}
                <h3 className="text-xl font-bold">{plan.name}</h3>
                <p className="mt-2">
                  <span className="text-4xl font-extrabold">{plan.price}</span>
                  <span className="text-gray-500">{plan.period}</span>
                </p>
                <ul className="mt-6 flex-1 space-y-3">
                  {plan.features.map((f) => (
                    <li
                      key={f}
                      className="flex items-start gap-2 text-sm text-gray-300"
                    >
                      <span className="mt-0.5 text-emerald-400">✓</span>
                      {f}
                    </li>
                  ))}
                </ul>
                <Link
                  href={plan.href}
                  className={`mt-8 block rounded-lg py-3 text-center font-semibold transition ${
                    plan.highlight
                      ? "bg-emerald-500 text-white shadow-lg shadow-emerald-500/30 hover:bg-emerald-400"
                      : "border border-gray-700 text-gray-300 hover:border-gray-500 hover:text-white"
                  }`}
                >
                  {plan.cta}
                </Link>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* Footer */}
      <footer className="border-t border-gray-800/50 px-6 py-10">
        <div className="mx-auto flex max-w-5xl flex-col items-center justify-between gap-4 sm:flex-row">
          <p className="text-sm text-gray-500">
            © 2026 MCPGuard. All rights reserved.
          </p>
          <div className="flex gap-6 text-sm text-gray-500">
            <Link href="/learn" className="transition hover:text-white">
              Docs
            </Link>
            <Link href="/scan" className="transition hover:text-white">
              Scanner
            </Link>
            <Link href="/dashboard" className="transition hover:text-white">
              Dashboard
            </Link>
          </div>
        </div>
      </footer>
    </div>
  );
}
