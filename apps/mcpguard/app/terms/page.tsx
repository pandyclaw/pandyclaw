import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Terms of Service — MCPGuard",
  description: "MCPGuard terms of service. Read our terms for using the MCP security scanning platform.",
};

export default function TermsPage() {
  return (
    <div className="mx-auto max-w-3xl px-6 py-16">
      <h1 className="mb-2 text-3xl font-bold text-white">Terms of Service</h1>
      <p className="mb-10 text-sm text-gray-500">Effective: March 25, 2026</p>

      <div className="space-y-8 text-gray-300 leading-relaxed">
        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">Acceptance of Terms</h2>
          <p>
            By accessing or using MCPGuard, you agree to be bound by these Terms of Service.
            If you do not agree to these terms, do not use the service. MCPGuard is operated
            by PandyClaw.
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">Description of Service</h2>
          <p>
            MCPGuard is a security scanning tool designed to analyze Model Context Protocol
            (MCP) servers for potential vulnerabilities. The service checks authentication
            configuration, TLS/SSL certificates, rate limiting, input validation, and other
            security parameters. Scan results are provided as informational reports and do
            not constitute a guarantee of security or a professional security audit.
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">Authorized Scanning Only</h2>
          <p>
            You may only use MCPGuard to scan MCP servers that you own or for which you have
            explicit written authorization from the server owner. Scanning servers without
            proper authorization is strictly prohibited and may violate applicable laws.
            PandyClaw is not responsible for any unauthorized use of the scanning service.
            You represent and warrant that you have all necessary rights and permissions to
            scan any server URL you submit to MCPGuard.
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">Acceptable Use</h2>
          <p>You agree not to:</p>
          <ul className="ml-4 mt-2 list-disc space-y-2">
            <li>Scan any server you do not own or have explicit permission to scan</li>
            <li>Use MCPGuard to exploit vulnerabilities discovered during scans</li>
            <li>Attempt to overwhelm, disrupt, or denial-of-service any server via scans</li>
            <li>Reverse-engineer, decompile, or disassemble any part of MCPGuard</li>
            <li>Use the service for any unlawful purpose or in violation of any applicable laws</li>
            <li>Share scan results publicly without the server owner&apos;s consent</li>
            <li>Automate access to MCPGuard beyond documented API limits</li>
            <li>Resell or redistribute access to the scanning service</li>
          </ul>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">Limitation of Liability</h2>
          <p>
            MCPGuard is provided &quot;as is&quot; and &quot;as available&quot; without
            warranties of any kind, either express or implied. PandyClaw does not warrant
            that scan results are complete, accurate, or free of errors. Security scanning
            is inherently limited and may not detect all vulnerabilities. PandyClaw shall not
            be liable for any damages arising from your use of scan results, including but
            not limited to direct, indirect, incidental, consequential, or punitive damages.
            You acknowledge that no automated security scan can substitute for a
            comprehensive professional security assessment.
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">No Liability for Scan Results</h2>
          <p>
            PandyClaw makes no representations or warranties regarding the accuracy or
            completeness of any security scan results. A passing scan does not guarantee that
            a server is secure, and a failing scan does not necessarily indicate an active
            vulnerability. You are solely responsible for decisions made based on scan
            results. PandyClaw disclaims all liability for any actions taken or not taken
            based on information provided by MCPGuard.
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">Intellectual Property</h2>
          <p>
            MCPGuard, including its design, code, and scanning methodologies, is the
            intellectual property of PandyClaw. Your scan results belong to you, but you
            grant PandyClaw a non-exclusive license to use anonymized, aggregated scan data
            to improve the service and publish security research.
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">Account Termination</h2>
          <p>
            PandyClaw reserves the right to suspend or terminate your access to MCPGuard at
            any time, with or without notice, for conduct that we determine violates these
            Terms of Service, is harmful to other users, or is otherwise objectionable.
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">Indemnification</h2>
          <p>
            You agree to indemnify, defend, and hold harmless PandyClaw and its
            officers, directors, employees, agents, licensors, and suppliers from
            and against any and all claims, liabilities, damages, judgments,
            awards, losses, costs, expenses, or fees (including reasonable
            attorneys&apos; fees) arising out of or relating to your violation of
            these Terms, your use of MCPGuard, any unauthorized scanning
            activities, or any activity related to your account.
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">
            Dispute Resolution &amp; Class Action Waiver
          </h2>
          <p className="mb-2">
            Any dispute arising out of or relating to these Terms or MCPGuard
            shall be resolved on an individual basis. You agree to waive any right
            to participate in a class action lawsuit or class-wide arbitration
            against PandyClaw.
          </p>
          <p>
            If for any reason a claim proceeds in court rather than in
            arbitration, you and PandyClaw each waive any right to a jury trial.
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">Severability</h2>
          <p>
            If any provision of these Terms is held to be invalid, illegal, or
            unenforceable, the remaining provisions shall remain in full force and
            effect. The invalid provision shall be modified to the minimum extent
            necessary to make it valid and enforceable.
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">Force Majeure</h2>
          <p>
            PandyClaw shall not be liable for any failure or delay in performance
            arising out of events beyond its reasonable control, including natural
            disasters, pandemic, internet or telecommunications failures, power
            outages, cyber attacks, war, terrorism, or other force majeure events.
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">Entire Agreement</h2>
          <p>
            These Terms, together with our Privacy Policy and any other legal
            notices published by PandyClaw, constitute the entire agreement
            between you and PandyClaw regarding your use of MCPGuard. These Terms
            supersede any prior agreements or understandings relating to the
            subject matter herein.
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">Assignment</h2>
          <p>
            PandyClaw may assign or transfer its rights and obligations under
            these Terms at any time without notice. You may not assign your rights
            or obligations without PandyClaw&apos;s prior written consent. Any
            attempted assignment in violation of this section is void.
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">Changes to Terms</h2>
          <p>
            We may modify these Terms of Service at any time. Changes will be posted on this
            page with an updated effective date. Your continued use of MCPGuard after changes
            are posted constitutes acceptance of the modified terms.
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">Governing Law</h2>
          <p>
            These Terms of Service are governed by and construed in accordance with
            applicable law, without regard to conflict of law principles.
          </p>
        </section>

        <section>
          <h2 className="mb-3 text-xl font-semibold text-white">Contact</h2>
          <p>
            For questions about these Terms of Service, contact us at{" "}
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
