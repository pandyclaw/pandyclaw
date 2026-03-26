import Link from "next/link";
import { EmailCapture } from "./email-capture";
import { PhoneMockup } from "./phone-mockup";
import { UserAuthButton } from "./components/user-auth-button";

const categories = [
  {
    name: "Markets & Finance",
    icon: "📈",
    desc: "Futures, equities, commodities — what moved and why",
    color: "from-emerald-500/20 to-emerald-500/5 border-emerald-500/20",
  },
  {
    name: "AI & Technology",
    icon: "🤖",
    desc: "Breakthroughs, launches, and what they mean for you",
    color: "from-violet-500/20 to-violet-500/5 border-violet-500/20",
  },
  {
    name: "Business Opportunities",
    icon: "💡",
    desc: "Side hustles, arbitrage, and emerging niches",
    color: "from-amber-500/20 to-amber-500/5 border-amber-500/20",
  },
  {
    name: "Crypto & Web3",
    icon: "⛓️",
    desc: "DeFi, tokens, regulation — signal over noise",
    color: "from-cyan-500/20 to-cyan-500/5 border-cyan-500/20",
  },
  {
    name: "World & Geopolitics",
    icon: "🌍",
    desc: "What's happening globally that affects your portfolio",
    color: "from-rose-500/20 to-rose-500/5 border-rose-500/20",
  },
];

const comparisons = [
  {
    vs: "Morning Brew",
    them: "They email.",
    us: "We personalize.",
    detail: "Same newsletter for 4M people vs. cards tuned to your interests.",
  },
  {
    vs: "WSJ",
    them: "They write novels.",
    us: "We write cards.",
    detail: "2,000 word articles vs. 30-second swipeable intelligence.",
  },
  {
    vs: "Twitter/X",
    them: "They show you noise.",
    us: "We filter signal.",
    detail: "Infinite scroll dopamine vs. curated, finite daily briefing.",
  },
];

const steps = [
  {
    num: "01",
    title: "Swipe through today's intelligence",
    desc: "Every morning, 15-20 cards. Right = interested. Left = skip. Done in 5 minutes.",
  },
  {
    num: "02",
    title: "AI learns what matters to you",
    desc: "Your swipes train the algorithm. More of what you care about, less noise.",
  },
  {
    num: "03",
    title: "Get smarter in 5 minutes",
    desc: "Each card is a distilled insight — headline, context, and why it matters.",
  },
];

