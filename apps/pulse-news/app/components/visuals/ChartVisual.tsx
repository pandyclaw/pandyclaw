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
import type { ChartConfig } from "@/app/lib/data";

interface Props {
  config: ChartConfig;
  interactive?: boolean;
}

export default function ChartVisual({ config, interactive = false }: Props) {
  const { chartType, data, xLabel, yLabel, accentColor = "#3b82f6" } = config;
  const height = interactive ? 280 : 200;

  const tooltipStyle = {
    backgroundColor: "#18181b",
    border: "1px solid #3f3f46",
    borderRadius: "8px",
    fontSize: "12px",
    color: "#e4e4e7",
  };

  if (chartType === "donut") {
    return (
      <div className="w-full flex flex-col items-center" style={{ height }}>
        <ResponsiveContainer width="100%" height="100%">
          <PieChart>
            <Pie
              data={data}
              dataKey="value"
              nameKey="label"
              cx="50%"
              cy="50%"
              innerRadius={interactive ? 55 : 40}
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
      <div className="w-full" style={{ height }}>
        <ResponsiveContainer width="100%" height="100%">
          <BarChart data={data} margin={{ top: 8, right: 8, bottom: 20, left: 0 }}>
            <XAxis
              dataKey="label"
              tick={{ fill: "#a1a1aa", fontSize: 10 }}
              axisLine={{ stroke: "#3f3f46" }}
              tickLine={false}
              label={xLabel ? { value: xLabel, position: "bottom", fill: "#71717a", fontSize: 10, offset: 4 } : undefined}
            />
            <YAxis
              tick={{ fill: "#a1a1aa", fontSize: 10 }}
              axisLine={false}
              tickLine={false}
              width={36}
              label={yLabel ? { value: yLabel, angle: -90, position: "insideLeft", fill: "#71717a", fontSize: 10, offset: 10 } : undefined}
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
    <div className="w-full" style={{ height }}>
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
            tick={{ fill: "#a1a1aa", fontSize: 10 }}
            axisLine={{ stroke: "#3f3f46" }}
            tickLine={false}
            label={xLabel ? { value: xLabel, position: "bottom", fill: "#71717a", fontSize: 10, offset: 4 } : undefined}
          />
          <YAxis
            tick={{ fill: "#a1a1aa", fontSize: 10 }}
            axisLine={false}
            tickLine={false}
            width={40}
            domain={["dataMin - 200", "dataMax + 100"]}
            label={yLabel ? { value: yLabel, angle: -90, position: "insideLeft", fill: "#71717a", fontSize: 10, offset: 10 } : undefined}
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
