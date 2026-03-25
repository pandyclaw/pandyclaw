"use client";

import { useState } from "react";

type Tone = "professional" | "friendly" | "casual" | "empathetic";

export default function SettingsPage() {
  const [tone, setTone] = useState<Tone>("professional");
  const [toneIntensity, setToneIntensity] = useState(70);
  const [customPhrases, setCustomPhrases] = useState("Thanks for dining with us\nWe appreciate your feedback\nCome back soon");
  const [doNotSay, setDoNotSay] = useState("sorry for the inconvenience\nwe apologize for any\nplease accept our");
  const [autoRespondPositive, setAutoRespondPositive] = useState(true);
  const [autoRespondNeutral, setAutoRespondNeutral] = useState(true);
  const [autoRespondNegative, setAutoRespondNegative] = useState(false);
  const [responseDelay, setResponseDelay] = useState(15);
  const [emailNotifications, setEmailNotifications] = useState(true);
  const [negativeAlerts, setNegativeAlerts] = useState(true);
  const [weeklyDigest, setWeeklyDigest] = useState(true);
  const [saved, setSaved] = useState(false);

  function handleSave() {
    setSaved(true);
    setTimeout(() => setSaved(false), 2000);
  }

  function Toggle({ enabled, onChange }: { enabled: boolean; onChange: (v: boolean) => void }) {
    return (
      <button
        onClick={() => onChange(!enabled)}
        className={`relative inline-flex h-6 w-11 items-center rounded-full transition ${
          enabled ? "bg-emerald-500" : "bg-zinc-700"
        }`}
      >
        <span
          className={`inline-block h-4 w-4 rounded-full bg-white transition ${
            enabled ? "translate-x-6" : "translate-x-1"
          }`}
        />
      </button>
    );
  }

  return (
    <div className="min-h-screen bg-zinc-950 text-white">
      {/* Nav */}
      <nav className="flex items-center justify-between px-8 py-6 max-w-6xl mx-auto">
        <a href="/" className="text-xl font-bold tracking-tight hover:text-emerald-400 transition">
          ReviewBot
        </a>
        <div className="flex items-center gap-4">
          <a href="/dashboard" className="text-sm text-zinc-400 hover:text-white transition">
            Dashboard
          </a>
          <a href="/demo" className="text-sm text-zinc-400 hover:text-white transition">
            Demo
          </a>
          <span className="rounded-full bg-emerald-500/10 px-3 py-1.5 text-xs font-semibold text-emerald-400">
            Pro Plan
          </span>
        </div>
      </nav>

      <div className="max-w-3xl mx-auto px-6 pb-16">
        <div className="mb-8">
          <h1 className="text-3xl font-bold">Settings</h1>
          <p className="mt-1 text-zinc-400">Configure how ReviewBot responds to your reviews.</p>
        </div>

        {/* Brand Voice */}
        <section className="rounded-2xl border border-zinc-800 bg-zinc-900 p-6 mb-6">
          <h2 className="text-lg font-semibold mb-1">Brand Voice</h2>
          <p className="text-sm text-zinc-500 mb-6">Define how your responses should sound.</p>

          <div className="space-y-6">
            {/* Default tone */}
            <div>
              <label className="block text-sm font-medium text-zinc-300 mb-3">Default Tone</label>
              <div className="flex flex-wrap gap-2">
                {(["professional", "friendly", "casual", "empathetic"] as const).map((t) => (
                  <button
                    key={t}
                    onClick={() => setTone(t)}
                    className={`rounded-full px-4 py-2 text-sm font-medium transition ${
                      tone === t
                        ? "bg-emerald-500 text-black"
                        : "border border-zinc-700 text-zinc-400 hover:border-zinc-500"
                    }`}
                  >
                    {t.charAt(0).toUpperCase() + t.slice(1)}
                  </button>
                ))}
              </div>
            </div>

            {/* Tone intensity */}
            <div>
              <label className="block text-sm font-medium text-zinc-300 mb-2">
                Tone Intensity — <span className="text-emerald-400">{toneIntensity}%</span>
              </label>
              <p className="text-xs text-zinc-500 mb-3">
                Lower = more neutral/generic. Higher = more personality and brand voice.
              </p>
              <input
                type="range"
                min={0}
                max={100}
                value={toneIntensity}
                onChange={(e) => setToneIntensity(Number(e.target.value))}
                className="w-full accent-emerald-500"
              />
              <div className="flex justify-between text-xs text-zinc-600 mt-1">
                <span>Generic</span>
                <span>On-brand</span>
              </div>
            </div>

            {/* Custom phrases */}
            <div>
              <label className="block text-sm font-medium text-zinc-300 mb-2">
                Preferred Phrases <span className="text-zinc-500">(one per line)</span>
              </label>
              <textarea
                value={customPhrases}
                onChange={(e) => setCustomPhrases(e.target.value)}
                rows={3}
                className="w-full rounded-xl border border-zinc-700 bg-zinc-800 px-4 py-3 text-sm text-white placeholder:text-zinc-500 focus:border-emerald-500 focus:outline-none focus:ring-1 focus:ring-emerald-500 resize-none"
              />
            </div>

            {/* Do not say */}
            <div>
              <label className="block text-sm font-medium text-zinc-300 mb-2">
                Do Not Say <span className="text-zinc-500">(phrases to avoid, one per line)</span>
              </label>
              <textarea
                value={doNotSay}
                onChange={(e) => setDoNotSay(e.target.value)}
                rows={3}
                className="w-full rounded-xl border border-zinc-700 bg-zinc-800 px-4 py-3 text-sm text-white placeholder:text-zinc-500 focus:border-emerald-500 focus:outline-none focus:ring-1 focus:ring-emerald-500 resize-none"
              />
            </div>
          </div>
        </section>

        {/* Auto-Response Rules */}
        <section className="rounded-2xl border border-zinc-800 bg-zinc-900 p-6 mb-6">
          <h2 className="text-lg font-semibold mb-1">Auto-Response Rules</h2>
          <p className="text-sm text-zinc-500 mb-6">Control which reviews get auto-responded to.</p>

          <div className="space-y-5">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-zinc-300">Positive Reviews (4-5 stars)</p>
                <p className="text-xs text-zinc-500">Auto-send AI responses to positive reviews</p>
              </div>
              <Toggle enabled={autoRespondPositive} onChange={setAutoRespondPositive} />
            </div>

            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-zinc-300">Neutral Reviews (3 stars)</p>
                <p className="text-xs text-zinc-500">Auto-send AI responses to neutral reviews</p>
              </div>
              <Toggle enabled={autoRespondNeutral} onChange={setAutoRespondNeutral} />
            </div>

            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-zinc-300">Negative Reviews (1-2 stars)</p>
                <p className="text-xs text-zinc-500">Recommended: Review manually before sending</p>
              </div>
              <Toggle enabled={autoRespondNegative} onChange={setAutoRespondNegative} />
            </div>

            <div className="border-t border-zinc-800 pt-5">
              <label className="block text-sm font-medium text-zinc-300 mb-2">
                Response Delay — <span className="text-emerald-400">{responseDelay} minutes</span>
              </label>
              <p className="text-xs text-zinc-500 mb-3">
                Wait time before sending auto-responses. Longer delays feel more natural.
              </p>
              <input
                type="range"
                min={0}
                max={120}
                step={5}
                value={responseDelay}
                onChange={(e) => setResponseDelay(Number(e.target.value))}
                className="w-full accent-emerald-500"
              />
              <div className="flex justify-between text-xs text-zinc-600 mt-1">
                <span>Instant</span>
                <span>2 hours</span>
              </div>
            </div>
          </div>
        </section>

        {/* Notifications */}
        <section className="rounded-2xl border border-zinc-800 bg-zinc-900 p-6 mb-6">
          <h2 className="text-lg font-semibold mb-1">Notifications</h2>
          <p className="text-sm text-zinc-500 mb-6">Stay informed about your reviews.</p>

          <div className="space-y-5">
            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-zinc-300">Email Notifications</p>
                <p className="text-xs text-zinc-500">Get notified for every new review</p>
              </div>
              <Toggle enabled={emailNotifications} onChange={setEmailNotifications} />
            </div>

            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-zinc-300">Negative Review Alerts</p>
                <p className="text-xs text-zinc-500">Instant alert for 1-2 star reviews</p>
              </div>
              <Toggle enabled={negativeAlerts} onChange={setNegativeAlerts} />
            </div>

            <div className="flex items-center justify-between">
              <div>
                <p className="text-sm font-medium text-zinc-300">Weekly Digest</p>
                <p className="text-xs text-zinc-500">Summary of reviews and AI performance</p>
              </div>
              <Toggle enabled={weeklyDigest} onChange={setWeeklyDigest} />
            </div>
          </div>
        </section>

        {/* Save */}
        <div className="flex items-center justify-between">
          <p className="text-xs text-zinc-600">
            Settings are saved to your ReviewBot account.
          </p>
          <button
            onClick={handleSave}
            className={`rounded-full px-8 py-3 text-sm font-semibold transition ${
              saved
                ? "bg-emerald-600 text-white"
                : "bg-emerald-500 text-black hover:bg-emerald-400"
            }`}
          >
            {saved ? "Saved!" : "Save Settings"}
          </button>
        </div>

        {/* Mock note */}
        <div className="mt-8 rounded-2xl border border-zinc-800/50 bg-zinc-900/50 p-6 text-center">
          <p className="text-sm text-zinc-500">
            This is a preview of ReviewBot settings. Connect your account to activate these features.
          </p>
          <a
            href="/#pricing"
            className="mt-3 inline-flex items-center text-sm text-emerald-400 hover:text-emerald-300 transition"
          >
            Upgrade to Pro &rarr;
          </a>
        </div>
      </div>
    </div>
  );
}
