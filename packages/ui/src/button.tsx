import { type ButtonHTMLAttributes } from "react";

interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: "primary" | "secondary" | "ghost";
  size?: "sm" | "md" | "lg";
}

export function Button({ variant = "primary", size = "md", className = "", children, ...props }: ButtonProps) {
  const base = "inline-flex items-center justify-center font-semibold transition rounded-full";
  const variants = {
    primary: "bg-emerald-500 text-black hover:bg-emerald-400",
    secondary: "border border-zinc-700 text-zinc-300 hover:bg-zinc-800",
    ghost: "text-zinc-400 hover:text-white",
  };
  const sizes = { sm: "px-3 py-1.5 text-xs", md: "px-5 py-2 text-sm", lg: "px-6 py-3 text-base" };
  return <button className={`${base} ${variants[variant]} ${sizes[size]} ${className}`} {...props}>{children}</button>;
}
