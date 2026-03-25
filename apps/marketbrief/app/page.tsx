import SubscribeForm from "./subscribe-form";

export default function Home() {
  return (
    <div className="min-h-screen bg-zinc-950 text-white">
      {/* Nav */}
      <nav className="flex items-center justify-between px-8 py-6 max-w-6xl mx-auto">
        <span className="text-xl font-bold tracking-tight">
          <span className="text-amber-400">Market</span>Brief
        </span>
        <a
          href="#subscribe"
          className="rounded-full bg-amber-400 px-5 py-2 text-sm font-semibold text-black transition hover:bg-amber-300"
        >
          Subscribe
        </a>
      </nav>

      {/* Hero */}
      <section className="flex flex-col items-center text-center px-6 pt-20 pb-16 max-w-4xl mx-auto">
        <div className="mb-6 inline-flex items-center rounded-full border border-amber-400/30 bg-amber-400/5 px-4 py-1.5 text-sm text-amber-400">
          500+ traders trust their morning brief
        </div>
        <h1 className="text-5xl sm:text-6xl font-extrabold tracking-tight leading-tight">
          Wall Street Intelligence.
          <br />
          <span className="text-amber-400">$10 a Month.</span>
        </h1>
        <p className="mt-6 text-lg sm:text-xl text-zinc-400 max-w-2xl">
          AI-curated market brief delivered before market open. Stocks, crypto, macro, opportunities.
        </p>
      </section>

      {/* Sample Brief Preview */}
      <section className="max-w-2xl mx-auto px-6 pb-20">
        <div className="rounded-2xl border border-zinc-800 bg-zinc-900 overflow-hidden">
          <div className="flex items-center gap-2 border-b border-zinc-800 px-6 py-4">
            <div className="w-3 h-3 rounded-full bg-red-500/80" />
            <div className="w-3 h-3 rounded-full bg-yellow-500/80" />
            <div className="w-3 h-3 rounded-full bg-green-500/80" />
            <span className="ml-3 text-xs text-zinc-500">MarketBrief — Mar 25, 2026</span>
          </div>
          <div className="px-6 py-6 space-y-5 text-sm">
            <div>
              <h3 className="font-semibold text-amber-400 mb-1">Market Pulse</h3>
              <p className="text-zinc-300">S&amp;P 500 futures +0.4% pre-market. Nasdaq leading on AI chip earnings beat. VIX at 14.2 — complacency zone.</p>
            </div>
            <div>
              <h3 className="font-semibold text-amber-400 mb-1">Top Movers</h3>
              <div className="grid grid-cols-2 gap-2 text-zinc-400">
                <span className="text-green-400">NVDA +6.2%</span>
                <span className="text-green-400">PLTR +3.8%</span>
                <span className="text-red-400">NKE -4.1%</span>
                <span className="text-green-400">BTC $87,420 +2.1%</span>
              </div>
            </div>
            <div>
              <h3 className="font-semibold text-amber-400 mb-1">Macro Watch</h3>
              <p className="text-zinc-300">Fed minutes at 2pm ET. PCE Friday — consensus 2.5%. 10Y yield 4.18%, dollar flat.</p>
            </div>
            <div>
              <h3 className="font-semibold text-amber-400 mb-1">Opportunity</h3>
              <p className="text-zinc-300">Semiconductor ETF (SMH) breaking out of 3-week consolidation on volume. Watch $245 level.</p>
            </div>
            <div className="pt-2 border-t border-zinc-800 text-xs text-zinc-500 italic">
              Full brief includes 12 more sections: sector rotation, earnings calendar, options flow, crypto analysis...
            </div>
          </div>
        </div>
      </section>

      {/* Pricing / Subscribe */}
      <section id="subscribe" className="max-w-xl mx-auto px-6 py-20 text-center">
        <h2 className="text-3xl font-bold mb-2">Get Your Morning Edge</h2>
        <p className="text-zinc-400 mb-8">Delivered to your inbox by 6:30am ET, every trading day.</p>

        <div className="rounded-2xl border border-zinc-800 bg-zinc-900 p-8">
          <div className="flex items-center justify-center gap-6 mb-8">
            <div className="text-center">
              <div className="text-3xl font-bold">$9.99</div>
              <div className="text-xs text-zinc-400 mt-1">per month</div>
            </div>
            <div className="w-px h-12 bg-zinc-700" />
            <div className="text-center">
              <div className="text-3xl font-bold">$79</div>
              <div className="text-xs text-zinc-400 mt-1">per year</div>
              <div className="text-xs text-amber-400 mt-0.5">Save 34%</div>
            </div>
          </div>

          <SubscribeForm />
          <p className="mt-4 text-xs text-zinc-500">Free 7-day trial. Cancel anytime. No credit card required to start.</p>
        </div>
      </section>

      {/* Social Proof */}
      <section className="max-w-4xl mx-auto px-6 pb-20 grid gap-6 sm:grid-cols-3">
        {[
          { quote: "Replaced 3 paid newsletters. The opportunity section alone is worth it.", name: "Alex K.", role: "Day Trader" },
          { quote: "I read it every morning before the bell. Concise, actionable, no fluff.", name: "Sarah M.", role: "Portfolio Manager" },
          { quote: "The macro analysis rivals what I used to get at my old fund.", name: "James R.", role: "Crypto Trader" },
        ].map((t) => (
          <div key={t.name} className="rounded-xl border border-zinc-800 bg-zinc-900/50 p-6">
            <p className="text-sm text-zinc-300 leading-relaxed">&ldquo;{t.quote}&rdquo;</p>
            <div className="mt-4 text-xs">
              <span className="font-semibold text-zinc-200">{t.name}</span>
              <span className="text-zinc-500 ml-2">{t.role}</span>
            </div>
          </div>
        ))}
      </section>

      {/* Footer */}
      <footer className="border-t border-zinc-800">
        <div className="max-w-5xl mx-auto px-6 py-10 flex flex-col sm:flex-row items-center justify-between gap-4 text-sm text-zinc-500">
          <span><span className="text-amber-400 font-semibold">Market</span><span className="font-semibold text-zinc-300">Brief</span></span>
          <div className="flex items-center gap-6">
            <a href="#" className="hover:text-zinc-300 transition">Privacy</a>
            <a href="#" className="hover:text-zinc-300 transition">Terms</a>
            <a href="#" className="hover:text-zinc-300 transition">Contact</a>
          </div>
          <p>&copy; 2026 MarketBrief. All rights reserved.</p>
        </div>
      </footer>
    </div>
  );
}
