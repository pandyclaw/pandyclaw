// Shared data: topics, cards, types, visuals

export interface Topic {
  id: string;
  label: string;
  emoji: string;
  color: string; // tailwind color key
  bgClass: string;
  borderClass: string;
  textClass: string;
}

// --- Visual config types ---

export interface MapMarker {
  lat: number;
  lng: number;
  label: string;
  color?: string;
}

export interface MapLine {
  from: [number, number];
  to: [number, number];
  color?: string;
  dashed?: boolean;
}

export interface MapConfig {
  center: [number, number];
  zoom: number;
  markers: MapMarker[];
  lines?: MapLine[];
}

export interface ChartDataPoint {
  label: string;
  value: number;
  color?: string;
}

export interface ChartConfig {
  chartType: "line" | "bar" | "donut" | "area";
  data: ChartDataPoint[];
  xLabel?: string;
  yLabel?: string;
  accentColor?: string;
}

export interface InfographicItem {
  icon: string;
  label: string;
  value: string;
  highlight?: boolean;
}

export interface InfographicConfig {
  layout: "comparison" | "timeline" | "features";
  title?: string;
  items: InfographicItem[];
  accentColor?: string;
}

export interface StatConfig {
  bigNumber: string;
  label: string;
  sublabel?: string;
  trend: "up" | "down" | "neutral";
  comparison?: string;
  accentColor?: string;
}

export type VisualConfig = MapConfig | ChartConfig | InfographicConfig | StatConfig;

export interface Visual {
  type: "map" | "chart" | "infographic" | "stat";
  config: VisualConfig;
}

export const TOPICS: Topic[] = [
  { id: "markets", label: "Markets & Stocks", emoji: "\u{1F4C8}", color: "emerald", bgClass: "bg-emerald-500/20", borderClass: "border-emerald-500/40", textClass: "text-emerald-400" },
  { id: "crypto", label: "Crypto & Web3", emoji: "\u{1FA99}", color: "purple", bgClass: "bg-purple-500/20", borderClass: "border-purple-500/40", textClass: "text-purple-400" },
  { id: "ai", label: "AI & Technology", emoji: "\u{1F916}", color: "blue", bgClass: "bg-blue-500/20", borderClass: "border-blue-500/40", textClass: "text-blue-400" },
  { id: "business", label: "Business & Startups", emoji: "\u{1F680}", color: "amber", bgClass: "bg-amber-500/20", borderClass: "border-amber-500/40", textClass: "text-amber-400" },
  { id: "world", label: "World News", emoji: "\u{1F30D}", color: "rose", bgClass: "bg-rose-500/20", borderClass: "border-rose-500/40", textClass: "text-rose-400" },
  { id: "health", label: "Health & Science", emoji: "\u{1F9EC}", color: "teal", bgClass: "bg-teal-500/20", borderClass: "border-teal-500/40", textClass: "text-teal-400" },
  { id: "realestate", label: "Real Estate", emoji: "\u{1F3E0}", color: "orange", bgClass: "bg-orange-500/20", borderClass: "border-orange-500/40", textClass: "text-orange-400" },
  { id: "sidehustles", label: "Side Hustles", emoji: "\u{1F4B0}", color: "yellow", bgClass: "bg-yellow-500/20", borderClass: "border-yellow-500/40", textClass: "text-yellow-400" },
];

export function getTopicById(id: string): Topic | undefined {
  return TOPICS.find((t) => t.id === id);
}

export interface NewsCard {
  id: number;
  topicId: string;
  category: string;
  headline: string;
  summary: string;
  source: string;
  timeAgo: string;
  sentiment?: "bullish" | "bearish" | "neutral";
  imageUrl: string;
  fullArticle: string;
  whyItMatters: string;
  relatedIds: number[];
  visual?: Visual;
}

