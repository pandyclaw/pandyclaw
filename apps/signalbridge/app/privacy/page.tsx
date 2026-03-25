import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Privacy Policy — SignalBridge",
  description:
    "Privacy Policy for SignalBridge by PandyClaw. Learn how we collect, use, and protect your data.",
};

export default function PrivacyPage() {
  return (
    <div className="bg-zinc-950 text-zinc-300">
      <div className="max-w-3xl mx-auto px-6 py-16">
        <h1 className="text-3xl font-bold text-white mb-2">Privacy Policy</h1>
        <p className="text-sm text-zinc-500 mb-10">
          Effective: March 25, 2026
        </p>

        <p className="mb-6">
          PandyClaw (&quot;we,&quot; &quot;us,&quot; or &quot;our&quot;) operates
          SignalBridge. This Privacy Policy explains how we collect, use,
          disclose, and safeguard your information when you use our application.
        </p>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            1. Information We Collect
          </h2>
          <p className="mb-3">
            We may collect information you provide directly, including:
          </p>
          <ul className="list-disc list-inside space-y-1 ml-2">
            <li>Account registration details (name, email address)</li>
            <li>User preferences and watchlist configurations</li>
            <li>Usage data and interaction logs</li>
            <li>Device and browser information</li>
            <li>IP address and approximate location</li>
          </ul>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            2. Market Data
          </h2>
          <p className="mb-3">
            SignalBridge aggregates and displays data from prediction markets and
            stock exchanges. All financial data, signals, probabilities, and
            analysis shown within SignalBridge are provided{" "}
            <strong className="text-white">
              for informational purposes only
            </strong>
            . This data should not be construed as investment advice,
            solicitation, or a recommendation to buy or sell any security or
            financial instrument.
          </p>
          <p>
            Market data may be delayed, estimated, or derived from third-party
            sources. We do not guarantee the accuracy, completeness, or
            timeliness of any market data presented.
          </p>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            3. How We Use Your Information
          </h2>
          <ul className="list-disc list-inside space-y-1 ml-2">
            <li>To provide, maintain, and improve SignalBridge</li>
            <li>To personalize your experience and deliver relevant signals</li>
            <li>To communicate with you about updates and features</li>
            <li>To monitor and analyze usage patterns and trends</li>
            <li>To detect, prevent, and address technical issues</li>
            <li>To comply with legal obligations</li>
          </ul>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            4. Data Sharing
          </h2>
          <p className="mb-3">
            We do not sell your personal information. We may share data with:
          </p>
          <ul className="list-disc list-inside space-y-1 ml-2">
            <li>
              Service providers who assist in operating our application
              (hosting, analytics)
            </li>
            <li>
              Law enforcement or regulatory bodies when required by applicable
              law
            </li>
            <li>
              Third parties in connection with a merger, acquisition, or sale of
              assets
            </li>
          </ul>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            5. Data Security
          </h2>
          <p>
            We implement industry-standard security measures to protect your
            information, including encryption in transit and at rest. However, no
            method of electronic transmission or storage is 100% secure, and we
            cannot guarantee absolute security.
          </p>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            6. Your Rights
          </h2>
          <p className="mb-3">
            Depending on your jurisdiction, you may have the right to:
          </p>
          <ul className="list-disc list-inside space-y-1 ml-2">
            <li>Access, correct, or delete your personal data</li>
            <li>Object to or restrict processing of your data</li>
            <li>Request data portability</li>
            <li>Withdraw consent at any time</li>
          </ul>
          <p className="mt-3">
            To exercise any of these rights, contact us at{" "}
            <a
              href="mailto:support@pandyclaw.com"
              className="text-emerald-400 hover:underline"
            >
              support@pandyclaw.com
            </a>
            .
          </p>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">7. Cookies</h2>
          <p>
            SignalBridge may use cookies and similar tracking technologies to
            enhance your experience, remember preferences, and analyze usage. You
            can control cookie settings through your browser. Disabling cookies
            may limit certain features of the application.
          </p>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            8. Children&apos;s Privacy
          </h2>
          <p>
            SignalBridge is rated 17+ and is not intended for individuals under 17
            years of age due to the financial nature of the content. We do not
            knowingly collect personal information from anyone under 17. If we
            become aware that we have collected personal information from someone
            under 17, we will take steps to delete that information promptly. If
            you believe someone under 17 has provided us with personal
            information, please contact us at{" "}
            <a
              href="mailto:support@pandyclaw.com"
              className="text-emerald-400 hover:underline"
            >
              support@pandyclaw.com
            </a>
            .
          </p>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            9. Data Retention
          </h2>
          <p>
            We retain your personal information for as long as your account is
            active or as needed to provide you services. Watchlist configurations
            and usage data are retained while your account is active. Usage
            analytics are retained for up to 24 months. If you delete your
            account, we will delete or anonymize your personal data within 30
            days, except where required by law or legitimate business purposes.
          </p>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            10. International Data Transfers
          </h2>
          <p>
            Your information is stored and processed in the United States. If
            you are accessing SignalBridge from outside the United States, please
            be aware that your information may be transferred to, stored, and
            processed in the United States, where data protection laws may
            differ from those in your jurisdiction. By using SignalBridge, you
            consent to the transfer of your information to the United States.
            Where required by applicable law, we implement appropriate
            safeguards including Standard Contractual Clauses approved by the
            European Commission.
          </p>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            11. GDPR — European Economic Area Rights
          </h2>
          <p className="mb-3">
            If you are located in the EEA, UK, or Switzerland, you have
            additional rights under the GDPR:
          </p>
          <ul className="list-disc list-inside space-y-1 ml-2">
            <li>
              <span className="text-white">Lawful basis:</span> We process your
              data based on consent, contract performance, legal obligations,
              and legitimate interests in operating the service.
            </li>
            <li>
              <span className="text-white">Right to erasure:</span> You may
              request deletion of your personal data, subject to legal retention
              requirements.
            </li>
            <li>
              <span className="text-white">Right to be forgotten:</span> Where
              your data has been made public, we will take reasonable steps to
              inform other controllers of your erasure request.
            </li>
            <li>
              <span className="text-white">Supervisory authority:</span> You
              have the right to lodge a complaint with your local data
              protection authority.
            </li>
            <li>
              <span className="text-white">Data retention periods:</span>{" "}
              Account data retained while active. Analytics retained up to 24
              months. Data deleted within 30 days of account deletion.
            </li>
          </ul>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            12. CCPA/CPRA — California Privacy Rights
          </h2>
          <p className="mb-3">
            If you are a California resident, you have additional rights under
            the CCPA and CPRA:
          </p>
          <ul className="list-disc list-inside space-y-1 ml-2">
            <li>
              <span className="text-white">Right to know:</span> Request
              disclosure of categories and specific personal information
              collected.
            </li>
            <li>
              <span className="text-white">Right to delete:</span> Request
              deletion of your personal information, subject to exceptions.
            </li>
            <li>
              <span className="text-white">Right to opt-out:</span> We do not
              sell your personal information. If this changes, we will provide a
              &quot;Do Not Sell My Personal Information&quot; link.
            </li>
            <li>
              <span className="text-white">Non-discrimination:</span> We will
              not discriminate against you for exercising your privacy rights.
            </li>
          </ul>
          <p className="mt-3">
            To exercise your California privacy rights, contact us at{" "}
            <a
              href="mailto:support@pandyclaw.com"
              className="text-emerald-400 hover:underline"
            >
              support@pandyclaw.com
            </a>
            . We will respond within 45 days.
          </p>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            13. Do Not Track
          </h2>
          <p>
            Some browsers transmit &quot;Do Not Track&quot; (DNT) signals.
            Because there is no agreed-upon standard for interpreting DNT
            signals, SignalBridge does not currently respond to DNT browser
            signals. You can manage your privacy preferences through your
            browser cookie controls.
          </p>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            14. Changes to This Policy
          </h2>
          <p>
            We may update this Privacy Policy from time to time. Changes will be
            posted on this page with an updated effective date. Your continued
            use of SignalBridge after changes constitutes acceptance of the
            revised policy.
          </p>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            9. Contact Us
          </h2>
          <p>
            If you have questions about this Privacy Policy, please contact us
            at{" "}
            <a
              href="mailto:support@pandyclaw.com"
              className="text-emerald-400 hover:underline"
            >
              support@pandyclaw.com
            </a>
            .
          </p>
        </section>
      </div>
    </div>
  );
}
