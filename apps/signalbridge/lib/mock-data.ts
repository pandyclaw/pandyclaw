// ── Mock data for SignalBridge ──

export type Signal = {
  id: string;
  title: string;
  sector: string;
  type: "prediction" | "technical" | "convergence";
  direction: "bullish" | "bearish" | "neutral";
  strength: number; // 0-100
  confidence: number; // 0-100
  predictionMarket: {
    question: string;
    yesOdds: number;
    noOdds: number;
    volume: number;
    trend: "up" | "down" | "flat";
    source: string;
  };
  stock: {
    ticker: string;
    price: number;
    change: number;
    changePercent: number;
    signal: "buy" | "sell" | "hold";
    technicalScore: number;
  };
  catalysts: { date: string; event: string; impact: "high" | "medium" | "low" }[];
  confidenceBreakdown: { predictionMarket: number; technical: number };
  relatedSignalIds: string[];
  timestamp: string;
  oddsHistory: { date: string; odds: number; price: number }[];
};

const now = new Date();
const dayMs = 86400000;

function genOddsHistory(startOdds: number, endOdds: number, startPrice: number, endPrice: number, days = 30) {
  const pts: { date: string; odds: number; price: number }[] = [];
  for (let i = 0; i < days; i++) {
    const t = i / (days - 1);
    const noise = (Math.random() - 0.5) * 6;
    const priceNoise = (Math.random() - 0.5) * 3;
    pts.push({
      date: new Date(now.getTime() - (days - i) * dayMs).toISOString().slice(0, 10),
      odds: Math.round(startOdds + (endOdds - startOdds) * t + noise),
      price: +(startPrice + (endPrice - startPrice) * t + priceNoise).toFixed(2),
    });
  }
  return pts;
}

