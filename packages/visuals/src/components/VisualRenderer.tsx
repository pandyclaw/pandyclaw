"use client";

import type {
  VisualRendererProps,
  ChartConfig,
  InfographicConfig,
  StatConfig,
  MapConfig,
} from "../types";

import ChartVisual from "./ChartVisual";
import InfographicVisual from "./InfographicVisual";
import StatVisual from "./StatVisual";

// MapVisual uses leaflet which requires dynamic import in Next.js (no SSR).
// Consumers in Next.js should use: dynamic(() => import('@pandyclaw/visuals').then(m => m.MapVisual), { ssr: false })
// For non-Next.js React apps, direct import works fine.
import MapVisual from "./MapVisual";

export default function VisualRenderer({
  visual,
  interactive = false,
  className,
}: VisualRendererProps) {
  const { type, config } = visual;

  return (
    <div className={`w-full h-full flex items-center justify-center bg-zinc-950/80 p-3 ${className || ""}`}>
      {type === "map" && <MapVisual config={config as MapConfig} interactive={interactive} />}
      {type === "chart" && <ChartVisual config={config as ChartConfig} interactive={interactive} />}
      {type === "infographic" && <InfographicVisual config={config as InfographicConfig} interactive={interactive} />}
      {type === "stat" && <StatVisual config={config as StatConfig} interactive={interactive} />}
    </div>
  );
}