export default function Home() {
  return (
    <div className="min-h-screen">
      {/* Nav */}
      <nav className="fixed top-0 inset-x-0 z-50 backdrop-blur-xl bg-zinc-950/80 border-b border-zinc-800/50">
        <div className="max-w-5xl mx-auto flex items-center justify-between px-6 py-4">
          <div className="flex items-center gap-2.5">
            <div className="w-3 h-3 rounded-full bg-red-500 animate-pulse-glow" />
            <span className="text-xl font-bold tracking-tight">Pulse</span>
          </div>
          <div className="flex items-center gap-4">
            <Link
              href="/demo"
              className="text-sm text-zinc-400 hover:text-white transition-colors"
            >
              Try Demo
            </Link>
            <a
              href="#subscribe"
              className="text-sm bg-red-500 hover:bg-red-600 text-white px-4 py-2 rounded-full transition-colors"
            >
              Get Pulse
            </a>
            <UserAuthButton />
          </div>
        </div>
      </nav>

      {/* Hero */}
      <section className="relative pt-32 pb-20 px-6 overflow-hidden">
        {/* Gradient orb background */}
        <div className="absolute top-20 left-1/2 -translate-x-1/2 w-[600px] h-[600px] bg-red-500/5 rounded-full blur-[120px] pointer-events-none" />

        <div className="max-w-5xl mx-auto flex flex-col lg:flex-row items-center gap-16">
          <div className="flex-1 text-center lg:text-left">
            <div className="inline-flex items-center gap-2 text-xs text-zinc-500 uppercase tracking-widest mb-6 border border-zinc-800 rounded-full px-4 py-1.5">
              <span className="w-1.5 h-1.5 rounded-full bg-red-500 animate-pulse" />
              Your Daily Intelligence
            </div>
            <h1 className="text-5xl sm:text-6xl lg:text-7xl font-bold tracking-tight leading-[1.05] mb-6 animate-fade-in-up">
              Your morning is
              <br />
              <span className="text-red-500">5 minutes.</span>
              <br />
              Make them count.
            </h1>
            <p className="text-lg text-zinc-400 max-w-md mb-10 animate-fade-in-up delay-200 mx-auto lg:mx-0">
              Swipe through AI-curated news cards. Right for interested, left to
              skip. Your feed gets smarter every day.
            </p>
            <div className="flex flex-col sm:flex-row items-center gap-4 animate-fade-in-up delay-300 justify-center lg:justify-start">
              <a
                href="#"
                className="bg-red-500 hover:bg-red-600 text-white font-semibold text-lg px-8 py-3.5 rounded-full transition-all shadow-lg shadow-red-500/20 hover:shadow-red-500/30 hover:scale-[1.02]"
              >
                Get the App
              </a>
              <a
                href="#subscribe"
                className="border border-zinc-700 hover:border-zinc-500 text-zinc-300 font-medium text-lg px-8 py-3.5 rounded-full transition-all hover:bg-zinc-900"
              >
                Get the Email
              </a>
            </div>
          </div>

          {/* Phone mockup */}
          <div className="flex-shrink-0 animate-fade-in-up delay-400">
            <PhoneMockup />
          </div>
        </div>
      </section>

      {/* How it works */}
      <section className="py-24 px-6 border-t border-zinc-800/50">
        <div className="max-w-5xl mx-auto">
          <h2 className="text-3xl sm:text-4xl font-bold text-center mb-4">
            How it works
          </h2>
          <p className="text-zinc-500 text-center mb-16 max-w-md mx-auto">
            Three steps. Zero friction. All signal.
          </p>
          <div className="grid md:grid-cols-3 gap-8">
            {steps.map((step) => (
              <div key={step.num} className="group">
                <div className="text-5xl font-bold text-zinc-800 group-hover:text-red-500/30 transition-colors mb-4">
                  {step.num}
                </div>
                <h3 className="text-xl font-semibold mb-2">{step.title}</h3>
                <p className="text-zinc-500 leading-relaxed">{step.desc}</p>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* Categories */}
      <section className="py-24 px-6 bg-zinc-900/30 border-t border-zinc-800/50">
        <div className="max-w-5xl mx-auto">
          <h2 className="text-3xl sm:text-4xl font-bold text-center mb-4">
            Intelligence, curated
          </h2>
          <p className="text-zinc-500 text-center mb-16 max-w-md mx-auto">
            Five verticals. One swipe feed. You decide what matters.
          </p>
          <div className="grid sm:grid-cols-2 lg:grid-cols-3 gap-4">
            {categories.map((cat) => (
              <div
                key={cat.name}
                className={`bg-gradient-to-br ${cat.color} border rounded-2xl p-6 hover:scale-[1.02] transition-transform`}
              >
                <div className="text-3xl mb-3">{cat.icon}</div>
                <h3 className="text-lg font-semibold mb-1">{cat.name}</h3>
                <p className="text-sm text-zinc-400">{cat.desc}</p>
              </div>
            ))}
            {/* Try demo card */}
            <Link
              href="/demo"
              className="border border-dashed border-zinc-700 rounded-2xl p-6 flex flex-col items-center justify-center text-center hover:border-red-500/50 hover:bg-red-500/5 transition-all group"
            >
              <div className="text-3xl mb-3">👆</div>
              <h3 className="text-lg font-semibold mb-1 group-hover:text-red-400 transition-colors">
                Try the swipe demo
              </h3>
              <p className="text-sm text-zinc-500">
                See how it feels — 5 cards, 30 seconds
              </p>
            </Link>
          </div>
        </div>
      </section>

      {/* Comparison */}
      <section className="py-24 px-6 border-t border-zinc-800/50">
        <div className="max-w-5xl mx-auto">
          <h2 className="text-3xl sm:text-4xl font-bold text-center mb-4">
            Why Pulse vs&hellip;
          </h2>
          <p className="text-zinc-500 text-center mb-16 max-w-md mx-auto">
            We&apos;re not another newsletter. We&apos;re a new format.
          </p>
          <div className="grid md:grid-cols-3 gap-6">
            {comparisons.map((c) => (
              <div
                key={c.vs}
                className="border border-zinc-800 rounded-2xl p-6 hover:border-zinc-700 transition-colors"
              >
                <div className="text-sm text-zinc-600 mb-3">
                  vs {c.vs}
                </div>
                <div className="text-zinc-500 line-through text-sm mb-1">
                  {c.them}
                </div>
                <div className="text-white font-semibold text-lg mb-3">
                  {c.us}
                </div>
                <p className="text-sm text-zinc-500 leading-relaxed">
                  {c.detail}
                </p>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* Email capture */}
      <section
        id="subscribe"
        className="py-24 px-6 bg-zinc-900/30 border-t border-zinc-800/50"
      >
        <div className="max-w-xl mx-auto text-center">
          <h2 className="text-3xl sm:text-4xl font-bold mb-4">
            Get Pulse in your inbox — free
          </h2>
          <p className="text-zinc-500 mb-10">
            Daily intelligence, delivered before your first coffee. Unsubscribe
            anytime.
          </p>
          <EmailCapture />
        </div>
      </section>

      {/* Footer */}
      <footer className="border-t border-zinc-800/50 py-8 px-6">
        <div className="max-w-5xl mx-auto flex flex-col sm:flex-row items-center justify-between gap-4">
          <div className="flex items-center gap-2">
            <div className="w-2 h-2 rounded-full bg-red-500" />
            <span className="text-sm font-semibold">Pulse</span>
            <span className="text-xs text-zinc-600">by PandyClaw</span>
          </div>
          <div className="flex items-center gap-6 text-xs text-zinc-600">
            <Link href="/demo" className="hover:text-zinc-400 transition-colors">
              Demo
            </Link>
            <a href="#subscribe" className="hover:text-zinc-400 transition-colors">
              Subscribe
            </a>
            <span>&copy; {new Date().getFullYear()}</span>
          </div>
        </div>
      </footer>
    </div>
  );
}
