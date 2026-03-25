// Components
export { default as ChartVisual } from "./components/ChartVisual";
export { default as MapVisual } from "./components/MapVisual";
export { default as InfographicVisual } from "./components/InfographicVisual";
export { default as StatVisual } from "./components/StatVisual";
export { default as VisualRenderer } from "./components/VisualRenderer";

// Types
export type {
  MapMarker,
  MapLine,
  MapConfig,
  ChartDataPoint,
  ChartConfig,
  InfographicItem,
  InfographicConfig,
  StatConfig,
  VisualConfig,
  VisualData,
  VisualComponentProps,
  VisualRendererProps,
} from "./types";

// Utilities
export { PALETTE, DARK_THEME, sequentialColors } from "./utils/colors";
export type { PaletteKey } from "./utils/colors";
export { exportImage, downloadImage } from "./utils/exportImage";
export type { ExportOptions } from "./utils/exportImage";
