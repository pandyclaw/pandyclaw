// --- Map ---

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

// --- Chart ---

export interface ChartDataPoint {
  label: string;
  value: number;
  color?: string;
}

export interface ChartConfig {
  chartType: "line" | "bar" | "donut" | "area" | "pie";
  data: ChartDataPoint[];
  xLabel?: string;
  yLabel?: string;
  accentColor?: string;
}

// --- Infographic ---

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

// --- Stat ---

export interface StatConfig {
  bigNumber: string;
  label: string;
  sublabel?: string;
  trend: "up" | "down" | "neutral";
  comparison?: string;
  accentColor?: string;
}

// --- Union ---

export type VisualConfig = MapConfig | ChartConfig | InfographicConfig | StatConfig;

export interface VisualData {
  type: "map" | "chart" | "infographic" | "stat";
  config: VisualConfig;
}

// --- Component props ---

export interface VisualComponentProps<T = VisualConfig> {
  config: T;
  interactive?: boolean;
  className?: string;
}

export interface VisualRendererProps {
  visual: VisualData;
  interactive?: boolean;
  className?: string;
}
