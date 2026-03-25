import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Terms of Service — ReviewBot",
  description: "ReviewBot terms of service. Read the terms governing your use of our AI review response platform.",
};

export default function TermsPage() {
  return (
    <div className="max-w-3xl mx-auto px-6 py-16">
      <h1 className="text-3xl font-bold text-white mb-2">Terms of Service</h1>
      <p className="text-zinc-500 text-sm mb-10">Effective: March 25, 2026</p>

      <div className="space-y-8 text-zinc-300 leading-relaxed">
        <section>
          <h2 className="text-xl font-semibold text-white mb-3">Acceptance of Terms</h2>
          <p>
            By accessing or using ReviewBot, operated by PandyClaw (&quot;we,&quot; &quot;our,&quot;
            or &quot;us&quot;), you agree to be bound by these Terms of Service. If you do not agree
            to these terms, do not use the service. We reserve the right to update these terms at any
            time, and your continued use constitutes acceptance of any modifications.
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">Service Description</h2>
          <p>
            ReviewBot is an AI-powered platform that automatically generates responses to customer
            reviews on Google and Yelp in your brand voice. The service monitors your connected
            review platforms, analyzes incoming reviews, and drafts contextually appropriate responses
            that you can approve, edit, or publish automatically based on your configured preferences.
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">User Accounts</h2>
          <p>
            You must create an account to use ReviewBot. You are responsible for maintaining the
            confidentiality of your account credentials and for all activities that occur under your
            account. You agree to provide accurate and complete information during registration and to
            update your information as needed. You must notify us immediately of any unauthorized use
            of your account.
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">API Integrations</h2>
          <p>
            ReviewBot connects to third-party platforms including Google Business Profile and Yelp
            through their official APIs. By connecting these services, you authorize ReviewBot to
            access your review data and post responses on your behalf. You are responsible for
            ensuring that your use of ReviewBot complies with the terms of service of each connected
            platform. We are not responsible for changes to third-party APIs that may affect service
            functionality.
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">Acceptable Use</h2>
          <p className="mb-2">You agree not to use ReviewBot to:</p>
          <ul className="list-disc list-inside space-y-1 ml-2">
            <li>Violate any applicable laws or regulations</li>
            <li>Post fraudulent, misleading, or deceptive review responses</li>
            <li>Harass, threaten, or defame any individual or entity</li>
            <li>Interfere with or disrupt the service or its infrastructure</li>
            <li>Attempt to gain unauthorized access to other accounts or systems</li>
            <li>Use the service to generate spam or unsolicited communications</li>
            <li>Reverse-engineer, decompile, or disassemble any part of the service</li>
          </ul>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">AI-Generated Content</h2>
          <p>
            ReviewBot uses artificial intelligence to generate review responses. While we strive for
            high-quality, accurate, and appropriate outputs, AI-generated content may occasionally
            contain errors, inaccuracies, or inappropriate language. You are solely responsible for
            reviewing and approving all responses before they are published. PandyClaw is not liable
            for any damages arising from AI-generated content that you choose to publish. We
            recommend enabling manual approval mode for sensitive or high-stakes review categories.
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">Intellectual Property</h2>
          <p>
            All content, features, and functionality of ReviewBot (including but not limited to
            software, design, text, graphics, and logos) are the exclusive property of PandyClaw and
            are protected by copyright, trademark, and other intellectual property laws. You retain
            ownership of your business data and content you provide. You grant us a limited license
            to use your data solely to provide and improve the service.
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">Disclaimers</h2>
          <p>
            ReviewBot is provided &quot;as is&quot; and &quot;as available&quot; without warranties of
            any kind, either express or implied, including but not limited to implied warranties of
            merchantability, fitness for a particular purpose, and non-infringement. We do not
            warrant that the service will be uninterrupted, error-free, or secure. We do not
            guarantee any specific results from the use of the service.
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">Limitation of Liability</h2>
          <p>
            To the maximum extent permitted by law, PandyClaw shall not be liable for any indirect,
            incidental, special, consequential, or punitive damages, including but not limited to
            loss of profits, data, business opportunities, or goodwill, arising out of or related to
            your use of ReviewBot. Our total liability for any claims arising under these terms shall
            not exceed the amount you paid us in the twelve (12) months preceding the claim.
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">Termination</h2>
          <p>
            We may suspend or terminate your access to ReviewBot at any time, with or without cause,
            and with or without notice. You may terminate your account at any time by contacting us.
            Upon termination, your right to use the service ceases immediately. We may retain your
            data for a reasonable period as required by law or legitimate business purposes. Sections
            regarding intellectual property, disclaimers, limitation of liability, and governing law
            survive termination.
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">Governing Law</h2>
          <p>
            These Terms of Service shall be governed by and construed in accordance with the laws of
            the State of California, without regard to its conflict of law provisions. Any disputes
            arising from these terms or your use of ReviewBot shall be resolved in the state or
            federal courts located in California.
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">Indemnification</h2>
          <p>
            You agree to indemnify, defend, and hold harmless PandyClaw and its
            officers, directors, employees, agents, licensors, and suppliers from
            and against any and all claims, liabilities, damages, judgments,
            awards, losses, costs, expenses, or fees (including reasonable
            attorneys&apos; fees) arising out of or relating to your violation of
            these Terms, your use of ReviewBot, any content you publish through
            the service, or any activity related to your account.
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">
            Dispute Resolution &amp; Class Action Waiver
          </h2>
          <p className="mb-2">
            Any dispute arising out of or relating to these Terms or ReviewBot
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
          <h2 className="text-xl font-semibold text-white mb-3">Severability</h2>
          <p>
            If any provision of these Terms is held to be invalid, illegal, or
            unenforceable, the remaining provisions shall remain in full force and
            effect. The invalid provision shall be modified to the minimum extent
            necessary to make it valid and enforceable.
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">Force Majeure</h2>
          <p>
            PandyClaw shall not be liable for any failure or delay in performance
            arising out of events beyond its reasonable control, including natural
            disasters, pandemic, internet or telecommunications failures, power
            outages, cyber attacks, war, terrorism, or other force majeure events.
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">Entire Agreement</h2>
          <p>
            These Terms, together with our Privacy Policy and any other legal
            notices published by PandyClaw, constitute the entire agreement
            between you and PandyClaw regarding your use of ReviewBot. These Terms
            supersede any prior agreements or understandings relating to the
            subject matter herein.
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">Assignment</h2>
          <p>
            PandyClaw may assign or transfer its rights and obligations under
            these Terms at any time without notice. You may not assign your rights
            or obligations without PandyClaw&apos;s prior written consent. Any
            attempted assignment in violation of this section is void.
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">Changes to These Terms</h2>
          <p>
            We reserve the right to modify these Terms of Service at any time. We will notify you of
            material changes by posting the updated terms on this page and updating the effective
            date. Your continued use of ReviewBot after changes are posted constitutes your
            acceptance of the revised terms.
          </p>
        </section>

        <section>
          <h2 className="text-xl font-semibold text-white mb-3">Contact Us</h2>
          <p>
            If you have questions about these Terms of Service, please contact us at{" "}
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
