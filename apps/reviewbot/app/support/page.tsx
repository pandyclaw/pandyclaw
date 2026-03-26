import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Support",
  description: "Get help and support.",
};

export default function SupportPage() {
  return (
    <div className="bg-zinc-950 text-zinc-300 min-h-screen">
      <div className="max-w-3xl mx-auto px-6 py-16">
        <h1 className="text-3xl font-bold text-white mb-6">Support</h1>
        <p className="mb-6">
          Need help? We&apos;re here for you.
        </p>
        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">Contact Us</h2>
          <p className="mb-3">
            Email us at{" "}
            <a href="mailto:shi.global.co@gmail.com" className="text-emerald-400 hover:underline">
              shi.global.co@gmail.com
            </a>
          </p>
          <p>We typically respond within 24 hours.</p>
        </section>
        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">FAQ</h2>
          <div className="space-y-4">
            <div>
              <h3 className="text-white font-medium">How do I cancel my subscription?</h3>
              <p className="text-sm">Go to Settings → Apple ID → Subscriptions on your iPhone to manage or cancel.</p>
            </div>
            <div>
              <h3 className="text-white font-medium">How do I request a refund?</h3>
              <p className="text-sm">Refunds are handled through Apple. Visit reportaproblem.apple.com.</p>
            </div>
            <div>
              <h3 className="text-white font-medium">How do I delete my account?</h3>
              <p className="text-sm">Email us at shi.global.co@gmail.com and we&apos;ll process your request within 48 hours.</p>
            </div>
          </div>
        </section>
      </div>
    </div>
  );
}
