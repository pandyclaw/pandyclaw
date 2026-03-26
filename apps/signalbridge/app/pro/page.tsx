"use client";

import { useState } from "react";
import { useAuth } from "@/lib/auth";

const MONTHLY_PRICE_ID = "price_1TF9F9Q65dbCdrcunyVjru2G";
const ANNUAL_PRICE_ID = "price_1TF9F9Q65dbCdrcur8GzfFK3";

export default function ProPage() {
  const { user, isPro, signInWithApple } = useAuth();
  const [billing, setBilling] = useState<"monthly" | "annual">("annual");
  const [loading, setLoading] = useState(false);

  const handleCheckout = async () => {
    if (!user) {
      await signInWithApple();
      return;
    }
    setLoading(true);
    const res = await fetch("/api/checkout", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        priceId: billing === "monthly" ? MONTHLY_PRICE_ID : ANNUAL_PRICE_ID,
        userId: user.id,
        userEmail: user.email,
      }),
    });
    const { url } = await res.json();
    if (url) window.location.href = url;
    setLoading(false);
  };

  if (isPro) {
    return (
      <div className="min-h-screen bg-zinc-950 flex items-center justify-center">
        <div className="text-center">
          <div className="text-5xl mb-4">🎉</div>
          <h1 className="text-2xl font-bold text-white mb-2">You&apos;re already Pro!</h1>
          <p className="text-zinc-400">You have access to all premium features.</p>
          <a href="/" className="mt-6 inline-block text-emerald-400 hover:underline">← Back to app</a>
        </div>
      </div>
    );
  }

  return (
    <div className="min-h-screen bg-zinc-950 text-white">
      <div className="max-w-lg mx-auto px-4 py-16">
        <h1 className="text-3xl font-bold text-center mb-2">Upgrade to SignalBridge Pro</h1>
        <p className="text-zinc-400 text-center mb-8">Unlock all premium features</p>

        <div className="flex justify-center gap-2 mb-8">
          <button
            onClick={() => setBilling("monthly")}
            className={`px-4 py-2 rounded-full text-sm font-medium ${
              billing === "monthly" ? "bg-emerald-600 text-white" : "bg-zinc-800 text-zinc-400"
            }`}
          >
            Monthly
          </button>
          <button
            onClick={() => setBilling("annual")}
            className={`px-4 py-2 rounded-full text-sm font-medium ${
              billing === "annual" ? "bg-emerald-600 text-white" : "bg-zinc-800 text-zinc-400"
            }`}
          >
            Annual <span className="text-emerald-300 text-xs ml-1">Save 33%+</span>
          </button>
        </div>

        <div className="bg-zinc-900 border border-zinc-800 rounded-2xl p-8 text-center mb-6">
          <div className="text-4xl font-bold mb-1">
            ${billing === "monthly" ? "14.99" : "99.99"}
          </div>
          <div className="text-zinc-400 text-sm">
            {billing === "monthly" ? "per month" : "per year"}
          </div>
        </div>

        <button
          onClick={handleCheckout}
          disabled={loading}
          className="w-full py-3 rounded-xl bg-emerald-600 hover:bg-emerald-500 font-semibold text-lg transition disabled:opacity-50"
        >
          {loading ? "Loading..." : user ? "Subscribe Now" : "Sign In to Subscribe"}
        </button>

        <p className="text-zinc-500 text-xs text-center mt-4">
          Cancel anytime. Powered by Stripe. Your subscription will auto-renew.
        </p>
      </div>
    </div>
  );
}
