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
  title: "MCPGuard — MCP Server Security Scanner",
  description:
    "Scan your Model Context Protocol servers for security vulnerabilities. Check authentication, TLS, rate limiting, input validation, and more.",
  keywords: ["MCP", "Model Context Protocol", "security", "scanner", "vulnerability"],
};

function Nav() {
  return (
    <nav className="sticky top-0 z-50 border-b border-gray-800 bg-gray-950/80 backdrop-blur-md">
      <div className="mx-auto flex h-14 max-w-6xl items-center justify-between px-4 sm:px-6">
        <Link href="/" className="text-lg font-bold text-white">
          <span className="text-emerald-400">MCP</span>Guard
        </Link>
        <div className="flex items-center gap-6 text-sm text-gray-400">
          <Link href="/scan" className="transition hover:text-white">
            Scan
          </Link>
          <Link href="/dashboard" className="transition hover:text-white">
            Dashboard
          </Link>
          <Link href="/learn" className="transition hover:text-white">
            Learn
          </Link>
        </div>
      </div>
    </nav>
  );
}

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
      <body className="min-h-full flex flex-col bg-gray-950 text-white">
        <Nav />
        <main className="flex-1">{children}</main>
      </body>
    </html>
  );
}
