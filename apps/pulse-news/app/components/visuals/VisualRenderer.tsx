"use client";

import dynamic from "next/dynamic";
import type { Visual, ChartConfig, InfographicConfig, StatConfig, MapConfig } from "@/app/lib/data";

const MapVisual = dynamic(() => import("./MapVisual"), { ssr: false });
import ChartVisual from "./ChartVisual";
import InfographicVisual from "./InfographicVisual";
import StatVisual from "./StatVisual";

interface Props {
  visual: Visual;
  interactive?: boolean;
}

export default function VisualRenderer({ visual, interactive = false }: Props) {
  const { type, config } = visual;

  return (
    <div className="w-full h-full flex items-center justify-center bg-zinc-950/80 p-3">
      {type === "map" && <MapVisual config={config as MapConfig} interactive={interactive} />}
      {type === "chart" && <ChartVisual config={config as ChartConfig} interactive={interactive} />}
      {type === "infographic" && <InfographicVisual config={config as InfographicConfig} interactive={interactive} />}
      {type === "stat" && <StatVisual config={config as StatConfig} interactive={interactive} />}
    </div>
  );
}