export const signals: Signal[] = [
  {
    id: "sig-001",
    title: "Fed Rate Cut Probability Surging — Tech Rally Incoming",
    sector: "Technology",
    type: "convergence",
    direction: "bullish",
    strength: 87,
    confidence: 82,
    predictionMarket: {
      question: "Will the Fed cut rates by 25bp at June FOMC?",
      yesOdds: 72,
      noOdds: 28,
      volume: 12400000,
      trend: "up",
      source: "Polymarket",
    },
    stock: { ticker: "QQQ", price: 590.81, change: 4.22, changePercent: 0.72, signal: "buy", technicalScore: 78 },
    catalysts: [
      { date: "2026-04-02", event: "ISM Manufacturing", impact: "medium" },
      { date: "2026-04-04", event: "Non-Farm Payrolls", impact: "high" },
      { date: "2026-06-18", event: "FOMC Decision", impact: "high" },
    ],
    confidenceBreakdown: { predictionMarket: 65, technical: 35 },
    relatedSignalIds: ["sig-003", "sig-006"],
    timestamp: new Date().toISOString(),
    oddsHistory: genOddsHistory(45, 72, 565, 590, 30),
  },
  {
    id: "sig-002",
    title: "Election Odds Shift — Defense Sector Divergence",
    sector: "Defense",
    type: "prediction",
    direction: "bullish",
    strength: 74,
    confidence: 68,
    predictionMarket: {
      question: "Will the incumbent win the 2026 midterm Senate majority?",
      yesOdds: 58,
      noOdds: 42,
      volume: 8900000,
      trend: "down",
      source: "Kalshi",
    },
    stock: { ticker: "LMT", price: 482.30, change: 6.15, changePercent: 1.29, signal: "buy", technicalScore: 71 },
    catalysts: [
      { date: "2026-04-15", event: "Q1 Earnings", impact: "high" },
      { date: "2026-05-01", event: "Defense Budget Vote", impact: "high" },
      { date: "2026-11-03", event: "Midterm Elections", impact: "high" },
    ],
    confidenceBreakdown: { predictionMarket: 70, technical: 30 },
    relatedSignalIds: ["sig-005"],
    timestamp: new Date().toISOString(),
    oddsHistory: genOddsHistory(62, 58, 460, 482, 30),
  },
  {
    id: "sig-003",
    title: "NVDA Earnings Beat Priced In — Options Market Agrees",
    sector: "Technology",
    type: "convergence",
    direction: "bullish",
    strength: 91,
    confidence: 85,
    predictionMarket: {
      question: "Will NVDA beat Q1 2026 EPS estimates by >10%?",
      yesOdds: 78,
      noOdds: 22,
      volume: 18700000,
      trend: "up",
      source: "Polymarket",
    },
    stock: { ticker: "NVDA", price: 142.55, change: 3.88, changePercent: 2.8, signal: "buy", technicalScore: 89 },
    catalysts: [
      { date: "2026-04-23", event: "GTC Keynote", impact: "medium" },
      { date: "2026-05-28", event: "Q1 Earnings", impact: "high" },
    ],
    confidenceBreakdown: { predictionMarket: 55, technical: 45 },
    relatedSignalIds: ["sig-001", "sig-006"],
    timestamp: new Date().toISOString(),
    oddsHistory: genOddsHistory(55, 78, 122, 142, 30),
  },
  {
    id: "sig-004",
    title: "Gold Rally Overextended — Mean Reversion Signal",
    sector: "Commodities",
    type: "technical",
    direction: "bearish",
    strength: 69,
    confidence: 61,
    predictionMarket: {
      question: "Will gold close above $4,500 by April 30?",
      yesOdds: 64,
      noOdds: 36,
      volume: 5200000,
      trend: "up",
      source: "Kalshi",
    },
    stock: { ticker: "GLD", price: 420.14, change: 16.01, changePercent: 3.96, signal: "sell", technicalScore: 35 },
    catalysts: [
      { date: "2026-03-26", event: "Durable Goods Orders", impact: "medium" },
      { date: "2026-04-04", event: "Non-Farm Payrolls", impact: "high" },
    ],
    confidenceBreakdown: { predictionMarket: 30, technical: 70 },
    relatedSignalIds: ["sig-008"],
    timestamp: new Date().toISOString(),
    oddsHistory: genOddsHistory(40, 64, 390, 420, 30),
  },
  {
    id: "sig-005",
    title: "Sector Rotation: Energy → Utilities Bet",
    sector: "Energy",
    type: "prediction",
    direction: "bearish",
    strength: 62,
    confidence: 55,
    predictionMarket: {
      question: "Will crude oil drop below $60/bbl by Q3?",
      yesOdds: 44,
      noOdds: 56,
      volume: 6100000,
      trend: "up",
      source: "Polymarket",
    },
    stock: { ticker: "XLE", price: 84.22, change: -1.33, changePercent: -1.56, signal: "sell", technicalScore: 38 },
    catalysts: [
      { date: "2026-04-03", event: "OPEC+ Meeting", impact: "high" },
      { date: "2026-04-10", event: "EIA Inventory", impact: "medium" },
    ],
    confidenceBreakdown: { predictionMarket: 60, technical: 40 },
    relatedSignalIds: ["sig-002"],
    timestamp: new Date().toISOString(),
    oddsHistory: genOddsHistory(30, 44, 89, 84, 30),
  },
  {
    id: "sig-006",
    title: "AI Chip Export Ban Odds Dropping — Semis Bullish",
    sector: "Technology",
    type: "convergence",
    direction: "bullish",
    strength: 79,
    confidence: 73,
    predictionMarket: {
      question: "Will US expand AI chip export restrictions in 2026?",
      yesOdds: 31,
      noOdds: 69,
      volume: 9500000,
      trend: "down",
      source: "Kalshi",
    },
    stock: { ticker: "SMH", price: 268.44, change: 5.92, changePercent: 2.25, signal: "buy", technicalScore: 76 },
    catalysts: [
      { date: "2026-04-15", event: "Commerce Dept Review", impact: "high" },
      { date: "2026-05-01", event: "TSMC Earnings", impact: "medium" },
    ],
    confidenceBreakdown: { predictionMarket: 60, technical: 40 },
    relatedSignalIds: ["sig-001", "sig-003"],
    timestamp: new Date().toISOString(),
    oddsHistory: genOddsHistory(52, 31, 245, 268, 30),
  },
  {
    id: "sig-007",
    title: "Healthcare Bill Passage — Pharma Upside",
    sector: "Healthcare",
    type: "prediction",
    direction: "bullish",
    strength: 66,
    confidence: 59,
    predictionMarket: {
      question: "Will drug pricing reform pass the Senate by July?",
      yesOdds: 38,
      noOdds: 62,
      volume: 4300000,
      trend: "down",
      source: "Polymarket",
    },
    stock: { ticker: "XLV", price: 148.90, change: 1.12, changePercent: 0.76, signal: "buy", technicalScore: 64 },
    catalysts: [
      { date: "2026-04-20", event: "Senate Committee Vote", impact: "high" },
      { date: "2026-06-15", event: "Floor Vote Expected", impact: "high" },
    ],
    confidenceBreakdown: { predictionMarket: 55, technical: 45 },
    relatedSignalIds: [],
    timestamp: new Date().toISOString(),
    oddsHistory: genOddsHistory(50, 38, 144, 149, 30),
  },
  {
    id: "sig-008",
    title: "Inflation Surprise Fading — Bond Rally Setup",
    sector: "Fixed Income",
    type: "convergence",
    direction: "bullish",
    strength: 72,
    confidence: 70,
    predictionMarket: {
      question: "Will CPI come in below 2.5% for March?",
      yesOdds: 61,
      noOdds: 39,
      volume: 11200000,
      trend: "up",
      source: "Kalshi",
    },
    stock: { ticker: "TLT", price: 91.45, change: 0.88, changePercent: 0.97, signal: "buy", technicalScore: 67 },
    catalysts: [
      { date: "2026-04-10", event: "CPI Release", impact: "high" },
      { date: "2026-04-11", event: "PPI Release", impact: "medium" },
    ],
    confidenceBreakdown: { predictionMarket: 50, technical: 50 },
    relatedSignalIds: ["sig-001", "sig-004"],
    timestamp: new Date().toISOString(),
    oddsHistory: genOddsHistory(42, 61, 88, 91, 30),
  },
  {
    id: "sig-009",
    title: "China Stimulus Odds Rising — EM Breakout",
    sector: "Emerging Markets",
    type: "prediction",
    direction: "bullish",
    strength: 58,
    confidence: 52,
    predictionMarket: {
      question: "Will China announce >$500B stimulus by Q2?",
      yesOdds: 47,
      noOdds: 53,
      volume: 7800000,
      trend: "up",
      source: "Polymarket",
    },
    stock: { ticker: "EEM", price: 44.33, change: 0.61, changePercent: 1.4, signal: "hold", technicalScore: 55 },
    catalysts: [
      { date: "2026-04-05", event: "NPC Session", impact: "high" },
      { date: "2026-04-20", event: "GDP Print", impact: "high" },
    ],
    confidenceBreakdown: { predictionMarket: 65, technical: 35 },
    relatedSignalIds: [],
    timestamp: new Date().toISOString(),
    oddsHistory: genOddsHistory(32, 47, 42, 44, 30),
  },
  {
    id: "sig-010",
    title: "Bitcoin ETF Inflows Accelerating — Crypto Momentum",
    sector: "Crypto",
    type: "technical",
    direction: "bullish",
    strength: 83,
    confidence: 76,
    predictionMarket: {
      question: "Will BTC exceed $100K by June 2026?",
      yesOdds: 55,
      noOdds: 45,
      volume: 22100000,
      trend: "up",
      source: "Polymarket",
    },
    stock: { ticker: "IBIT", price: 58.72, change: 2.14, changePercent: 3.78, signal: "buy", technicalScore: 81 },
    catalysts: [
      { date: "2026-04-01", event: "SEC ETF Review", impact: "medium" },
      { date: "2026-04-15", event: "Bitcoin Halving Anniversary", impact: "low" },
    ],
    confidenceBreakdown: { predictionMarket: 45, technical: 55 },
    relatedSignalIds: [],
    timestamp: new Date().toISOString(),
    oddsHistory: genOddsHistory(35, 55, 48, 59, 30),
  },
];

export const sectors = [...new Set(signals.map((s) => s.sector))];
export const signalTypes = ["prediction", "technical", "convergence"] as const;

export function getSignalById(id: string) {
  return signals.find((s) => s.id === id);
}

export function filterSignals(opts: {
  sector?: string;
  type?: string;
  minStrength?: number;
  direction?: string;
}) {
  return signals.filter((s) => {
    if (opts.sector && s.sector !== opts.sector) return false;
    if (opts.type && s.type !== opts.type) return false;
    if (opts.minStrength && s.strength < opts.minStrength) return false;
    if (opts.direction && s.direction !== opts.direction) return false;
    return true;
  });
}
