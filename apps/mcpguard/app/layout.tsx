import type { Metadata, Viewport } from "next";
import { Geist, Geist_Mono } from "next/font/google";
import Link from "next/link";
import { AuthProvider } from "@/lib/auth";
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
  title: "MCPGuard — MCP Server Security Scanner",
  description:
    "Scan your Model Context Protocol servers for security vulnerabilities. Check authentication, TLS, rate limiting, input validation, and more.",
  keywords: ["MCP", "Model Context Protocol", "security", "scanner", "vulnerability"],
  openGraph: {
    title: "MCPGuard — MCP Server Security Scanner",
    description:
      "Scan your Model Context Protocol servers for security vulnerabilities. Check authentication, TLS, rate limiting, input validation, and more.",
    type: "website",
    url: "https://mcpguard.pandyclaw.com",
  },
  twitter: {
    card: "summary_large_image",
    title: "MCPGuard — MCP Server Security Scanner",
    description:
      "Scan your Model Context Protocol servers for security vulnerabilities. Check authentication, TLS, rate limiting, input validation, and more.",
  },
};

export const viewport: Viewport = {
  width: 'device-width',
  initialScale: 1,
  viewportFit: 'cover',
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
          <UserAuthButton />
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
        <IOSFixesProvider><AuthProvider>
        <Nav />
        <main className="flex-1">{children}</main>
        <footer className="border-t border-gray-800 py-6">
          <div className="mx-auto flex max-w-6xl items-center justify-between px-4 text-sm text-gray-500 sm:px-6">
            <span>&copy; 2026 PandyClaw. All rights reserved.</span>
            <div className="flex items-center gap-4">
              <Link href="/privacy" className="transition hover:text-emerald-400">
                Privacy
              </Link>
              <Link href="/terms" className="transition hover:text-emerald-400">
                Terms
              </Link>
            </div>
          </div>
        </footer>
        </AuthProvider></IOSFixesProvider>
      </body>
    </html>
  );
}
