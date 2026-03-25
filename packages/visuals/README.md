# @pandyclaw/visuals

Reusable React component library for auto-generating contextual visuals — charts, maps, infographics, and stat cards. Dark theme by default.

## Installation

```bash
npm install @pandyclaw/visuals
# or link locally
npm link @pandyclaw/visuals
```

Peer dependencies: `react`, `react-dom`

## Usage

### Chart Visual

```tsx
import { ChartVisual } from "@pandyclaw/visuals";

<ChartVisual
  config={{
    chartType: "area", // "line" | "bar" | "area" | "donut" | "pie"
    data: [
      { label: "Jan", value: 100 },
      { label: "Feb", value: 150 },
      { label: "Mar", value: 130 },
    ],
    xLabel: "Month",
    yLabel: "Revenue ($K)",
    accentColor: "#10b981",
  }}
  interactive
/>;
```

### Map Visual

```tsx
import { MapVisual } from "@pandyclaw/visuals";

// In Next.js, use dynamic import:
// const MapVisual = dynamic(() => import('@pandyclaw/visuals').then(m => m.MapVisual), { ssr: false })

<MapVisual
  config={{
    center: [40.7128, -74.006],
    zoom: 10,
    markers: [{ lat: 40.7128, lng: -74.006, label: "NYC", color: "#ef4444" }],
  }}
  interactive
/>;
```

### Infographic Visual

```tsx
import { InfographicVisual } from "@pandyclaw/visuals";

<InfographicVisual
  config={{
    layout: "comparison", // "comparison" | "timeline" | "features"
    title: "Market Cap",
    items: [
      { icon: "🍎", label: "Apple", value: "$3.4T" },
      { icon: "🟢", label: "NVIDIA", value: "$3.1T", highlight: true },
    ],
    accentColor: "#3b82f6",
  }}
/>;
```

### Stat Visual

```tsx
import { StatVisual } from "@pandyclaw/visuals";

<StatVisual
  config={{
    bigNumber: "24%",
    label: "Growth Rate",
    sublabel: "Year over year",
    trend: "up",
    comparison: "vs 18% last quarter",
    accentColor: "#10b981",
  }}
  interactive
/>;
```

### Visual Renderer (auto-picks component)

```tsx
import { VisualRenderer } from "@pandyclaw/visuals";

<VisualRenderer
  visual={{
    type: "chart",
    config: {
      chartType: "bar",
      data: [{ label: "Q1", value: 100 }],
    },
  }}
  interactive
/>;
```

### Export as Image

```tsx
import { exportImage, downloadImage } from "@pandyclaw/visuals";

// Get data URL
const dataUrl = await exportImage(elementRef.current, { format: "png", pixelRatio: 2 });

// Trigger download
await downloadImage(elementRef.current, "chart.png");
```

## Color Utilities

```tsx
import { PALETTE, DARK_THEME, sequentialColors } from "@pandyclaw/visuals";

// Pre-defined palettes
PALETTE.emerald.primary; // "#10b981"

// Generate sequential color scale
const colors = sequentialColors("#3b82f6", 5);

// Dark theme constants for custom charts
DARK_THEME.tooltip; // tooltip style object
DARK_THEME.axis; // axis styling
```
