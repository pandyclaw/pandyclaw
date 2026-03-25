# Pulse News: Custom Visuals + TTS Audio System

**Built**: 2026-03-25
**Status**: Complete, build passing (zero errors)

---

## Part 1: Auto-Generated Custom Visuals

Replaced all Unsplash stock photos with contextual, auto-generated visuals rendered client-side. Zero API costs.

### New Dependencies
- `leaflet` + `react-leaflet` + `@types/leaflet` — Interactive maps with dark CartoDB tiles
- `recharts` — React-native charting (bar, area, donut/pie)

### Visual Components Created

| Component | Path | Purpose |
|-----------|------|---------|
| `MapVisual` | `app/components/visuals/MapVisual.tsx` | Leaflet maps with dark tiles, markers, polylines. Dynamic import (no SSR). |
| `ChartVisual` | `app/components/visuals/ChartVisual.tsx` | Recharts wrapper for area, bar, and donut charts. |
| `InfographicVisual` | `app/components/visuals/InfographicVisual.tsx` | SVG-styled comparison and feature grid layouts. |
| `StatVisual` | `app/components/visuals/StatVisual.tsx` | Bold number callouts with trend indicators. |
| `VisualRenderer` | `app/components/visuals/VisualRenderer.tsx` | Master dispatcher — picks the right visual by type. |

### Visual Configs Per Card

| Card | Topic | Visual Type | Details |
|------|-------|-------------|---------|
| 1 - S&P 500 breakout | Markets | Area chart | 10-month price trajectory showing break above 5,800 |
| 2 - Bitcoin ETF inflows | Crypto | Bar chart | Fund-by-fund inflow breakdown (IBIT $780M, FBTC $210M, etc.) |
| 3 - Claude 4.6 Opus | AI | Infographic (comparison) | Context window evolution: GPT-4 128K → Claude 4.6 1M |
| 4 - NVIDIA earnings | Markets | Bar chart | Quarterly revenue growth Q1'23 → Q1'24 showing 427% surge |
| 5 - Ethereum restaking | Crypto | Donut chart | TVL breakdown by protocol (EigenLayer, Renzo, Puffer, etc.) |
| 6 - Stripe AI billing | Business | Infographic (features) | 2x2 feature grid: invoices, disputes, reconciliation, pricing |
| 7 - EU AI Act | World | Map | Europe centered, Brussels HQ + major capitals with enforcement lines |
| 8 - GitHub Copilot X | AI | Stat card | "40%" repos opted in, 34% faster time-to-merge |
| 9 - Ozempic Alzheimer's | Health | Stat card | "24%" risk reduction, 2M-patient study context |
| 10 - AI coloring books | Side Hustles | Stat card | "$3-8K" monthly revenue, $0 upfront cost |

### Data Model Changes

Added to `NewsCard` interface in `app/lib/data.ts`:
```typescript
visual?: {
  type: 'map' | 'chart' | 'infographic' | 'stat';
  config: MapConfig | ChartConfig | InfographicConfig | StatConfig;
}
```

New type interfaces: `MapConfig`, `MapMarker`, `MapLine`, `ChartConfig`, `ChartDataPoint`, `InfographicConfig`, `InfographicItem`, `StatConfig`, `Visual`.

### Feed vs Detail Rendering

- **Feed card**: Compact visual in top 55% of card (replaces Unsplash image). Non-interactive.
- **Detail page**: Full-width interactive visual. Maps are draggable/zoomable, charts show tooltips, stats are larger.

---

## Part 2: Free TTS Audio System

Built-in text-to-speech using the browser's Web Speech API — zero cost, zero dependencies.

### Component: `app/components/AudioPlayer.tsx`

**Two modes:**
1. **Compact** (feed cards): Small speaker icon button in top-right of each card. Reads the summary aloud.
2. **Full** (detail page): Floating bar above bottom nav with play/pause, progress bar, and speed control.

### Features

- Play/pause toggle
- Progress indicator (estimated from word count)
- Speed control: 1x, 1.5x, 2x (persisted in `localStorage` as `pulse-tts-speed`)
- Auto-cancels on navigation/unmount
- Prefers high-quality voices (Samantha, Google Natural) when available
- Dark glassmorphism design matching app theme
- Non-blocking: compact button uses `stopPropagation` to not trigger swipe/tap

---

## Config Changes

### next.config.ts
- CSP `img-src`: Added `https://*.basemaps.cartocdn.com` and `https://unpkg.com` (map tiles + marker icons)
- CSP `connect-src`: Added same domains for tile fetching

### globals.css
- Added `@import "leaflet/dist/leaflet.css"` for map styling
- Added `.pulse-map-tooltip` dark theme overrides
- Added `.pulse-map-marker` transparent background fix

### package.json
New dependencies: `leaflet`, `react-leaflet`, `@types/leaflet`, `recharts`

---

## Architecture Notes

- All visuals render client-side (no server costs, no API keys)
- Leaflet is dynamically imported via `next/dynamic` with `ssr: false` to avoid `window` errors
- Map tiles use CartoDB dark basemap (free, attribution-free for dev)
- Marker icons loaded from unpkg CDN (Leaflet defaults)
- Charts use Recharts' `ResponsiveContainer` for fluid sizing
- TTS uses only the native Web Speech API — no external service
