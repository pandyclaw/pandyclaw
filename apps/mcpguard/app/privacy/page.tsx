import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Privacy Policy — MCPGuard",
  description: "MCPGuard privacy policy. Learn how we collect, use, and protect your data.",
};

export default function PrivacyPage() {
  return (
    <div className="mx-auto max-w-3xl px-6 py-16">
      <h1 className="mb-2 text-3xl font-bold text-white">Privacy Policy</h1>
      <p className="mb-10 text-sm text-gray-500">Effective: March 25, 2026</p>

      <div className="space-y-8 text-gray-300 leading-relaxed">
        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">Information We Collect</h2>
          <p>
            When you use MCPGuard, we may collect information you provide directly, such as
            your email address when creating an account, server URLs submitted for scanning,
            and any feedback or support requests you send us. We also collect usage data
            automatically, including browser type, operating system, IP address, pages
            visited, and timestamps of interactions with our service.
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">Scan Data</h2>
          <p>
            When you initiate a security scan, MCPGuard connects to the MCP server URL you
            provide and performs non-invasive security checks including authentication
            configuration, TLS certificate validation, rate limiting assessment, and input
            validation testing. Scan results are stored temporarily to generate your security
            report and are automatically deleted after 90 days unless you choose to save them
            to your dashboard. We do not store credentials, tokens, or any sensitive data
            transmitted by the scanned server.
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">How We Use Your Information</h2>
          <ul className="ml-4 list-disc space-y-2">
            <li>To provide, maintain, and improve the MCPGuard scanning service</li>
            <li>To generate security reports and vulnerability assessments</li>
            <li>To send you scan completion notifications and security alerts</li>
            <li>To respond to your support requests and feedback</li>
            <li>To detect, prevent, and address abuse or technical issues</li>
            <li>To produce aggregated, anonymized analytics about MCP security trends</li>
          </ul>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">Data Sharing</h2>
          <p>
            We do not sell your personal information. We may share data with trusted
            third-party service providers who assist in operating our platform (hosting,
            analytics, email delivery), but only to the extent necessary for them to perform
            their services. We may also disclose information if required by law or to protect
            the rights, safety, or property of PandyClaw, our users, or the public.
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">Data Security</h2>
          <p>
            We implement industry-standard security measures to protect your data, including
            encryption in transit (TLS), encryption at rest, access controls, and regular
            security audits. However, no method of transmission or storage is 100% secure,
            and we cannot guarantee absolute security.
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">Your Rights</h2>
          <p>
            You have the right to access, correct, or delete your personal data at any time.
            You may also request a copy of your data in a portable format, opt out of
            non-essential communications, and request that we restrict processing of your
            data. To exercise any of these rights, contact us at{" "}
            <a href="mailto:support@pandyclaw.com" className="text-emerald-400 hover:underline">
              support@pandyclaw.com
            </a>
            .
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">Cookies</h2>
          <p>
            MCPGuard uses essential cookies to maintain your session and remember your
            preferences. We may also use analytics cookies to understand how our service is
            used. You can control cookie settings through your browser. Disabling essential
            cookies may affect the functionality of the service.
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">Security Scan Disclaimer</h2>
          <p>
            MCPGuard security scans are provided for informational purposes only
            and do not constitute a guarantee of security, a professional security
            audit, or a certification of any kind. Scan results may not detect all
            vulnerabilities. You should not rely solely on MCPGuard scans to
            determine the security posture of any system. You are responsible for
            ensuring you have proper authorization before scanning any server.
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">Children&apos;s Privacy</h2>
          <p>
            MCPGuard is not intended for children under 13 years of age. We do not
            knowingly collect personal information from children under 13. If we
            become aware that we have collected personal information from a child
            under 13, we will take steps to delete that information promptly. If
            you believe a child under 13 has provided us with personal
            information, please contact us at{" "}
            <a href="mailto:support@pandyclaw.com" className="text-emerald-400 hover:underline">
              support@pandyclaw.com
            </a>
            .
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">Data Retention</h2>
          <p>
            We retain your personal information for as long as your account is
            active or as needed to provide you services. Scan results are retained
            for 90 days unless saved to your dashboard. Usage data and analytics
            are retained for up to 24 months. If you delete your account, we will
            delete or anonymize your personal data within 30 days, except where
            required by law.
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">International Data Transfers</h2>
          <p>
            Your information is stored and processed in the United States. If you
            are accessing MCPGuard from outside the United States, please be aware
            that your information may be transferred to, stored, and processed in
            the United States, where data protection laws may differ from those in
            your jurisdiction. By using MCPGuard, you consent to the transfer of
            your information to the United States. Where required by applicable
            law, we implement appropriate safeguards including Standard
            Contractual Clauses approved by the European Commission.
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">
            GDPR — European Economic Area Rights
          </h2>
          <p className="mb-2">
            If you are located in the EEA, UK, or Switzerland, you have additional
            rights under the GDPR:
          </p>
          <ul className="ml-4 list-disc space-y-2">
            <li>
              <span className="text-white">Lawful basis:</span> We process your data
              based on consent, contract performance, legal obligations, and legitimate
              interests in operating and improving the service.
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
              retained while active. Scan results retained 90 days. Analytics retained
              up to 24 months. Data deleted within 30 days of account deletion.
            </li>
          </ul>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">
            CCPA/CPRA — California Privacy Rights
          </h2>
          <p className="mb-2">
            If you are a California resident, you have additional rights under the
            CCPA and CPRA:
          </p>
          <ul className="ml-4 list-disc space-y-2">
            <li>
              <span className="text-white">Right to know:</span> Request disclosure of
              the categories and specific pieces of personal information collected.
            </li>
            <li>
              <span className="text-white">Right to delete:</span> Request deletion of
              your personal information, subject to certain exceptions.
            </li>
            <li>
              <span className="text-white">Right to opt-out:</span> We do not sell
              your personal information. If this changes, we will provide a &quot;Do
              Not Sell My Personal Information&quot; link.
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
          <h2 className="mb-3 text-xl font-semibold text-white">Do Not Track</h2>
          <p>
            Some browsers transmit &quot;Do Not Track&quot; (DNT) signals. Because
            there is no agreed-upon standard for interpreting DNT signals,
            MCPGuard does not currently respond to DNT browser signals. You can
            manage your privacy preferences through your browser cookie controls.
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">Changes to This Policy</h2>
          <p>
            We may update this Privacy Policy from time to time. We will notify you of any
            material changes by posting the updated policy on this page and updating the
            effective date. Your continued use of MCPGuard after changes are posted
            constitutes acceptance of the revised policy.
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">Contact Us</h2>
          <p>
            If you have questions about this Privacy Policy or our data practices, contact
            us at{" "}
            <a href="mailto:support@pandyclaw.com" className="text-emerald-400 hover:underline">
              support@pandyclaw.com
            </a>
            .
          </p>
          <p className="mt-2">
            PandyClaw
            <br />
            MCPGuard — MCP Server Security Scanner
          </p>
        </section>
      </div>
    </div>
  );
}
