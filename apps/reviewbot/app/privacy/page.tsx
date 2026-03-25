import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Privacy Policy — ReviewBot",
  description: "ReviewBot privacy policy. Learn how we collect, use, and protect your data.",
};

export default function PrivacyPage() {
  return (
    <div className="max-w-3xl mx-auto px-6 py-16">
      <h1 className="text-3xl font-bold text-white mb-2">Privacy Policy</h1>
      <p className="text-zinc-500 text-sm mb-10">Effective: March 25, 2026</p>

      <div className="space-y-8 text-zinc-300 leading-relaxed">
        <section>
          <p>
            PandyClaw (&quot;we,&quot; &quot;our,&quot; or &quot;us&quot;) operates ReviewBot. This Privacy Policy
            explains how we collect, use, disclose, and safeguard your information when you use our
            application. Please read this policy carefully. By using ReviewBot, you agree to the
            collection and use of information in accordance with this policy.
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">Information We Collect</h2>
          <p className="mb-2">We may collect the following types of information:</p>
          <ul className="list-disc list-inside space-y-1 ml-2">
            <li>Account information (name, email address, business name)</li>
            <li>Business profile data (location, category, brand voice preferences)</li>
            <li>Review data fetched from connected platforms (Google, Yelp)</li>
            <li>AI-generated response content and your edits to responses</li>
            <li>Usage data (features accessed, interaction patterns, timestamps)</li>
            <li>Device and browser information (IP address, browser type, operating system)</li>
          </ul>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">How We Use Your Information</h2>
          <p className="mb-2">We use the information we collect to:</p>
          <ul className="list-disc list-inside space-y-1 ml-2">
            <li>Provide, operate, and maintain ReviewBot</li>
            <li>Generate AI-powered review responses in your brand voice</li>
            <li>Improve and personalize your experience</li>
            <li>Analyze usage patterns to enhance our service</li>
            <li>Communicate with you about updates, support, and promotional offers</li>
            <li>Detect and prevent fraud or abuse</li>
          </ul>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">Third-Party Services</h2>
          <p>
            ReviewBot integrates with third-party platforms including the Google Business Profile API
            and the Yelp Fusion API to fetch and respond to reviews on your behalf. When you connect
            these services, we access review data through their official APIs in accordance with
            their respective terms of service. We do not store your Google or Yelp account
            credentials. Authentication is handled through secure OAuth or API key mechanisms
            provided by each platform. Please review the privacy policies of{" "}
            <a
              href="https://policies.google.com/privacy"
              className="text-emerald-400 hover:underline"
              target="_blank"
              rel="noopener noreferrer"
            >
              Google
            </a>{" "}
            and{" "}
            <a
              href="https://www.yelp.com/tos/privacy_policy"
              className="text-emerald-400 hover:underline"
              target="_blank"
              rel="noopener noreferrer"
            >
              Yelp
            </a>{" "}
            for details on how they handle your data.
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">Data Sharing</h2>
          <p className="mb-2">
            We do not sell your personal information. We may share your data only in the following
            circumstances:
          </p>
          <ul className="list-disc list-inside space-y-1 ml-2">
            <li>With AI model providers to generate review responses (data is not retained by providers for training)</li>
            <li>With service providers who assist in operating our platform (hosting, analytics)</li>
            <li>When required by law, regulation, or legal process</li>
            <li>To protect the rights, safety, or property of PandyClaw, our users, or the public</li>
            <li>In connection with a merger, acquisition, or sale of assets (with prior notice)</li>
          </ul>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">Data Security</h2>
          <p>
            We implement industry-standard security measures to protect your information, including
            encryption in transit (TLS) and at rest, access controls, and regular security audits.
            However, no method of electronic transmission or storage is 100% secure, and we cannot
            guarantee absolute security. You are responsible for maintaining the confidentiality of
            your account credentials.
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">Your Rights</h2>
          <p className="mb-2">Depending on your jurisdiction, you may have the right to:</p>
          <ul className="list-disc list-inside space-y-1 ml-2">
            <li>Access the personal data we hold about you</li>
            <li>Request correction of inaccurate data</li>
            <li>Request deletion of your data</li>
            <li>Object to or restrict certain processing activities</li>
            <li>Export your data in a portable format</li>
            <li>Withdraw consent at any time (where processing is based on consent)</li>
          </ul>
          <p className="mt-2">
            To exercise any of these rights, contact us at{" "}
            <a href="mailto:support@pandyclaw.com" className="text-emerald-400 hover:underline">
              support@pandyclaw.com
            </a>
            .
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">Cookies</h2>
          <p>
            ReviewBot uses cookies and similar tracking technologies to maintain your session,
            remember your preferences, and analyze usage patterns. Essential cookies are required for
            the application to function. You may disable non-essential cookies through your browser
            settings, though this may affect certain features of the service.
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">AI-Generated Content &amp; Your Data</h2>
          <p>
            ReviewBot uses AI to generate review responses. AI-generated response
            drafts are created using your business profile and review context. You
            are solely responsible for reviewing, editing, and approving all
            AI-generated responses before they are published. PandyClaw is not
            responsible for any AI-generated content that you choose to publish
            without review.
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">Children&apos;s Privacy</h2>
          <p>
            ReviewBot is not intended for children under 13 years of age. We do
            not knowingly collect personal information from children under 13. If
            we become aware that we have collected personal information from a
            child under 13, we will take steps to delete that information
            promptly. If you believe a child under 13 has provided us with
            personal information, please contact us at{" "}
            <a href="mailto:support@pandyclaw.com" className="text-emerald-400 hover:underline">
              support@pandyclaw.com
            </a>
            .
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">Data Retention</h2>
          <p>
            We retain your personal information for as long as your account is
            active or as needed to provide you services. Review data and
            AI-generated responses are retained while your account is active.
            Usage data and analytics are retained for up to 24 months. If you
            delete your account, we will delete or anonymize your personal data
            within 30 days, except where we are required to retain it for legal,
            regulatory, or legitimate business purposes, in which case it will be
            retained for no longer than required by applicable law.
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">International Data Transfers</h2>
          <p>
            Your information is stored and processed in the United States. If you
            are accessing ReviewBot from outside the United States, please be
            aware that your information may be transferred to, stored, and
            processed in the United States, where data protection laws may differ
            from those in your jurisdiction. By using ReviewBot, you consent to
            the transfer of your information to the United States. Where required
            by applicable law, we implement appropriate safeguards for
            international data transfers, including Standard Contractual Clauses
            approved by the European Commission.
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">
            GDPR — European Economic Area Rights
          </h2>
          <p className="mb-2">
            If you are located in the European Economic Area (EEA), United
            Kingdom, or Switzerland, you have additional rights under the General
            Data Protection Regulation (GDPR):
          </p>
          <ul className="list-disc list-inside space-y-1 ml-2">
            <li>
              <span className="text-white">Lawful basis:</span> We process your data
              based on (a) your consent, (b) performance of a contract, (c) legal
              obligations, and (d) legitimate interests in operating and improving
              the service.
            </li>
            <li>
              <span className="text-white">Right to erasure:</span> You may request
              deletion of your personal data, subject to legal retention requirements.
            </li>
            <li>
              <span className="text-white">Right to be forgotten:</span> Where your
              data has been made public, we will take reasonable steps to inform other
              controllers of your erasure request.
            </li>
            <li>
              <span className="text-white">Supervisory authority:</span> You have the
              right to lodge a complaint with your local data protection authority.
            </li>
            <li>
              <span className="text-white">Data retention periods:</span> Account data
              is retained while active. Usage analytics retained up to 24 months. Data
              deleted or anonymized within 30 days of account deletion.
            </li>
          </ul>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">
            CCPA/CPRA — California Privacy Rights
          </h2>
          <p className="mb-2">
            If you are a California resident, you have additional rights under the
            CCPA and CPRA:
          </p>
          <ul className="list-disc list-inside space-y-1 ml-2">
            <li>
              <span className="text-white">Right to know:</span> Request disclosure of
              the categories and specific pieces of personal information collected.
            </li>
            <li>
              <span className="text-white">Right to delete:</span> Request deletion of
              your personal information, subject to certain exceptions.
            </li>
            <li>
              <span className="text-white">Right to opt-out of sale:</span> We do not
              sell your personal information. If this changes, we will provide a
              &quot;Do Not Sell My Personal Information&quot; link.
            </li>
            <li>
              <span className="text-white">Non-discrimination:</span> We will not
              discriminate against you for exercising your CCPA/CPRA rights.
            </li>
          </ul>
          <p className="mt-2">
            To exercise your California privacy rights, contact us at{" "}
            <a href="mailto:support@pandyclaw.com" className="text-emerald-400 hover:underline">
              support@pandyclaw.com
            </a>
            . We will respond within 45 days.
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">Do Not Track</h2>
          <p>
            Some browsers transmit &quot;Do Not Track&quot; (DNT) signals. Because
            there is no common agreed-upon standard for interpreting DNT signals,
            ReviewBot does not currently respond to DNT browser signals. You can
            manage your privacy preferences through your account settings and
            browser cookie controls.
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">Changes to This Policy</h2>
          <p>
            We may update this Privacy Policy from time to time. We will notify you of any material
            changes by posting the new policy on this page and updating the effective date. Your
            continued use of ReviewBot after changes are posted constitutes your acceptance of the
            revised policy.
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">Contact Us</h2>
          <p>
            If you have questions or concerns about this Privacy Policy, please contact us at{" "}
            <a href="mailto:support@pandyclaw.com" className="text-emerald-400 hover:underline">
              support@pandyclaw.com
            </a>
            .
          </p>
        </section>
      </div>
    </div>
  );
}
