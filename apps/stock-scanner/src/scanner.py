#!/usr/bin/env python3
"""Daily stock scanner: market regime → sector RS → trend template → VCP setups."""

import json, warnings, datetime as dt
from pathlib import Path
import numpy as np
import yfinance as yf

warnings.filterwarnings("ignore")

# --- S&P 500 + Nasdaq 100 universe (fetched from Wikipedia) ---
def get_universe():
    """Return a static universe of liquid US stocks"""
    return ['AAPL','MSFT','GOOGL','AMZN','NVDA','META','TSLA','BRK-B','UNH','JNJ',
    'V','XOM','JPM','PG','MA','HD','CVX','MRK','ABBV','LLY','PEP','KO','COST','AVGO',
    'TMO','MCD','WMT','CSCO','ACN','ABT','DHR','NEE','TXN','PM','UNP','HON','LOW','AMGN',
    'UPS','IBM','INTC','CAT','RTX','BA','GS','AXP','SBUX','AMD','ISRG','MDT','BLK','SPGI',
    'GILD','ADI','REGN','SYK','LRCX','VRTX','ZTS','NOW','PANW','SNPS','CDNS','KLAC','MRVL',
    'CRWD','FTNT','DDOG','NET','SNOW','MDB','SHOP','SQ','COIN','PLTR','SOFI',
    'UBER','ABNB','DASH','TTD','HUBS','ZS','SMCI','ARM','ONON','DECK','ELF',
    'WDAY','CRM','ORCL','ADBE','NFLX','DIS','CMCSA','TMUS','ANET','MNST','FICO']


def market_regime():
    print("📊 Checking market regime...")
    d = yf.download(["SPY", "QQQ", "^VIX"], period="2y", progress=False)
    spy = d["Close"]["SPY"].dropna()
    vix = d["Close"]["^VIX"].dropna().iloc[-1]
    above_200 = spy.iloc[-1] > spy.rolling(200).mean().iloc[-1]
    above_50 = spy.iloc[-1] > spy.rolling(50).mean().iloc[-1]
    if vix > 30:
        regime = "HIGH_VOL"
    elif above_200 and above_50:
        regime = "BULL"
    elif above_200:
        regime = "CORRECTION"
    else:
        regime = "BEAR"
    print(f"  SPY: {spy.iloc[-1]:.2f} | VIX: {vix:.1f} | Regime: {regime}")
    return {"regime": regime, "spy": round(float(spy.iloc[-1]), 2), "vix": round(float(vix), 1)}

# --- 2. Sector Scan ---
def sector_scan():
    print("🏭 Scanning sectors...")
    sectors = ["XLK", "XLV", "XLF", "XLE", "XLI", "XLP", "XLY", "XLU", "XLB", "XLRE", "XLC"]
    d = yf.download(sectors + ["SPY"], period="2mo", progress=False)["Close"].dropna()
    spy_ret = d["SPY"].pct_change(20).iloc[-1]
    rs = {s: float(d[s].pct_change(20).iloc[-1] - spy_ret) for s in sectors}
    ranked = sorted(rs, key=rs.get, reverse=True)
    top3 = [(s, round(rs[s] * 100, 2)) for s in ranked[:3]]
    print(f"  Top sectors: {', '.join(f'{s} ({v:+.1f}%)' for s, v in top3)}")
    return top3

