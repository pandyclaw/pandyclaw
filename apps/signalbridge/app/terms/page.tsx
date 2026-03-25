import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Terms of Service — SignalBridge",
  description:
    "Terms of Service for SignalBridge by PandyClaw. Read our terms before using the application.",
};

export default function TermsPage() {
  return (
    <div className="bg-zinc-950 text-zinc-300">
      <div className="max-w-3xl mx-auto px-6 py-16">
        <h1 className="text-3xl font-bold text-white mb-2">
          Terms of Service
        </h1>
        <p className="text-sm text-zinc-500 mb-10">
          Effective: March 25, 2026
        </p>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            1. Acceptance of Terms
          </h2>
          <p>
            By accessing or using SignalBridge, operated by PandyClaw
            (&quot;we,&quot; &quot;us,&quot; or &quot;our&quot;), you agree to be
            bound by these Terms of Service. If you do not agree to these terms,
            do not use the application. You must be at least 17 years of age to
            use SignalBridge due to the financial nature of the content.
          </p>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            2. Service Description
          </h2>
          <p>
            SignalBridge fuses prediction market data with stock technical
            analysis to surface trade ideas and market signals. The service
            aggregates publicly available data, applies quantitative analysis,
            and presents synthesized insights to users.
          </p>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            3. Financial Disclaimer
          </h2>
          <div className="bg-zinc-900 border border-zinc-700 rounded-lg p-4 space-y-3">
            <p className="text-white font-semibold">
              IMPORTANT: PLEASE READ CAREFULLY
            </p>
            <p>
              SignalBridge is{" "}
              <strong className="text-white">not investment advice</strong>.
              Nothing contained in this application constitutes a solicitation,
              recommendation, endorsement, or offer to buy or sell any
              securities, financial instruments, or other assets.
            </p>
            <p>
              PandyClaw is{" "}
              <strong className="text-white">
                not a registered broker-dealer, investment advisor, or financial
                planner
              </strong>
              . We are not registered with the Securities and Exchange Commission
              (SEC), the Financial Industry Regulatory Authority (FINRA), or any
              state or federal regulatory authority.
            </p>
            <p>
              All data, signals, probabilities, analysis, and trade ideas
              presented within SignalBridge are provided{" "}
              <strong className="text-white">
                for informational and educational purposes only
              </strong>
              . Past performance does not guarantee future results.
            </p>
            <p>
              <strong className="text-white">
                You use SignalBridge entirely at your own risk.
              </strong>{" "}
              Any trading or investment decisions you make are solely your
              responsibility. You should consult with a qualified financial
              advisor before making any investment decisions. PandyClaw shall not
              be held liable for any losses, damages, or costs arising from your
              reliance on information provided by SignalBridge.
            </p>
          </div>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            4. User Accounts
          </h2>
          <p className="mb-3">
            You are responsible for maintaining the confidentiality of your
            account credentials and for all activities that occur under your
            account. You agree to:
          </p>
          <ul className="list-disc list-inside space-y-1 ml-2">
            <li>Provide accurate and complete registration information</li>
            <li>Notify us immediately of any unauthorized account access</li>
            <li>Not share your account with others</li>
          </ul>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            5. Acceptable Use
          </h2>
          <p className="mb-3">You agree not to:</p>
          <ul className="list-disc list-inside space-y-1 ml-2">
            <li>
              Use SignalBridge for any unlawful purpose or in violation of any
              applicable laws
            </li>
            <li>
              Attempt to reverse-engineer, decompile, or disassemble the
              application
            </li>
            <li>
              Scrape, harvest, or collect data from the application through
              automated means without our consent
            </li>
            <li>
              Interfere with or disrupt the integrity or performance of the
              service
            </li>
            <li>
              Redistribute, resell, or sublicense any data or content from
              SignalBridge
            </li>
          </ul>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            6. Intellectual Property
          </h2>
          <p>
            All content, features, and functionality of SignalBridge -- including
            but not limited to text, graphics, logos, algorithms, and software --
            are the exclusive property of PandyClaw and are protected by
            copyright, trademark, and other intellectual property laws. You are
            granted a limited, non-exclusive, non-transferable license to use the
            application for personal, non-commercial purposes.
          </p>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            7. Disclaimers
          </h2>
          <p className="mb-3">
            SignalBridge is provided on an &quot;AS IS&quot; and &quot;AS
            AVAILABLE&quot; basis without warranties of any kind, whether express
            or implied, including but not limited to:
          </p>
          <ul className="list-disc list-inside space-y-1 ml-2">
            <li>
              Implied warranties of merchantability, fitness for a particular
              purpose, and non-infringement
            </li>
            <li>
              Accuracy, reliability, or completeness of any market data,
              predictions, or signals
            </li>
            <li>Uninterrupted or error-free operation of the service</li>
          </ul>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            8. Limitation of Liability
          </h2>
          <p>
            To the maximum extent permitted by applicable law, PandyClaw and its
            officers, directors, employees, and agents shall not be liable for
            any indirect, incidental, special, consequential, or punitive
            damages, including but not limited to loss of profits, data, or
            trading losses, arising out of or in connection with your use of
            SignalBridge, whether based on warranty, contract, tort, or any other
            legal theory, even if we have been advised of the possibility of such
            damages.
          </p>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            9. Termination
          </h2>
          <p>
            We reserve the right to suspend or terminate your access to
            SignalBridge at any time, with or without cause and with or without
            notice. Upon termination, your right to use the application ceases
            immediately. Provisions that by their nature should survive
            termination shall survive, including disclaimers, limitations of
            liability, and intellectual property rights.
          </p>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            10. Governing Law
          </h2>
          <p>
            These Terms shall be governed by and construed in accordance with the
            laws of the United States, without regard to conflict of law
            principles. Any disputes arising from these Terms or your use of
            SignalBridge shall be resolved in the appropriate courts.
          </p>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            11. Indemnification
          </h2>
          <p>
            You agree to indemnify, defend, and hold harmless PandyClaw and its
            officers, directors, employees, agents, licensors, and suppliers
            from and against any and all claims, liabilities, damages,
            judgments, awards, losses, costs, expenses, or fees (including
            reasonable attorneys&apos; fees) arising out of or relating to your
            violation of these Terms, your use of SignalBridge, any trading or
            investment decisions you make based on information from the service,
            or any activity related to your account.
          </p>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            12. Dispute Resolution &amp; Class Action Waiver
          </h2>
          <p className="mb-3">
            Any dispute arising out of or relating to these Terms or
            SignalBridge shall be resolved on an individual basis. You agree to
            waive any right to participate in a class action lawsuit or
            class-wide arbitration against PandyClaw.
          </p>
          <p>
            If for any reason a claim proceeds in court rather than in
            arbitration, you and PandyClaw each waive any right to a jury trial.
          </p>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            13. Severability
          </h2>
          <p>
            If any provision of these Terms is held to be invalid, illegal, or
            unenforceable, the remaining provisions shall remain in full force
            and effect. The invalid provision shall be modified to the minimum
            extent necessary to make it valid and enforceable.
          </p>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            14. Force Majeure
          </h2>
          <p>
            PandyClaw shall not be liable for any failure or delay in
            performance arising out of events beyond its reasonable control,
            including natural disasters, pandemic, internet or
            telecommunications failures, power outages, cyber attacks, war,
            terrorism, or other force majeure events.
          </p>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            15. Entire Agreement
          </h2>
          <p>
            These Terms, together with our Privacy Policy and any other legal
            notices published by PandyClaw, constitute the entire agreement
            between you and PandyClaw regarding your use of SignalBridge. These
            Terms supersede any prior agreements or understandings.
          </p>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            16. Assignment
          </h2>
          <p>
            PandyClaw may assign or transfer its rights and obligations under
            these Terms at any time without notice. You may not assign your
            rights or obligations without PandyClaw&apos;s prior written
            consent. Any attempted assignment in violation of this section is
            void.
          </p>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            17. Changes to Terms
          </h2>
          <p>
            We reserve the right to modify these Terms at any time. Updated
            terms will be posted on this page with a revised effective date. Your
            continued use of SignalBridge after changes constitutes acceptance of
            the new terms.
          </p>
        </section>

        <section className="mb-8">
          <h2 className="text-xl font-semibold text-white mb-3">
            18. Contact Us
          </h2>
          <p>
            If you have questions about these Terms, contact us at{" "}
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
