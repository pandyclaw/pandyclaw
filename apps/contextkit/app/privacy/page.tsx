import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Privacy Policy — ContextKit",
  description:
    "Privacy Policy for ContextKit, an AI context window optimization tool by PandyClaw.",
};

export default function PrivacyPage() {
  return (
    <div className="max-w-3xl mx-auto px-6 py-16 text-zinc-300 leading-relaxed">
      <h1 className="text-3xl font-bold text-zinc-100 mb-2">Privacy Policy</h1>
      <p className="text-sm text-zinc-500 mb-10">
        Effective: March 25, 2026
      </p>

      <p className="mb-6">
        PandyClaw (&quot;we,&quot; &quot;us,&quot; or &quot;our&quot;) operates
        ContextKit. This Privacy Policy explains how we collect, use, and
        protect information when you use our service.
      </p>

      <h2 className="text-xl font-semibold text-zinc-100 mt-10 mb-4">
        Information We Collect
      </h2>
      <p className="mb-4">
        We may collect the following types of information:
      </p>
      <ul className="list-disc pl-6 space-y-2 mb-6">
        <li>
          <strong className="text-zinc-100">Account information:</strong> Email
          address, display name, and authentication credentials when you create
          an account.
        </li>
        <li>
          <strong className="text-zinc-100">Usage data:</strong> Information
          about how you interact with ContextKit, including features used, token
          counts processed, and session duration.
        </li>
        <li>
          <strong className="text-zinc-100">Device and browser data:</strong>{" "}
          Browser type, operating system, IP address, and general location
          (country/region level).
        </li>
      </ul>

      <h2 className="text-xl font-semibold text-zinc-100 mt-10 mb-4">
        Code Data
      </h2>
      <p className="mb-4">
        ContextKit is designed to optimize your codebase for AI context windows.
        We want to be transparent about how your code is handled:
      </p>
      <ul className="list-disc pl-6 space-y-2 mb-6">
        <li>
          Code submitted to ContextKit is processed{" "}
          <strong className="text-zinc-100">locally in your browser</strong> or{" "}
          <strong className="text-zinc-100">ephemerally on our servers</strong>{" "}
          and is not stored after processing completes.
        </li>
        <li>
          We do not retain, train on, or share the contents of your source code.
        </li>
        <li>
          Aggregated, non-identifiable metrics (e.g., average token counts,
          file-type distributions) may be collected to improve the service.
        </li>
      </ul>

      <h2 className="text-xl font-semibold text-zinc-100 mt-10 mb-4">
        How We Use Information
      </h2>
      <ul className="list-disc pl-6 space-y-2 mb-6">
        <li>To provide, maintain, and improve ContextKit.</li>
        <li>To communicate with you about your account or the service.</li>
        <li>To detect and prevent fraud, abuse, or security incidents.</li>
        <li>
          To generate aggregate analytics that help us understand usage patterns.
        </li>
      </ul>

      <h2 className="text-xl font-semibold text-zinc-100 mt-10 mb-4">
        Data Sharing
      </h2>
      <p className="mb-4">
        We do not sell your personal information. We may share data only in
        these circumstances:
      </p>
      <ul className="list-disc pl-6 space-y-2 mb-6">
        <li>
          <strong className="text-zinc-100">Service providers:</strong> Trusted
          third-party services that assist in operating ContextKit (e.g.,
          hosting, analytics), bound by confidentiality obligations.
        </li>
        <li>
          <strong className="text-zinc-100">Legal requirements:</strong> When
          required by law, regulation, or valid legal process.
        </li>
        <li>
          <strong className="text-zinc-100">Business transfers:</strong> In
          connection with a merger, acquisition, or sale of assets, with notice
          to affected users.
        </li>
      </ul>

      <h2 className="text-xl font-semibold text-zinc-100 mt-10 mb-4">
        Data Security
      </h2>
      <p className="mb-6">
        We implement industry-standard security measures to protect your
        information, including encryption in transit (TLS) and at rest. However,
        no method of transmission or storage is 100% secure, and we cannot
        guarantee absolute security.
      </p>

      <h2 className="text-xl font-semibold text-zinc-100 mt-10 mb-4">
        Your Rights
      </h2>
      <p className="mb-4">
        Depending on your jurisdiction, you may have the right to:
      </p>
      <ul className="list-disc pl-6 space-y-2 mb-6">
        <li>Access the personal information we hold about you.</li>
        <li>Request correction of inaccurate data.</li>
        <li>Request deletion of your data.</li>
        <li>Object to or restrict certain processing activities.</li>
        <li>Export your data in a portable format.</li>
      </ul>
      <p className="mb-6">
        To exercise any of these rights, contact us at{" "}
        <a
          href="mailto:support@pandyclaw.com"
          className="text-emerald-400 hover:underline"
        >
          support@pandyclaw.com
        </a>
        .
      </p>

      <h2 className="text-xl font-semibold text-zinc-100 mt-10 mb-4">
        Cookies
      </h2>
      <p className="mb-6">
        ContextKit may use cookies and similar technologies for authentication,
        preferences, and analytics. You can control cookie behavior through your
        browser settings. Disabling cookies may affect certain features of the
        service.
      </p>

      <h2 className="text-xl font-semibold text-zinc-100 mt-10 mb-4">
        Your Code &amp; Intellectual Property
      </h2>
      <p className="mb-4">
        You retain all intellectual property rights to code you process through
        ContextKit. Code is processed locally in your browser or ephemerally on
        our servers and is not stored after processing completes. We do not
        retain, train on, or share the contents of your source code.
      </p>

      <h2 className="text-xl font-semibold text-zinc-100 mt-10 mb-4">
        Children&apos;s Privacy
      </h2>
      <p className="mb-4">
        ContextKit is not intended for children under 13 years of age. We do
        not knowingly collect personal information from children under 13. If
        we become aware that we have collected personal information from a child
        under 13, we will take steps to delete that information promptly. If
        you believe a child under 13 has provided us with personal information,
        please contact us at{" "}
        <a
          href="mailto:support@pandyclaw.com"
          className="text-emerald-400 hover:underline"
        >
          support@pandyclaw.com
        </a>
        .
      </p>

      <h2 className="text-xl font-semibold text-zinc-100 mt-10 mb-4">
        Data Retention
      </h2>
      <p className="mb-4">
        We retain your personal information for as long as your account is
        active or as needed to provide you services. Code submitted for
        processing is not retained after the session completes. Usage data and
        analytics are retained for up to 24 months. If you delete your account,
        we will delete or anonymize your personal data within 30 days, except
        where required by law.
      </p>

      <h2 className="text-xl font-semibold text-zinc-100 mt-10 mb-4">
        International Data Transfers
      </h2>
      <p className="mb-4">
        Your information is stored and processed in the United States. If you
        are accessing ContextKit from outside the United States, please be
        aware that your information may be transferred to, stored, and
        processed in the United States, where data protection laws may differ
        from those in your jurisdiction. By using ContextKit, you consent to
        the transfer of your information to the United States. Where required
        by applicable law, we implement appropriate safeguards including
        Standard Contractual Clauses approved by the European Commission.
      </p>

      <h2 className="text-xl font-semibold text-zinc-100 mt-10 mb-4">
        GDPR — European Economic Area Rights
      </h2>
      <p className="mb-4">
        If you are located in the EEA, UK, or Switzerland, you have additional
        rights under the GDPR:
      </p>
      <ul className="list-disc pl-6 space-y-2 mb-6">
        <li>
          <strong className="text-zinc-100">Lawful basis:</strong> We process
          your data based on consent, contract performance, legal obligations,
          and legitimate interests in operating and improving the service.
        </li>
        <li>
          <strong className="text-zinc-100">Right to erasure:</strong> You may
          request deletion of your personal data, subject to legal retention
          requirements.
        </li>
        <li>
          <strong className="text-zinc-100">Right to be forgotten:</strong>{" "}
          Where your data has been made public, we will take reasonable steps to
          inform other controllers of your erasure request.
        </li>
        <li>
          <strong className="text-zinc-100">Supervisory authority:</strong> You
          have the right to lodge a complaint with your local data protection
          authority.
        </li>
        <li>
          <strong className="text-zinc-100">Data retention periods:</strong>{" "}
          Account data retained while active. Code not retained after
          processing. Analytics retained up to 24 months. Data deleted within 30
          days of account deletion.
        </li>
      </ul>

      <h2 className="text-xl font-semibold text-zinc-100 mt-10 mb-4">
        CCPA/CPRA — California Privacy Rights
      </h2>
      <p className="mb-4">
        If you are a California resident, you have additional rights under the
        CCPA and CPRA:
      </p>
      <ul className="list-disc pl-6 space-y-2 mb-6">
        <li>
          <strong className="text-zinc-100">Right to know:</strong> Request
          disclosure of the categories and specific pieces of personal
          information collected.
        </li>
        <li>
          <strong className="text-zinc-100">Right to delete:</strong> Request
          deletion of your personal information, subject to certain exceptions.
        </li>
        <li>
          <strong className="text-zinc-100">Right to opt-out:</strong> We do not
          sell your personal information. If this changes, we will provide a
          &quot;Do Not Sell My Personal Information&quot; link.
        </li>
        <li>
          <strong className="text-zinc-100">Non-discrimination:</strong> We will
          not discriminate against you for exercising your CCPA/CPRA rights.
        </li>
      </ul>
      <p className="mb-6">
        To exercise your California privacy rights, contact us at{" "}
        <a
          href="mailto:support@pandyclaw.com"
          className="text-emerald-400 hover:underline"
        >
          support@pandyclaw.com
        </a>
        . We will respond within 45 days.
      </p>

      <h2 className="text-xl font-semibold text-zinc-100 mt-10 mb-4">
        Do Not Track
      </h2>
      <p className="mb-6">
        Some browsers transmit &quot;Do Not Track&quot; (DNT) signals. Because
        there is no agreed-upon standard for interpreting DNT signals,
        ContextKit does not currently respond to DNT browser signals. You can
        manage your privacy preferences through your browser cookie controls.
      </p>

      <h2 className="text-xl font-semibold text-zinc-100 mt-10 mb-4">
        Changes to This Policy
      </h2>
      <p className="mb-6">
        We may update this Privacy Policy from time to time. We will notify you
        of material changes by posting the updated policy on this page with a
        revised effective date. Your continued use of ContextKit after changes
        constitutes acceptance of the updated policy.
      </p>

      <h2 className="text-xl font-semibold text-zinc-100 mt-10 mb-4">
        Contact Us
      </h2>
      <p>
        If you have questions about this Privacy Policy, please contact us at{" "}
        <a
          href="mailto:support@pandyclaw.com"
          className="text-emerald-400 hover:underline"
        >
          support@pandyclaw.com
        </a>
        .
      </p>
    </div>
  );
}