export const SAMPLE_CARDS: NewsCard[] = [
  {
    id: 1,
    topicId: "markets",
    category: "Markets & Stocks",
    headline: "S&P 500 breaks 5,800 as rate cut bets surge after soft CPI print",
    summary: "Core inflation fell to 2.8% YoY — lowest since March 2021. Fed fund futures now pricing 3 cuts by year-end. Tech and small caps leading the rally.",
    source: "Reuters",
    timeAgo: "2h ago",
    sentiment: "bullish",
    imageUrl: "https://images.unsplash.com/photo-1611974789855-9c2a0a7236a3?w=800&h=600&fit=crop",
    fullArticle: "The S&P 500 surged past the 5,800 level for the first time after March's CPI report came in softer than expected. Core inflation dropped to 2.8% year-over-year, marking the lowest reading since March 2021 and giving the Federal Reserve more room to begin easing monetary policy. Fed fund futures immediately repriced, now showing a 78% probability of three rate cuts by December. The Nasdaq Composite jumped 2.1%, led by mega-cap tech names. Small-cap stocks outperformed with the Russell 2000 up 2.8%, signaling broad-based risk appetite. Treasury yields fell sharply, with the 10-year dropping 12 basis points to 4.05%. Market breadth was exceptionally strong with 85% of S&P components advancing.",
    whyItMatters: "This CPI print is the clearest signal yet that the Fed's tightening cycle has achieved its goal. Three rate cuts would meaningfully reduce borrowing costs for consumers and businesses, potentially extending the bull market. The broad participation — especially small caps — suggests this isn't just a mega-cap AI story anymore.",
    relatedIds: [4, 7],
    visual: {
      type: "chart",
      config: {
        chartType: "area",
        data: [
          { label: "Jan", value: 4750 },
          { label: "Feb", value: 4820 },
          { label: "Mar", value: 4680 },
          { label: "Apr", value: 4900 },
          { label: "May", value: 5050 },
          { label: "Jun", value: 5200 },
          { label: "Jul", value: 5350 },
          { label: "Aug", value: 5580 },
          { label: "Sep", value: 5650 },
          { label: "Oct", value: 5800 },
        ],
        xLabel: "2024",
        yLabel: "S&P 500",
        accentColor: "#10b981",
      } as ChartConfig,
    },
  },
  {
    id: 2,
    topicId: "crypto",
    category: "Crypto & Web3",
    headline: "Bitcoin ETF inflows hit $1.2B in single day — institutional FOMO accelerating",
    summary: "BlackRock's IBIT alone pulled in $780M. On-chain data shows whale wallets accumulating. BTC holding above $72K with $80K next major resistance.",
    source: "CoinDesk",
    timeAgo: "3h ago",
    sentiment: "bullish",
    imageUrl: "https://images.unsplash.com/photo-1518546305927-5a555bb7020d?w=800&h=600&fit=crop",
    fullArticle: "Bitcoin spot ETFs recorded their largest single-day inflow since launch, with $1.2 billion flooding in across all approved funds. BlackRock's iShares Bitcoin Trust (IBIT) dominated with $780 million of the total. Fidelity's FBTC added another $210 million. On-chain analytics firm Glassnode reports that wallets holding 100+ BTC have increased their positions by 4.2% over the past 30 days — a classic accumulation pattern. Bitcoin is consolidating above $72,000 with strong support at $68,500. Technical analysis points to $80,000 as the next major resistance, with the $100K psychological level in play for Q3. Funding rates remain moderate, suggesting the rally has room to extend without excessive leverage.",
    whyItMatters: "Institutional adoption through ETFs is creating consistent, structural demand for Bitcoin that didn't exist in previous cycles. The $1.2B single-day inflow suggests pension funds and wealth managers are moving from 'exploring' to 'allocating.' This demand flywheel — combined with the recent halving reducing new supply — creates a fundamentally different market structure than 2021.",
    relatedIds: [5],
    visual: {
      type: "chart",
      config: {
        chartType: "bar",
        data: [
          { label: "IBIT", value: 780, color: "#a855f7" },
          { label: "FBTC", value: 210, color: "#c084fc" },
          { label: "ARKB", value: 95, color: "#d8b4fe" },
          { label: "BITB", value: 62, color: "#e9d5ff" },
          { label: "Others", value: 53, color: "#f3e8ff" },
        ],
        xLabel: "ETF Fund",
        yLabel: "Inflows ($M)",
        accentColor: "#a855f7",
      } as ChartConfig,
    },
  },
  {
    id: 3,
    topicId: "ai",
    category: "AI & Technology",
    headline: "Claude 4.6 Opus ships with 1M context — agents can now read entire codebases",
    summary: "Anthropic's latest model handles million-token contexts natively. Early benchmarks show 94% accuracy on needle-in-haystack at 800K tokens. Developer tools ecosystem exploding.",
    source: "TechCrunch",
    timeAgo: "1h ago",
    imageUrl: "https://images.unsplash.com/photo-1677442136019-21780ecad995?w=800&h=600&fit=crop",
    fullArticle: "Anthropic released Claude 4.6 Opus with native 1-million-token context support, marking a significant leap in AI capability. The model maintains 94% accuracy on needle-in-haystack retrieval tests at 800K tokens, compared to 71% for the previous generation. Early adopters report that the model can ingest entire codebases — including repositories with 500+ files — and provide coherent analysis, refactoring suggestions, and bug identification across the full context. The developer tools ecosystem is rapidly adapting: IDE plugins, code review tools, and agent frameworks are all being updated to leverage the expanded context. Anthropic also introduced a new 'agent mode' SDK that allows Claude to autonomously execute multi-step programming tasks with tool use.",
    whyItMatters: "Million-token context changes the fundamental workflow for software development. Instead of explaining context to an AI assistant file by file, developers can now load entire projects and get holistic analysis. This is the inflection point where AI coding assistants become true engineering partners rather than autocomplete tools. Expect significant productivity gains in the next 6 months.",
    relatedIds: [8],
    visual: {
      type: "infographic",
      config: {
        layout: "comparison",
        title: "Context Window Evolution",
        items: [
          { icon: "📄", label: "GPT-4 Turbo", value: "128K tokens" },
          { icon: "📚", label: "Claude 3 Opus", value: "200K tokens" },
          { icon: "📖", label: "Gemini 1.5", value: "1M tokens" },
          { icon: "🧠", label: "Claude 4.6 Opus", value: "1M tokens", highlight: true },
        ],
        accentColor: "#3b82f6",
      } as InfographicConfig,
    },
  },
  {
    id: 4,
    topicId: "markets",
    category: "Markets & Stocks",
    headline: "NVIDIA earnings crush estimates — $28B revenue, data center up 427% YoY",
    summary: "Jensen delivers again. Revenue beat by $2.4B. Forward guidance raised 15%. The AI capex supercycle shows zero signs of slowing down.",
    source: "Bloomberg",
    timeAgo: "5h ago",
    sentiment: "bullish",
    imageUrl: "https://images.unsplash.com/photo-1629904853716-f0bc54eea481?w=800&h=600&fit=crop",
    fullArticle: "NVIDIA reported fiscal Q1 revenue of $28 billion, crushing the $25.6 billion consensus estimate by $2.4 billion. Data center revenue — the segment driven by AI chip demand — surged 427% year-over-year to $22.6 billion. CEO Jensen Huang raised forward guidance by 15%, citing 'insatiable demand' for Blackwell architecture GPUs. Gross margins expanded to 78.4%, up from 76.7% last quarter. The company announced a $25 billion share buyback program. In the earnings call, Huang highlighted sovereign AI infrastructure buildouts as a new demand vector, with countries investing billions to ensure domestic AI capabilities. After-hours, the stock rose 8%, adding roughly $200 billion in market cap.",
    whyItMatters: "NVIDIA's results are the single best proxy for the AI investment cycle. A 427% data center growth rate means enterprise AI spending is still accelerating, not plateauing. The sovereign AI angle opens an entirely new TAM — governments are now competing in the GPU arms race. This validates continued overweight positions in the AI infrastructure theme.",
    relatedIds: [1, 3],
    visual: {
      type: "chart",
      config: {
        chartType: "bar",
        data: [
          { label: "Q1 '23", value: 7.2, color: "#065f46" },
          { label: "Q2 '23", value: 13.5, color: "#047857" },
          { label: "Q3 '23", value: 18.1, color: "#059669" },
          { label: "Q4 '23", value: 22.1, color: "#10b981" },
          { label: "Q1 '24", value: 28.0, color: "#34d399" },
        ],
        xLabel: "Quarter",
        yLabel: "Revenue ($B)",
        accentColor: "#10b981",
      } as ChartConfig,
    },
  },
  {
    id: 5,
    topicId: "crypto",
    category: "Crypto & Web3",
    headline: "Ethereum restaking TVL passes $15B — EigenLayer mainnet goes live",
    summary: "Restaking unlocks yield stacking on ETH. Validators earning 8-12% APY. Risk: slashing cascades in correlated failures. DeFi's next big narrative.",
    source: "The Block",
    timeAgo: "4h ago",
    sentiment: "neutral",
    imageUrl: "https://images.unsplash.com/photo-1639762681485-074b7f938ba0?w=800&h=600&fit=crop",
    fullArticle: "EigenLayer's mainnet launch pushed total restaking TVL past $15 billion within the first week. The protocol allows Ethereum validators to 'restake' their ETH to secure additional services (called AVSs), earning layered yields of 8-12% APY on top of base staking rewards. Over 200,000 validators have opted in. The restaking narrative has become DeFi's hottest theme, with derivative protocols like Renzo, Puffer, and Ether.fi capturing billions in deposits. However, risk researchers warn of potential slashing cascades — if a correlated failure hits multiple AVSs simultaneously, validators could face compounding penalties. The Ethereum Foundation has expressed cautious support, noting that restaking could either strengthen or destabilize the network depending on implementation.",
    whyItMatters: "Restaking is the first major innovation in DeFi yield since the 2020 'DeFi summer.' It fundamentally changes ETH's risk-reward profile by enabling yield stacking. But the systemic risk is real — a correlated slashing event could trigger a bank-run dynamic. This is high-conviction, high-risk. Position sizing matters more than conviction here.",
    relatedIds: [2],
    visual: {
      type: "chart",
      config: {
        chartType: "donut",
        data: [
          { label: "EigenLayer", value: 8.2, color: "#a855f7" },
          { label: "Renzo", value: 2.8, color: "#c084fc" },
          { label: "Puffer", value: 1.9, color: "#d8b4fe" },
          { label: "Ether.fi", value: 1.4, color: "#e9d5ff" },
          { label: "Others", value: 0.7, color: "#f3e8ff" },
        ],
        xLabel: "Protocol",
        yLabel: "TVL ($B)",
        accentColor: "#a855f7",
      } as ChartConfig,
    },
  },
  {
    id: 6,
    topicId: "business",
    category: "Business & Startups",
    headline: "Stripe launches AI billing — auto-generates invoices, handles disputes with GPT-4",
    summary: "New Stripe AI suite automates 80% of billing ops for SaaS companies. Free tier included. Potential to eliminate entire back-office functions.",
    source: "Fortune",
    timeAgo: "6h ago",
    imageUrl: "https://images.unsplash.com/photo-1556742049-0cfed4f6a45d?w=800&h=600&fit=crop",
    fullArticle: "Stripe unveiled its AI-powered billing suite that automates invoice generation, payment reconciliation, and dispute handling using GPT-4. The system can auto-categorize expenses, generate professional invoices from natural language descriptions, and handle chargeback disputes by compiling evidence and drafting responses. In beta testing with 500 merchants, the AI resolved 73% of disputes without human intervention — up from the industry average of 30% manual resolution. The core features are available on Stripe's free tier, with advanced analytics and custom workflows on paid plans. Stripe CEO Patrick Collison said the goal is to 'make billing invisible' for SaaS businesses.",
    whyItMatters: "This is Stripe doing what it does best — taking painful business operations and making them disappear. The 73% autonomous dispute resolution rate is remarkable and signals a broader trend: AI is now capable enough to handle adversarial financial processes. For SaaS founders, this eliminates the need for dedicated billing operations staff. For the industry, it raises the bar for what payment infrastructure should handle out of the box.",
    relatedIds: [3, 8],
    visual: {
      type: "infographic",
      config: {
        layout: "features",
        title: "Stripe AI Billing Suite",
        items: [
          { icon: "📄", label: "Auto Invoices", value: "Natural language → invoice" },
          { icon: "🤖", label: "Dispute AI", value: "73% auto-resolved" },
          { icon: "📊", label: "Smart Reconciliation", value: "Auto-categorized" },
          { icon: "💰", label: "Pricing", value: "Free tier included" },
        ],
        accentColor: "#f59e0b",
      } as InfographicConfig,
    },
  },
  {
    id: 7,
    topicId: "world",
    category: "World News",
    headline: "EU passes landmark AI Act enforcement rules — $38M max fines begin July",
    summary: "Strictest AI regulation goes live. Bans social scoring, emotion recognition in workplaces. US tech giants scrambling to comply or exit EU market.",
    source: "BBC News",
    timeAgo: "7h ago",
    imageUrl: "https://images.unsplash.com/photo-1519923834699-7324b3d0962f?w=800&h=600&fit=crop",
    fullArticle: "The European Union published final enforcement guidelines for the AI Act, the world's most comprehensive artificial intelligence regulation. Starting July 1, companies face fines up to \u20AC35 million ($38M) or 7% of global revenue for violations. The act outright bans AI-powered social scoring systems, emotion recognition in workplaces and schools, and predictive policing based on profiling. High-risk AI systems — including those used in hiring, credit scoring, and healthcare — must undergo conformity assessments and maintain detailed documentation. US tech companies including Google, Meta, and Microsoft have formed a compliance consortium to share implementation costs. Smaller AI startups warn the compliance burden could force them out of the EU market entirely.",
    whyItMatters: "The EU AI Act will become the de facto global standard, just as GDPR did for privacy. Companies building AI products need to design for EU compliance from day one — retrofitting is 10x more expensive. The ban on emotion recognition and social scoring draws clear ethical lines that will likely spread to other jurisdictions. This accelerates demand for AI governance tools and compliance-as-a-service startups.",
    relatedIds: [3, 6],
    visual: {
      type: "map",
      config: {
        center: [50.85, 4.35],
        zoom: 4,
        markers: [
          { lat: 50.85, lng: 4.35, label: "Brussels (EU HQ)", color: "#f43f5e" },
          { lat: 48.86, lng: 2.35, label: "Paris", color: "#fb7185" },
          { lat: 52.52, lng: 13.4, label: "Berlin", color: "#fb7185" },
          { lat: 41.9, lng: 12.5, label: "Rome", color: "#fb7185" },
          { lat: 40.42, lng: -3.7, label: "Madrid", color: "#fb7185" },
        ],
        lines: [
          { from: [50.85, 4.35], to: [48.86, 2.35], color: "#f43f5e" },
          { from: [50.85, 4.35], to: [52.52, 13.4], color: "#f43f5e" },
          { from: [50.85, 4.35], to: [41.9, 12.5], color: "#f43f5e" },
          { from: [50.85, 4.35], to: [40.42, -3.7], color: "#f43f5e" },
        ],
      } as MapConfig,
    },
  },
  {
    id: 8,
    topicId: "ai",
    category: "AI & Technology",
    headline: "GitHub Copilot X now writes and merges its own PRs — 40% of repos opt in",
    summary: "Autonomous coding agent mode ships to GA. Reviews code, writes tests, opens PRs, and self-merges after CI passes. Developers split on trust vs. speed.",
    source: "Wired",
    timeAgo: "3h ago",
    imageUrl: "https://images.unsplash.com/photo-1555066931-4365d14bab8c?w=800&h=600&fit=crop",
    fullArticle: "GitHub launched Copilot X's autonomous agent mode to general availability, allowing the AI to independently write code, create pull requests, run CI pipelines, and self-merge after tests pass. Within 48 hours, 40% of GitHub Enterprise repositories enabled the feature. The system works by receiving task descriptions in natural language, breaking them into subtasks, writing implementation code, generating tests, and iterating until CI passes. A human review step is optional but enabled by default. Early metrics show a 34% reduction in time-to-merge for routine tasks like dependency updates, bug fixes, and feature implementations under 200 lines. Critics argue that self-merging AI code without mandatory human review creates dangerous precedents for code quality and security. Proponents counter that the AI catches more bugs than average human reviewers in A/B testing.",
    whyItMatters: "This is the most aggressive deployment of autonomous AI in software engineering to date. The 40% opt-in rate in 48 hours shows massive latent demand for AI automation in development workflows. The philosophical split — trust vs. control — will define how the industry evolves. Companies that figure out the right human-AI review balance will ship significantly faster than those that don't.",
    relatedIds: [3],
    visual: {
      type: "stat",
      config: {
        bigNumber: "40%",
        label: "Repos Opted In",
        sublabel: "Within 48 hours of GA launch",
        trend: "up",
        comparison: "34% faster time-to-merge",
        accentColor: "#3b82f6",
      } as StatConfig,
    },
  },
  {
    id: 9,
    topicId: "health",
    category: "Health & Science",
    headline: "Ozempic linked to 24% reduction in Alzheimer's risk in massive 2M-patient study",
    summary: "GLP-1 drugs show unexpected neuroprotective effects. Novo Nordisk stock hits all-time high. Potential to reshape both obesity AND neurology markets.",
    source: "Nature Medicine",
    timeAgo: "8h ago",
    imageUrl: "https://images.unsplash.com/photo-1559757175-5700dde675bc?w=800&h=600&fit=crop",
    fullArticle: "A landmark study analyzing 2 million patient records found that GLP-1 receptor agonists like semaglutide (Ozempic/Wegovy) are associated with a 24% reduction in Alzheimer's disease risk over a 5-year follow-up period. The study, published in Nature Medicine, controlled for weight loss effects and found the neuroprotective benefit persisted independently. Researchers hypothesize that GLP-1 drugs reduce neuroinflammation and improve brain insulin signaling — both key factors in Alzheimer's pathogenesis. Novo Nordisk announced it will fund Phase 3 clinical trials specifically targeting cognitive decline. The company's stock surged 6% to an all-time high, briefly making it Europe's most valuable company. Eli Lilly, maker of competing GLP-1 drug tirzepatide (Mounjaro), also rose 4% on expectations of similar findings.",
    whyItMatters: "If confirmed in randomized trials, this could be the most important drug repurposing discovery in decades. Alzheimer's affects 55 million people globally with no effective treatment. GLP-1 drugs already have safety profiles established across millions of patients. The convergence of obesity treatment and neurodegeneration could create a $200B+ market opportunity and fundamentally change how we think about metabolic health and brain aging.",
    relatedIds: [],
    visual: {
      type: "stat",
      config: {
        bigNumber: "24%",
        label: "Alzheimer's Risk Reduction",
        sublabel: "2M-patient study over 5 years",
        trend: "down",
        comparison: "Independent of weight loss effects",
        accentColor: "#14b8a6",
      } as StatConfig,
    },
  },
  {
    id: 10,
    topicId: "sidehustles",
    category: "Side Hustles",
    headline: "AI-generated coloring books earning $3-8K/month on Amazon KDP — zero art skills needed",
    summary: "Creators using Midjourney + KDP print-on-demand. Top sellers have 50+ books. $0 upfront cost. Niche targeting is the moat — not the art itself.",
    source: "Trend Analysis",
    timeAgo: "1d ago",
    imageUrl: "https://images.unsplash.com/photo-1513364776144-60967b0f800f?w=800&h=600&fit=crop",
    fullArticle: "A growing community of entrepreneurs is generating $3,000-$8,000 per month selling AI-generated coloring books through Amazon's Kindle Direct Publishing (KDP) platform. The process involves using AI image generators like Midjourney to create line-art illustrations, compiling them into themed coloring books, and publishing through KDP's print-on-demand service — requiring zero upfront inventory costs. Top sellers have published 50+ niche titles targeting specific audiences: 'Mandalas for Anxiety Relief,' 'Dinosaurs for Toddlers,' 'Gothic Architecture for Adults.' The key insight from successful sellers is that niche selection and keyword optimization matter far more than art quality. One creator shared their breakdown: $0 production cost, $4.99-$7.99 price point, ~$2.50 royalty per sale, 100-200 sales per title per month for well-targeted niches. The barrier to entry is low but scaling requires systematic niche research and volume.",
    whyItMatters: "This represents the new economics of digital publishing: AI eliminates the production bottleneck, Amazon handles distribution and fulfillment, and the creator's real job is market research and niche targeting. It's not passive income — it requires upfront research and volume — but the zero-capital, zero-inventory model makes it accessible to anyone willing to put in the strategic work.",
    relatedIds: [],
    visual: {
      type: "stat",
      config: {
        bigNumber: "$3-8K",
        label: "Monthly Revenue",
        sublabel: "Per creator on Amazon KDP",
        trend: "up",
        comparison: "$0 upfront cost, ~$2.50 royalty/sale",
        accentColor: "#eab308",
      } as StatConfig,
    },
  },
];

