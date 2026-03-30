import type { Metadata, Viewport } from "next";
import { Geist, Geist_Mono } from "next/font/google";
import Link from "next/link";
import { Providers } from "./providers";
import { UserAuthButton } from "./components/user-auth-button";
import { IOSFixesProvider } from '../hooks/IOSFixesProvider';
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
  openGraph: {
    title: "ContextKit — Optimized Context for AI Coding",
    description:
      "Pack your codebase, docs, and architecture into optimized context windows for AI coding assistants.",
    type: "website",
    url: "https://contextkit.pandyclaw.com",
  },
  twitter: {
    card: "summary_large_image",
    title: "ContextKit — Optimized Context for AI Coding",
    description:
      "Pack your codebase, docs, and architecture into optimized context windows for AI coding assistants.",
  },
};

export const viewport: Viewport = {
  width: 'device-width',
  initialScale: 1,
  viewportFit: 'cover',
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
        <IOSFixesProvider>
        <Providers>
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
              <UserAuthButton />
            </div>
          </div>
        </nav>
        <main className="flex-1">{children}</main>
        <footer className="border-t border-zinc-800/60 py-8 text-center text-sm text-zinc-500">
          <div className="max-w-6xl mx-auto px-6 space-y-3">
            <div className="flex items-center justify-center gap-4">
              <Link
                href="/privacy"
                className="hover:text-emerald-400 transition-colors"
              >
                Privacy
              </Link>
              <span className="text-zinc-700">&middot;</span>
              <Link
                href="/terms"
                className="hover:text-emerald-400 transition-colors"
              >
                Terms
              </Link>
            </div>
            <p>
              ContextKit &mdash; Open source context optimization for AI coding
              assistants.
            </p>
            <p className="text-zinc-600">
              &copy; {new Date().getFullYear()} PandyClaw. All rights reserved.
            </p>
          </div>
        </footer>
        </Providers>
        </IOSFixesProvider>
      </body>
    </html>
  );
}
