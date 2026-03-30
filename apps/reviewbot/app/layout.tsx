import type { Metadata, Viewport } from "next";
import { Geist, Geist_Mono } from "next/font/google";
import Link from "next/link";
import { AuthProvider } from "../lib/auth";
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
  title: "ReviewBot — AI Review Response for Local Businesses",
  description:
    "AI responds to your Google & Yelp reviews in your brand voice. 24/7. Never miss a review again.",
  openGraph: {
    title: "ReviewBot — AI Review Response for Local Businesses",
    description:
      "AI responds to your Google & Yelp reviews in your brand voice. 24/7. Never miss a review again.",
    type: "website",
    url: "https://reviewbot.pandyclaw.com",
  },
  twitter: {
    card: "summary_large_image",
    title: "ReviewBot — AI Review Response for Local Businesses",
    description:
      "AI responds to your Google & Yelp reviews in your brand voice. 24/7. Never miss a review again.",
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
      className={`${geistSans.variable} ${geistMono.variable} h-full antialiased dark`}
    >
      <body className="min-h-full flex flex-col bg-zinc-950 text-white">
        <IOSFixesProvider><AuthProvider>
        <header className="border-b border-zinc-800/50">
          <div className="max-w-6xl mx-auto px-8 py-3 flex items-center justify-end">
            <UserAuthButton />
          </div>
        </header>
        <main className="flex-1">{children}</main>
        <footer className="border-t border-zinc-800 py-6">
          <div className="max-w-3xl mx-auto px-6 flex items-center justify-between text-sm text-zinc-500">
            <span>&copy; {new Date().getFullYear()} PandyClaw. All rights reserved.</span>
            <div className="flex gap-4">
              <Link href="/privacy" className="hover:text-zinc-300 transition-colors">
                Privacy Policy
              </Link>
              <Link href="/terms" className="hover:text-zinc-300 transition-colors">
                Terms of Service
              </Link>
            </div>
          </div>
        </footer>
        </AuthProvider></IOSFixesProvider>
      </body>
    </html>
  );
}