# --- 3 & 4. Trend Template + VCP ---
def scan_stocks(universe):
    print(f"🔍 Downloading {len(universe)} stocks (batch)...")
    data = yf.download(universe, period="2y", progress=False, threads=True)
    close = data["Close"]
    volume = data["Volume"]
    high = data["High"]
    low = data["Low"]

    # SPY benchmark for RS
    spy = close["SPY"] if "SPY" in close.columns else yf.download("SPY", period="2y", progress=False)["Close"]["SPY"]
    spy_ret = spy.pct_change(252).iloc[-1]

    print("📐 Applying trend template filter...")
    trend_pass = []
    for t in universe:
        try:
            c = close[t].dropna()
            if len(c) < 252:
                continue
            price = c.iloc[-1]
            ma50 = c.rolling(50).mean().iloc[-1]
            ma150 = c.rolling(150).mean().iloc[-1]
            ma200 = c.rolling(200).mean().iloc[-1]
            ma200_prev = c.rolling(200).mean().iloc[-21]
            hi52 = c[-252:].max()
            lo52 = c[-252:].min()
            stock_ret = c.pct_change(252).iloc[-1]
            rs_pct = stock_ret - spy_ret  # relative strength vs SPY

            if not (price > ma150 > ma200): continue
            if not (ma200 > ma200_prev): continue
            if not (price > ma50): continue
            if not (price >= lo52 * 1.25): continue
            if not (price >= hi52 * 0.75): continue
            trend_pass.append({"ticker": t, "price": float(price), "rs": float(rs_pct),
                               "ma50": float(ma50), "hi52": float(hi52), "lo52": float(lo52)})
        except Exception:
            continue

    # RS percentile ranking among passers
    if trend_pass:
        rs_vals = sorted(s["rs"] for s in trend_pass)
        for s in trend_pass:
            s["rs_rank"] = round(100 * (rs_vals.index(s["rs"]) + 1) / len(rs_vals), 1)
        trend_pass = [s for s in trend_pass if s["rs_rank"] >= 70]

    print(f"  {len(trend_pass)} stocks pass trend template + RS filter")

    # --- VCP scoring ---
    print("🔬 Scoring VCP setups...")
    results = []
    for s in trend_pass:
        t = s["ticker"]
        try:
            c = close[t].dropna()
            v = volume[t].dropna()
            h = high[t].dropna()
            l = low[t].dropna()
            if len(c) < 60:
                continue

            # ATR(20) / price declining
            tr = np.maximum(h[-21:].values - l[-21:].values,
                            np.maximum(abs(h[-21:].values - c[-22:-1].values), abs(l[-21:].values - c[-22:-1].values)))
            atr_now = np.mean(tr[-5:]) / c.iloc[-1]
            atr_prev = np.mean(tr[:5]) / c.iloc[-6]
            atr_declining = atr_now < atr_prev

            # Volume dry-up: below 50-day avg for 3+ of last 5 days
            vol_avg50 = v.rolling(50).mean().iloc[-1]
            dry_days = sum(1 for x in v[-5:] if x < vol_avg50)
            vol_dryup = dry_days >= 3

            # BB width in bottom 30th percentile
            bb_width = (c.rolling(20).std() * 2) / c.rolling(20).mean()
            bb_now = bb_width.iloc[-1]
            bb_pct = (bb_width[-252:] < bb_now).sum() / min(len(bb_width.dropna()), 252)
            bb_tight = bb_pct <= 0.30

            # Price within 5% of highest close in base (last 60 days)
            base_hi = c[-60:].max()
            near_pivot = c.iloc[-1] >= base_hi * 0.95

            score = sum([atr_declining * 25, vol_dryup * 25, bb_tight * 25, near_pivot * 25])
            # Quality bonus: extra points for strong RS and tight volume
            score = min(100, score + int(s["rs_rank"] > 90) * 5 + int(dry_days >= 4) * 5)

            if score >= 25:
                results.append({
                    "ticker": t,
                    "price": round(s["price"], 2),
                    "rs_rank": s["rs_rank"],
                    "vol_dryup_score": f"{dry_days}/5",
                    "dist_to_breakout": f"{((base_hi / c.iloc[-1]) - 1) * 100:.1f}%",
                    "score": score,
                })
        except Exception:
            continue

    results.sort(key=lambda x: x["score"], reverse=True)
    return results[:10]

# --- 5. Output & Save ---
def main():
    print(f"\n{'='*60}")
    print(f"  DAILY STOCK SCANNER — {dt.date.today()}")
    print(f"{'='*60}\n")

    regime = market_regime()
    top_sectors = sector_scan()
    universe = get_universe()
    top_vcp = scan_stocks(universe)

    print(f"\n{'='*60}")
    print(f"  RESULTS")
    print(f"{'='*60}")
    print(f"\n  Market: {regime['regime']} (SPY {regime['spy']}, VIX {regime['vix']})")
    print(f"  Top Sectors: {', '.join(s for s, _ in top_sectors)}\n")

    if top_vcp:
        print(f"  {'Ticker':<8} {'Price':>8} {'RS':>6} {'VolDry':>8} {'Breakout':>10} {'Score':>6}")
        print(f"  {'-'*48}")
        for r in top_vcp:
            print(f"  {r['ticker']:<8} {r['price']:>8.2f} {r['rs_rank']:>5.0f}% {r['vol_dryup_score']:>8} {r['dist_to_breakout']:>10} {r['score']:>5}")
    else:
        print("  No VCP candidates found today.")

    output = {"date": str(dt.date.today()), "regime": regime, "top_sectors": top_sectors, "vcp_candidates": top_vcp}
    out_path = Path("/Users/pandy/PandyClaw/apps/stock-scanner/data/daily_scan.json")
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(output, indent=2, default=str))
    print(f"\n  💾 Saved to {out_path}\n")

if __name__ == "__main__":
    main()
