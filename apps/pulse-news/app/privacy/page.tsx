import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Privacy Policy — Pulse News",
};

export default function PrivacyPage() {
  return (
    <div className="min-h-screen bg-zinc-950 py-16 px-4 sm:px-6 lg:px-8">
      <div className="max-w-3xl mx-auto">
        <h1 className="text-3xl font-bold text-white mb-2">Privacy Policy</h1>
        <p className="text-zinc-500 text-sm mb-10">
          Effective Date: March 25, 2026
        </p>

        <div className="space-y-8 text-zinc-300 leading-relaxed">
          <p>
            PandyClaw (&quot;we,&quot; &quot;us,&quot; or &quot;our&quot;)
            operates Pulse News (the &quot;App&quot;). This Privacy Policy
            explains how we collect, use, disclose, and safeguard your
            information when you use our App.
          </p>

          <section>
            <h2 className="text-xl font-semibold text-white mb-3">
              Information We Collect
            </h2>
            <p className="mb-3">
              We may collect the following types of information:
            </p>
            <ul className="list-disc list-inside space-y-2 text-zinc-400">
              <li>
                <span className="text-zinc-300">Account information:</span>{" "}
                name, email address, and profile details you provide when
                creating an account.
              </li>
              <li>
                <span className="text-zinc-300">Usage data:</span> information
                about how you interact with the App, including articles viewed,
                reading preferences, swipe patterns, and session duration.
              </li>
              <li>
                <span className="text-zinc-300">Device information:</span>{" "}
                device type, operating system, browser type, unique device
                identifiers, and IP address.
              </li>
              <li>
                <span className="text-zinc-300">
                  Content preferences:
                </span>{" "}
                topics, sources, and categories you follow or interact with to
                personalize your briefings.
              </li>
            </ul>
          </section>

          <section>
            <h2 className="text-xl font-semibold text-white mb-3">
              How We Use Your Information
            </h2>
            <p className="mb-3">We use the information we collect to:</p>
            <ul className="list-disc list-inside space-y-2 text-zinc-400">
              <li>Provide, operate, and maintain the App.</li>
              <li>
                Personalize your news feed and AI-curated briefings based on your
                interests.
              </li>
              <li>
                Improve and optimize the App&apos;s performance and user
                experience.
              </li>
              <li>
                Send you service-related communications, including updates and
                security alerts.
              </li>
              <li>
                Analyze usage trends and patterns to enhance our AI curation
                algorithms.
              </li>
              <li>
                Comply with legal obligations and enforce our terms of service.
              </li>
            </ul>
          </section>

          <section>
            <h2 className="text-xl font-semibold text-white mb-3">
              Data Sharing
            </h2>
            <p className="mb-3">
              We do not sell your personal information. We may share your
              information in the following circumstances:
            </p>
            <ul className="list-disc list-inside space-y-2 text-zinc-400">
              <li>
                <span className="text-zinc-300">Service providers:</span> with
                trusted third-party vendors who assist us in operating the App,
                subject to confidentiality agreements.
              </li>
              <li>
                <span className="text-zinc-300">Legal requirements:</span> when
                required by law, regulation, or legal process.
              </li>
              <li>
                <span className="text-zinc-300">Business transfers:</span> in
                connection with a merger, acquisition, or sale of assets.
              </li>
              <li>
                <span className="text-zinc-300">With your consent:</span> when
                you have given explicit permission to share your information.
              </li>
            </ul>
          </section>

          <section>
            <h2 className="text-xl font-semibold text-white mb-3">
              Data Security
            </h2>
            <p>
              We implement industry-standard security measures to protect your
              personal information, including encryption in transit and at rest,
              access controls, and regular security audits. However, no method of
              transmission over the Internet or electronic storage is 100%
              secure, and we cannot guarantee absolute security.
            </p>
          </section>

          <section>
            <h2 className="text-xl font-semibold text-white mb-3">
              Your Rights
            </h2>
            <p className="mb-3">
              Depending on your jurisdiction, you may have the following rights
              regarding your personal information:
            </p>
            <ul className="list-disc list-inside space-y-2 text-zinc-400">
              <li>
                Access, correct, or delete your personal information.
              </li>
              <li>
                Object to or restrict the processing of your data.
              </li>
              <li>
                Request portability of your data in a structured, machine-readable
                format.
              </li>
              <li>Withdraw consent at any time where processing is based on consent.</li>
              <li>
                Lodge a complaint with a supervisory authority.
              </li>
            </ul>
            <p className="mt-3">
              To exercise any of these rights, please contact us at{" "}
              <a
                href="mailto:support@pandyclaw.com"
                className="text-emerald-400 hover:underline"
              >
                support@pandyclaw.com
              </a>
              .
            </p>
          </section>

          <section>
            <h2 className="text-xl font-semibold text-white mb-3">Cookies</h2>
            <p>
              We use cookies and similar tracking technologies to enhance your
              experience, analyze usage, and deliver personalized content. You
              can manage your cookie preferences through your browser settings.
              Disabling cookies may affect the functionality of certain features
              within the App.
            </p>
          </section>

          <section>
            <h2 className="text-xl font-semibold text-white mb-3">
              Children&apos;s Privacy
            </h2>
            <p>
              Pulse News is not intended for children under 13 years of age. We
              do not knowingly collect personal information from children under
              13. If we become aware that we have collected personal information
              from a child under 13, we will take steps to delete that
              information promptly. If you believe a child under 13 has provided
              us with personal information, please contact us at{" "}
              <a
                href="mailto:support@pandyclaw.com"
                className="text-emerald-400 hover:underline"
              >
                support@pandyclaw.com
              </a>
              .
            </p>
          </section>

          <section>
            <h2 className="text-xl font-semibold text-white mb-3">
              Data Retention
            </h2>
            <p>
              We retain your personal information for as long as your account is
              active or as needed to provide you services. Usage data and
              analytics are retained for up to 24 months. If you delete your
              account, we will delete or anonymize your personal data within 30
              days, except where we are required to retain it for legal,
              regulatory, or legitimate business purposes (such as fraud
              prevention or compliance with financial regulations), in which case
              it will be retained for no longer than required by applicable law.
            </p>
          </section>

          <section>
            <h2 className="text-xl font-semibold text-white mb-3">
              International Data Transfers
            </h2>
            <p>
              Your information is stored and processed in the United States. If
              you are accessing Pulse News from outside the United States, please
              be aware that your information may be transferred to, stored, and
              processed in the United States, where data protection laws may
              differ from those in your jurisdiction. By using Pulse News, you
              consent to the transfer of your information to the United States.
              Where required by applicable law, we implement appropriate
              safeguards for international data transfers, including Standard
              Contractual Clauses approved by the European Commission.
            </p>
          </section>

          <section>
            <h2 className="text-xl font-semibold text-white mb-3">
              GDPR — European Economic Area Rights
            </h2>
            <p className="mb-3">
              If you are located in the European Economic Area (EEA), United
              Kingdom, or Switzerland, you have additional rights under the
              General Data Protection Regulation (GDPR):
            </p>
            <ul className="list-disc list-inside space-y-2 text-zinc-400">
              <li>
                <span className="text-zinc-300">Lawful basis for processing:</span>{" "}
                We process your data based on (a) your consent, (b) performance
                of a contract with you, (c) compliance with legal obligations,
                and (d) our legitimate interests in operating and improving the
                App, provided those interests are not overridden by your rights.
              </li>
              <li>
                <span className="text-zinc-300">Right to erasure:</span> You may
                request that we delete your personal data, subject to legal
                retention requirements.
              </li>
              <li>
                <span className="text-zinc-300">Right to be forgotten:</span>{" "}
                Where your data has been made public, we will take reasonable
                steps to inform other controllers processing your data of your
                erasure request.
              </li>
              <li>
                <span className="text-zinc-300">Right to lodge a complaint:</span>{" "}
                You have the right to lodge a complaint with your local data
                protection supervisory authority if you believe your data has
                been processed in violation of applicable law.
              </li>
              <li>
                <span className="text-zinc-300">Data retention periods:</span>{" "}
                Account data is retained while your account is active. Usage
                analytics are retained for up to 24 months. All personal data is
                deleted or anonymized within 30 days of account deletion.
              </li>
            </ul>
          </section>

          <section>
            <h2 className="text-xl font-semibold text-white mb-3">
              CCPA/CPRA — California Privacy Rights
            </h2>
            <p className="mb-3">
              If you are a California resident, you have additional rights under
              the California Consumer Privacy Act (CCPA) and the California
              Privacy Rights Act (CPRA):
            </p>
            <ul className="list-disc list-inside space-y-2 text-zinc-400">
              <li>
                <span className="text-zinc-300">Right to know:</span> You may
                request disclosure of the categories and specific pieces of
                personal information we have collected about you, the sources of
                that information, our purposes for collecting it, and the
                categories of third parties with whom we share it.
              </li>
              <li>
                <span className="text-zinc-300">Right to delete:</span> You may
                request deletion of your personal information, subject to
                certain exceptions.
              </li>
              <li>
                <span className="text-zinc-300">Right to opt-out of sale:</span>{" "}
                We do not sell your personal information. If this changes, we
                will provide a &quot;Do Not Sell My Personal Information&quot;
                link.
              </li>
              <li>
                <span className="text-zinc-300">Non-discrimination:</span> We
                will not discriminate against you for exercising your CCPA/CPRA
                rights. You will not receive different pricing or quality of
                service for exercising your rights.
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
              . We will verify your identity before processing your request and
              respond within 45 days.
            </p>
          </section>

          <section>
            <h2 className="text-xl font-semibold text-white mb-3">
              Do Not Track
            </h2>
            <p>
              Some browsers transmit &quot;Do Not Track&quot; (DNT) signals to
              websites. Because there is no common agreed-upon standard for
              interpreting DNT signals, Pulse News does not currently respond to
              DNT browser signals. We will revisit this policy if a uniform
              standard is established. You can still manage your privacy
              preferences through your account settings and browser cookie
              controls.
            </p>
          </section>

          <section>
            <h2 className="text-xl font-semibold text-white mb-3">
              Changes to This Policy
            </h2>
            <p>
              We may update this Privacy Policy from time to time. We will notify
              you of any material changes by posting the new policy on this page
              and updating the effective date. Your continued use of the App
              after changes are posted constitutes your acceptance of the revised
              policy.
            </p>
          </section>

          <section>
            <h2 className="text-xl font-semibold text-white mb-3">Contact</h2>
            <p>
              If you have any questions or concerns about this Privacy Policy,
              please contact us at{" "}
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
    </div>
  );
}
