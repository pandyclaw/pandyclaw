import type { Metadata } from "next";
import { Geist, Geist_Mono } from "next/font/google";
import Link from "next/link";
import "./globals.css";

const geistSans = Geist({
  variable: "--font-geist-sans",
  subsets: ["latin"],
});

const geistMono = Geist_Mono({
  variable: "--font-geist-mono",
  subsets: ["latin"],
});

export const metadata: Metadata = {
  title: "ContextKit — Optimized Context for AI Coding",
  description:
    "Pack your codebase, docs, and architecture into optimized context windows for AI coding assistants.",
};

const navLinks = [
  { href: "/playground", label: "Playground" },
  { href: "/docs", label: "Docs" },
  { href: "/templates", label: "Templates" },
];

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html
      lang="en"
      className={`${geistSans.variable} ${geistMono.variable} h-full antialiased`}
    >
      <body className="min-h-full flex flex-col bg-[#0a0a0b] text-zinc-100">
        <nav className="sticky top-0 z-50 border-b border-zinc-800/60 bg-[#0a0a0b]/80 backdrop-blur-md">
          <div className="flex items-center justify-between max-w-6xl mx-auto px-6 py-4">
            <Link
              href="/"
              className="text-xl font-bold tracking-tight font-mono hover:text-emerald-400 transition-colors"
            >
              ContextKit
            </Link>
            <div className="flex items-center gap-6 text-sm text-zinc-400">
              {navLinks.map((link) => (
                <Link
                  key={link.href}
                  href={link.href}
                  className="hover:text-zinc-100 transition-colors"
                >
                  {link.label}
                </Link>
              ))}
              <a
                href="https://github.com/contextkit/contextkit"
                target="_blank"
                rel="noopener noreferrer"
                className="hover:text-zinc-100 transition-colors"
              >
                GitHub
              </a>
            </div>
          </div>
        </nav>
        <main className="flex-1">{children}</main>
        <footer className="border-t border-zinc-800/60 py-8 text-center text-sm text-zinc-500">
          <div className="max-w-6xl mx-auto px-6">
            ContextKit &mdash; Open source context optimization for AI coding
            assistants.
          </div>
        </footer>
      </body>
    </html>
  );
}
