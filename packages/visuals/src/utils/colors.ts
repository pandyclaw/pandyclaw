/** Category color palettes for visuals */

export const PALETTE = {
  emerald: { primary: "#10b981", light: "#34d399", bg: "rgba(16,185,129,0.15)" },
  purple: { primary: "#a855f7", light: "#c084fc", bg: "rgba(168,85,247,0.15)" },
  blue: { primary: "#3b82f6", light: "#60a5fa", bg: "rgba(59,130,246,0.15)" },
  amber: { primary: "#f59e0b", light: "#fbbf24", bg: "rgba(245,158,11,0.15)" },
  rose: { primary: "#f43f5e", light: "#fb7185", bg: "rgba(244,63,94,0.15)" },
  teal: { primary: "#14b8a6", light: "#2dd4bf", bg: "rgba(20,184,166,0.15)" },
  orange: { primary: "#f97316", light: "#fb923c", bg: "rgba(249,115,22,0.15)" },
  yellow: { primary: "#eab308", light: "#facc15", bg: "rgba(234,179,8,0.15)" },
  red: { primary: "#ef4444", light: "#f87171", bg: "rgba(239,68,68,0.15)" },
  cyan: { primary: "#06b6d4", light: "#22d3ee", bg: "rgba(6,182,212,0.15)" },
} as const;

export type PaletteKey = keyof typeof PALETTE;

/** Sequential color scale for multi-series data */
export function sequentialColors(base: string, count: number): string[] {
  const colors: string[] = [];
  for (let i = 0; i < count; i++) {
    const opacity = 1 - (i / count) * 0.6;
    colors.push(`${base}${Math.round(opacity * 255).toString(16).padStart(2, "0")}`);
  }
  return colors;
}

/** Dark-theme chart styling constants */
export const DARK_THEME = {
  tooltip: {
    backgroundColor: "#18181b",
    border: "1px solid #3f3f46",
    borderRadius: "8px",
    fontSize: "12px",
    color: "#e4e4e7",
  },
  axis: {
    tick: { fill: "#a1a1aa", fontSize: 10 },
    line: { stroke: "#3f3f46" },
    label: { fill: "#71717a", fontSize: 10 },
  },
  grid: { stroke: "#3f3f46" },
  background: "#09090b",
} as const;