export function getCardById(id: number): NewsCard | undefined {
  return SAMPLE_CARDS.find((c) => c.id === id);
}

export function getCardsByTopics(topicIds: string[]): NewsCard[] {
  return SAMPLE_CARDS.filter((c) => topicIds.includes(c.topicId));
}

export const CATEGORY_COLORS: Record<string, { badge: string; gradient: string }> = {
  markets: { badge: "bg-emerald-500/20 text-emerald-400 border-emerald-500/30", gradient: "from-emerald-500/10 via-transparent" },
  crypto: { badge: "bg-purple-500/20 text-purple-400 border-purple-500/30", gradient: "from-purple-500/10 via-transparent" },
  ai: { badge: "bg-blue-500/20 text-blue-400 border-blue-500/30", gradient: "from-blue-500/10 via-transparent" },
  business: { badge: "bg-amber-500/20 text-amber-400 border-amber-500/30", gradient: "from-amber-500/10 via-transparent" },
  world: { badge: "bg-rose-500/20 text-rose-400 border-rose-500/30", gradient: "from-rose-500/10 via-transparent" },
  health: { badge: "bg-teal-500/20 text-teal-400 border-teal-500/30", gradient: "from-teal-500/10 via-transparent" },
  realestate: { badge: "bg-orange-500/20 text-orange-400 border-orange-500/30", gradient: "from-orange-500/10 via-transparent" },
  sidehustles: { badge: "bg-yellow-500/20 text-yellow-400 border-yellow-500/30", gradient: "from-yellow-500/10 via-transparent" },
};

export function getSentimentBadge(sentiment?: "bullish" | "bearish" | "neutral") {
  switch (sentiment) {
    case "bullish":
      return { label: "\u{1F7E2} Bullish", className: "bg-emerald-500/20 text-emerald-400 border-emerald-500/30" };
    case "bearish":
      return { label: "\u{1F534} Bearish", className: "bg-red-500/20 text-red-400 border-red-500/30" };
    case "neutral":
      return { label: "\u26AA Neutral", className: "bg-zinc-500/20 text-zinc-400 border-zinc-500/30" };
    default:
      return null;
  }
}
