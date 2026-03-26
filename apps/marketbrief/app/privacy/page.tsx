import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Privacy Policy — MarketBrief",
  description: "Privacy Policy for MarketBrief by Axis Technologies LLC",
};

export default function PrivacyPolicy() {
  return (
    <div className="min-h-screen bg-zinc-950 text-gray-300">
      <div className="max-w-4xl mx-auto px-6 py-16">
        <h1 className="text-4xl font-bold text-white mb-2">Privacy Policy</h1>
        <p className="text-gray-400 mb-12">Last updated: March 25, 2026</p>

        <p className="text-gray-300 leading-relaxed mb-4">
          This Privacy Notice for <strong className="text-white">AXIS TECHNOLOGIES LLC</strong> (doing
          business as <strong className="text-white">MarketBrief</strong>) (&quot;we,&quot; &quot;us,&quot;
          or &quot;our&quot;), describes how and why we might collect, store, use, and/or share
          (&quot;process&quot;) your information when you use our services (&quot;Services&quot;),
          such as when you:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>
            Visit our website at{" "}
            <a
              href="https://marketbrief.vercel.app"
              className="text-blue-400 hover:text-blue-300 underline"
            >
              https://marketbrief.vercel.app
            </a>
            , or any website of ours that links to this Privacy Notice
          </li>
          <li>Engage with us in other related ways, including any sales, marketing, or events</li>
        </ul>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Questions or concerns?</strong> Reading this Privacy Notice
          will help you understand your privacy rights and choices. If you do not agree with our
          policies and practices, please do not use our Services. If you still have any questions or
          concerns, please contact us at{" "}
          <a
            href="mailto:axistechsupport@gmail.com"
            className="text-blue-400 hover:text-blue-300 underline"
          >
            axistechsupport@gmail.com
          </a>
          .
        </p>

        {/* TABLE OF CONTENTS */}
        <h2 className="text-2xl font-semibold text-white mt-12 mb-4">Table of Contents</h2>
        <ol className="list-decimal list-inside space-y-2 mb-4 text-gray-300">
          <li><a href="#section-1" className="text-blue-400 hover:text-blue-300 underline">WHAT INFORMATION DO WE COLLECT?</a></li>
          <li><a href="#section-2" className="text-blue-400 hover:text-blue-300 underline">HOW DO WE PROCESS YOUR INFORMATION?</a></li>
          <li><a href="#section-3" className="text-blue-400 hover:text-blue-300 underline">WHAT LEGAL BASES DO WE RELY ON TO PROCESS YOUR PERSONAL INFORMATION?</a></li>
          <li><a href="#section-4" className="text-blue-400 hover:text-blue-300 underline">WHEN AND WITH WHOM DO WE SHARE YOUR PERSONAL INFORMATION?</a></li>
          <li><a href="#section-5" className="text-blue-400 hover:text-blue-300 underline">DO WE USE COOKIES AND OTHER TRACKING TECHNOLOGIES?</a></li>
          <li><a href="#section-6" className="text-blue-400 hover:text-blue-300 underline">HOW DO WE HANDLE YOUR SOCIAL LOGINS?</a></li>
          <li><a href="#section-7" className="text-blue-400 hover:text-blue-300 underline">HOW LONG DO WE KEEP YOUR INFORMATION?</a></li>
          <li><a href="#section-8" className="text-blue-400 hover:text-blue-300 underline">HOW DO WE KEEP YOUR INFORMATION SAFE?</a></li>
          <li><a href="#section-9" className="text-blue-400 hover:text-blue-300 underline">DO WE COLLECT INFORMATION FROM MINORS?</a></li>
          <li><a href="#section-10" className="text-blue-400 hover:text-blue-300 underline">WHAT ARE YOUR PRIVACY RIGHTS?</a></li>
          <li><a href="#section-11" className="text-blue-400 hover:text-blue-300 underline">CONTROLS FOR DO-NOT-TRACK FEATURES</a></li>
          <li><a href="#section-12" className="text-blue-400 hover:text-blue-300 underline">DO UNITED STATES RESIDENTS HAVE SPECIFIC PRIVACY RIGHTS?</a></li>
          <li><a href="#section-13" className="text-blue-400 hover:text-blue-300 underline">ARTIFICIAL INTELLIGENCE AND FINANCIAL DATA</a></li>
          <li><a href="#section-14" className="text-blue-400 hover:text-blue-300 underline">DO WE MAKE UPDATES TO THIS NOTICE?</a></li>
          <li><a href="#section-15" className="text-blue-400 hover:text-blue-300 underline">HOW CAN YOU CONTACT US ABOUT THIS NOTICE?</a></li>
          <li><a href="#section-16" className="text-blue-400 hover:text-blue-300 underline">HOW CAN YOU REVIEW, UPDATE, OR DELETE THE DATA WE COLLECT FROM YOU?</a></li>
        </ol>

        {/* SECTION 1 */}
        <h2 id="section-1" className="text-2xl font-semibold text-white mt-12 mb-4">
          1. WHAT INFORMATION DO WE COLLECT?
        </h2>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">
          Personal information you disclose to us
        </h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We collect personal information that you
          voluntarily provide to us when you register on the Services, express an interest in
          obtaining information about us or our products and Services, when you participate in
          activities on the Services, or otherwise when you contact us.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Personal information provided by you.</strong> The personal
          information that we collect depends on the context of your interactions with us and the
          Services, the choices you make, and the products and features you use. The personal
          information we collect may include the following:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>Names</li>
          <li>Phone numbers</li>
          <li>Email addresses</li>
          <li>Mailing addresses</li>
          <li>Usernames</li>
          <li>Passwords</li>
          <li>Contact preferences</li>
          <li>Contact or authentication data</li>
          <li>Billing addresses</li>
          <li>Debit/credit card numbers</li>
          <li>Market data preferences and watchlists</li>
          <li>Briefing delivery preferences</li>
        </ul>

        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Sensitive Information.</strong> When necessary, with your
          consent or as otherwise permitted by applicable law, we process the following categories
          of sensitive information: financial data (account login information, payment card details).
        </p>

        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Payment Data.</strong> We may collect data necessary to
          process your payment if you choose to make purchases, such as your payment instrument
          number and the security code associated with your payment instrument. All payment data is
          stored by our payment processor, and you should review its privacy policies and contact
          the payment processor directly to respond to your questions.
        </p>

        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Social Media Login Data.</strong> We may provide you with
          the option to register with us using your existing social media account details, like your
          Facebook, X, or other social media account. If you choose to register in this way, we
          will collect certain profile information about you from the social media provider, as
          described in the section called &quot;HOW DO WE HANDLE YOUR SOCIAL LOGINS?&quot; below.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">
          Information automatically collected
        </h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> Some information — such as your Internet
          Protocol (IP) address and/or browser and device characteristics — is collected
          automatically when you visit our Services.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We automatically collect certain information when you visit, use, or navigate the
          Services. This information does not reveal your specific identity (like your name or
          contact information) but may include device and usage information, such as your IP address,
          browser and device characteristics, operating system, language preferences, referring URLs,
          device name, country, location, information about how and when you use our Services, and
          other technical information. This information is primarily needed to maintain the security
          and operation of our Services, and for our internal analytics and reporting purposes.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          Like many businesses, we also collect information through cookies and similar technologies.
          The information we collect includes:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>
            <strong className="text-white">Log and Usage Data.</strong> Log and usage data is
            service-related, diagnostic, usage, and performance information our servers automatically
            collect when you access or use our Services and which we record in log files. This log
            data may include your IP address, device information, browser type, and settings and
            information about your activity in the Services (such as the date/time stamps associated
            with your usage, pages and files viewed, searches, and other actions you take such as
            which features you use), device event information (such as system activity, error reports,
            and hardware settings).
          </li>
          <li>
            <strong className="text-white">Device Data.</strong> We collect device data such as
            information about your computer, phone, tablet, or other device you use to access the
            Services. Depending on the device used, this device data may include information such as
            your IP address (or proxy server), device and application identification numbers,
            location, browser type, hardware model, Internet service provider and/or mobile carrier,
            operating system, and system configuration information.
          </li>
          <li>
            <strong className="text-white">Location Data.</strong> We collect location data such as
            information about your device&apos;s location, which can be either precise or imprecise.
            How much information we collect depends on the type and settings of the device you use to
            access the Services. For example, we may use GPS and other technologies to collect
            geolocation data that tells us your current location (based on your IP address).
          </li>
        </ul>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">
          Categories of Personal Information Collected
        </h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          We have collected the following categories of personal information in the past twelve (12)
          months:
        </p>
        <div className="overflow-x-auto mb-4">
          <table className="w-full border-collapse border border-zinc-700 text-sm">
            <thead>
              <tr className="bg-zinc-900">
                <th className="border border-zinc-700 px-4 py-3 text-left text-white font-semibold">Category</th>
                <th className="border border-zinc-700 px-4 py-3 text-left text-white font-semibold">Examples</th>
                <th className="border border-zinc-700 px-4 py-3 text-center text-white font-semibold">Collected</th>
              </tr>
            </thead>
            <tbody className="bg-zinc-950">
              <tr>
                <td className="border border-zinc-700 px-4 py-3 text-gray-300">A. Identifiers</td>
                <td className="border border-zinc-700 px-4 py-3 text-gray-300">Contact details, such as real name, alias, postal address, telephone or mobile contact number, unique personal identifier, online identifier, Internet Protocol address, email address, and account name</td>
                <td className="border border-zinc-700 px-4 py-3 text-center text-green-400">Yes</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-3 text-gray-300">B. Personal information (CA Civil Code &sect; 1798.80)</td>
                <td className="border border-zinc-700 px-4 py-3 text-gray-300">Name, contact information, education, employment, employment history, and financial information</td>
                <td className="border border-zinc-700 px-4 py-3 text-center text-green-400">Yes</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-3 text-gray-300">C. Protected classification characteristics</td>
                <td className="border border-zinc-700 px-4 py-3 text-gray-300">Gender, age, date of birth, race and ethnicity, national origin, marital status, and other demographic data</td>
                <td className="border border-zinc-700 px-4 py-3 text-center text-red-400">No</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-3 text-gray-300">D. Commercial information</td>
                <td className="border border-zinc-700 px-4 py-3 text-gray-300">Transaction information, purchase history, financial details, and payment information</td>
                <td className="border border-zinc-700 px-4 py-3 text-center text-green-400">Yes</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-3 text-gray-300">E. Biometric information</td>
                <td className="border border-zinc-700 px-4 py-3 text-gray-300">Fingerprints, voiceprints, iris scans, and other biometric identifiers</td>
                <td className="border border-zinc-700 px-4 py-3 text-center text-red-400">No</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-3 text-gray-300">F. Internet or other similar network activity</td>
                <td className="border border-zinc-700 px-4 py-3 text-gray-300">Browsing history, search history, online behavior, interest data, and interactions with our and other websites, applications, systems, and advertisements</td>
                <td className="border border-zinc-700 px-4 py-3 text-center text-green-400">Yes</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-3 text-gray-300">G. Geolocation data</td>
                <td className="border border-zinc-700 px-4 py-3 text-gray-300">Device location</td>
                <td className="border border-zinc-700 px-4 py-3 text-center text-green-400">Yes</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-3 text-gray-300">H. Audio, electronic, visual, thermal, olfactory, or similar information</td>
                <td className="border border-zinc-700 px-4 py-3 text-gray-300">Images, audio, video, and recordings created in connection with our business activities</td>
                <td className="border border-zinc-700 px-4 py-3 text-center text-red-400">No</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-3 text-gray-300">I. Professional or employment-related information</td>
                <td className="border border-zinc-700 px-4 py-3 text-gray-300">Business contact details, job title, work history, and professional qualifications</td>
                <td className="border border-zinc-700 px-4 py-3 text-center text-red-400">No</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-3 text-gray-300">J. Education information</td>
                <td className="border border-zinc-700 px-4 py-3 text-gray-300">Student records and directory information</td>
                <td className="border border-zinc-700 px-4 py-3 text-center text-red-400">No</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-3 text-gray-300">K. Inferences drawn from collected personal information</td>
                <td className="border border-zinc-700 px-4 py-3 text-gray-300">Inferences drawn from any of the collected personal information listed above to create a profile or summary about, for example, an individual&apos;s preferences, characteristics, and behavior</td>
                <td className="border border-zinc-700 px-4 py-3 text-center text-green-400">Yes</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-3 text-gray-300">L. Sensitive personal information</td>
                <td className="border border-zinc-700 px-4 py-3 text-gray-300">Account login information, financial account information</td>
                <td className="border border-zinc-700 px-4 py-3 text-center text-green-400">Yes</td>
              </tr>
            </tbody>
          </table>
        </div>

        <p className="text-gray-300 leading-relaxed mb-4">
          We will use and retain the collected personal information as needed to provide the Services
          or for as long as the user has an account with us, and for a reasonable period thereafter
          as necessary to comply with our legal obligations, resolve disputes, and enforce our
          agreements.
        </p>

        {/* SECTION 2 */}
        <h2 id="section-2" className="text-2xl font-semibold text-white mt-12 mb-4">
          2. HOW DO WE PROCESS YOUR INFORMATION?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We process your information to provide,
          improve, and administer our Services, communicate with you, for security and fraud
          prevention, and to comply with law. We may also process your information for other purposes
          with your consent.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We process your personal information for a variety of reasons, depending on how you
          interact with our Services, including:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>To facilitate account creation and authentication and otherwise manage user accounts</li>
          <li>To deliver and facilitate delivery of services to the user, including AI-curated market briefings</li>
          <li>To respond to user inquiries/offer support to users</li>
          <li>To send administrative information to you, such as changes to our terms, conditions, and policies</li>
          <li>To fulfill and manage your orders, payments, returns, and exchanges</li>
          <li>To enable user-to-user communications</li>
          <li>To request feedback and to contact you about your use of our Services</li>
          <li>To send you marketing and promotional communications (with your consent where required)</li>
          <li>To deliver targeted advertising to you</li>
          <li>To protect our Services, including fraud monitoring and prevention</li>
          <li>To identify usage trends so we can improve our Services</li>
          <li>To determine the effectiveness of our marketing and promotional campaigns</li>
          <li>To save or protect an individual&apos;s vital interest, such as to prevent harm</li>
          <li>To personalize AI-generated market briefings based on your preferences and interaction patterns</li>
        </ul>

        {/* SECTION 3 */}
        <h2 id="section-3" className="text-2xl font-semibold text-white mt-12 mb-4">
          3. WHAT LEGAL BASES DO WE RELY ON TO PROCESS YOUR PERSONAL INFORMATION?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We only process your personal information
          when we believe it is necessary and we have a valid legal reason (i.e., legal basis) to do
          so under applicable law, like with your consent, to comply with laws, to provide you with
          services to enter into or fulfill our contractual obligations, to protect your rights, or
          to fulfill our legitimate business interests.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">
          If you are located in the EU or UK
        </h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          The General Data Protection Regulation (GDPR) and UK GDPR require us to explain the valid
          legal bases we rely on in order to process your personal information. As such, we may rely
          on the following legal bases to process your personal information:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li><strong className="text-white">Consent.</strong> We may process your information if you have given us permission to use your personal information for a specific purpose. You can withdraw your consent at any time.</li>
          <li><strong className="text-white">Performance of a Contract.</strong> We may process your personal information when we believe it is necessary to fulfill our contractual obligations to you, including providing our Services or at your request prior to entering into a contract with you.</li>
          <li><strong className="text-white">Legitimate Interests.</strong> We may process your information when we believe it is reasonably necessary to achieve our legitimate business interests and those interests do not outweigh your interests and fundamental rights and freedoms.</li>
          <li><strong className="text-white">Legal Obligations.</strong> We may process your information where we believe it is necessary for compliance with our legal obligations, such as to cooperate with a law enforcement body or regulatory agency.</li>
          <li><strong className="text-white">Vital Interests.</strong> We may process your information where we believe it is necessary to protect your vital interests or the vital interests of a third party.</li>
        </ul>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">
          If you are located in Canada
        </h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          We may process your information if you have given us specific permission (i.e., express
          consent) to use your personal information for a specific purpose, or in situations where
          your permission can be inferred (i.e., implied consent). You can withdraw your consent at
          any time. In some exceptional cases, we may be legally permitted under applicable law to
          process your information without your consent, including when collection is clearly in the
          interests of an individual and consent cannot be obtained in a timely way, for business
          transactions, or for compliance with a subpoena, warrant, court order, or rules of court.
        </p>

        {/* SECTION 4 */}
        <h2 id="section-4" className="text-2xl font-semibold text-white mt-12 mb-4">
          4. WHEN AND WITH WHOM DO WE SHARE YOUR PERSONAL INFORMATION?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We may share information in specific
          situations described in this section and/or with the following third parties.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We may need to share your personal information in the following situations:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li><strong className="text-white">Business Transfers.</strong> We may share or transfer your information in connection with, or during negotiations of, any merger, sale of company assets, financing, or acquisition of all or a portion of our business to another company.</li>
          <li><strong className="text-white">When we use Google Analytics.</strong> We may share your information with Google Analytics to track and analyze the use of the Services. The Google Analytics Advertising Features that we may use include Google Analytics Demographics and Interests Reporting. To opt out of being tracked by Google Analytics across the Services, visit <a href="https://tools.google.com/dlpage/gaoptout" className="text-blue-400 hover:text-blue-300 underline">https://tools.google.com/dlpage/gaoptout</a>.</li>
          <li><strong className="text-white">Affiliates.</strong> We may share your information with our affiliates, in which case we will require those affiliates to honor this Privacy Notice.</li>
          <li><strong className="text-white">Business Partners.</strong> We may share your information with our business partners to offer you certain products, services, or promotions.</li>
          <li><strong className="text-white">AI Service Providers.</strong> We may share limited data with third-party AI service providers that help us generate and curate market briefing content. These providers are contractually obligated to protect your information.</li>
          <li><strong className="text-white">Market Data Providers.</strong> We may share limited usage analytics with market data providers to facilitate the delivery of real-time and delayed market data through our Services.</li>
        </ul>

        {/* SECTION 5 */}
        <h2 id="section-5" className="text-2xl font-semibold text-white mt-12 mb-4">
          5. DO WE USE COOKIES AND OTHER TRACKING TECHNOLOGIES?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We may use cookies and other tracking
          technologies to collect and store your information.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We may use cookies and similar tracking technologies (like web beacons and pixels) to
          gather information when you interact with our Services. Some online tracking technologies
          help us maintain the security of our Services and your account, prevent crashes, fix bugs,
          save your preferences, and assist with basic site functions.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We also permit third parties and service providers to use online tracking technologies on
          our Services for analytics and advertising, including to help manage and display
          advertisements, to tailor advertisements to your interests, or to send abandoned shopping
          cart reminders (depending on your communication preferences). The third parties and service
          providers use their technology to provide advertising about products and services tailored
          to your interests which may appear either on our Services or on other websites.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          Specific information about how we use such technologies and how you can refuse certain
          cookies is set out in our Cookie Notice. To the extent any personal information is
          collected through cookies, our Privacy Notice applies in addition to our Cookie Notice.
        </p>

        {/* SECTION 6 */}
        <h2 id="section-6" className="text-2xl font-semibold text-white mt-12 mb-4">
          6. HOW DO WE HANDLE YOUR SOCIAL LOGINS?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> If you choose to register or log in to
          our Services using a social media account, we may have access to certain information about
          you.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          Our Services offer you the ability to register and log in using your third-party social
          media account details (like your Facebook or X logins). Where you choose to do this, we
          will receive certain profile information about you from your social media provider. The
          profile information we receive may vary depending on the social media provider concerned,
          but will often include your name, email address, friends list, and profile picture, as well
          as other information you choose to make public on such a social media platform.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We will use the information we receive only for the purposes that are described in this
          Privacy Notice or that are otherwise made clear to you on the relevant Services. Please
          note that we do not control, and are not responsible for, other uses of your personal
          information by your third-party social media provider. We recommend that you review their
          privacy notice to understand how they collect, use, and share your personal information,
          and how you can set your privacy preferences on their sites and apps.
        </p>

        {/* SECTION 7 */}
        <h2 id="section-7" className="text-2xl font-semibold text-white mt-12 mb-4">
          7. HOW LONG DO WE KEEP YOUR INFORMATION?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We keep your information for as long as
          necessary to fulfill the purposes outlined in this Privacy Notice unless otherwise required
          by law.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We will only keep your personal information for as long as it is necessary for the purposes
          set out in this Privacy Notice, unless a longer retention period is required or permitted by
          law (such as tax, accounting, or other legal requirements). No purpose in this notice will
          require us keeping your personal information for longer than the period of time in which
          users have an account with us, plus an additional 90 days following account deletion.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          When we have no ongoing legitimate business need to process your personal information, we
          will either delete or anonymize such information, or, if this is not possible (for example,
          because your personal information has been stored in backup archives), then we will securely
          store your personal information and isolate it from any further processing until deletion is
          possible.
        </p>

        {/* SECTION 8 */}
        <h2 id="section-8" className="text-2xl font-semibold text-white mt-12 mb-4">
          8. HOW DO WE KEEP YOUR INFORMATION SAFE?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We aim to protect your personal
          information through a system of organizational and technical security measures.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We have implemented appropriate and reasonable technical and organizational security
          measures designed to protect the security of any personal information we process. However,
          despite our safeguards and efforts to secure your information, no electronic transmission
          over the Internet or information storage technology can be guaranteed to be 100% secure,
          so we cannot promise or guarantee that hackers, cybercriminals, or other unauthorized third
          parties will not be able to defeat our security and improperly collect, access, steal, or
          modify your information. Although we will do our best to protect your personal information,
          transmission of personal information to and from our Services is at your own risk. You
          should only access the Services within a secure environment.
        </p>

        {/* SECTION 9 */}
        <h2 id="section-9" className="text-2xl font-semibold text-white mt-12 mb-4">
          9. DO WE COLLECT INFORMATION FROM MINORS?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We do not knowingly collect data from or
          market to children under 18 years of age.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We do not knowingly collect, solicit data from, or market to children under 18 years of
          age, nor do we knowingly sell such personal information. By using the Services, you
          represent that you are at least 18 or that you are the parent or guardian of such a minor
          and consent to such minor dependent&apos;s use of the Services. If we learn that personal
          information from users less than 18 years of age has been collected, we will deactivate the
          account and take reasonable measures to promptly delete such data from our records. If you
          become aware of any data we may have collected from children under age 18, please contact
          us at{" "}
          <a
            href="mailto:axistechsupport@gmail.com"
            className="text-blue-400 hover:text-blue-300 underline"
          >
            axistechsupport@gmail.com
          </a>
          .
        </p>

        {/* SECTION 10 */}
        <h2 id="section-10" className="text-2xl font-semibold text-white mt-12 mb-4">
          10. WHAT ARE YOUR PRIVACY RIGHTS?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> Depending on your state of residence in
          the US or in some regions, such as the European Economic Area (EEA), United Kingdom (UK),
          Switzerland, and Canada, you have rights that allow you greater access to and control over
          your personal information. You may review, change, or terminate your account at any time,
          depending on your country, province, or state of residence.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          In some regions (like the EEA, UK, Switzerland, and Canada), you have certain rights under
          applicable data protection laws. These may include the right (i) to request access and
          obtain a copy of your personal information, (ii) to request rectification or erasure,
          (iii) to restrict the processing of your personal information, (iv) if applicable, to data
          portability, and (v) not to be subject to automated decision-making. In certain
          circumstances, you may also have the right to object to the processing of your personal
          information.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you are a resident in the European Economic Area and you believe we are unlawfully
          processing your personal information, you also have the right to complain to your{" "}
          <a
            href="https://ec.europa.eu/justice/data-protection/bodies/authorities/index_en.htm"
            className="text-blue-400 hover:text-blue-300 underline"
            target="_blank"
            rel="noopener noreferrer"
          >
            Member State data protection authority
          </a>{" "}
          or{" "}
          <a
            href="https://ico.org.uk/make-a-complaint/data-protection-complaints/data-protection-complaints/"
            className="text-blue-400 hover:text-blue-300 underline"
            target="_blank"
            rel="noopener noreferrer"
          >
            UK data protection authority
          </a>
          .
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you are a resident in Switzerland, you may contact the{" "}
          <a
            href="https://www.edoeb.admin.ch/edoeb/en/home.html"
            className="text-blue-400 hover:text-blue-300 underline"
            target="_blank"
            rel="noopener noreferrer"
          >
            Federal Data Protection and Information Commissioner
          </a>
          .
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Withdrawing your consent</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          If we are relying on your consent to process your personal information, which may be
          express and/or implied consent depending on the applicable law, you have the right to
          withdraw your consent at any time. You can withdraw your consent at any time by contacting
          us using the contact details provided in the section &quot;HOW CAN YOU CONTACT US ABOUT
          THIS NOTICE?&quot; below. However, please note that this will not affect the lawfulness of
          the processing before its withdrawal nor, when applicable law allows, will it affect the
          processing of your personal information conducted in reliance on lawful processing grounds
          other than consent.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">
          Opting out of marketing and promotional communications
        </h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          You can unsubscribe from our marketing and promotional communications at any time by
          clicking on the unsubscribe link in the emails that we send, or by contacting us using the
          details provided in the section &quot;HOW CAN YOU CONTACT US ABOUT THIS NOTICE?&quot;
          below. You will then be removed from the marketing lists. However, we may still communicate
          with you — for example, to send you service-related messages that are necessary for the
          administration and use of your account, to respond to service requests, or for other
          non-marketing purposes.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Account information</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you would at any time like to review or change the information in your account or
          terminate your account, you can log in to your account settings and update your user
          account, or contact us using the contact information provided. Upon your request to
          terminate your account, we will deactivate or delete your account and information from our
          active databases. However, we may retain some information in our files to prevent fraud,
          troubleshoot problems, assist with any investigations, enforce our legal terms, and/or
          comply with applicable legal requirements.
        </p>

        {/* SECTION 11 */}
        <h2 id="section-11" className="text-2xl font-semibold text-white mt-12 mb-4">
          11. CONTROLS FOR DO-NOT-TRACK FEATURES
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          Most web browsers and some mobile operating systems and mobile applications include a
          Do-Not-Track (&quot;DNT&quot;) feature or setting you can activate to signal your privacy
          preference not to have data about your online browsing activities monitored and collected.
          At this stage, no uniform technology standard for recognizing and implementing DNT signals
          has been finalized. As such, we do not currently respond to DNT browser signals or any
          other mechanism that automatically communicates your choice not to be tracked online. If a
          standard for online tracking is adopted that we must follow in the future, we will inform
          you about that practice in a revised version of this Privacy Notice.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          California law requires us to let you know how we respond to web browser DNT signals.
          Because there currently is not an industry or legal standard for recognizing or honoring DNT
          signals, we do not respond to them at this time.
        </p>

        {/* SECTION 12 */}
        <h2 id="section-12" className="text-2xl font-semibold text-white mt-12 mb-4">
          12. DO UNITED STATES RESIDENTS HAVE SPECIFIC PRIVACY RIGHTS?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> If you are a resident of California,
          Colorado, Connecticut, Delaware, Florida, Indiana, Iowa, Kentucky, Maryland, Minnesota,
          Montana, Nebraska, New Hampshire, New Jersey, Oregon, Tennessee, Texas, Utah, or Virginia,
          you may have additional rights regarding your personal data. Learn more about your state
          privacy rights below.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">
          California Residents (CCPA/CPRA)
        </h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          California Civil Code Section 1798.83, also known as the &quot;Shine The Light&quot; law,
          permits our users who are California residents to request and obtain from us, once a year
          and free of charge, information about categories of personal information (if any) we
          disclosed to third parties for direct marketing purposes and the names and addresses of
          all third parties with which we shared personal information in the immediately preceding
          calendar year. If you are a California resident and would like to make such a request,
          please submit your request in writing to us using the contact information provided below.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you are under 18 years of age, reside in California, and have a registered account with
          the Services, you have the right to request removal of unwanted data that you publicly post
          on the Services. To request removal of such data, please contact us using the contact
          information provided below and include the email address associated with your account and a
          statement that you reside in California. We will make sure the data is not publicly
          displayed on the Services, but please be aware that the data may not be completely or
          comprehensively removed from all our systems (e.g., backups, etc.).
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">CCPA Privacy Notice.</strong> This section supplements the
          information contained in this Privacy Notice and applies solely to all visitors, users, and
          others who reside in the State of California. Under the California Consumer Privacy Act
          (CCPA) as amended by the California Privacy Rights Act (CPRA), you have the following
          rights:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li><strong className="text-white">Right to Know.</strong> You have the right to request that we disclose the categories and specific pieces of personal information we have collected about you, the categories of sources from which the information is collected, the business or commercial purpose for collecting or selling the information, and the categories of third parties with whom we share personal information.</li>
          <li><strong className="text-white">Right to Delete.</strong> You have the right to request the deletion of your personal information that we have collected, subject to certain exceptions.</li>
          <li><strong className="text-white">Right to Correct.</strong> You have the right to request correction of inaccurate personal information that we maintain about you.</li>
          <li><strong className="text-white">Right to Opt-Out of Sale or Sharing.</strong> You have the right to opt out of the sale or sharing of your personal information. We do not sell your personal information. If we ever begin to sell personal information, we will provide a &quot;Do Not Sell or Share My Personal Information&quot; link on our website.</li>
          <li><strong className="text-white">Right to Non-Discrimination.</strong> You have the right not to receive discriminatory treatment for exercising any of your CCPA/CPRA rights. We will not discriminate against you for exercising any of your rights.</li>
          <li><strong className="text-white">Right to Limit Use of Sensitive Personal Information.</strong> You have the right to direct us to limit the use and disclosure of your sensitive personal information to that use which is necessary to perform the Services or provide the goods reasonably expected.</li>
        </ul>

        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">CCPA Metrics Disclosure.</strong> In accordance with the
          CCPA, we are required to disclose metrics regarding consumer requests received in the
          preceding calendar year. During the preceding calendar year, we received and processed
          consumer requests related to disclosure, deletion, and opt-out of sale. We responded to
          all verifiable consumer requests within 45 days of receipt, or within any applicable
          extension period. We will update these metrics annually and make them available upon
          request.
        </p>

        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Do Not Sell or Share My Personal Information.</strong> We
          do not sell your personal information as traditionally defined. However, under the broad
          definition of &quot;sale&quot; or &quot;sharing&quot; under the CCPA/CPRA, certain data
          transfers to third-party advertising partners for cross-context behavioral advertising may
          constitute a &quot;share.&quot; If you wish to opt out of this type of sharing, you may
          contact us at{" "}
          <a
            href="mailto:axistechsupport@gmail.com"
            className="text-blue-400 hover:text-blue-300 underline"
          >
            axistechsupport@gmail.com
          </a>{" "}
          to submit your request. You may also use an opt-out preference signal, such as the Global
          Privacy Control (&quot;GPC&quot;), to opt out of the sharing of your personal information.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Minnesota Residents</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you are a Minnesota resident, you have the right to request access to and a copy of your
          personal data, the right to request correction or deletion, the right to restrict
          processing, and the right to opt out of the sale of your personal data, targeted
          advertising, and certain profiling activities. You may exercise these rights by contacting
          us at{" "}
          <a
            href="mailto:axistechsupport@gmail.com"
            className="text-blue-400 hover:text-blue-300 underline"
          >
            axistechsupport@gmail.com
          </a>
          .
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Delaware Residents</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          Under the Delaware Personal Data Privacy Act, Delaware residents have the right to confirm
          whether we are processing their personal data, access that data, correct inaccuracies,
          request deletion, obtain a portable copy, and opt out of targeted advertising, sale of
          personal data, and profiling. To exercise these rights, please contact us at{" "}
          <a
            href="mailto:axistechsupport@gmail.com"
            className="text-blue-400 hover:text-blue-300 underline"
          >
            axistechsupport@gmail.com
          </a>
          .
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Maryland Residents</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          Under the Maryland Online Data Privacy Act, Maryland residents have the right to access,
          correct, delete, and obtain a portable copy of their personal data. You also have the right
          to opt out of the sale of personal data, targeted advertising, and profiling. Maryland law
          also restricts the processing of sensitive data without consent. To exercise these rights,
          contact us at{" "}
          <a
            href="mailto:axistechsupport@gmail.com"
            className="text-blue-400 hover:text-blue-300 underline"
          >
            axistechsupport@gmail.com
          </a>
          .
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Oregon Residents</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          Under the Oregon Consumer Privacy Act, Oregon residents have the right to know what
          personal data we collect, to access and obtain a copy of that data, to request correction
          or deletion, and to opt out of the sale of personal data, targeted advertising, and
          profiling. To exercise these rights, contact us at{" "}
          <a
            href="mailto:axistechsupport@gmail.com"
            className="text-blue-400 hover:text-blue-300 underline"
          >
            axistechsupport@gmail.com
          </a>
          .
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Connecticut Residents</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          Under the Connecticut Data Privacy Act (CTDPA), Connecticut residents have the right to
          access, correct, delete, and obtain a portable copy of their personal data. You also have
          the right to opt out of the sale of personal data, targeted advertising, and profiling
          in furtherance of decisions that produce legal or similarly significant effects. To exercise
          these rights, contact us at{" "}
          <a
            href="mailto:axistechsupport@gmail.com"
            className="text-blue-400 hover:text-blue-300 underline"
          >
            axistechsupport@gmail.com
          </a>
          .
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Florida Residents</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          Under the Florida Digital Bill of Rights, Florida residents have the right to access,
          correct, and delete personal data, the right to obtain a portable copy of data, and the
          right to opt out of the sale of personal data, targeted advertising, and certain profiling.
          To exercise these rights, please contact us at{" "}
          <a
            href="mailto:axistechsupport@gmail.com"
            className="text-blue-400 hover:text-blue-300 underline"
          >
            axistechsupport@gmail.com
          </a>
          .
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">
          Exercising Your Rights — All US Residents
        </h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          To exercise any of the rights described above, you may submit a verifiable consumer request
          by contacting us at{" "}
          <a
            href="mailto:axistechsupport@gmail.com"
            className="text-blue-400 hover:text-blue-300 underline"
          >
            axistechsupport@gmail.com
          </a>
          . We will respond to your request within 45 days. If we need more time (up to an
          additional 45 days), we will inform you of the reason and extension period in writing. You
          may designate an authorized agent to make a request on your behalf. We may deny a request
          from an authorized agent who does not submit proof of authorization from you. We will not
          discriminate against you for exercising any of your privacy rights.
        </p>

        {/* SECTION 13 */}
        <h2 id="section-13" className="text-2xl font-semibold text-white mt-12 mb-4">
          13. ARTIFICIAL INTELLIGENCE AND FINANCIAL DATA
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> MarketBrief uses artificial intelligence
          to generate market briefings and analysis. This section explains how AI is used and
          important financial disclaimers regarding our service.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">
          AI Disclosure
        </h3>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>MarketBrief uses artificial intelligence to curate, analyze, and summarize market data and news for delivery in your daily briefing.</li>
          <li>AI-generated market analysis may contain errors or inaccuracies. We do not guarantee the accuracy, completeness, or reliability of any AI-generated content.</li>
          <li>Market briefings are generated by AI systems and should not be treated as expert financial analysis or as a substitute for professional financial advice.</li>
          <li>Your reading preferences and interaction data may be used to personalize AI-generated content, including which sectors, instruments, and market themes are featured in your briefing.</li>
          <li>We use third-party AI service providers to generate and curate briefing content. These providers are bound by data processing agreements that restrict their use of your data.</li>
          <li>We do not use your personal data to train AI models. Your information is used solely for generating and personalizing your market briefings.</li>
        </ul>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">
          Financial Data Disclaimer
        </h3>
        <div className="bg-zinc-900 border border-yellow-600/50 rounded-lg p-6 mb-4">
          <p className="text-gray-300 leading-relaxed mb-4">
            <strong className="text-white">NOT FINANCIAL ADVICE.</strong> For informational and
            educational purposes only. Past performance does not guarantee future results.
          </p>
          <ul className="list-disc list-inside space-y-2 text-gray-300">
            <li>MarketBrief is NOT a registered investment advisor, broker-dealer, or financial planner. We are not registered with any financial regulatory authority in any jurisdiction.</li>
            <li>All market data, analysis, and briefings provided through our Services are for informational and educational purposes only and do not constitute financial advice of any kind.</li>
            <li>Nothing in our briefings constitutes a recommendation to buy, sell, or hold any security, commodity, cryptocurrency, or other financial instrument.</li>
            <li>Past performance of any mentioned security, strategy, or market indicator does not guarantee future results. Markets are inherently unpredictable.</li>
            <li>Market data presented in our briefings may be delayed and is not guaranteed to be accurate or complete. Real-time data should be obtained from your broker or financial data provider.</li>
            <li>You should consult a qualified financial professional before making any investment decisions. We strongly encourage you to do your own research and due diligence.</li>
            <li>We are not responsible for any trading losses, financial losses, or other damages incurred based on information provided through our Services or any actions taken in reliance on our briefings.</li>
          </ul>
        </div>

        <p className="text-gray-300 leading-relaxed mb-4">
          By using MarketBrief, you acknowledge and agree that any market data, analysis, or
          briefings are provided on an &quot;as is&quot; basis for general informational purposes
          only. You assume full responsibility for any investment or trading decisions you make. The
          inclusion of any specific security, company, or financial product in our briefings does not
          constitute an endorsement or recommendation.
        </p>

        {/* SECTION 14 */}
        <h2 id="section-14" className="text-2xl font-semibold text-white mt-12 mb-4">
          14. DO WE MAKE UPDATES TO THIS NOTICE?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> Yes, we will update this notice as
          necessary to stay compliant with relevant laws.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We may update this Privacy Notice from time to time. The updated version will be indicated
          by an updated &quot;Last updated&quot; date at the top of this Privacy Notice. If we make
          material changes to this Privacy Notice, we may notify you either by prominently posting a
          notice of such changes or by directly sending you a notification. We encourage you to
          review this Privacy Notice frequently to be informed of how we are protecting your
          information.
        </p>

        {/* SECTION 15 */}
        <h2 id="section-15" className="text-2xl font-semibold text-white mt-12 mb-4">
          15. HOW CAN YOU CONTACT US ABOUT THIS NOTICE?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you have questions or comments about this notice, you may email us at{" "}
          <a
            href="mailto:axistechsupport@gmail.com"
            className="text-blue-400 hover:text-blue-300 underline"
          >
            axistechsupport@gmail.com
          </a>{" "}
          or contact us by post at:
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">AXIS TECHNOLOGIES LLC</strong>
          <br />
          339 Market St
          <br />
          Saddle Brook, NJ 07663
          <br />
          United States
          <br />
          <a
            href="mailto:axistechsupport@gmail.com"
            className="text-blue-400 hover:text-blue-300 underline"
          >
            axistechsupport@gmail.com
          </a>
        </p>

        {/* SECTION 16 */}
        <h2 id="section-16" className="text-2xl font-semibold text-white mt-12 mb-4">
          16. HOW CAN YOU REVIEW, UPDATE, OR DELETE THE DATA WE COLLECT FROM YOU?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          Based on the applicable laws of your country or state of residence in the US, you may have
          the right to request access to the personal information we collect from you, details about
          how we have processed it, correct inaccuracies, or delete your personal information. You
          may also have the right to withdraw your consent to our processing of your personal
          information. These rights may be limited in some circumstances by applicable law.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          To request to review, update, or delete your personal information, please email us at{" "}
          <a
            href="mailto:axistechsupport@gmail.com"
            className="text-blue-400 hover:text-blue-300 underline"
          >
            axistechsupport@gmail.com
          </a>
          . We will respond to your request within 30 days.
        </p>

        <div className="border-t border-zinc-800 mt-16 pt-8">
          <p className="text-gray-500 text-sm text-center">
            &copy; {new Date().getFullYear()} AXIS TECHNOLOGIES LLC. All rights reserved.
          </p>
        </div>
      </div>
    </div>
  );
}
