interface BadgeProps {
  children: React.ReactNode;
  color?: "green" | "red" | "yellow" | "blue" | "zinc";
  className?: string;
}

const colors = {
  green: "bg-green-500/15 text-green-400",
  red: "bg-red-500/15 text-red-400",
  yellow: "bg-yellow-500/15 text-yellow-400",
  blue: "bg-blue-500/15 text-blue-400",
  zinc: "bg-zinc-700 text-zinc-300",
};

export function Badge({ children, color = "zinc", className = "" }: BadgeProps) {
  return <span className={`text-xs px-2 py-0.5 rounded-full font-medium ${colors[color]} ${className}`}>{children}</span>;
}
