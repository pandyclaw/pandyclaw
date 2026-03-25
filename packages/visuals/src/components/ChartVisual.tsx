"use client";

import {
  BarChart,
  Bar,
  AreaChart,
  Area,
  XAxis,
  YAxis,
  Tooltip,
  ResponsiveContainer,
  Cell,
  PieChart,
  Pie,
} from "recharts";
import type { ChartConfig, VisualComponentProps } from "../types";
import { DARK_THEME } from "../utils/colors";

export default function ChartVisual({
  config,
  interactive = false,
  className,
}: VisualComponentProps<ChartConfig>) {
  const { chartType, data, xLabel, yLabel, accentColor = "#3b82f6" } = config;
  const height = interactive ? 280 : 200;

  const tooltipStyle = DARK_THEME.tooltip;
  const axisTickStyle = DARK_THEME.axis.tick;
  const axisLineStyle = DARK_THEME.axis.line;
  const axisLabelFill = DARK_THEME.axis.label.fill;
  const axisLabelFontSize = DARK_THEME.axis.label.fontSize;

  if (chartType === "donut" || chartType === "pie") {
    const isDonut = chartType === "donut";
    return (
      <div className={`w-full flex flex-col items-center ${className || ""}`} style={{ height }}>
        <ResponsiveContainer width="100%" height="100%">
          <PieChart>
            <Pie
              data={data}
              dataKey="value"
              nameKey="label"
              cx="50%"
              cy="50%"
              innerRadius={isDonut ? (interactive ? 55 : 40) : 0}
              outerRadius={interactive ? 90 : 70}
              paddingAngle={2}
              stroke="none"
            >
              {data.map((entry, i) => (
                <Cell key={i} fill={entry.color || accentColor} />
              ))}
            </Pie>
            <Tooltip contentStyle={tooltipStyle} />
          </PieChart>
        </ResponsiveContainer>
        <div className="flex flex-wrap justify-center gap-x-3 gap-y-1 mt-1">
          {data.map((entry, i) => (
            <div key={i} className="flex items-center gap-1.5 text-[10px] text-zinc-400">
              <div
                className="w-2 h-2 rounded-full shrink-0"
                style={{ backgroundColor: entry.color || accentColor }}
              />
              {entry.label}
            </div>
          ))}
        </div>
      </div>
    );
  }

  if (chartType === "bar") {
    return (
      <div className={`w-full ${className || ""}`} style={{ height }}>
        <ResponsiveContainer width="100%" height="100%">
          <BarChart data={data} margin={{ top: 8, right: 8, bottom: 20, left: 0 }}>
            <XAxis
              dataKey="label"
              tick={axisTickStyle}
              axisLine={axisLineStyle}
              tickLine={false}
              label={xLabel ? { value: xLabel, position: "bottom", fill: axisLabelFill, fontSize: axisLabelFontSize, offset: 4 } : undefined}
            />
            <YAxis
              tick={axisTickStyle}
              axisLine={false}
              tickLine={false}
              width={36}
              label={yLabel ? { value: yLabel, angle: -90, position: "insideLeft", fill: axisLabelFill, fontSize: axisLabelFontSize, offset: 10 } : undefined}
            />
            <Tooltip contentStyle={tooltipStyle} cursor={{ fill: "rgba(255,255,255,0.03)" }} />
            <Bar dataKey="value" radius={[4, 4, 0, 0]}>
              {data.map((entry, i) => (
                <Cell key={i} fill={entry.color || accentColor} />
              ))}
            </Bar>
          </BarChart>
        </ResponsiveContainer>
      </div>
    );
  }

  // line or area
  return (
    <div className={`w-full ${className || ""}`} style={{ height }}>
      <ResponsiveContainer width="100%" height="100%">
        <AreaChart data={data} margin={{ top: 8, right: 8, bottom: 20, left: 0 }}>
          <defs>
            <linearGradient id={`grad-${accentColor}`} x1="0" y1="0" x2="0" y2="1">
              <stop offset="0%" stopColor={accentColor} stopOpacity={0.3} />
              <stop offset="95%" stopColor={accentColor} stopOpacity={0} />
            </linearGradient>
          </defs>
          <XAxis
            dataKey="label"
            tick={axisTickStyle}
            axisLine={axisLineStyle}
            tickLine={false}
            label={xLabel ? { value: xLabel, position: "bottom", fill: axisLabelFill, fontSize: axisLabelFontSize, offset: 4 } : undefined}
          />
          <YAxis
            tick={axisTickStyle}
            axisLine={false}
            tickLine={false}
            width={40}
            domain={["dataMin - 200", "dataMax + 100"]}
            label={yLabel ? { value: yLabel, angle: -90, position: "insideLeft", fill: axisLabelFill, fontSize: axisLabelFontSize, offset: 10 } : undefined}
          />
          <Tooltip contentStyle={tooltipStyle} />
          <Area
            type="monotone"
            dataKey="value"
            stroke={accentColor}
            strokeWidth={2}
            fill={`url(#grad-${accentColor})`}
          />
        </AreaChart>
      </ResponsiveContainer>
    </div>
  );
}
