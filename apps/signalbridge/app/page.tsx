import Link from "next/link";

const features = [
  {
    title: "Prediction Signals",
    desc: "Aggregate odds from top prediction markets and translate them into actionable trading signals.",
    icon: "\u{1F4CA}",
  },
  {
    title: "Quant Overlays",
    desc: "Layer technical indicators, VWAP bands, and momentum scores on every signal for extra conviction.",
    icon: "\u{1F4C8}",
  },
  {
    title: "Smart Alerts",
    desc: "Get notified the moment prediction and price signals converge on the same thesis.",
    icon: "\u{1F514}",
  },
  {
    title: "Dual-Lens Analysis",
    desc: "See every market move through two powerful lenses — crowd intelligence and quantitative signals.",
    icon: "\u{1F50D}",
  },
  {
    title: "Watchlist & Alerts",
    desc: "Track signals that matter to you. Set price targets and odds thresholds for instant notifications.",
    icon: "\u{2B50}",
  },
  {
    title: "API Access",
    desc: "Programmatic access to signal data for your own models, backtests, and trading systems.",
    icon: "\u{1F527}",
  },
];

const testimonials = [
  {
    name: "Sarah K.",
    role: "Portfolio Manager, Apex Capital",
    quote:
      "SignalBridge caught the Fed pivot signal 3 weeks before the market moved. The convergence alerts alone are worth the subscription.",
  },
  {
    name: "Marcus T.",
    role: "Quant Trader",
    quote:
      "I was manually scraping prediction markets and correlating with TA. SignalBridge does it 10x better, in real time.",
  },
  {
    name: "Elena R.",
    role: "Hedge Fund Analyst",
    quote:
      "The dual-axis charts showing odds vs price are incredibly powerful. You see the divergences instantly.",
  },
];

const plans = [
  {
    name: "Free",
    price: "$0",
    period: "forever",
    features: ["5 signals per day", "Delayed data (15 min)", "Basic dashboard", "Community support"],
    cta: "Get Started",
    highlight: false,
  },
  {
    name: "Pro",
    price: "$39",
    period: "/mo",
    features: [
      "Unlimited signals",
      "Real-time data",
      "Custom alerts & watchlist",
      "Signal convergence alerts",
      "Priority support",
      "30-day history",
    ],
    cta: "Start Free Trial",
    highlight: true,
  },
  {
    name: "Fund",
    price: "$199",
    period: "/mo",
    features: [
      "Everything in Pro",
      "Full API access",
      "Bulk data export",
      "Custom model inputs",
      "90-day deep history",
      "Dedicated account manager",
    ],
    cta: "Contact Sales",
    highlight: false,
  },
];

