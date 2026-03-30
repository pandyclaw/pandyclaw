import type { Metadata, Viewport } from "next";
import { Geist, Geist_Mono } from "next/font/google";
import Link from "next/link";
import { Providers } from "./providers";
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
  title: "Pulse — Your Daily Intelligence",
  description:
    "Your morning is 5 minutes. Make them count. Swipe through the news that matters, powered by AI.",
  openGraph: {
    title: "Pulse — Your Daily Intelligence",
    description:
      "Your morning is 5 minutes. Make them count. Swipe through the news that matters, powered by AI.",
    type: "website",
    url: "https://pulse.pandyclaw.com",
  },
  twitter: {
    card: "summary_large_image",
    title: "Pulse — Your Daily Intelligence",
    description:
      "Your morning is 5 minutes. Make them count. Swipe through the news that matters, powered by AI.",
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
        <IOSFixesProvider><Providers>
        <main className="flex-1">{children}</main>
        <footer className="border-t border-zinc-800 py-6">
          <div className="max-w-5xl mx-auto px-4 flex flex-col sm:flex-row items-center justify-between gap-4 text-sm text-zinc-500">
            <p>&copy; {new Date().getFullYear()} PandyClaw. All rights reserved.</p>
            <div className="flex gap-6">
              <Link href="/privacy" className="hover:text-emerald-400 transition-colors">
                Privacy Policy
              </Link>
              <Link href="/terms" className="hover:text-emerald-400 transition-colors">
                Terms of Service
              </Link>
            </div>
          </div>
        </footer>
        </Providers></IOSFixesProvider>
      </body>
    </html>
  );
}
