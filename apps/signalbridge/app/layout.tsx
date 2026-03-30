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
  title: "SignalBridge — Prediction Markets Meet Stock Analysis",
  description:
    "Fuse real-time prediction market data with quantitative stock signals. Surface high-conviction trade ideas before the crowd.",
  openGraph: {
    title: "SignalBridge — Prediction Markets Meet Stock Analysis",
    description:
      "Fuse real-time prediction market data with quantitative stock signals. Surface high-conviction trade ideas before the crowd.",
    type: "website",
    url: "https://signalbridge.pandyclaw.com",
  },
  twitter: {
    card: "summary_large_image",
    title: "SignalBridge — Prediction Markets Meet Stock Analysis",
    description:
      "Fuse real-time prediction market data with quantitative stock signals. Surface high-conviction trade ideas before the crowd.",
  },
};

export const viewport: Viewport = {
  width: 'device-width',
  initialScale: 1,
  viewportFit: 'cover',
};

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
      <body className="min-h-full flex flex-col bg-zinc-950 text-white">
        <IOSFixesProvider>
        <AuthProvider>
          <header className="border-b border-zinc-800">
            <nav className="max-w-7xl mx-auto px-6 flex items-center justify-between h-14">
              <Link
                href="/"
                className="text-lg font-bold tracking-tight"
              >
                <span className="text-emerald-400">Signal</span>Bridge
              </Link>
              <UserAuthButton />
            </nav>
          </header>

          <main className="flex-1">{children}</main>

          <footer className="border-t border-zinc-800 py-6">
          <div className="max-w-7xl mx-auto px-6 flex flex-col sm:flex-row items-center justify-between gap-4 text-sm text-zinc-500">
            <div className="flex items-center gap-4">
              <Link
                href="/privacy"
                className="hover:text-zinc-300 transition-colors"
              >
                Privacy Policy
              </Link>
              <Link
                href="/terms"
                className="hover:text-zinc-300 transition-colors"
              >
                Terms of Service
              </Link>
            </div>
            <p>&copy; {new Date().getFullYear()} PandyClaw. All rights reserved.</p>
          </div>
          <div className="max-w-7xl mx-auto px-6 mt-3">
            <p className="text-xs text-zinc-600 text-center">
              SignalBridge is for informational purposes only. Not investment
              advice. Not a registered broker-dealer or investment advisor. Use
              at your own risk.
            </p>
          </div>
        </footer>
        </AuthProvider>
        </IOSFixesProvider>
      </body>
    </html>
  );
}
