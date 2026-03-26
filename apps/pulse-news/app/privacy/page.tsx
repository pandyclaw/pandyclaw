import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Privacy Policy — Pulse News",
  description: "Privacy Policy for Pulse News by Axis Technologies LLC",
};

export default function PrivacyPolicy() {
  return (
    <div className="min-h-screen bg-zinc-950 text-gray-300">
      <div className="max-w-4xl mx-auto px-6 py-16">
        <h1 className="text-4xl font-bold text-white mb-2">Privacy Policy</h1>
        <p className="text-gray-400 mb-12">Last updated: March 25, 2026</p>

        <p className="text-gray-300 leading-relaxed mb-4">
          This Privacy Notice for <strong className="text-white">AXIS TECHNOLOGIES LLC</strong> (&quot;we,&quot; &quot;us,&quot; or &quot;our&quot;),
          describes how and why we might collect, store, use, and/or share (&quot;process&quot;) your information when you use
          our services (&quot;Services&quot;), such as when you:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>Visit our website at <a href="https://pulse-news.vercel.app" className="text-blue-400 hover:text-blue-300 underline">https://pulse-news.vercel.app</a></li>
          <li>Download and use our mobile application (Pulse News)</li>
          <li>Engage with us in other related ways, including any sales, marketing, or events</li>
        </ul>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Questions or concerns?</strong> Reading this Privacy Notice will help you understand your
          privacy rights and choices. If you do not agree with our policies and practices, please do not use our Services.
          If you still have any questions or concerns, please contact us at{" "}
          <a href="mailto:axistechsupport@gmail.com" className="text-blue-400 hover:text-blue-300 underline">axistechsupport@gmail.com</a>.
        </p>

        {/* TABLE OF CONTENTS */}
        <h2 className="text-2xl font-semibold text-white mt-12 mb-4">Table of Contents</h2>
        <ol className="list-decimal list-inside space-y-2 mb-4 text-blue-400">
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
          <li><a href="#section-13" className="hover:text-blue-300 underline">ARTIFICIAL INTELLIGENCE (AI) TECHNOLOGIES</a></li>
          <li><a href="#section-14" className="hover:text-blue-300 underline">DO WE MAKE UPDATES TO THIS NOTICE?</a></li>
          <li><a href="#section-15" className="hover:text-blue-300 underline">HOW CAN YOU CONTACT US ABOUT THIS NOTICE?</a></li>
          <li><a href="#section-16" className="hover:text-blue-300 underline">HOW CAN YOU REVIEW, UPDATE, OR DELETE THE DATA WE COLLECT FROM YOU?</a></li>
        </ol>

        {/* SECTION 1 */}
        <h2 id="section-1" className="text-2xl font-semibold text-white mt-12 mb-4">
          1. WHAT INFORMATION DO WE COLLECT?
        </h2>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Personal information you disclose to us</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We collect personal information that you voluntarily provide to us
          when you register on the Services, express an interest in obtaining information about us or our products and
          Services, when you participate in activities on the Services, or otherwise when you contact us.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Personal information provided by you.</strong> The personal information that we collect
          depends on the context of your interactions with us and the Services, the choices you make, and the products
          and features you use. The personal information we collect may include the following:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>Names</li>
          <li>Email addresses</li>
          <li>Phone numbers</li>
          <li>Mailing addresses</li>
          <li>Usernames</li>
          <li>Passwords</li>
          <li>Contact preferences</li>
          <li>Contact or authentication data</li>
          <li>Billing addresses</li>
          <li>Debit/credit card numbers (for payment processing only)</li>
        </ul>

        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Sensitive Information.</strong> We do not process sensitive information.
        </p>

        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Social Media Login Data.</strong> We may provide you with the option to register with us
          using your existing social media account details, like your Facebook, X, or other social media account.
          If you choose to register in this way, we will collect certain profile information about you from the
          social media provider, as described in the section called &quot;HOW DO WE HANDLE YOUR SOCIAL LOGINS?&quot; below.
        </p>

        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Application Data.</strong> If you use our application(s), we also may collect the following
          information if you choose to provide us with access or permission:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>
            <em>Geolocation Information.</em> We may request access or permission to track location-based information
            from your mobile device, either continuously or while you are using our mobile application(s), to provide
            certain location-based services. If you wish to change our access or permissions, you may do so in your
            device&apos;s settings.
          </li>
          <li>
            <em>Mobile Device Access.</em> We may request access or permission to certain features from your mobile
            device, including your mobile device&apos;s notifications, and other features. If you wish to change our
            access or permissions, you may do so in your device&apos;s settings.
          </li>
          <li>
            <em>Push Notifications.</em> We may request to send you push notifications regarding your account or
            certain features of the application(s). If you wish to opt out from receiving these types of
            communications, you may turn them off in your device&apos;s settings.
          </li>
        </ul>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Information automatically collected</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> Some information — such as your Internet Protocol (IP) address and/or
          browser and device characteristics — is collected automatically when you visit our Services.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We automatically collect certain information when you visit, use, or navigate the Services. This information
          does not reveal your specific identity (like your name or contact information) but may include device and
          usage information, such as your IP address, browser and device characteristics, operating system, language
          preferences, referring URLs, device name, country, location, information about how and when you use our
          Services, and other technical information. This information is primarily needed to maintain the security
          and operation of our Services, and for our internal analytics and reporting purposes.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          Like many businesses, we also collect information through cookies and similar technologies. The information
          we collect includes:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>
            <em>Log and Usage Data.</em> Log and usage data is service-related, diagnostic, usage, and performance
            information our servers automatically collect when you access or use our Services and which we record in
            log files. This data may include your IP address, device information, browser type, and settings and
            information about your activity in the Services (such as the date/time stamps associated with your usage,
            pages and files viewed, searches, and other actions you take such as which features you use), device event
            information (such as system activity, error reports, and hardware settings).
          </li>
          <li>
            <em>Device Data.</em> We collect device data such as information about your computer, phone, tablet, or
            other device you use to access the Services. Depending on the device used, this device data may include
            information such as your IP address (or proxy server), device and application identification numbers,
            location, browser type, hardware model, Internet service provider and/or mobile carrier, operating system,
            and system configuration information.
          </li>
          <li>
            <em>Location Data.</em> We collect location data such as information about your device&apos;s location, which
            can be either precise or imprecise. How much information we collect depends on the type and settings of
            the device you use to access the Services. We may use GPS and other technologies to collect geolocation
            data that tells us your current location (based on your IP address). You can opt out of allowing us to
            collect this information either by refusing access to the information or by disabling your Location
            setting on your device.
          </li>
        </ul>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Summary of data categories</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          The following table summarizes the categories of personal information we may collect:
        </p>
        <div className="overflow-x-auto mb-4">
          <table className="w-full border-collapse border border-zinc-700 text-sm">
            <thead>
              <tr className="bg-zinc-900">
                <th className="border border-zinc-700 px-4 py-2 text-left text-white">Category</th>
                <th className="border border-zinc-700 px-4 py-2 text-left text-white">Examples</th>
                <th className="border border-zinc-700 px-4 py-2 text-left text-white">Collected</th>
              </tr>
            </thead>
            <tbody className="bg-zinc-950">
              <tr>
                <td className="border border-zinc-700 px-4 py-2">A. Identifiers</td>
                <td className="border border-zinc-700 px-4 py-2">Name, email address, phone number, account name</td>
                <td className="border border-zinc-700 px-4 py-2 text-white font-semibold">Yes</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-2">B. Personal information (CA Civil Code &sect;1798.80)</td>
                <td className="border border-zinc-700 px-4 py-2">Name, address, telephone number</td>
                <td className="border border-zinc-700 px-4 py-2 text-white font-semibold">Yes</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-2">C. Protected classification characteristics</td>
                <td className="border border-zinc-700 px-4 py-2">Gender, age, date of birth, citizenship, marital status</td>
                <td className="border border-zinc-700 px-4 py-2">No</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-2">D. Commercial information</td>
                <td className="border border-zinc-700 px-4 py-2">Transaction information, purchase history, financial details, payment information</td>
                <td className="border border-zinc-700 px-4 py-2">No</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-2">E. Biometric information</td>
                <td className="border border-zinc-700 px-4 py-2">Fingerprints, voiceprints, iris scans</td>
                <td className="border border-zinc-700 px-4 py-2">No</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-2">F. Internet or other similar network activity</td>
                <td className="border border-zinc-700 px-4 py-2">Browsing history, search history, online behavior, interest data, interactions with our and other websites/apps</td>
                <td className="border border-zinc-700 px-4 py-2 text-white font-semibold">Yes</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-2">G. Geolocation data</td>
                <td className="border border-zinc-700 px-4 py-2">Device location</td>
                <td className="border border-zinc-700 px-4 py-2 text-white font-semibold">Yes</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-2">H. Audio, electronic, visual, thermal, olfactory, or similar information</td>
                <td className="border border-zinc-700 px-4 py-2">Images, audio, video or call recordings</td>
                <td className="border border-zinc-700 px-4 py-2">No</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-2">I. Professional or employment-related information</td>
                <td className="border border-zinc-700 px-4 py-2">Business contact details, job title, work history, employer</td>
                <td className="border border-zinc-700 px-4 py-2">No</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-2">J. Education information</td>
                <td className="border border-zinc-700 px-4 py-2">Student records, directory information</td>
                <td className="border border-zinc-700 px-4 py-2">No</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-2">K. Inferences drawn from collected personal information</td>
                <td className="border border-zinc-700 px-4 py-2">Preferences, characteristics, psychological trends, predispositions, behavior, attitudes, intelligence, abilities, aptitudes</td>
                <td className="border border-zinc-700 px-4 py-2 text-white font-semibold">Yes</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-2">L. Sensitive personal information</td>
                <td className="border border-zinc-700 px-4 py-2">Account login information, financial account numbers, health/medical data</td>
                <td className="border border-zinc-700 px-4 py-2">No</td>
              </tr>
            </tbody>
          </table>
        </div>

        {/* SECTION 2 */}
        <h2 id="section-2" className="text-2xl font-semibold text-white mt-12 mb-4">
          2. HOW DO WE PROCESS YOUR INFORMATION?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We process your information to provide, improve, and administer our
          Services, communicate with you, for security and fraud prevention, and to comply with law. We may also
          process your information for other purposes with your consent.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We process your personal information for a variety of reasons, depending on how you interact with our
          Services, including:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>To facilitate account creation and authentication and otherwise manage user accounts</li>
          <li>To deliver and facilitate delivery of services to the user</li>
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
          <li>To save or protect an individual&apos;s vital interest</li>
          <li>To generate AI-powered news summaries and audio narration tailored to your preferences</li>
        </ul>

        {/* SECTION 3 */}
        <h2 id="section-3" className="text-2xl font-semibold text-white mt-12 mb-4">
          3. WHAT LEGAL BASES DO WE RELY ON TO PROCESS YOUR PERSONAL INFORMATION?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We only process your personal information when we believe it is
          necessary and we have a valid legal reason (i.e., legal basis) to do so under applicable law, like with your
          consent, to comply with laws, to provide you with services to enter into or fulfill our contractual
          obligations, to protect your rights, or to fulfill our legitimate business interests.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white"><em>If you are located in the EU or UK, this section applies to you.</em></strong>
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          The General Data Protection Regulation (GDPR) and UK GDPR require us to explain the valid legal bases we
          rely on in order to process your personal information. As such, we may rely on the following legal bases:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>
            <strong className="text-white">Consent.</strong> We may process your information if you have given us permission
            (i.e., consent) to use your personal information for a specific purpose. You can withdraw your consent at
            any time.
          </li>
          <li>
            <strong className="text-white">Performance of a Contract.</strong> We may process your personal information when we
            believe it is necessary to fulfill our contractual obligations to you, including providing our Services or
            at your request prior to entering into a contract with you.
          </li>
          <li>
            <strong className="text-white">Legitimate Interests.</strong> We may process your information when we believe it is
            reasonably necessary to achieve our legitimate business interests and those interests do not outweigh your
            interests and fundamental rights and freedoms.
          </li>
          <li>
            <strong className="text-white">Legal Obligations.</strong> We may process your information where we believe it is
            necessary for compliance with our legal obligations, such as to cooperate with a law enforcement body or
            regulatory agency.
          </li>
          <li>
            <strong className="text-white">Vital Interests.</strong> We may process your information where we believe it is
            necessary to protect your vital interests or the vital interests of a third party.
          </li>
        </ul>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white"><em>If you are located in Canada, this section applies to you.</em></strong>
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We may process your information if you have given us specific permission (i.e., express consent) to use your
          personal information for a specific purpose, or in situations where your permission can be inferred (i.e.,
          implied consent). You can withdraw your consent at any time. In some exceptional cases, we may be legally
          permitted under applicable law to process your information without your consent, including for example under
          certain conditions to investigate and prevent fraudulent transactions.
        </p>

        {/* SECTION 4 */}
        <h2 id="section-4" className="text-2xl font-semibold text-white mt-12 mb-4">
          4. WHEN AND WITH WHOM DO WE SHARE YOUR PERSONAL INFORMATION?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We may share information in specific situations described in this
          section and/or with the following third parties.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We may need to share your personal information in the following situations:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>
            <strong className="text-white">Business Transfers.</strong> We may share or transfer your information in connection
            with, or during negotiations of, any merger, sale of company assets, financing, or acquisition of all or
            a portion of our business to another company.
          </li>
          <li>
            <strong className="text-white">When we use Google Maps Platform APIs.</strong> We may share your information with
            certain Google Maps Platform APIs (e.g., Google Maps API, Places API). Google Maps uses GPS, Wi-Fi,
            and cell towers to estimate your location. GPS is accurate to about 20 meters, while Wi-Fi and cell
            towers help when GPS is unavailable.
          </li>
          <li>
            <strong className="text-white">Affiliates.</strong> We may share your information with our affiliates, in which case
            we will require those affiliates to honor this Privacy Notice. Affiliates include our parent company and
            any subsidiaries, joint venture partners, or other companies that we control or that are under common
            control with us.
          </li>
          <li>
            <strong className="text-white">Business Partners.</strong> We may share your information with our business partners
            to offer you certain products, services, or promotions.
          </li>
          <li>
            <strong className="text-white">AI Service Providers.</strong> We may share certain data with third-party artificial
            intelligence service providers for the purpose of generating news summaries, audio narration, and
            personalized content delivery.
          </li>
        </ul>

        {/* SECTION 5 */}
        <h2 id="section-5" className="text-2xl font-semibold text-white mt-12 mb-4">
          5. DO WE USE COOKIES AND OTHER TRACKING TECHNOLOGIES?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We may use cookies and other tracking technologies to collect and
          store your information.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We may use cookies and similar tracking technologies (like web beacons and pixels) to gather information
          when you interact with our Services. Some online tracking technologies help us maintain the security of our
          Services and your account, prevent crashes, fix bugs, save your preferences, and assist with basic site
          functions.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We also permit third parties and service providers to use online tracking technologies on our Services for
          analytics and advertising, including to help manage and display advertisements, to tailor advertisements to
          your interests, or to send abandoned shopping cart reminders (depending on your communication preferences).
          The third parties and service providers use their technology to provide advertising about products and
          services tailored to your interests which may appear either on our Services or on other websites.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          Specific information about how we use such technologies and how you can refuse certain cookies is set out
          in our Cookie Notice. To the extent these technologies are deemed to be a &quot;sale&quot;/&quot;sharing&quot; (which
          includes targeted advertising, as defined under the applicable laws) you can opt out as described below
          under &quot;Do United States Residents Have Specific Privacy Rights?&quot;
        </p>

        {/* SECTION 6 */}
        <h2 id="section-6" className="text-2xl font-semibold text-white mt-12 mb-4">
          6. HOW DO WE HANDLE YOUR SOCIAL LOGINS?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> If you choose to register or log in to our Services using a social
          media account, we may have access to certain information about you.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          Our Services offer you the ability to register and log in using your third-party social media account
          details (like your Facebook or X logins). Where you choose to do this, we will receive certain profile
          information about you from your social media provider. The profile information we receive may vary
          depending on the social media provider concerned, but will often include your name, email address, friends
          list, and profile picture, as well as other information you choose to make public on such a social media
          platform.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We will use the information we receive only for the purposes that are described in this Privacy Notice or
          that are otherwise made clear to you on the relevant Services. Please note that we do not control, and are
          not responsible for, other uses of your personal information by your third-party social media provider. We
          recommend that you review their privacy notice to understand how they collect, use, and share your personal
          information, and how you can set your privacy preferences on their sites and apps.
        </p>

        {/* SECTION 7 */}
        <h2 id="section-7" className="text-2xl font-semibold text-white mt-12 mb-4">
          7. HOW LONG DO WE KEEP YOUR INFORMATION?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We keep your information for as long as necessary to fulfill the
          purposes outlined in this Privacy Notice unless otherwise required by law.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We will only keep your personal information for as long as it is necessary for the purposes set out in this
          Privacy Notice, unless a longer retention period is required or permitted by law (such as tax, accounting,
          or other legal requirements). No purpose in this notice will require us keeping your personal information
          for longer than the period of time in which users have an account with us.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          When we have no ongoing legitimate business need to process your personal information, we will either delete
          or anonymize such information, or, if this is not possible (for example, because your personal information
          has been stored in backup archives), then we will securely store your personal information and isolate it
          from any further processing until deletion is possible.
        </p>

        {/* SECTION 8 */}
        <h2 id="section-8" className="text-2xl font-semibold text-white mt-12 mb-4">
          8. HOW DO WE KEEP YOUR INFORMATION SAFE?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We aim to protect your personal information through a system of
          organizational and technical security measures.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We have implemented appropriate and reasonable technical and organizational security measures designed to
          protect the security of any personal information we process. However, despite our safeguards and efforts to
          secure your information, no electronic transmission over the Internet or information storage technology can
          be guaranteed to be 100% secure, so we cannot promise or guarantee that hackers, cybercriminals, or other
          unauthorized third parties will not be able to defeat our security and improperly collect, access, steal,
          or modify your information. Although we will do our best to protect your personal information, transmission
          of personal information to and from our Services is at your own risk. You should only access the Services
          within a secure environment.
        </p>

        {/* SECTION 9 */}
        <h2 id="section-9" className="text-2xl font-semibold text-white mt-12 mb-4">
          9. DO WE COLLECT INFORMATION FROM MINORS?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We do not knowingly collect data from or market to children under 18
          years of age.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We do not knowingly collect, solicit data from, or market to children under 18 years of age, nor do we
          knowingly sell such personal information. By using the Services, you represent that you are at least 18 or
          that you are the parent or guardian of such a minor and consent to such minor dependent&apos;s use of the
          Services. If we learn that personal information from users less than 18 years of age has been collected, we
          will deactivate the account and take reasonable measures to promptly delete such data from our records. If
          you become aware of any data we may have collected from children under age 18, please contact us at{" "}
          <a href="mailto:axistechsupport@gmail.com" className="text-blue-400 hover:text-blue-300 underline">axistechsupport@gmail.com</a>.
        </p>

        {/* SECTION 10 */}
        <h2 id="section-10" className="text-2xl font-semibold text-white mt-12 mb-4">
          10. WHAT ARE YOUR PRIVACY RIGHTS?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> Depending on your state of residence in the US or in some regions,
          such as the European Economic Area (EEA), United Kingdom (UK), Switzerland, and Canada, you have rights
          that allow you greater access to and control over your personal information.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          In some regions (like the EEA, UK, Switzerland, and Canada), you have certain rights under applicable data
          protection laws. These may include the right (i) to request access and obtain a copy of your personal
          information, (ii) to request rectification or erasure, (iii) to restrict the processing of your personal
          information, (iv) if applicable, to data portability, and (v) not to be subject to automated
          decision-making. In certain circumstances, you may also have the right to object to the processing of your
          personal information.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you are a resident in the European Economic Area and you believe we are unlawfully processing your
          personal information, you also have the right to complain to your{" "}
          <a href="https://ec.europa.eu/justice/data-protection/bodies/authorities/index_en.htm" className="text-blue-400 hover:text-blue-300 underline" target="_blank" rel="noopener noreferrer">
            Member State data protection authority
          </a>{" "}
          or{" "}
          <a href="https://ico.org.uk/make-a-complaint/data-protection-complaints/data-protection-complaints/" className="text-blue-400 hover:text-blue-300 underline" target="_blank" rel="noopener noreferrer">
            UK data protection authority
          </a>.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you are a resident in Switzerland, you may contact the{" "}
          <a href="https://www.edoeb.admin.ch/edoeb/en/home.html" className="text-blue-400 hover:text-blue-300 underline" target="_blank" rel="noopener noreferrer">
            Federal Data Protection and Information Commissioner
          </a>.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Withdrawing your consent</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          If we are relying on your consent to process your personal information, which may be express and/or implied
          consent depending on the applicable law, you have the right to withdraw your consent at any time. You can
          withdraw your consent at any time by contacting us by using the contact details provided in the section
          &quot;HOW CAN YOU CONTACT US ABOUT THIS NOTICE?&quot; below. However, please note that this will not affect the
          lawfulness of the processing before its withdrawal nor, when applicable law allows, will it affect the
          processing of your personal information conducted in reliance on lawful processing grounds other than consent.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Account information</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you would at any time like to review or change the information in your account or terminate your account,
          you can:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>Log in to your account settings and update your user account</li>
          <li>Contact us using the contact information provided</li>
        </ul>
        <p className="text-gray-300 leading-relaxed mb-4">
          Upon your request to terminate your account, we will deactivate or delete your account and information from
          our active databases. However, we may retain some information in our files to prevent fraud, troubleshoot
          problems, assist with any investigations, enforce our legal terms and/or comply with applicable legal
          requirements.
        </p>

        {/* SECTION 11 */}
        <h2 id="section-11" className="text-2xl font-semibold text-white mt-12 mb-4">
          11. CONTROLS FOR DO-NOT-TRACK FEATURES
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          Most web browsers and some mobile operating systems and mobile applications include a Do-Not-Track
          (&quot;DNT&quot;) feature or setting you can activate to signal your privacy preference not to have data about your
          online browsing activities monitored and collected. At this stage, no uniform technology standard for
          recognizing and implementing DNT signals has been finalized. As such, we do not currently respond to DNT
          browser signals or any other mechanism that automatically communicates your choice not to be tracked online.
          If a standard for online tracking is adopted that we must follow in the future, we will inform you about
          that practice in a revised version of this Privacy Notice.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          California law requires us to let you know how we respond to web browser DNT signals. Because there
          currently is not an industry or legal standard for recognizing or honoring DNT signals, we do not respond
          to them at this time.
        </p>

        {/* SECTION 12 */}
        <h2 id="section-12" className="text-2xl font-semibold text-white mt-12 mb-4">
          12. DO UNITED STATES RESIDENTS HAVE SPECIFIC PRIVACY RIGHTS?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> If you are a resident of California, Colorado, Connecticut, Delaware,
          Florida, Indiana, Iowa, Kentucky, Maryland, Minnesota, Montana, Nebraska, New Hampshire, New Jersey, Oregon,
          Tennessee, Texas, Utah, or Virginia, you may have the right to request access to and receive details about
          the personal information we maintain about you and how we have processed it, correct inaccuracies, get a
          copy of, or delete your personal information. You may also have the right to withdraw your consent to our
          processing of your personal information. These rights may be limited in some circumstances by applicable
          law.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Categories of personal information we collect</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          We have collected the following categories of personal information in the past twelve (12) months. Please
          refer to the data categories table in Section 1 above for details.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Your rights under US state privacy laws</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          You have rights under certain US state privacy laws. However, these rights are not absolute, and in certain
          cases, we may decline your request as permitted by law. These rights include:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li><strong className="text-white">Right to know</strong> whether or not we are processing your personal data</li>
          <li><strong className="text-white">Right to access</strong> your personal data</li>
          <li><strong className="text-white">Right to correct</strong> inaccuracies in your personal data</li>
          <li><strong className="text-white">Right to request deletion</strong> of your personal data</li>
          <li><strong className="text-white">Right to obtain a copy</strong> of the personal data you previously shared with us</li>
          <li><strong className="text-white">Right to opt out</strong> of the processing of your personal data if it is used for targeted advertising (or sharing as defined under California&apos;s privacy law), the sale of personal data, or profiling in furtherance of decisions that produce legal or similarly significant effects</li>
          <li><strong className="text-white">Right to non-discrimination</strong> for exercising your rights</li>
        </ul>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">California (CCPA/CPRA)</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          California Civil Code Section 1798.83, also known as the &quot;Shine The Light&quot; law permits our users who are
          California residents to request and obtain from us, once a year and free of charge, information about
          categories of personal information (if any) we disclosed to third parties for direct marketing purposes
          and the names and addresses of all third parties with which we shared personal information in the
          immediately preceding calendar year. If you are a California resident and would like to make such a
          request, please submit your request in writing to us using the contact information provided below.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you are under 18 years of age, reside in California, and have a registered account with the Services,
          you have the right to request removal of unwanted data that you publicly post on the Services. To request
          removal of such data, please contact us using the contact information provided below and include the email
          address associated with your account and a statement that you reside in California. We will make sure the
          data is not publicly displayed on the Services, but please be aware that the data may not be completely or
          comprehensively removed from all our systems (e.g., backups, etc.).
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">CCPA metrics disclosure</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          Pursuant to the California Consumer Privacy Act (CCPA), we are required to disclose metrics regarding
          consumer data requests received and processed during the preceding calendar year. We will compile and
          publish these metrics annually, including the number of requests to know, requests to delete, requests to
          opt-out, and the median response time for each request type. These metrics will be available upon request
          by contacting us at{" "}
          <a href="mailto:axistechsupport@gmail.com" className="text-blue-400 hover:text-blue-300 underline">axistechsupport@gmail.com</a>.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Do Not Sell or Share My Personal Information</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          We do not sell personal information as the term &quot;sell&quot; is traditionally understood. However, under
          California&apos;s CCPA/CPRA, &quot;sale&quot; has a broader definition that may include sharing personal information with
          third parties for targeted advertising purposes. To the extent any sharing of your data qualifies as a
          &quot;sale&quot; or &quot;sharing&quot; under the CCPA/CPRA, you have the right to opt out. You may submit an opt-out request
          by contacting us at{" "}
          <a href="mailto:axistechsupport@gmail.com" className="text-blue-400 hover:text-blue-300 underline">axistechsupport@gmail.com</a>{" "}
          with the subject line &quot;Do Not Sell or Share My Personal Information.&quot; We do not knowingly sell or share
          the personal information of consumers under 16 years of age.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Minnesota</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          Minnesota residents have the right to request access to, correction of, and deletion of their personal
          data. You also have the right to obtain a portable copy of your personal data, and the right to opt out
          of the sale of personal data, targeted advertising, and certain profiling activities. We will respond to
          verified consumer requests within the time period required by Minnesota law.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Delaware</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          Delaware residents have the right to confirm whether we are processing their personal data, access their
          personal data, correct inaccuracies, request deletion, and obtain a portable copy. You may also opt out
          of the processing of personal data for purposes of targeted advertising, the sale of personal data, or
          profiling in furtherance of decisions that produce legal or similarly significant effects.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Maryland</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          Maryland residents have the right to access, correct, delete, and obtain a portable copy of their personal
          data. You also have the right to opt out of the sale of personal data, targeted advertising, and profiling.
          Maryland law provides heightened protections for sensitive data and data related to minors.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Oregon</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          Oregon residents have the right to know what personal data we collect, to access it, correct inaccuracies,
          delete it, obtain a portable copy, and opt out of the processing of personal data for targeted advertising,
          the sale of personal data, or profiling. You may exercise these rights by contacting us at the email
          address provided below.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Connecticut</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          Connecticut residents have the right to confirm whether we are processing personal data about them, access
          such data, correct inaccuracies, delete personal data, and obtain a copy in a portable, readily usable
          format. You may also opt out of the processing of personal data for purposes of targeted advertising, the
          sale of personal data, or profiling in furtherance of solely automated decisions that produce legal or
          similarly significant effects.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Florida</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          Florida residents have the right to access, correct, and delete personal data. You also have the right to
          opt out of the sale of personal data, targeted advertising, and certain profiling. Florida law provides
          additional protections for sensitive data and data related to children. We will respond to verifiable
          consumer requests in accordance with the Florida Digital Bill of Rights.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">How to exercise your rights</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          To exercise your privacy rights, you may contact us by email at{" "}
          <a href="mailto:axistechsupport@gmail.com" className="text-blue-400 hover:text-blue-300 underline">axistechsupport@gmail.com</a>.
          We will act upon any request in accordance with applicable data protection laws. If you are a US resident
          making such a request, we may ask you to verify your identity before processing it.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you have a complaint about how we handle your data, you have the right to appeal our decision by
          contacting us at{" "}
          <a href="mailto:axistechsupport@gmail.com" className="text-blue-400 hover:text-blue-300 underline">axistechsupport@gmail.com</a>.
          If your appeal is denied, you may contact your state attorney general to submit a complaint.
        </p>

        {/* SECTION 13 */}
        <h2 id="section-13" className="text-2xl font-semibold text-white mt-12 mb-4">
          13. ARTIFICIAL INTELLIGENCE (AI) TECHNOLOGIES
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We use artificial intelligence technologies to power certain features
          of Pulse News, including AI-generated news summaries and audio narration. This section explains how we
          use AI and your choices regarding these features.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          Pulse News uses artificial intelligence (&quot;AI&quot;) to provide core features of the Service, including but not
          limited to:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>Generating concise news summaries from aggregated third-party news sources</li>
          <li>Producing audio narration of news content using text-to-speech AI models</li>
          <li>Creating visual infographics and data presentations</li>
          <li>Personalizing your news feed based on your reading preferences and behavior</li>
          <li>Curating and prioritizing content relevant to your interests</li>
        </ul>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Accuracy and limitations</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          AI-generated content, including news summaries and audio narration, may not always be accurate, complete,
          or up-to-date. AI models can produce errors, omissions, or misinterpretations of source material. We
          strongly encourage users to verify important information by consulting the original news sources.
          AI-generated content should not be relied upon as the sole source of information for making important
          decisions.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Third-party AI services</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          The AI models used in Pulse News are provided by third-party artificial intelligence service providers.
          Your data may be processed by these AI systems to generate content and improve the quality of our Services.
          These third-party providers are contractually obligated to maintain the confidentiality and security of
          your data in accordance with applicable privacy laws.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Data processing by AI systems</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          Data may be processed by AI systems to improve content delivery, personalize your experience, and enhance
          the overall quality of the Service. This processing may include analyzing your reading patterns,
          preferences, and engagement metrics to tailor news summaries and recommendations to your interests.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Opting out of AI-powered features</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          You can opt out of AI-powered features by adjusting your settings within the Pulse News application.
          Disabling AI features may limit the functionality of the Service, including the availability of
          AI-generated summaries, audio narration, and personalized content recommendations. To opt out, navigate
          to your account settings or contact us at{" "}
          <a href="mailto:axistechsupport@gmail.com" className="text-blue-400 hover:text-blue-300 underline">axistechsupport@gmail.com</a>{" "}
          for assistance.
        </p>

        {/* SECTION 14 */}
        <h2 id="section-14" className="text-2xl font-semibold text-white mt-12 mb-4">
          14. DO WE MAKE UPDATES TO THIS NOTICE?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> Yes, we will update this notice as necessary to stay compliant with
          relevant laws.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We may update this Privacy Notice from time to time. The updated version will be indicated by an updated
          &quot;Last updated&quot; date at the top of this Privacy Notice. If we make material changes to this Privacy Notice,
          we may notify you either by prominently posting a notice of such changes or by directly sending you a
          notification. We encourage you to review this Privacy Notice frequently to be informed of how we are
          protecting your information.
        </p>

        {/* SECTION 15 */}
        <h2 id="section-15" className="text-2xl font-semibold text-white mt-12 mb-4">
          15. HOW CAN YOU CONTACT US ABOUT THIS NOTICE?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you have questions or comments about this notice, you may contact us at:
        </p>
        <div className="mb-4 text-gray-300 leading-relaxed">
          <p className="font-semibold text-white">AXIS TECHNOLOGIES LLC</p>
          <p>339 Market St</p>
          <p>Saddle Brook, NJ 07663</p>
          <p>United States</p>
          <p>
            <a href="mailto:axistechsupport@gmail.com" className="text-blue-400 hover:text-blue-300 underline">axistechsupport@gmail.com</a>
          </p>
        </div>

        {/* SECTION 16 */}
        <h2 id="section-16" className="text-2xl font-semibold text-white mt-12 mb-4">
          16. HOW CAN YOU REVIEW, UPDATE, OR DELETE THE DATA WE COLLECT FROM YOU?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          Based on the applicable laws of your country or state of residence in the US, you may have the right to
          request access to the personal information we collect from you, details about how we have processed it,
          correct inaccuracies, or delete your personal information. You may also have the right to withdraw your
          consent to our processing of your personal information. These rights may be limited in some circumstances
          by applicable law.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          To request to review, update, or delete your personal information, please contact us at{" "}
          <a href="mailto:axistechsupport@gmail.com" className="text-blue-400 hover:text-blue-300 underline">axistechsupport@gmail.com</a>.
        </p>

        <div className="mt-16 pt-8 border-t border-zinc-800 text-gray-500 text-sm">
          <p>&copy; {new Date().getFullYear()} AXIS TECHNOLOGIES LLC. All rights reserved.</p>
        </div>
      </div>
    </div>
  );
}
