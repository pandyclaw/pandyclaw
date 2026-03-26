import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Privacy Policy — ReviewBot",
  description: "Privacy Policy for ReviewBot by Axis Technologies LLC",
};

export default function PrivacyPolicy() {
  return (
    <div className="min-h-screen bg-zinc-950 text-gray-300">
      <div className="max-w-4xl mx-auto px-6 py-16">
        <h1 className="text-4xl font-bold text-white mb-2">Privacy Policy</h1>
        <p className="text-gray-400 mb-12">Last updated: March 25, 2026</p>

        <p className="text-gray-300 leading-relaxed mb-4">
          This Privacy Notice for <strong className="text-white">AXIS TECHNOLOGIES LLC</strong> (&quot;we,&quot; &quot;us,&quot; or &quot;our&quot;), describes how and why we might collect, store, use, and/or share (&quot;process&quot;) your information when you use our services (&quot;Services&quot;), such as when you:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>Visit our website at{" "}
            <a href="https://reviewbot.vercel.app" className="text-blue-400 hover:text-blue-300 underline">
              https://reviewbot.vercel.app
            </a>
          </li>
          <li>Use ReviewBot, our AI-powered business review response generator for drafting professional replies</li>
          <li>Engage with us in other related ways, including any sales, marketing, or events</li>
        </ul>

        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Questions or concerns?</strong> Reading this Privacy Notice will help you understand your privacy rights and choices. If you do not agree with our policies and practices, please do not use our Services. If you still have any questions or concerns, please contact us at{" "}
          <a href="mailto:axistechsupport@gmail.com" className="text-blue-400 hover:text-blue-300 underline">
            axistechsupport@gmail.com
          </a>.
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
          <li><a href="#section-13" className="text-blue-400 hover:text-blue-300 underline">ARTIFICIAL INTELLIGENCE (AI) TECHNOLOGIES</a></li>
          <li><a href="#section-14" className="text-blue-400 hover:text-blue-300 underline">DO WE MAKE UPDATES TO THIS NOTICE?</a></li>
          <li><a href="#section-15" className="text-blue-400 hover:text-blue-300 underline">HOW CAN YOU CONTACT US ABOUT THIS NOTICE?</a></li>
          <li><a href="#section-16" className="text-blue-400 hover:text-blue-300 underline">HOW CAN YOU REVIEW, UPDATE, OR DELETE THE DATA WE COLLECT FROM YOU?</a></li>
        </ol>

        {/* SECTION 1 */}
        <h2 id="section-1" className="text-2xl font-semibold text-white mt-12 mb-4">
          1. WHAT INFORMATION DO WE COLLECT?
        </h2>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Personal information you disclose to us</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We collect personal information that you voluntarily provide to us when you register on the Services, express an interest in obtaining information about us or our products and Services, when you participate in activities on the Services, or otherwise when you contact us.
        </p>

        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Personal information provided by you.</strong> The personal information that we collect depends on the context of your interactions with us and the Services, the choices you make, and the products and features you use. The personal information we collect may include the following:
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
          <li>Debit/credit card numbers (via payment processor)</li>
        </ul>

        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Sensitive Information.</strong> We do not process sensitive information.
        </p>

        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Social Media Login Data.</strong> We may provide you with the option to register with us using your existing social media account details, like your Facebook, X, or other social media account. If you choose to register in this way, we will collect certain profile information about you from the social media provider, as described in the section called &quot;HOW DO WE HANDLE YOUR SOCIAL LOGINS?&quot; below.
        </p>

        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Application Data.</strong> If you use our application(s), we also may collect the following information if you choose to provide us with access or permission:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li><em>Push Notifications.</em> We may request to send you push notifications regarding your account or certain features of the application(s). If you wish to opt out from receiving these types of communications, you may turn them off in your device&apos;s settings.</li>
        </ul>

        <p className="text-gray-300 leading-relaxed mb-4">
          This information is primarily needed to maintain the security and operation of our application(s), for troubleshooting, and for our internal analytics and reporting purposes.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Information automatically collected</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> Some information — such as your Internet Protocol (IP) address and/or browser and device characteristics — is collected automatically when you visit our Services.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We automatically collect certain information when you visit, use, or navigate the Services. This information does not reveal your specific identity (like your name or contact information) but may include device and usage information, such as your IP address, browser and device characteristics, operating system, language preferences, referring URLs, device name, country, location, information about how and when you use our Services, and other technical information. This information is primarily needed to maintain the security and operation of our Services, and for our internal analytics and reporting purposes.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          Like many businesses, we also collect information through cookies and similar technologies. The information we collect includes:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li><em>Log and Usage Data.</em> Log and usage data is service-related, diagnostic, usage, and performance information our servers automatically collect when you access or use our Services and which we record in log files. This log data may include your IP address, device information, browser type and settings, and information about your activity in the Services (such as the date/time stamps associated with your usage, pages and files viewed, searches, and other actions you take such as which features you use), device event information (such as system activity, error reports, and hardware settings).</li>
          <li><em>Device Data.</em> We collect device data such as information about your computer, phone, tablet, or other device you use to access the Services. Depending on the device used, this device data may include information such as your IP address (or proxy server), device and application identification numbers, location, browser type, hardware model, Internet service provider and/or mobile carrier, operating system, and system configuration information.</li>
          <li><em>Location Data.</em> We collect location data such as information about your device&apos;s location, which can be either precise or imprecise. How much information we collect depends on the type and settings of the device you use to access the Services. For example, we may use GPS and other technologies to collect geolocation data that tells us your current location (based on your IP address). You can opt out of allowing us to collect this information either by refusing access to the information or by disabling your Location setting on your device. However, if you choose to opt out, you may not be able to use certain aspects of the Services.</li>
        </ul>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Personal Information Categories</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          The following table summarizes the categories of personal information we may collect, with examples and whether each is collected:
        </p>

        <div className="overflow-x-auto mb-4">
          <table className="w-full border border-zinc-700 text-sm">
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
                <td className="border border-zinc-700 px-4 py-2">B. Personal information (CA Civil Code §1798.80)</td>
                <td className="border border-zinc-700 px-4 py-2">Name, address, telephone number</td>
                <td className="border border-zinc-700 px-4 py-2 text-white font-semibold">Yes</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-2">C. Protected classification characteristics</td>
                <td className="border border-zinc-700 px-4 py-2">Gender, age, date of birth, race, citizenship, marital status</td>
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
                <td className="border border-zinc-700 px-4 py-2">Browsing history, search history, interaction with our or other websites/apps</td>
                <td className="border border-zinc-700 px-4 py-2 text-white font-semibold">Yes</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-2">G. Geolocation data</td>
                <td className="border border-zinc-700 px-4 py-2">Device location</td>
                <td className="border border-zinc-700 px-4 py-2">No</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-2">H. Audio, electronic, visual, thermal, olfactory, or similar information</td>
                <td className="border border-zinc-700 px-4 py-2">Audio recordings, images, video, thermal data</td>
                <td className="border border-zinc-700 px-4 py-2">No</td>
              </tr>
              <tr>
                <td className="border border-zinc-700 px-4 py-2">I. Professional or employment-related information</td>
                <td className="border border-zinc-700 px-4 py-2">Job title, employer, work history</td>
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
                <td className="border border-zinc-700 px-4 py-2">Financial account information, health information, precise geolocation</td>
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
          <strong className="text-white">In Short:</strong> We process your information to provide, improve, and administer our Services, communicate with you, for security and fraud prevention, and to comply with law. We may also process your information for other purposes with your consent.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We process your personal information for a variety of reasons, depending on how you interact with our Services, including:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li><strong className="text-white">To facilitate account creation and authentication</strong> and otherwise manage user accounts. We may process your information so you can create and log in to your account, as well as keep your account in working order.</li>
          <li><strong className="text-white">To deliver and facilitate delivery of services to the user.</strong> We may process your information to provide you with the requested service, including generating AI-powered review responses.</li>
          <li><strong className="text-white">To respond to user inquiries/offer support to users.</strong> We may process your information to respond to your inquiries and solve any potential issues you might have with the requested service.</li>
          <li><strong className="text-white">To send administrative information to you.</strong> We may process your information to send you details about our products and services, changes to our terms and policies, and other similar information.</li>
          <li><strong className="text-white">To fulfill and manage your orders.</strong> We may process your information to fulfill and manage your orders, payments, returns, and exchanges made through the Services.</li>
          <li><strong className="text-white">To enable user-to-user communications.</strong> We may process your information if you choose to use any of our offerings that allow for communication with another user.</li>
          <li><strong className="text-white">To request feedback.</strong> We may process your information when necessary to request feedback and to contact you about your use of our Services.</li>
          <li><strong className="text-white">To protect our Services.</strong> We may process your information as part of our efforts to keep our Services safe and secure, including fraud monitoring and prevention.</li>
          <li><strong className="text-white">To identify usage trends.</strong> We may process information about how you use our Services to better understand how they are being used so we can improve them.</li>
          <li><strong className="text-white">To determine the effectiveness of our marketing and promotional campaigns.</strong> We may process your information to better understand how to provide marketing and promotional campaigns that are most relevant to you.</li>
          <li><strong className="text-white">To save or protect an individual&apos;s vital interest.</strong> We may process your information when necessary to save or protect an individual&apos;s vital interest, such as to prevent harm.</li>
        </ul>

        {/* SECTION 3 */}
        <h2 id="section-3" className="text-2xl font-semibold text-white mt-12 mb-4">
          3. WHAT LEGAL BASES DO WE RELY ON TO PROCESS YOUR PERSONAL INFORMATION?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We only process your personal information when we believe it is necessary and we have a valid legal reason (i.e., legal basis) to do so under applicable law, like with your consent, to comply with laws, to provide you with services to enter into or fulfill our contractual obligations, to protect your rights, or to fulfill our legitimate business interests.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white"><em>If you are located in the EU or UK, this section applies to you.</em></strong>
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          The General Data Protection Regulation (GDPR) and UK GDPR require us to explain the valid legal bases we rely on in order to process your personal information. As such, we may rely on the following legal bases to process your personal information:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li><strong className="text-white">Consent.</strong> We may process your information if you have given us permission (i.e., consent) to use your personal information for a specific purpose. You can withdraw your consent at any time.</li>
          <li><strong className="text-white">Performance of a Contract.</strong> We may process your personal information when we believe it is necessary to fulfill our contractual obligations to you, including providing our Services or at your request prior to entering into a contract with you.</li>
          <li><strong className="text-white">Legitimate Interests.</strong> We may process your information when we believe it is reasonably necessary to achieve our legitimate business interests and those interests do not outweigh your interests and fundamental rights and freedoms.</li>
          <li><strong className="text-white">Legal Obligations.</strong> We may process your information where we believe it is necessary for compliance with our legal obligations, such as to cooperate with a law enforcement body or regulatory agency, exercise or defend our legal rights, or disclose your information as evidence in litigation in which we are involved.</li>
          <li><strong className="text-white">Vital Interests.</strong> We may process your information where we believe it is necessary to protect your vital interests or the vital interests of a third party, such as situations involving potential threats to the safety of any person.</li>
        </ul>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white"><em>If you are located in Canada, this section applies to you.</em></strong>
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We may process your information if you have given us specific permission (i.e., express consent) to use your personal information for a specific purpose, or in situations where your permission can be inferred (i.e., implied consent). You can withdraw your consent at any time. In some exceptional cases, we may be legally permitted under applicable law to process your information without your consent, including for example if collection is clearly in the interests of an individual and consent cannot be obtained in a timely way.
        </p>

        {/* SECTION 4 */}
        <h2 id="section-4" className="text-2xl font-semibold text-white mt-12 mb-4">
          4. WHEN AND WITH WHOM DO WE SHARE YOUR PERSONAL INFORMATION?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We may share information in specific situations described in this section and/or with the following categories of third parties.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Vendors, Consultants, and Other Third-Party Service Providers.</strong> We may share your data with third-party vendors, service providers, contractors, or agents (&quot;third parties&quot;) who perform services for us or on our behalf and require access to such information to do that work. The categories of third parties we may share personal information with are as follows:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>Cloud Computing Services</li>
          <li>Data Analytics Services</li>
          <li>Data Storage Service Providers</li>
          <li>Performance Monitoring Tools</li>
          <li>AI Service Providers (e.g., Anthropic for AI-generated review responses)</li>
          <li>User Account Registration &amp; Authentication Services</li>
          <li>Website Hosting Service Providers</li>
        </ul>
        <p className="text-gray-300 leading-relaxed mb-4">
          We also may need to share your personal information in the following situations:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li><strong className="text-white">Business Transfers.</strong> We may share or transfer your information in connection with, or during negotiations of, any merger, sale of company assets, financing, or acquisition of all or a portion of our business to another company.</li>
          <li><strong className="text-white">Affiliates.</strong> We may share your information with our affiliates, in which case we will require those affiliates to honor this Privacy Notice. Affiliates include our parent company and any subsidiaries, joint venture partners, or other companies that we control or that are under common control with us.</li>
          <li><strong className="text-white">Business Partners.</strong> We may share your information with our business partners to offer you certain products, services, or promotions.</li>
        </ul>

        {/* SECTION 5 */}
        <h2 id="section-5" className="text-2xl font-semibold text-white mt-12 mb-4">
          5. DO WE USE COOKIES AND OTHER TRACKING TECHNOLOGIES?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We may use cookies and other tracking technologies to collect and store your information.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We may use cookies and similar tracking technologies (like web beacons and pixels) to gather information when you interact with our Services. Some online tracking technologies help us maintain the security of our Services and your account, prevent crashes, fix bugs, save your preferences, and assist with basic site functions.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We also permit third parties and service providers to use online tracking technologies on our Services for analytics and advertising, including to help manage and display advertisements, to tailor advertisements to your interests, or to send abandoned shopping cart reminders (depending on your communication preferences). The third parties and service providers use their technology to provide advertising about products and services tailored to your interests which may appear either on our Services or on other websites.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          Specific information about how we use such technologies and how you can refuse certain cookies is set out in our Cookie Notice. To the extent any personal information is collected via cookies, the remainder of this Privacy Notice applies.
        </p>

        {/* SECTION 6 */}
        <h2 id="section-6" className="text-2xl font-semibold text-white mt-12 mb-4">
          6. HOW DO WE HANDLE YOUR SOCIAL LOGINS?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> If you choose to register or log in to our Services using a social media account, we may have access to certain information about you.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          Our Services offer you the ability to register and log in using your third-party social media account details (like your Google, Facebook, or X logins). Where you choose to do this, we will receive certain profile information about you from your social media provider. The profile information we receive may vary depending on the social media provider concerned, but will often include your name, email address, friends list, and profile picture, as well as other information you choose to make public on such a social media platform.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We will use the information we receive only for the purposes that are described in this Privacy Notice or that are otherwise made clear to you on the relevant Services. Please note that we do not control, and are not responsible for, other uses of your personal information by your third-party social media provider. We recommend that you review their privacy notice to understand how they collect, use, and share your personal information, and how you can set your privacy preferences on their sites and apps.
        </p>

        {/* SECTION 7 */}
        <h2 id="section-7" className="text-2xl font-semibold text-white mt-12 mb-4">
          7. HOW LONG DO WE KEEP YOUR INFORMATION?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We keep your information for as long as necessary to fulfill the purposes outlined in this Privacy Notice unless otherwise required by law.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We will only keep your personal information for as long as it is necessary for the purposes set out in this Privacy Notice, unless a longer retention period is required or permitted by law (such as tax, accounting, or other legal requirements). No purpose in this notice will require us keeping your personal information for longer than the period of time in which users have an account with us.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          When we have no ongoing legitimate business need to process your personal information, we will either delete or anonymize such information, or, if this is not possible (for example, because your personal information has been stored in backup archives), then we will securely store your personal information and isolate it from any further processing until deletion is possible.
        </p>

        {/* SECTION 8 */}
        <h2 id="section-8" className="text-2xl font-semibold text-white mt-12 mb-4">
          8. HOW DO WE KEEP YOUR INFORMATION SAFE?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We aim to protect your personal information through a system of organizational and technical security measures.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We have implemented appropriate and reasonable technical and organizational security measures designed to protect the security of any personal information we process. However, despite our safeguards and efforts to secure your information, no electronic transmission over the Internet or information storage technology can be guaranteed to be 100% secure, so we cannot promise or guarantee that hackers, cybercriminals, or other unauthorized third parties will not be able to defeat our security and improperly collect, access, steal, or modify your information. Although we will do our best to protect your personal information, transmission of personal information to and from our Services is at your own risk. You should only access the Services within a secure environment.
        </p>

        {/* SECTION 9 */}
        <h2 id="section-9" className="text-2xl font-semibold text-white mt-12 mb-4">
          9. DO WE COLLECT INFORMATION FROM MINORS?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We do not knowingly collect data from or market to children under 18 years of age.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We do not knowingly collect, solicit data from, or market to children under 18 years of age, nor do we knowingly sell such personal information. By using the Services, you represent that you are at least 18 or that you are the parent or guardian of such a minor and consent to such minor dependent&apos;s use of the Services. If we learn that personal information from users less than 18 years of age has been collected, we will deactivate the account and take reasonable measures to promptly delete such data from our records. If you become aware of any data we may have collected from children under age 18, please contact us at{" "}
          <a href="mailto:axistechsupport@gmail.com" className="text-blue-400 hover:text-blue-300 underline">
            axistechsupport@gmail.com
          </a>.
        </p>

        {/* SECTION 10 */}
        <h2 id="section-10" className="text-2xl font-semibold text-white mt-12 mb-4">
          10. WHAT ARE YOUR PRIVACY RIGHTS?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> Depending on your state of residence in the US or in some regions, such as the European Economic Area (EEA), United Kingdom (UK), Switzerland, and Canada, you have rights that allow you greater access to and control over your personal information. You may review, change, or terminate your account at any time, depending on your country, province, or state of residence.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          In some regions (like the EEA, UK, Switzerland, and Canada), you have certain rights under applicable data protection laws. These may include the right (i) to request access and obtain a copy of your personal information, (ii) to request rectification or erasure, (iii) to restrict the processing of your personal information, (iv) if applicable, to data portability, and (v) not to be subject to automated decision-making. In certain circumstances, you may also have the right to object to the processing of your personal information.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you are a resident in the European Economic Area and you believe we are unlawfully processing your personal information, you also have the right to complain to your{" "}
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
          If we are relying on your consent to process your personal information, which may be express and/or implied consent depending on the applicable law, you have the right to withdraw your consent at any time. You can withdraw your consent at any time by contacting us using the contact details provided in the section &quot;HOW CAN YOU CONTACT US ABOUT THIS NOTICE?&quot; below.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          However, please note that this will not affect the lawfulness of the processing before its withdrawal nor, when applicable law allows, will it affect the processing of your personal information conducted in reliance on lawful processing grounds other than consent.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Account Information</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you would at any time like to review or change the information in your account or terminate your account, you can:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>Log in to your account settings and update your user account.</li>
          <li>Contact us using the contact information provided.</li>
        </ul>
        <p className="text-gray-300 leading-relaxed mb-4">
          Upon your request to terminate your account, we will deactivate or delete your account and information from our active databases. However, we may retain some information in our files to prevent fraud, troubleshoot problems, assist with any investigations, enforce our legal terms, and/or comply with applicable legal requirements.
        </p>

        {/* SECTION 11 */}
        <h2 id="section-11" className="text-2xl font-semibold text-white mt-12 mb-4">
          11. CONTROLS FOR DO-NOT-TRACK FEATURES
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          Most web browsers and some mobile operating systems and mobile applications include a Do-Not-Track (&quot;DNT&quot;) feature or setting you can activate to signal your privacy preference not to have data about your online browsing activities monitored and collected. At this stage, no uniform technology standard for recognizing and implementing DNT signals has been finalized. As such, we do not currently respond to DNT browser signals or any other mechanism that automatically communicates your choice not to be tracked online. If a standard for online tracking is adopted that we must follow in the future, we will inform you about that practice in a revised version of this Privacy Notice.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          California law requires us to let you know how we respond to web browser DNT signals. Because there currently is not an industry or legal standard for recognizing or honoring DNT signals, we do not respond to them at this time.
        </p>

        {/* SECTION 12 */}
        <h2 id="section-12" className="text-2xl font-semibold text-white mt-12 mb-4">
          12. DO UNITED STATES RESIDENTS HAVE SPECIFIC PRIVACY RIGHTS?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> If you are a resident of California, Colorado, Connecticut, Delaware, Florida, Indiana, Iowa, Kentucky, Maryland, Minnesota, Montana, Nebraska, New Hampshire, New Jersey, Oregon, Tennessee, Texas, Utah, or Virginia, you may have additional rights regarding your personal data under applicable state privacy laws.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Your US State Privacy Rights</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          Several US states have enacted data privacy laws that grant their residents specific rights regarding their personal information. Below is a summary of rights that may be available to you depending on your state of residence:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li><strong className="text-white">Right to Know / Access.</strong> You have the right to request that we disclose what personal information we have collected about you, including the categories of personal information, the categories of sources, the business or commercial purpose for collecting it, and the categories of third parties to whom we disclosed it.</li>
          <li><strong className="text-white">Right to Delete.</strong> You have the right to request the deletion of your personal information that we have collected from you, subject to certain exceptions.</li>
          <li><strong className="text-white">Right to Correct.</strong> You have the right to request that we correct inaccurate personal information that we maintain about you.</li>
          <li><strong className="text-white">Right to Opt-Out of Sale or Sharing.</strong> You have the right to opt out of the &quot;sale&quot; of your personal information or the &quot;sharing&quot; of your personal information for cross-context behavioral advertising purposes. We do not sell personal information or share it for cross-context behavioral advertising.</li>
          <li><strong className="text-white">Right to Non-Discrimination.</strong> You have the right not to receive discriminatory treatment by us for the exercise of your privacy rights.</li>
          <li><strong className="text-white">Right to Data Portability.</strong> You have the right to obtain your personal information in a portable and, to the extent technically feasible, readily usable format that allows you to transmit the data to another entity without hindrance.</li>
          <li><strong className="text-white">Right to Limit Use of Sensitive Personal Information.</strong> If we collect sensitive personal information, you may have the right to direct us to only use or disclose it for purposes necessary to provide the Services.</li>
        </ul>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">California (CCPA/CPRA)</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          California residents have specific rights under the California Consumer Privacy Act (CCPA) as amended by the California Privacy Rights Act (CPRA). These include the right to know, the right to delete, the right to correct, the right to opt-out of the sale or sharing of personal information, and the right to limit the use of sensitive personal information. California residents may also designate an authorized agent to make requests on their behalf.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">CCPA Metrics Disclosure:</strong> In the preceding twelve (12) months, we have collected the categories of personal information described in Section 1 above. We disclose personal information to third-party service providers for business purposes as described in Section 4. We do not sell personal information to third parties and have not done so in the preceding twelve (12) months. We do not share personal information for cross-context behavioral advertising. We will provide annual metrics regarding consumer requests received, complied with, denied, and median response times as required by the CCPA regulations.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Do Not Sell or Share My Personal Information:</strong> We do not sell your personal information to third parties, and we do not share your personal information with third parties for cross-context behavioral advertising. If in the future we engage in such activities, we will provide you with clear notice and an opportunity to opt out. You may submit a verifiable consumer request to us using the contact information provided in Section 15. We will verify your identity before processing any request and may ask for additional information to confirm your identity.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Minnesota</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          Minnesota residents have the right to know, access, correct, delete, and obtain a portable copy of their personal data. Minnesota residents also have the right to opt out of targeted advertising, the sale of personal data, and profiling in furtherance of decisions that produce legal or similarly significant effects. You may also have the right to question the results of profiling.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Delaware</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          Delaware residents have the right to access, correct, delete, and obtain a portable copy of their personal data. Delaware residents also have the right to opt out of the processing of their personal data for purposes of targeted advertising, sale of personal data, or profiling in furtherance of decisions that produce legal or similarly significant effects.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Maryland</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          Maryland residents have the right to access, correct, delete, and obtain a portable copy of their personal data. Maryland law places additional restrictions on the sale of sensitive data and limits the collection of personal data to what is reasonably necessary and proportionate to provide or maintain a specific product or service requested by the consumer.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Oregon</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          Oregon residents have the right to know, access, correct, delete, and obtain a copy of their personal data. Oregon residents also have the right to opt out of the processing of personal data for targeted advertising, the sale of personal data, and profiling. Oregon law also requires controllers to conduct data protection assessments for certain processing activities.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Connecticut</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          Connecticut residents have the right to access, correct, delete, and obtain a copy of their personal data. Connecticut residents also have the right to opt out of the processing of personal data for purposes of targeted advertising, the sale of personal data, and profiling in furtherance of solely automated decisions that produce legal or similarly significant effects.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Florida</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          Florida residents have the right to access, correct, and delete their personal data, and the right to opt out of the sale of personal data and targeted advertising. Florida law provides additional protections for children&apos;s data and includes a private right of action for certain violations involving surveillance activities.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">How to Exercise Your Rights</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          To exercise any of the rights described above, please submit a verifiable consumer request to us by emailing us at{" "}
          <a href="mailto:axistechsupport@gmail.com" className="text-blue-400 hover:text-blue-300 underline">
            axistechsupport@gmail.com
          </a>. We will respond to your request within 45 days. If we need additional time, we will inform you of the reason and extension period in writing. If you have an account with us, we may deliver our written response to that account. Any disclosures we provide will only cover the 12-month period preceding the receipt of your request.
        </p>

        {/* SECTION 13 */}
        <h2 id="section-13" className="text-2xl font-semibold text-white mt-12 mb-4">
          13. ARTIFICIAL INTELLIGENCE (AI) TECHNOLOGIES
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> We use artificial intelligence technologies to provide core features of our Services. Below we describe how we use AI and your choices regarding it.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          ReviewBot uses artificial intelligence powered by Anthropic Claude to generate professional review responses. When you submit review text to our Services, the content is processed by our AI system to generate suggested responses that you may use as a starting point for replying to business reviews.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">How AI is used in ReviewBot:</strong>
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>The app uses artificial intelligence powered by Anthropic Claude to generate AI-generated review responses for business owners and managers.</li>
          <li>When you submit review text, it is sent to third-party AI services (Anthropic) for processing and response generation.</li>
          <li>AI-generated responses should always be reviewed and edited by a human before posting. AI-generated content may not accurately reflect your business&apos;s voice, policies, or specific circumstances.</li>
          <li>We do not use your review data, prompts, or generated responses to train AI models. Your content is processed solely for the purpose of providing you with the requested AI-generated response.</li>
          <li>Users retain full control over whether to use, modify, or discard AI-generated suggestions. No AI-generated content is posted or published on your behalf without your explicit action.</li>
        </ul>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Third-Party AI Processing:</strong> Review text you submit is processed by Anthropic&apos;s AI services. Anthropic&apos;s processing of this data is governed by their own privacy policy and terms of service. We encourage you to review{" "}
          <a href="https://www.anthropic.com/privacy" className="text-blue-400 hover:text-blue-300 underline" target="_blank" rel="noopener noreferrer">
            Anthropic&apos;s Privacy Policy
          </a>{" "}
          to understand how they handle data.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">AI Disclaimer:</strong> AI-generated responses are provided &quot;as is&quot; and may contain inaccuracies, errors, or content that does not appropriately address the original review. AI-generated responses should be reviewed and edited before posting. Axis Technologies LLC is not responsible for any consequences arising from the use of AI-generated content without proper human review.
        </p>

        {/* SECTION 14 */}
        <h2 id="section-14" className="text-2xl font-semibold text-white mt-12 mb-4">
          14. DO WE MAKE UPDATES TO THIS NOTICE?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">In Short:</strong> Yes, we will update this notice as necessary to stay compliant with relevant laws.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We may update this Privacy Notice from time to time. The updated version will be indicated by an updated &quot;Last updated&quot; date at the top of this Privacy Notice. If we make material changes to this Privacy Notice, we may notify you either by prominently posting a notice of such changes or by directly sending you a notification. We encourage you to review this Privacy Notice frequently to be informed of how we are protecting your information.
        </p>

        {/* SECTION 15 */}
        <h2 id="section-15" className="text-2xl font-semibold text-white mt-12 mb-4">
          15. HOW CAN YOU CONTACT US ABOUT THIS NOTICE?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you have questions or comments about this notice, you may email us at{" "}
          <a href="mailto:axistechsupport@gmail.com" className="text-blue-400 hover:text-blue-300 underline">
            axistechsupport@gmail.com
          </a>{" "}
          or contact us by post at:
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          AXIS TECHNOLOGIES LLC<br />
          339 Market St<br />
          Saddle Brook, NJ 07663<br />
          United States
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          Email:{" "}
          <a href="mailto:axistechsupport@gmail.com" className="text-blue-400 hover:text-blue-300 underline">
            axistechsupport@gmail.com
          </a>
        </p>

        {/* SECTION 16 */}
        <h2 id="section-16" className="text-2xl font-semibold text-white mt-12 mb-4">
          16. HOW CAN YOU REVIEW, UPDATE, OR DELETE THE DATA WE COLLECT FROM YOU?
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          Based on the applicable laws of your country or state of residence in the US, you may have the right to request access to the personal information we collect from you, details about how we have processed it, correct inaccuracies, or delete your personal information. You may also have the right to withdraw your consent to our processing of your personal information. These rights may be limited in some circumstances by applicable law.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          To request to review, update, or delete your personal information, please email us at{" "}
          <a href="mailto:axistechsupport@gmail.com" className="text-blue-400 hover:text-blue-300 underline">
            axistechsupport@gmail.com
          </a>.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We will respond to your request within 30 days of receipt. In certain circumstances, we may need to extend this period by an additional 60 days, in which case we will notify you of the extension and the reasons for it.
        </p>

        {/* Footer */}
        <div className="mt-16 pt-8 border-t border-zinc-800">
          <p className="text-gray-500 text-sm">
            &copy; {new Date().getFullYear()} AXIS TECHNOLOGIES LLC. All rights reserved.
          </p>
        </div>
      </div>
    </div>
  );
}