export default function Home() {
  return (
    <div className="min-h-screen bg-[#0a0e17] text-white flex flex-col">
      {/* Nav */}
      <nav className="flex items-center justify-between px-8 py-5 border-b border-white/5">
        <div className="text-xl font-bold tracking-tight">
          <span className="text-emerald-400">Signal</span>Bridge
        </div>
        <div className="flex items-center gap-6 text-sm text-gray-400">
          <a href="#features" className="hover:text-white transition">
            Features
          </a>
          <a href="#pricing" className="hover:text-white transition">
            Pricing
          </a>
          <Link
            href="/dashboard"
            className="ml-2 px-4 py-2 rounded-lg bg-emerald-500/10 text-emerald-400 border border-emerald-500/20 hover:bg-emerald-500/20 transition text-sm font-medium"
          >
            Live Demo
          </Link>
        </div>
      </nav>

      {/* Hero */}
      <main className="flex-1">
        <section className="flex flex-col items-center justify-center px-6 text-center pt-20 pb-16">
          <div className="max-w-3xl mx-auto">
            <div className="inline-flex items-center gap-2 px-3 py-1 mb-8 rounded-full border border-blue-500/20 bg-blue-500/5 text-blue-400 text-xs font-medium tracking-wide uppercase">
              <span className="w-1.5 h-1.5 rounded-full bg-blue-400 animate-pulse" />
              Now in Beta
            </div>

            <h1 className="text-5xl sm:text-6xl font-bold leading-tight tracking-tight mb-6">
              Prediction Markets Meet{" "}
              <span className="bg-gradient-to-r from-emerald-400 to-blue-400 bg-clip-text text-transparent">
                Stock Analysis
              </span>
            </h1>

            <p className="text-lg text-gray-400 leading-relaxed max-w-2xl mx-auto mb-10">
              SignalBridge fuses real-time prediction market data with quantitative stock signals to
              surface high-conviction trade ideas before the crowd catches on. One dashboard, two
              powerful lenses on every market move.
            </p>

            <div className="flex items-center justify-center gap-4">
              <Link
                href="/dashboard"
                className="inline-block px-8 py-4 rounded-xl bg-gradient-to-r from-emerald-500 to-blue-500 text-white font-semibold text-lg shadow-lg shadow-emerald-500/20 hover:shadow-emerald-500/30 hover:scale-105 transition-all duration-200"
              >
                Try Live Demo
              </Link>
              <a
                href="#pricing"
                className="inline-block px-8 py-4 rounded-xl border border-white/10 text-gray-300 font-semibold text-lg hover:bg-white/5 transition"
              >
                View Pricing
              </a>
            </div>

            <p className="mt-4 text-sm text-gray-500">
              Free during beta &middot; No credit card required
            </p>
          </div>
        </section>

        {/* Live demo preview */}
        <section className="max-w-5xl mx-auto px-6 mb-20">
          <div className="rounded-2xl border border-white/10 bg-white/[0.02] p-1 shadow-2xl shadow-emerald-500/5">
            <div className="rounded-xl bg-[#0d1117] p-6">
              <div className="flex items-center gap-2 mb-4">
                <span className="w-3 h-3 rounded-full bg-red-500/60" />
                <span className="w-3 h-3 rounded-full bg-yellow-500/60" />
                <span className="w-3 h-3 rounded-full bg-green-500/60" />
                <span className="ml-4 text-xs text-gray-600">signalbridge.io/dashboard</span>
              </div>
              <div className="grid grid-cols-2 gap-4">
                {/* Mini prediction cards */}
                <div className="space-y-3">
                  <div className="text-[10px] text-gray-500 uppercase tracking-wider mb-2">
                    Prediction Markets
                  </div>
                  {[
                    { q: "Fed rate cut June?", yes: 72, vol: "$12.4M", trend: "\u2191" },
                    { q: "NVDA beat >10% EPS?", yes: 78, vol: "$18.7M", trend: "\u2191" },
                    { q: "Gold above $4,500?", yes: 64, vol: "$5.2M", trend: "\u2191" },
                  ].map((p) => (
                    <div
                      key={p.q}
                      className="rounded-lg border border-white/5 bg-white/[0.02] p-3"
                    >
                      <div className="text-[11px] text-gray-400 mb-1">{p.q}</div>
                      <div className="flex items-center gap-3 text-[11px]">
                        <span className="text-emerald-400 font-mono">YES {p.yes}%</span>
                        <span className="text-gray-600">{p.vol}</span>
                        <span className="text-emerald-400">{p.trend}</span>
                      </div>
                    </div>
                  ))}
                </div>
                {/* Mini stock signals */}
                <div className="space-y-3">
                  <div className="text-[10px] text-gray-500 uppercase tracking-wider mb-2">
                    Stock Signals
                  </div>
                  {[
                    { t: "QQQ", p: "$590.81", ch: "+0.72%", sig: "BUY", sc: 78 },
                    { t: "NVDA", p: "$142.55", ch: "+2.80%", sig: "BUY", sc: 89 },
                    { t: "GLD", p: "$420.14", ch: "+3.96%", sig: "SELL", sc: 35 },
                  ].map((s) => (
                    <div
                      key={s.t}
                      className="rounded-lg border border-white/5 bg-white/[0.02] p-3 flex items-center justify-between"
                    >
                      <div>
                        <span className="font-mono text-[11px] font-semibold text-white">
                          {s.t}
                        </span>
                        <span className="text-[11px] text-gray-500 ml-2">{s.p}</span>
                      </div>
                      <div className="flex items-center gap-3 text-[11px]">
                        <span
                          className={
                            s.ch.startsWith("+") ? "text-emerald-400" : "text-red-400"
                          }
                        >
                          {s.ch}
                        </span>
                        <span
                          className={`font-semibold ${
                            s.sig === "BUY" ? "text-emerald-400" : "text-red-400"
                          }`}
                        >
                          {s.sig}
                        </span>
                      </div>
                    </div>
                  ))}
                </div>
              </div>
            </div>
          </div>
        </section>

        {/* Features */}
        <section id="features" className="max-w-5xl mx-auto px-6 mb-20">
          <div className="text-center mb-12">
            <h2 className="text-3xl font-bold mb-3">Everything you need</h2>
            <p className="text-gray-500">
              From prediction market aggregation to quantitative overlays
            </p>
          </div>
          <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6">
            {features.map((f) => (
              <div
                key={f.title}
                className="rounded-2xl border border-white/5 bg-white/[0.02] p-6 text-left hover:border-emerald-500/20 transition"
              >
                <div className="text-2xl mb-3">{f.icon}</div>
                <h3 className="text-white font-semibold mb-2">{f.title}</h3>
                <p className="text-sm text-gray-500 leading-relaxed">{f.desc}</p>
              </div>
            ))}
          </div>
        </section>

        {/* Testimonials */}
        <section className="max-w-5xl mx-auto px-6 mb-20">
          <div className="text-center mb-12">
            <h2 className="text-3xl font-bold mb-3">Trusted by traders</h2>
            <p className="text-gray-500">
              Professionals use SignalBridge to stay ahead of the market
            </p>
          </div>
          <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
            {testimonials.map((t) => (
              <div
                key={t.name}
                className="rounded-2xl border border-white/5 bg-white/[0.02] p-6"
              >
                <p className="text-sm text-gray-300 leading-relaxed mb-4 italic">
                  &ldquo;{t.quote}&rdquo;
                </p>
                <div>
                  <div className="text-sm font-semibold text-white">{t.name}</div>
                  <div className="text-xs text-gray-500">{t.role}</div>
                </div>
              </div>
            ))}
          </div>
        </section>

        {/* Pricing */}
        <section id="pricing" className="max-w-5xl mx-auto px-6 mb-20">
          <div className="text-center mb-12">
            <h2 className="text-3xl font-bold mb-3">Simple pricing</h2>
            <p className="text-gray-500">Start free, upgrade when you need more</p>
          </div>
          <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
            {plans.map((p) => (
              <div
                key={p.name}
                className={`rounded-2xl border p-6 flex flex-col ${
                  p.highlight
                    ? "border-emerald-500/30 bg-emerald-500/5 ring-1 ring-emerald-500/20"
                    : "border-white/5 bg-white/[0.02]"
                }`}
              >
                {p.highlight && (
                  <span className="text-[10px] uppercase tracking-wider text-emerald-400 font-semibold mb-3">
                    Most Popular
                  </span>
                )}
                <h3 className="text-xl font-bold text-white mb-1">{p.name}</h3>
                <div className="mb-4">
                  <span className="text-3xl font-bold text-white">{p.price}</span>
                  <span className="text-gray-500 text-sm">{p.period}</span>
                </div>
                <ul className="space-y-2 mb-6 flex-1">
                  {p.features.map((f) => (
                    <li key={f} className="flex items-center gap-2 text-sm text-gray-400">
                      <span className="text-emerald-400 text-xs">&#10003;</span>
                      {f}
                    </li>
                  ))}
                </ul>
                <button
                  className={`w-full py-3 rounded-xl text-sm font-semibold transition ${
                    p.highlight
                      ? "bg-gradient-to-r from-emerald-500 to-blue-500 text-white hover:shadow-lg hover:shadow-emerald-500/20"
                      : "border border-white/10 text-gray-300 hover:bg-white/5"
                  }`}
                >
                  {p.cta}
                </button>
              </div>
            ))}
          </div>
        </section>
      </main>

      {/* Footer */}
      <footer className="text-center text-xs text-gray-600 py-6 border-t border-white/5">
        &copy; {new Date().getFullYear()} SignalBridge. All rights reserved.
      </footer>
    </div>
  );
}
