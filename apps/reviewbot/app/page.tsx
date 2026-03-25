export default function Home() {
  return (
    <div className="min-h-screen bg-zinc-950 text-white">
      {/* Nav */}
      <nav className="flex items-center justify-between px-8 py-6 max-w-6xl mx-auto">
        <span className="text-xl font-bold tracking-tight">ReviewBot</span>
        <div className="flex items-center gap-4">
          <a href="/demo" className="text-sm text-zinc-400 hover:text-white transition">
            Demo
          </a>
          <a href="/dashboard" className="text-sm text-zinc-400 hover:text-white transition">
            Dashboard
          </a>
          <a
            href="#pricing"
            className="rounded-full bg-emerald-500 px-5 py-2 text-sm font-semibold text-black transition hover:bg-emerald-400"
          >
            Start Free
          </a>
        </div>
      </nav>

      {/* Hero */}
      <section className="flex flex-col items-center text-center px-6 pt-20 pb-16 max-w-4xl mx-auto">
        <h1 className="text-5xl sm:text-6xl font-extrabold tracking-tight leading-tight">
          Never Miss a Review Again
        </h1>
        <p className="mt-6 text-lg sm:text-xl text-zinc-400 max-w-2xl">
          AI responds to your Google & Yelp reviews in your brand voice. 24/7.
        </p>
        <div className="mt-10 flex flex-col sm:flex-row items-center gap-4">
          <a
            href="/demo"
            className="inline-flex items-center rounded-full bg-emerald-500 px-8 py-3.5 text-base font-semibold text-black transition hover:bg-emerald-400"
          >
            Try Free Demo
          </a>
          <a
            href="#pricing"
            className="inline-flex items-center rounded-full border border-zinc-600 px-8 py-3.5 text-base font-semibold text-zinc-300 transition hover:border-zinc-400 hover:text-white"
          >
            View Pricing
          </a>
        </div>
      </section>

      {/* How it works */}
      <section className="max-w-5xl mx-auto px-6 py-16">
        <h2 className="text-3xl font-bold text-center mb-12">How It Works</h2>
        <div className="grid gap-8 sm:grid-cols-3">
          {[
            { step: "1", title: "Connect", desc: "Link your Google Business, Yelp, or Facebook account in one click." },
            { step: "2", title: "Configure", desc: "Set your brand voice, tone preferences, and auto-response rules." },
            { step: "3", title: "Relax", desc: "ReviewBot crafts personalized responses to every review, 24/7." },
          ].map((s) => (
            <div key={s.step} className="text-center">
              <div className="mx-auto mb-4 flex h-12 w-12 items-center justify-center rounded-full bg-emerald-500/10 text-emerald-400 text-lg font-bold">
                {s.step}
              </div>
              <h3 className="text-lg font-semibold">{s.title}</h3>
              <p className="mt-2 text-sm text-zinc-400 leading-relaxed">{s.desc}</p>
            </div>
          ))}
        </div>
      </section>

      {/* Features */}
      <section className="max-w-5xl mx-auto px-6 py-16 grid gap-8 sm:grid-cols-3">
        {[
          {
            title: "Auto-Respond in Minutes",
            desc: "New review comes in, a thoughtful reply goes out — automatically. No more letting reviews sit unanswered for days.",
            icon: (
              <svg className="w-8 h-8 text-emerald-400" fill="none" viewBox="0 0 24 24" stroke="currentColor" strokeWidth={2}>
                <path strokeLinecap="round" strokeLinejoin="round" d="M13 10V3L4 14h7v7l9-11h-7z" />
              </svg>
            ),
          },
          {
            title: "Your Brand Voice",
            desc: "Train the AI on your tone — friendly, professional, casual, empathetic. Every response sounds like it came from you.",
            icon: (
              <svg className="w-8 h-8 text-emerald-400" fill="none" viewBox="0 0 24 24" stroke="currentColor" strokeWidth={2}>
                <path strokeLinecap="round" strokeLinejoin="round" d="M7 8h10M7 12h4m1 8l-4-4H5a2 2 0 01-2-2V6a2 2 0 012-2h14a2 2 0 012 2v8a2 2 0 01-2 2h-3l-4 4z" />
              </svg>
            ),
          },
          {
            title: "All Platforms",
            desc: "Google, Yelp, Facebook — manage every review from one dashboard. Connect in seconds.",
            icon: (
              <svg className="w-8 h-8 text-emerald-400" fill="none" viewBox="0 0 24 24" stroke="currentColor" strokeWidth={2}>
                <path strokeLinecap="round" strokeLinejoin="round" d="M3.055 11H5a2 2 0 012 2v1a2 2 0 002 2 2 2 0 012 2v2.945M8 3.935V5.5A2.5 2.5 0 0010.5 8h.5a2 2 0 012 2 2 2 0 104 0 2 2 0 012-2h1.064M15 20.488V18a2 2 0 012-2h3.064M21 12a9 9 0 11-18 0 9 9 0 0118 0z" />
              </svg>
            ),
          },
        ].map((f) => (
          <div
            key={f.title}
            className="rounded-2xl border border-zinc-800 bg-zinc-900 p-8 transition hover:border-emerald-500/40"
          >
            <div className="mb-4">{f.icon}</div>
            <h3 className="text-lg font-semibold">{f.title}</h3>
            <p className="mt-2 text-sm text-zinc-400 leading-relaxed">{f.desc}</p>
          </div>
        ))}
      </section>

      {/* Social proof */}
      <section className="max-w-4xl mx-auto px-6 py-16 text-center">
        <div className="grid gap-8 sm:grid-cols-3">
          <div>
            <p className="text-4xl font-bold text-emerald-400">2,400+</p>
            <p className="mt-1 text-sm text-zinc-400">Reviews responded to</p>
          </div>
          <div>
            <p className="text-4xl font-bold text-emerald-400">4 min</p>
            <p className="mt-1 text-sm text-zinc-400">Average response time</p>
          </div>
          <div>
            <p className="text-4xl font-bold text-emerald-400">94%</p>
            <p className="mt-1 text-sm text-zinc-400">Customer satisfaction</p>
          </div>
        </div>
      </section>

      {/* Pricing */}
      <section id="pricing" className="max-w-5xl mx-auto px-6 py-20">
        <h2 className="text-3xl font-bold text-center mb-4">Simple, Transparent Pricing</h2>
        <p className="text-center text-zinc-400 mb-12">No contracts. No surprises. Cancel anytime.</p>
        <div className="grid gap-8 sm:grid-cols-3">
          {[
            {
              name: "Free",
              price: "$0",
              period: "/mo",
              desc: "Perfect for trying ReviewBot out.",
              features: [
                "10 AI responses/month",
                "1 business location",
                "Google reviews only",
                "Professional tone",
                "Email support",
              ],
              cta: "Start Free",
              highlight: false,
            },
            {
              name: "Pro",
              price: "$29",
              period: "/mo",
              desc: "For businesses serious about reviews.",
              features: [
                "Unlimited AI responses",
                "Up to 5 business locations",
                "Google, Yelp, & Facebook",
                "Custom brand voice",
                "4 tone options",
                "Auto-response rules",
                "Analytics dashboard",
                "Priority support",
              ],
              cta: "Start Free Trial",
              highlight: true,
            },
            {
              name: "Agency",
              price: "$99",
              period: "/mo",
              desc: "For agencies managing multiple clients.",
              features: [
                "Unlimited everything",
                "Unlimited locations",
                "All platforms",
                "White-label responses",
                "Full API access",
                "Custom integrations",
                "Dedicated account manager",
                "SLA guarantee",
              ],
              cta: "Contact Sales",
              highlight: false,
            },
          ].map((plan) => (
            <div
              key={plan.name}
              className={`rounded-2xl border p-8 flex flex-col ${
                plan.highlight
                  ? "border-emerald-500 bg-emerald-500/5 ring-1 ring-emerald-500/20 relative"
                  : "border-zinc-800 bg-zinc-900"
              }`}
            >
              {plan.highlight && (
                <span className="mb-4 inline-block self-start rounded-full bg-emerald-500/10 px-3 py-1 text-xs font-semibold text-emerald-400">
                  Most Popular
                </span>
              )}
              <h3 className="text-lg font-semibold">{plan.name}</h3>
              <p className="mt-1 text-sm text-zinc-500">{plan.desc}</p>
              <div className="mt-4 flex items-baseline gap-1">
                <span className="text-4xl font-bold">{plan.price}</span>
                <span className="text-zinc-400 text-sm">{plan.period}</span>
              </div>
              <ul className="mt-8 flex-1 space-y-3">
                {plan.features.map((f) => (
                  <li key={f} className="flex items-center gap-2 text-sm text-zinc-300">
                    <svg className="w-4 h-4 text-emerald-400 shrink-0" fill="none" viewBox="0 0 24 24" stroke="currentColor" strokeWidth={2}>
                      <path strokeLinecap="round" strokeLinejoin="round" d="M5 13l4 4L19 7" />
                    </svg>
                    {f}
                  </li>
                ))}
              </ul>
              <button
                className={`mt-8 w-full rounded-full py-3 text-sm font-semibold transition ${
                  plan.highlight
                    ? "bg-emerald-500 text-black hover:bg-emerald-400"
                    : "bg-zinc-800 text-white hover:bg-zinc-700"
                }`}
              >
                {plan.cta}
              </button>
            </div>
          ))}
        </div>
      </section>

      {/* FAQ */}
      <section className="max-w-3xl mx-auto px-6 py-16">
        <h2 className="text-2xl font-bold text-center mb-10">Frequently Asked Questions</h2>
        <div className="space-y-6">
          {[
            {
              q: "Will the responses sound like a robot?",
              a: "No. ReviewBot crafts unique, context-aware responses that match your brand voice. Each reply references specific details from the review.",
            },
            {
              q: "Can I review responses before they're sent?",
              a: "Yes. You can set auto-response for positive reviews while manually approving negative ones. Full control in Settings.",
            },
            {
              q: "How fast are responses generated?",
              a: "Typically under 30 seconds. With auto-response enabled, reviews are answered within minutes of being posted.",
            },
            {
              q: "What if I don't like a generated response?",
              a: "You can regenerate with a different tone, edit the response, or write your own. ReviewBot learns from your edits over time.",
            },
          ].map((faq) => (
            <div key={faq.q} className="border-b border-zinc-800 pb-6">
              <h3 className="text-sm font-semibold text-zinc-200">{faq.q}</h3>
              <p className="mt-2 text-sm text-zinc-400 leading-relaxed">{faq.a}</p>
            </div>
          ))}
        </div>
      </section>

      {/* Footer */}
      <footer className="border-t border-zinc-800 mt-12">
        <div className="max-w-5xl mx-auto px-6 py-12 flex flex-col sm:flex-row items-center justify-between gap-6 text-sm text-zinc-500">
          <div className="flex items-center gap-6">
            <span className="font-semibold text-zinc-300">ReviewBot</span>
            <span>SOC 2 Compliant</span>
            <span>256-bit SSL</span>
          </div>
          <div className="flex items-center gap-6">
            <a href="#" className="hover:text-zinc-300 transition">Privacy</a>
            <a href="#" className="hover:text-zinc-300 transition">Terms</a>
            <a href="#" className="hover:text-zinc-300 transition">Contact</a>
          </div>
          <p>&copy; 2026 ReviewBot. All rights reserved.</p>
        </div>
      </footer>
    </div>
  );
}
