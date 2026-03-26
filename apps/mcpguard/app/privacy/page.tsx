import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Privacy Policy — MCPGuard",
  description: "Privacy Policy for MCPGuard by Axis Technologies LLC",
};

export default function PrivacyPolicy() {
  return (
    <div className="min-h-screen bg-zinc-950 text-gray-300">
      <div className="max-w-4xl mx-auto px-6 py-16">
        <h1 className="text-4xl font-bold text-white mb-2">Privacy Policy</h1>
        <p className="text-gray-400 mb-12">Last updated: March 25, 2026</p>

        <p className="text-gray-300 leading-relaxed mb-4">
          This Privacy Notice for <strong className="text-white">AXIS TECHNOLOGIES LLC</strong> (doing
          business as MCPGuard) (&quot;we,&quot; &quot;us,&quot; or &quot;our&quot;), describes how and why
          we might collect, store, use, and/or share (&quot;process&quot;) your information when you use
          our services (&quot;Services&quot;), such as when you:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>
            Visit our website at{" "}
            <a
              href="https://mcpguard.vercel.app"
              className="text-blue-400 hover:text-blue-300 underline"
            >
              https://mcpguard.vercel.app
            </a>
            , or any website of ours that links to this Privacy Notice
          </li>
          <li>Use MCPGuard, a security scanner for MCP (Model Context Protocol) server endpoints</li>
          <li>Engage with us in other related ways, including any sales, marketing, or events</li>
        </ul>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Questions or concerns?</strong> Reading this Privacy Notice will
          help you understand your privacy rights and choices. If you do not agree with our policies and
          practices, please do not use our Services. If you still have any questions or concerns, please
          contact us at{" "}
          <a
            href="mailto:axistechsupport@gmail.com"
            className="text-blue-400 hover:text-blue-300 underline"
          >
            axistechsupport@gmail.com
          </a>
          .
        </p>

        {/* Table of Contents */}
        <div className="mt-12 mb-12">
          <h2 className="text-2xl font-semibold text-white mb-4">TABLE OF CONTENTS</h2>
          <ol className="list-decimal list-inside space-y-2 text-blue-400">
            <li><a href="#section-1" className="hover:text-blue-300 underline">WHAT INFORMATION DO WE COLLECT?</a></li>
            <li><a href="#section-2" className="hover:text-blue-300 underline">HOW DO WE PROCESS YOUR INFORMATION?</a></li>
            <li><a href="#section-3" className="hover:text-blue-300 underline">WHAT LEGAL BASES DO WE RELY ON TO PROCESS YOUR PERSONAL INFORMATION?</a></li>
            <li><a href="#section-4" className="hover:text-blue-300 underline">WHEN AND WITH WHOM DO WE SHARE YOUR PERSONAL INFORMATION?</a></li>
            <li><a href="#section-5" className="hover:text-blue-300 underline">DO WE USE COOKIES AND OTHER TRACKING TECHNOLOGIES?</a></li>
            <li><a href="#section-6" className="hover:text-blue-300 underline">HOW DO WE HANDLE YOUR SOCIAL LOGINS?</a></li>
            <li><a href="#section-7" className="hover:text-blue-300 underline">HOW LONG DO WE KEEP YOUR INFORMATION?</a></li>
            <li><a href="#section-8" className="hover:text-blue-300 underline">HOW DO WE KEEP YOUR INFORMATION SAFE?</a></li>
            <li><a href="#section-9" className="hover:text-blue-300 underline">DO WE COLLECT INFORMATION FROM MINORS?</a></li>
            <li><a href="#section-10" className="hover:text-blue-300 underline">WHAT ARE YOUR PRIVACY RIGHTS?</a></li>
            <li><a href="#section-11" className="hover:text-blue-300 underline">CONTROLS FOR DO-NOT-TRACK FEATURES</a></li>
            <li><a href="#section-12" className="hover:text-blue-300 underline">DO UNITED STATES RESIDENTS HAVE SPECIFIC PRIVACY RIGHTS?</a></li>
            <li><a href="#section-13" className="hover:text-blue-300 underline">SECURITY SCANNING DISCLOSURE</a></li>
            <li><a href="#section-14" className="hover:text-blue-300 underline">DO WE MAKE UPDATES TO THIS NOTICE?</a></li>
            <li><a href="#section-15" className="hover:text-blue-300 underline">HOW CAN YOU CONTACT US ABOUT THIS NOTICE?</a></li>
            <li><a href="#section-16" className="hover:text-blue-300 underline">HOW CAN YOU REVIEW, UPDATE, OR DELETE THE DATA WE COLLECT FROM YOU?</a></li>
          </ol>
        </div>

        {/* Section 1 */}
        <h2 id="section-1" className="text-2xl font-semibold text-white mt-12 mb-4">
          1. WHAT INFORMATION DO WE COLLECT?
        </h2>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">
          Personal information you disclose to us
        </h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We collect personal information that you
          voluntarily provide to us when you register on the Services, express an interest in obtaining
          information about us or our products and Services, when you participate in activities on the
          Services, or otherwise when you contact us.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Personal information provided by you.</strong> The personal
          information that we collect depends on the context of your interactions with us and the
          Services, the choices you make, and the products and features you use. The personal information
          we collect may include the following:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>Names</li>
          <li>Email addresses</li>
          <li>Mailing addresses</li>
          <li>Phone numbers</li>
          <li>Usernames</li>
          <li>Passwords</li>
          <li>Contact preferences</li>
          <li>Contact or authentication data</li>
          <li>Billing addresses</li>
          <li>Debit/credit card numbers (processed by third-party payment processors)</li>
        </ul>

        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Sensitive Information.</strong> We do not process sensitive
          information.
        </p>

        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Social Media Login Data.</strong> We may provide you with the
          option to register with us using your existing social media account details, like your Facebook,
          X, or other social media account. If you choose to register in this way, we will collect certain
          profile information about you from the social media provider, as described in the section called
          &quot;HOW DO WE HANDLE YOUR SOCIAL LOGINS?&quot; below.
        </p>

        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Application Data.</strong> If you use our application(s), we
          also may collect the following information if you choose to provide us with access or permission:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>
            <em>Push Notifications.</em> We may request to send you push notifications regarding your
            account or certain features of the application(s). If you wish to opt out from receiving
            these types of communications, you may turn them off in your device&apos;s settings.
          </li>
        </ul>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">
          Information automatically collected
        </h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> Some information — such as your Internet
          Protocol (IP) address and/or browser and device characteristics — is collected automatically
          when you visit our Services.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We automatically collect certain information when you visit, use, or navigate the Services. This
          information does not reveal your specific identity (like your name or contact information) but
          may include device and usage information, such as your IP address, browser and device
          characteristics, operating system, language preferences, referring URLs, device name, country,
          location, information about how and when you use our Services, and other technical information.
          This information is primarily needed to maintain the security and operation of our Services, and
          for our internal analytics and reporting purposes.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          Like many businesses, we also collect information through cookies and similar technologies. The
          information we collect includes:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>
            <em>Log and Usage Data.</em> Log and usage data is service-related, diagnostic, usage, and
            performance information our servers automatically collect when you access or use our Services
            and which we record in log files. Depending on how you interact with us, this log data may
            include your IP address, device information, browser type, and settings and information about
            your activity in the Services (such as the date/time stamps associated with your usage, pages
            and files viewed, searches, and other actions you take such as which features you use), device
            event information (such as system activity, error reports, and hardware settings).
          </li>
          <li>
            <em>Device Data.</em> We collect device data such as information about your computer, phone,
            tablet, or other device you use to access the Services. Depending on the device used, this
            device data may include information such as your IP address (or proxy server), device and
            application identification numbers, location, browser type, hardware model, Internet service
            provider and/or mobile carrier, operating system, and system configuration information.
          </li>
          <li>
            <em>Location Data.</em> We collect location data such as information about your device&apos;s
            location, which can be either precise or imprecise. How much information we collect depends on
            the type and settings of the device you use to access the Services. For example, we may use
            GPS and other technologies to collect geolocation data that tells us your current location
            (based on your IP address). You can opt out of allowing us to collect this information either
            by refusing access to the information or by disabling your Location setting on your device.
            However, if you choose to opt out, you may not be able to use certain aspects of the Services.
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
          <table className="w-full border border-zinc-700 text-sm">
            <thead>
              <tr className="bg-zinc-900">
                <th className="border border-zinc-700 px-4 py-3 text-left text-white font-semibold">Category</th>
                <th className="border border-zinc-700 px-4 py-3 text-left text-white font-semibold">Examples</th>
                <th className="border border-zinc-700 px-4 py-3 text-center text-white font-semibold">Collected</th>
              </tr>
            </thead>
            <tbody className="bg-zinc-950">
              <tr>
                <td className="border border-zinc-700 px-4 py-3">A. Identifiers</td>
                <td className="border border-zinc-700 px-4 py-3">Contact details, such as real name, alias, postal address, telephone or mobile contact number, unique personal identifier, online identifier, Internet Protocol address, email address, and account name</td>
                <td className="border border-zinc-700 px-4 py-3 text-center text-white font-semibold">Yes</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-3">B. Personal information (CA Civil Code &sect; 1798.80(e))</td>
                <td className="border border-zinc-700 px-4 py-3">Name, contact information, education, employment, employment history, and financial information</td>
                <td className="border border-zinc-700 px-4 py-3 text-center text-white font-semibold">Yes</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-3">C. Protected classification characteristics</td>
                <td className="border border-zinc-700 px-4 py-3">Gender, age, date of birth, race and ethnicity, national origin, marital status, and other demographic data</td>
                <td className="border border-zinc-700 px-4 py-3 text-center">No</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-3">D. Commercial information</td>
                <td className="border border-zinc-700 px-4 py-3">Transaction information, purchase history, financial details, and payment information</td>
                <td className="border border-zinc-700 px-4 py-3 text-center">No</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-3">E. Biometric information</td>
                <td className="border border-zinc-700 px-4 py-3">Fingerprints, voiceprints, iris or retina scans, keystroke, gait, or other physical patterns</td>
                <td className="border border-zinc-700 px-4 py-3 text-center">No</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-3">F. Internet or other similar network activity</td>
                <td className="border border-zinc-700 px-4 py-3">Browsing history, search history, online behavior, interest data, and interactions with our and other websites, applications, systems, and advertisements</td>
                <td className="border border-zinc-700 px-4 py-3 text-center text-white font-semibold">Yes</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-3">G. Geolocation data</td>
                <td className="border border-zinc-700 px-4 py-3">Device location</td>
                <td className="border border-zinc-700 px-4 py-3 text-center">No</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-3">H. Audio, electronic, visual, thermal, olfactory, or similar information</td>
                <td className="border border-zinc-700 px-4 py-3">Images and audio, video, or call recordings created in connection with our business activities</td>
                <td className="border border-zinc-700 px-4 py-3 text-center">No</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-3">I. Professional or employment-related information</td>
                <td className="border border-zinc-700 px-4 py-3">Business contact details in order to provide you our Services at a business level or job title, work history, and professional qualifications</td>
                <td className="border border-zinc-700 px-4 py-3 text-center">No</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-3">J. Education information</td>
                <td className="border border-zinc-700 px-4 py-3">Student records and directory information</td>
                <td className="border border-zinc-700 px-4 py-3 text-center">No</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-3">K. Inferences drawn from collected personal information</td>
                <td className="border border-zinc-700 px-4 py-3">Inferences drawn from any of the collected personal information listed above to create a profile or summary about, for example, an individual&apos;s preferences and characteristics</td>
                <td className="border border-zinc-700 px-4 py-3 text-center">No</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-3">L. Sensitive personal information</td>
                <td className="border border-zinc-700 px-4 py-3">Account login information, financial account numbers, health data, precise geolocation, racial or ethnic origin, religious or philosophical beliefs, or sexual orientation</td>
                <td className="border border-zinc-700 px-4 py-3 text-center">No</td>
              </tr>
            </tbody>
          </table>
        </div>

        {/* Section 2 */}
        <h2 id="section-2" className="text-2xl font-semibold text-white mt-12 mb-4">
          2. HOW DO WE PROCESS YOUR INFORMATION?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We process your information to provide,
          improve, and administer our Services, communicate with you, for security and fraud prevention,
          and to comply with law. We may also process your information for other purposes with your
          consent.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We process your personal information for a variety of reasons, depending on how you interact
          with our Services, including:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>
            <strong className="text-white">To facilitate account creation and authentication and otherwise manage user accounts.</strong>{" "}
            We may process your information so you can create and log in to your account, as well as keep
            your account in working order.
          </li>
          <li>
            <strong className="text-white">To deliver and facilitate delivery of services to the user.</strong>{" "}
            We may process your information to provide you with the requested service, including
            performing security scans on MCP server endpoints you submit.
          </li>
          <li>
            <strong className="text-white">To respond to user inquiries/offer support to users.</strong>{" "}
            We may process your information to respond to your inquiries and solve any potential issues
            you might have with the requested service.
          </li>
          <li>
            <strong className="text-white">To send administrative information to you.</strong>{" "}
            We may process your information to send you details about our products and services, changes
            to our terms and policies, and other similar information.
          </li>
          <li>
            <strong className="text-white">To fulfill and manage your orders.</strong>{" "}
            We may process your information to fulfill and manage your orders, payments, returns, and
            exchanges made through the Services.
          </li>
          <li>
            <strong className="text-white">To request feedback.</strong>{" "}
            We may process your information when necessary to request feedback and to contact you about
            your use of our Services.
          </li>
          <li>
            <strong className="text-white">To protect our Services.</strong>{" "}
            We may process your information as part of our efforts to keep our Services safe and secure,
            including fraud monitoring and prevention.
          </li>
          <li>
            <strong className="text-white">To identify usage trends.</strong>{" "}
            We may process information about how you use our Services to better understand how they are
            being used so we can improve them.
          </li>
          <li>
            <strong className="text-white">To save or protect an individual&apos;s vital interest.</strong>{" "}
            We may process your information when necessary to save or protect an individual&apos;s vital
            interest, such as to prevent harm.
          </li>
        </ul>

        {/* Section 3 */}
        <h2 id="section-3" className="text-2xl font-semibold text-white mt-12 mb-4">
          3. WHAT LEGAL BASES DO WE RELY ON TO PROCESS YOUR PERSONAL INFORMATION?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We only process your personal information
          when we believe it is necessary and we have a valid legal reason (i.e., legal basis) to do so
          under applicable law, like with your consent, to comply with laws, to provide you with services
          to enter into or fulfill our contractual obligations, to protect your rights, or to fulfill our
          legitimate business interests.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          The General Data Protection Regulation (GDPR) and UK GDPR require us to explain the valid legal
          bases we rely on in order to process your personal information. As such, we may rely on the
          following legal bases to process your personal information:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>
            <strong className="text-white">Consent.</strong> We may process your information if you have
            given us permission (i.e., consent) to use your personal information for a specific purpose.
            You can withdraw your consent at any time.
          </li>
          <li>
            <strong className="text-white">Performance of a Contract.</strong> We may process your
            personal information when we believe it is necessary to fulfill our contractual obligations to
            you, including providing our Services or at your request prior to entering into a contract
            with you.
          </li>
          <li>
            <strong className="text-white">Legitimate Interests.</strong> We may process your information
            when we believe it is reasonably necessary to achieve our legitimate business interests and
            those interests do not outweigh your interests and fundamental rights and freedoms. For
            example, we may process your personal information for some of the purposes described in order
            to analyze how our Services are used so we can improve them to engage and retain users, and
            to diagnose problems and/or prevent fraudulent activities.
          </li>
          <li>
            <strong className="text-white">Legal Obligations.</strong> We may process your information
            where we believe it is necessary for compliance with our legal obligations, such as to
            cooperate with a law enforcement body or regulatory agency, exercise or defend our legal
            rights, or disclose your information as evidence in litigation in which we are involved.
          </li>
          <li>
            <strong className="text-white">Vital Interests.</strong> We may process your information
            where we believe it is necessary to protect your vital interests or the vital interests of a
            third party, such as situations involving potential threats to the safety of any person.
          </li>
        </ul>

        {/* Section 4 */}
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
          <li>
            <strong className="text-white">Business Transfers.</strong> We may share or transfer your
            information in connection with, or during negotiations of, any merger, sale of company assets,
            financing, or acquisition of all or a portion of our business to another company.
          </li>
          <li>
            <strong className="text-white">Affiliates.</strong> We may share your information with our
            affiliates, in which case we will require those affiliates to honor this Privacy Notice.
            Affiliates include our parent company and any subsidiaries, joint venture partners, or other
            companies that we control or that are under common control with us.
          </li>
          <li>
            <strong className="text-white">Business Partners.</strong> We may share your information with
            our business partners to offer you certain products, services, or promotions.
          </li>
          <li>
            <strong className="text-white">Service Providers.</strong> We may share your information with
            third-party service providers who perform services for us, such as hosting, analytics,
            customer service, email delivery, and payment processing.
          </li>
          <li>
            <strong className="text-white">Legal Requirements.</strong> We may disclose your information
            where we are legally required to do so in order to comply with applicable law, governmental
            requests, a judicial proceeding, court order, or legal process.
          </li>
        </ul>

        {/* Section 5 */}
        <h2 id="section-5" className="text-2xl font-semibold text-white mt-12 mb-4">
          5. DO WE USE COOKIES AND OTHER TRACKING TECHNOLOGIES?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We may use cookies and other tracking
          technologies to collect and store your information.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We may use cookies and similar tracking technologies (like web beacons and pixels) to gather
          information when you interact with our Services. Some online tracking technologies help us
          maintain the security of our Services and your account, prevent crashes, fix bugs, save your
          preferences, and assist with basic site functions.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We also permit third parties and service providers to use online tracking technologies on our
          Services for analytics and advertising, including to help manage and display advertisements, to
          tailor advertisements to your interests, or to send abandoned shopping cart reminders (depending
          on your communication preferences). The third parties and service providers use their technology
          to provide advertising about products and services tailored to your interests which may appear
          either on our Services or on other websites.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          To the extent these online tracking technologies are deemed to be a &quot;sale&quot;/&quot;sharing&quot; (which
          includes targeted advertising, as defined under the applicable laws) under applicable US state
          laws, you can opt out of these online tracking technologies by submitting a request as described
          below in the section &quot;DO UNITED STATES RESIDENTS HAVE SPECIFIC PRIVACY RIGHTS?&quot;
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          Specific information about how we use such technologies and how you can refuse certain cookies
          is set out in our Cookie Notice. You may adjust your browser settings to refuse or disable
          cookies. If you choose to reject cookies, you may still use our website though your access to
          some functionality and areas of our website may be restricted.
        </p>

        {/* Section 6 */}
        <h2 id="section-6" className="text-2xl font-semibold text-white mt-12 mb-4">
          6. HOW DO WE HANDLE YOUR SOCIAL LOGINS?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> If you choose to register or log in to our
          Services using a social media account, we may have access to certain information about you.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          Our Services offer you the ability to register and log in using your third-party social media
          account details (like your Facebook, Google, or Apple logins). Where you choose to do this, we
          will receive certain profile information about you from your social media provider. The profile
          information we receive may vary depending on the social media provider concerned, but will often
          include your name, email address, friends list, and profile picture, as well as other
          information you choose to make public on such a social media platform.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We will use the information we receive only for the purposes that are described in this Privacy
          Notice or that are otherwise made clear to you on the relevant Services. Please note that we do
          not control, and are not responsible for, other uses of your personal information by your
          third-party social media provider. We recommend that you review their privacy notice to
          understand how they collect, use, and share your personal information, and how you can set your
          privacy preferences on their sites and apps.
        </p>

        {/* Section 7 */}
        <h2 id="section-7" className="text-2xl font-semibold text-white mt-12 mb-4">
          7. HOW LONG DO WE KEEP YOUR INFORMATION?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We keep your information for as long as
          necessary to fulfill the purposes outlined in this Privacy Notice unless otherwise required by
          law.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We will only keep your personal information for as long as it is necessary for the purposes set
          out in this Privacy Notice, unless a longer retention period is required or permitted by law
          (such as tax, accounting, or other legal requirements). No purpose in this notice will require
          us keeping your personal information for longer than the period of time in which users have an
          account with us.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          When we have no ongoing legitimate business need to process your personal information, we will
          either delete or anonymize such information, or, if this is not possible (for example, because
          your personal information has been stored in backup archives), then we will securely store your
          personal information and isolate it from any further processing until deletion is possible.
        </p>

        {/* Section 8 */}
        <h2 id="section-8" className="text-2xl font-semibold text-white mt-12 mb-4">
          8. HOW DO WE KEEP YOUR INFORMATION SAFE?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We aim to protect your personal information
          through a system of organizational and technical security measures.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We have implemented appropriate and reasonable technical and organizational security measures
          designed to protect the security of any personal information we process. However, despite our
          safeguards and efforts to secure your information, no electronic transmission over the Internet
          or information storage technology can be guaranteed to be 100% secure, so we cannot promise or
          guarantee that hackers, cybercriminals, or other unauthorized third parties will not be able to
          defeat our security and improperly collect, access, steal, or modify your information. Although
          we will do our best to protect your personal information, transmission of personal information
          to and from our Services is at your own risk. You should only access the Services within a
          secure environment.
        </p>

        {/* Section 9 */}
        <h2 id="section-9" className="text-2xl font-semibold text-white mt-12 mb-4">
          9. DO WE COLLECT INFORMATION FROM MINORS?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We do not knowingly collect data from or
          market to children under 18 years of age.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We do not knowingly collect, solicit data from, or market to children under 18 years of age, nor
          do we knowingly sell such personal information. By using the Services, you represent that you are
          at least 18 or that you are the parent or guardian of such a minor and consent to such minor
          dependent&apos;s use of the Services. If we learn that personal information from users less than
          18 years of age has been collected, we will deactivate the account and take reasonable measures
          to promptly delete such data from our records. If you become aware of any data we may have
          collected from children under age 18, please contact us at{" "}
          <a
            href="mailto:axistechsupport@gmail.com"
            className="text-blue-400 hover:text-blue-300 underline"
          >
            axistechsupport@gmail.com
          </a>
          .
        </p>

        {/* Section 10 */}
        <h2 id="section-10" className="text-2xl font-semibold text-white mt-12 mb-4">
          10. WHAT ARE YOUR PRIVACY RIGHTS?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> Depending on your state of residence in the
          US or in some regions, such as the European Economic Area (EEA), United Kingdom (UK), Canada,
          and Switzerland, you have rights that allow you greater access to and control over your personal
          information. You may review, change, or terminate your account at any time, depending on your
          country, province, or state of residence.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          In some regions (like the EEA, UK, Switzerland, and Canada), you have certain rights under
          applicable data protection laws. These may include the right (i) to request access and obtain a
          copy of your personal information, (ii) to request rectification or erasure; (iii) to restrict
          the processing of your personal information; (iv) if applicable, to data portability; and (v) not
          to be subject to automated decision-making. In certain circumstances, you may also have the
          right to object to the processing of your personal information.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you are a resident in the European Economic Area and you believe we are unlawfully processing
          your personal information, you also have the right to complain to your{" "}
          <a
            href="https://ec.europa.eu/justice/data-protection/bodies/authorities/index_en.htm"
            target="_blank"
            rel="noopener noreferrer"
            className="text-blue-400 hover:text-blue-300 underline"
          >
            Member State data protection authority
          </a>{" "}
          or{" "}
          <a
            href="https://ico.org.uk/make-a-complaint/data-protection-complaints/data-protection-complaints/"
            target="_blank"
            rel="noopener noreferrer"
            className="text-blue-400 hover:text-blue-300 underline"
          >
            UK data protection authority
          </a>
          .
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you are a resident in Switzerland, you may contact the{" "}
          <a
            href="https://www.edoeb.admin.ch/edoeb/en/home.html"
            target="_blank"
            rel="noopener noreferrer"
            className="text-blue-400 hover:text-blue-300 underline"
          >
            Federal Data Protection and Information Commissioner
          </a>
          .
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Withdrawing your consent</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          If we are relying on your consent to process your personal information, which may be express
          and/or implied consent depending on the applicable law, you have the right to withdraw your
          consent at any time. You can withdraw your consent at any time by contacting us by using the
          contact details provided in the section &quot;HOW CAN YOU CONTACT US ABOUT THIS NOTICE?&quot;
          below.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          However, please note that this will not affect the lawfulness of the processing before its
          withdrawal nor, when applicable law allows, will it affect the processing of your personal
          information conducted in reliance on lawful processing grounds other than consent.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Account Information</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you would at any time like to review or change the information in your account or terminate
          your account, you can:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>Log in to your account settings and update your user account.</li>
          <li>Contact us using the contact information provided.</li>
        </ul>
        <p className="text-gray-300 leading-relaxed mb-4">
          Upon your request to terminate your account, we will deactivate or delete your account and
          information from our active databases. However, we may retain some information in our files to
          prevent fraud, troubleshoot problems, assist with any investigations, enforce our legal terms,
          and/or comply with applicable legal requirements.
        </p>

        {/* Section 11 */}
        <h2 id="section-11" className="text-2xl font-semibold text-white mt-12 mb-4">
          11. CONTROLS FOR DO-NOT-TRACK FEATURES
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          Most web browsers and some mobile operating systems and mobile applications include a
          Do-Not-Track (&quot;DNT&quot;) feature or setting you can activate to signal your privacy
          preference not to have data about your online browsing activities monitored and collected. At
          this stage, no uniform technology standard for recognizing and implementing DNT signals has been
          finalized. As such, we do not currently respond to DNT browser signals or any other mechanism
          that automatically communicates your choice not to be tracked online. If a standard for online
          tracking is adopted that we must follow in the future, we will inform you about that practice in
          a revised version of this Privacy Notice.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          California law requires us to let you know how we respond to web browser DNT signals. Because
          there currently is not an industry or legal standard for recognizing or honoring DNT signals, we
          do not respond to them at this time.
        </p>

        {/* Section 12 */}
        <h2 id="section-12" className="text-2xl font-semibold text-white mt-12 mb-4">
          12. DO UNITED STATES RESIDENTS HAVE SPECIFIC PRIVACY RIGHTS?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> If you are a resident of certain US states,
          you may have additional rights regarding your personal information, including the right to know,
          delete, correct, and opt-out of the sale of your personal information.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">
          Categories of Personal Information We Collect
        </h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          We have collected the following categories of personal information in the past twelve (12)
          months. Please see the table in Section 1 above for detailed categories and examples.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">
          Your Rights Under US State Privacy Laws
        </h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          Depending on which US state you reside in, you may have certain rights with respect to your
          personal information. These rights may include:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>
            <strong className="text-white">Right to Know</strong> — You have the right to request that we
            disclose the categories and specific pieces of personal information we have collected about
            you, the categories of sources from which we collected the information, the business or
            commercial purpose for collecting or selling the information, and the categories of third
            parties with whom we share the information.
          </li>
          <li>
            <strong className="text-white">Right to Delete</strong> — You have the right to request the
            deletion of your personal information that we have collected from you, subject to certain
            exceptions.
          </li>
          <li>
            <strong className="text-white">Right to Correct</strong> — You have the right to request that
            we correct inaccurate personal information that we maintain about you.
          </li>
          <li>
            <strong className="text-white">Right to Opt-Out of Sale or Sharing</strong> — Where
            applicable, you have the right to opt-out of the sale of your personal information or the
            sharing/processing of your personal information for targeted advertising purposes.
          </li>
          <li>
            <strong className="text-white">Right to Non-Discrimination</strong> — You have the right not
            to receive discriminatory treatment by us for the exercise of your privacy rights.
          </li>
          <li>
            <strong className="text-white">Right to Limit Use of Sensitive Personal Information</strong>{" "}
            — Where applicable, you have the right to limit the use and disclosure of your sensitive
            personal information to the use which is necessary to perform the services or provide the
            goods reasonably expected.
          </li>
        </ul>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">
          State-Specific Provisions
        </h3>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">California (CCPA/CPRA)</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you are a California resident, the California Consumer Privacy Act (CCPA), as amended by the
          California Privacy Rights Act (CPRA), grants you specific rights regarding your personal
          information. You have the right to request disclosure of the categories and specific pieces of
          personal information collected, the right to delete your personal information, the right to
          correct inaccurate personal information, the right to opt-out of the sale or sharing of your
          personal information, the right to limit use and disclosure of sensitive personal information,
          and the right to non-discrimination for exercising your rights. We will not discriminate against
          you for exercising any of your CCPA/CPRA rights.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          California Civil Code Section 1798.83, also known as the &quot;Shine The Light&quot; law,
          permits our users who are California residents to request and obtain from us, once a year and
          free of charge, information about categories of personal information (if any) we disclosed to
          third parties for direct marketing purposes and the names and addresses of all third parties
          with which we shared personal information in the immediately preceding calendar year.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Minnesota</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you are a Minnesota resident, you have the right to request access to and correction of your
          personal information, request deletion of your personal information, request portability of your
          personal information, opt-out of the sale of your personal information, opt-out of targeted
          advertising, and opt-out of profiling in furtherance of decisions that produce legal or similarly
          significant effects concerning you.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Delaware</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you are a Delaware resident, you have the right to confirm whether we process your personal
          data, access your personal data, correct inaccuracies, delete your personal data, obtain a copy
          in a portable format, opt-out of the processing for targeted advertising, the sale of personal
          data, or profiling in furtherance of decisions that produce legal or similarly significant
          effects.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Maryland</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you are a Maryland resident, you have the right to access, correct, and delete your personal
          data. You may also opt out of the sale of your personal data, targeted advertising, and
          profiling. Maryland law restricts how personal data may be used and shared, providing additional
          protections beyond federal requirements.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Oregon</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you are an Oregon resident, you have the right to confirm whether we process your personal
          data, access your data, correct inaccuracies, delete your personal data, obtain a copy in a
          portable format, and opt out of processing for targeted advertising, sale of personal data, or
          profiling.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Connecticut</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you are a Connecticut resident, you have the right to confirm whether we process your
          personal data, access your personal data, correct inaccuracies, delete your personal data,
          obtain a copy of your personal data in a portable format, and opt out of the processing of your
          personal data for targeted advertising, the sale of personal data, or profiling in furtherance
          of solely automated decisions that produce legal or similarly significant effects.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Florida</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you are a Florida resident, the Florida Digital Bill of Rights grants you certain rights with
          respect to your personal data. You have the right to confirm whether we process your personal
          data, access your personal data, correct inaccuracies, delete your personal data, and obtain a
          copy of your personal data. You may also opt out of the processing of personal data for
          targeted advertising, the sale of personal data, or profiling in furtherance of decisions that
          produce legal or similarly significant effects.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">
          CCPA Metrics Disclosure
        </h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          In accordance with the CCPA, we are required to disclose metrics regarding consumer requests
          received in the previous calendar year. This includes the number of requests to know, requests
          to delete, requests to opt-out, and requests to correct that were received, complied with (in
          whole or in part), and denied. These metrics will be updated annually and are available upon
          request by contacting us at{" "}
          <a
            href="mailto:axistechsupport@gmail.com"
            className="text-blue-400 hover:text-blue-300 underline"
          >
            axistechsupport@gmail.com
          </a>
          . We will respond to verified consumer requests within 45 days of receipt. If additional time is
          needed, we will notify you of the extension and the reason for it.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">
          Do Not Sell or Share My Personal Information
        </h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          We do not currently sell your personal information to third parties. We also do not share your
          personal information with third parties for cross-context behavioral advertising purposes. If we
          ever engage in such practices in the future, we will update this Privacy Notice and provide you
          with a clear and conspicuous &quot;Do Not Sell or Share My Personal Information&quot; link
          through which you may exercise your right to opt-out. If you wish to submit an opt-out request,
          or if you have questions about our data sharing practices, please contact us at{" "}
          <a
            href="mailto:axistechsupport@gmail.com"
            className="text-blue-400 hover:text-blue-300 underline"
          >
            axistechsupport@gmail.com
          </a>
          .
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">
          How to Exercise Your Rights
        </h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          To exercise your rights described above, please submit a verifiable consumer request to us by
          contacting us at{" "}
          <a
            href="mailto:axistechsupport@gmail.com"
            className="text-blue-400 hover:text-blue-300 underline"
          >
            axistechsupport@gmail.com
          </a>
          . We will verify your request using the information associated with your account, including your
          email address. Government identification may be required. We will respond to your request within
          45 days. If we need more time, we will inform you of the reason and extension period in writing.
        </p>

        {/* Section 13 */}
        <h2 id="section-13" className="text-2xl font-semibold text-white mt-12 mb-4">
          13. SECURITY SCANNING DISCLOSURE
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          MCPGuard is a security scanning tool designed to analyze MCP (Model Context Protocol) server
          endpoints. Because of the nature of this service, we want to be transparent about how security
          scanning data is collected, processed, and stored:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>
            MCPGuard performs security scans on MCP server endpoints you provide. By submitting an
            endpoint for scanning, you represent and warrant that you have the necessary authorization to
            initiate such a scan.
          </li>
          <li>
            Scan results are informational only and do not constitute a security certification, guarantee,
            or warranty of any kind. The absence of detected vulnerabilities does not mean a server is
            secure.
          </li>
          <li>
            We store scan results temporarily to display them to you. Scan results are automatically
            deleted after 30 days from the date of the scan.
          </li>
          <li>
            Server endpoint URLs you submit may be logged for abuse prevention purposes. These logs help
            us detect and prevent misuse of the MCPGuard service, such as unauthorized scanning or
            denial-of-service attempts.
          </li>
          <li>
            You are solely responsible for ensuring you have proper authorization to scan any endpoints
            you submit to MCPGuard. Unauthorized scanning of endpoints may violate applicable laws and
            regulations.
          </li>
          <li>
            MCPGuard does not perform penetration testing or attempt to exploit known vulnerabilities. Our
            scans are non-invasive and designed to identify potential security concerns without causing
            harm to the scanned endpoints.
          </li>
          <li>
            Scan results should be used as one component of a comprehensive security assessment. They
            should not be relied upon as the sole indicator of the security posture of any MCP server
            endpoint. We strongly recommend engaging qualified security professionals for thorough
            security audits.
          </li>
        </ul>

        {/* Section 14 */}
        <h2 id="section-14" className="text-2xl font-semibold text-white mt-12 mb-4">
          14. DO WE MAKE UPDATES TO THIS NOTICE?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> Yes, we will update this notice as necessary
          to stay compliant with relevant laws.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We may update this Privacy Notice from time to time. The updated version will be indicated by an
          updated &quot;Last updated&quot; date at the top of this Privacy Notice. If we make material
          changes to this Privacy Notice, we may notify you either by prominently posting a notice of such
          changes or by directly sending you a notification. We encourage you to review this Privacy
          Notice frequently to be informed of how we are protecting your information.
        </p>

        {/* Section 15 */}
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

        {/* Section 16 */}
        <h2 id="section-16" className="text-2xl font-semibold text-white mt-12 mb-4">
          16. HOW CAN YOU REVIEW, UPDATE, OR DELETE THE DATA WE COLLECT FROM YOU?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          Based on the applicable laws of your country or state of residence in the US, you may have the
          right to request access to the personal information we collect from you, details about how we
          have processed it, correct inaccuracies, or delete your personal information. You may also have
          the right to withdraw your consent to our processing of your personal information. These rights
          may be limited in some circumstances by applicable law.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          To request to review, update, or delete your personal information, please contact us at{" "}
          <a
            href="mailto:axistechsupport@gmail.com"
            className="text-blue-400 hover:text-blue-300 underline"
          >
            axistechsupport@gmail.com
          </a>
          . We will respond to your request within 30 days.
        </p>

        <div className="mt-16 pt-8 border-t border-zinc-800">
          <p className="text-gray-500 text-sm">
            &copy; {new Date().getFullYear()} AXIS TECHNOLOGIES LLC. All rights reserved.
          </p>
        </div>
      </div>
    </div>
  );
}
