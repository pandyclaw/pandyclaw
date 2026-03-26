import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Privacy Notice — MarketBrief",
  description: "Privacy Notice for MarketBrief by Axis Technologies LLC",
};

export default function PrivacyPage() {
  return (
    <div className="min-h-screen bg-zinc-950 text-gray-300">
      <div className="max-w-4xl mx-auto px-6 py-16">
        <h1 className="text-4xl font-bold text-white mb-2">Privacy Notice</h1>
        <p className="text-gray-400 mb-12">Last updated: March 25, 2026</p>

        <p className="text-gray-300 leading-relaxed mb-4">
          This Privacy Notice for <strong className="text-white">AXIS TECHNOLOGIES LLC</strong> (doing business as <strong className="text-white">MarketBrief</strong>) (&quot;we,&quot; &quot;us,&quot; or &quot;our&quot;), describes how and why we might access, collect, store, use, and/or share (&quot;process&quot;) your personal information when you use our services (&quot;Services&quot;), including when you:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>Visit our website at <a href="https://marketbrief.vercel.app" className="text-blue-400 hover:text-blue-300 underline">https://marketbrief.vercel.app</a>, or any website of ours that links to this Privacy Notice</li>
          <li>Engage with us in other related ways, including any sales, marketing, or events</li>
        </ul>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Questions or concerns?</strong> Reading this Privacy Notice will help you understand your privacy rights and choices. If you do not agree with our policies and practices, please do not use our Services. If you still have any questions or concerns, please contact us at the information provided in Section 15.
        </p>

        <h2 className="text-2xl font-semibold text-white mt-12 mb-4">TABLE OF CONTENTS</h2>
        <ol className="list-decimal list-inside space-y-2 mb-4 text-blue-400">
          <li><a href="#section-1" className="text-blue-400 hover:text-blue-300 underline">WHAT INFORMATION DO WE COLLECT?</a></li>
          <li><a href="#section-2" className="text-blue-400 hover:text-blue-300 underline">HOW DO WE PROCESS YOUR INFORMATION?</a></li>
          <li><a href="#section-3" className="text-blue-400 hover:text-blue-300 underline">WHAT LEGAL BASES DO WE RELY ON TO PROCESS YOUR INFORMATION?</a></li>
          <li><a href="#section-4" className="text-blue-400 hover:text-blue-300 underline">WHEN AND WITH WHOM DO WE SHARE YOUR PERSONAL INFORMATION?</a></li>
          <li><a href="#section-5" className="text-blue-400 hover:text-blue-300 underline">DO WE USE COOKIES AND OTHER TRACKING TECHNOLOGIES?</a></li>
          <li><a href="#section-6" className="text-blue-400 hover:text-blue-300 underline">DO WE OFFER ARTIFICIAL INTELLIGENCE-BASED PRODUCTS?</a></li>
          <li><a href="#section-7" className="text-blue-400 hover:text-blue-300 underline">HOW DO WE HANDLE YOUR SOCIAL LOGINS?</a></li>
          <li><a href="#section-8" className="text-blue-400 hover:text-blue-300 underline">HOW LONG DO WE KEEP YOUR INFORMATION?</a></li>
          <li><a href="#section-9" className="text-blue-400 hover:text-blue-300 underline">HOW DO WE KEEP YOUR INFORMATION SAFE?</a></li>
          <li><a href="#section-10" className="text-blue-400 hover:text-blue-300 underline">DO WE COLLECT INFORMATION FROM MINORS?</a></li>
          <li><a href="#section-11" className="text-blue-400 hover:text-blue-300 underline">WHAT ARE YOUR PRIVACY RIGHTS?</a></li>
          <li><a href="#section-12" className="text-blue-400 hover:text-blue-300 underline">CONTROLS FOR DO-NOT-TRACK FEATURES</a></li>
          <li><a href="#section-13" className="text-blue-400 hover:text-blue-300 underline">DO UNITED STATES RESIDENTS HAVE SPECIFIC PRIVACY RIGHTS?</a></li>
          <li><a href="#section-14" className="text-blue-400 hover:text-blue-300 underline">DO WE MAKE UPDATES TO THIS NOTICE?</a></li>
          <li><a href="#section-15" className="text-blue-400 hover:text-blue-300 underline">HOW CAN YOU CONTACT US ABOUT THIS NOTICE?</a></li>
          <li><a href="#section-16" className="text-blue-400 hover:text-blue-300 underline">HOW CAN YOU REVIEW, UPDATE, OR DELETE THE DATA WE COLLECT FROM YOU?</a></li>
        </ol>

        {/* SECTION 1 */}
        <h2 id="section-1" className="text-2xl font-semibold text-white mt-12 mb-4">1. WHAT INFORMATION DO WE COLLECT?</h2>
        <p className="italic text-gray-400 mb-4"><strong className="text-white not-italic">In Short:</strong> We collect personal information that you voluntarily provide to us when you register, express interest in our services, or contact us, as well as information automatically collected when you use our services.</p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Personal Information Provided by You</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          We collect personal information that you voluntarily provide to us when you register on the Services, express an interest in obtaining information about us or our products and Services, when you participate in activities on the Services, or otherwise when you contact us.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Personal Information Provided by You.</strong> The personal information that we collect depends on the context of your interactions with us and the Services, the choices you make, and the products and features you use. The personal information we collect may include the following:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>Names</li>
          <li>Email addresses</li>
          <li>Mailing addresses</li>
          <li>Phone numbers</li>
          <li>Usernames</li>
          <li>Passwords</li>
          <li>Contact preferences</li>
          <li>Authentication data</li>
          <li>Billing addresses</li>
          <li>Debit/credit card numbers</li>
        </ul>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Sensitive Information.</strong> We do not process sensitive information.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Social Media Login Data.</strong> We may provide you with the option to register with us using your existing social media account details, like your Google, Apple, or GitHub account. If you choose to register in this way, we will collect certain profile information about you from the social media provider, as described in the section called &quot;<a href="#section-7" className="text-blue-400 hover:text-blue-300 underline">HOW DO WE HANDLE YOUR SOCIAL LOGINS?</a>&quot; below.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Information Automatically Collected</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          We automatically collect certain information when you visit, use, or navigate the Services. This information does not reveal your specific identity (like your name or contact information) but may include device and usage information, such as your IP address, browser and device characteristics, operating system, language preferences, referring URLs, device name, country, location, information about how and when you use our Services, and other technical information. This information is primarily needed to maintain the security and operation of our Services, and for our internal analytics and reporting purposes.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">The information we collect includes:</p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li><strong className="text-white">Log and Usage Data.</strong> Log and usage data is service-related, diagnostic, usage, and performance information our servers automatically collect when you access or use our Services and which we record in log files. Depending on how you interact with us, this log data may include your IP address, device information, browser type and settings, and information about your activity in the Services (such as the date/time stamps associated with your usage, pages and files viewed, searches, and other actions you take such as which features you use), device event information (such as system activity, error reports, and hardware settings).</li>
          <li><strong className="text-white">Device Data.</strong> We collect device data such as information about your computer, phone, tablet, or other device you use to access the Services. Depending on the device used, this device data may include information such as your IP address (or proxy server), device and application identification numbers, location, browser type, hardware model, Internet service provider and/or mobile carrier, operating system, and system configuration information.</li>
          <li><strong className="text-white">Location Data.</strong> We collect location data such as information about your device&apos;s location, which can be either precise or imprecise. How much information we collect depends on the type and settings of the device you use to access the Services. For example, we may use GPS and other technologies to collect geolocation data that tells us your current location (based on your IP address). You can opt out of allowing us to collect this information either by refusing access to the information or by disabling your Location setting on your device.</li>
        </ul>

        {/* SECTION 2 */}
        <h2 id="section-2" className="text-2xl font-semibold text-white mt-12 mb-4">2. HOW DO WE PROCESS YOUR INFORMATION?</h2>
        <p className="italic text-gray-400 mb-4"><strong className="text-white not-italic">In Short:</strong> We process your personal information to provide and improve our services, communicate with you, ensure security, and comply with legal obligations.</p>

        <p className="text-gray-300 leading-relaxed mb-4">
          We process your personal information for a variety of reasons, depending on how you interact with our Services, including:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li><strong className="text-white">To facilitate account creation and authentication and otherwise manage user accounts.</strong> We may process your information so you can create and log in to your account, as well as keep your account in working order.</li>
          <li><strong className="text-white">To deliver and facilitate the delivery of services to the user.</strong> We may process your information to provide you with the requested service.</li>
          <li><strong className="text-white">To respond to user inquiries/offer support to users.</strong> We may process your information to respond to your inquiries and solve any potential issues you might have with the requested service.</li>
          <li><strong className="text-white">To send administrative information to you.</strong> We may process your information to send you details about our products and services, changes to our terms and policies, and other similar information.</li>
          <li><strong className="text-white">To fulfill and manage your orders.</strong> We may process your information to fulfill and manage your orders, payments, returns, and exchanges made through the Services.</li>
          <li><strong className="text-white">To request feedback.</strong> We may process your information when necessary to request feedback and to contact you about your use of our Services.</li>
          <li><strong className="text-white">To protect our Services.</strong> We may process your information as part of our efforts to keep our Services safe and secure, including fraud monitoring and prevention.</li>
          <li><strong className="text-white">To identify usage trends.</strong> We may process information about how you use our Services to better understand how they are being used so we can improve them.</li>
          <li><strong className="text-white">To save or protect an individual&apos;s vital interest.</strong> We may process your information when necessary to save or protect an individual&apos;s vital interest, such as to prevent harm.</li>
          <li><strong className="text-white">To provide AI market analysis and briefing generation.</strong> We may process your information to generate personalized market briefings, curate financial news, and analyze market data using artificial intelligence technologies.</li>
          <li><strong className="text-white">To personalize content.</strong> We may process your information to understand your reading preferences, market interests, and interaction patterns to deliver more relevant briefings and content.</li>
        </ul>

        {/* SECTION 3 */}
        <h2 id="section-3" className="text-2xl font-semibold text-white mt-12 mb-4">3. WHAT LEGAL BASES DO WE RELY ON TO PROCESS YOUR INFORMATION?</h2>
        <p className="italic text-gray-400 mb-4"><strong className="text-white not-italic">In Short:</strong> We only process your personal information when we have a valid legal reason to do so, such as your consent, to fulfill a contract, or to comply with legal obligations.</p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">If you are located in the EU or UK</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          The General Data Protection Regulation (GDPR) and UK GDPR require us to explain the valid legal bases we rely on in order to process your personal information. As such, we may rely on the following legal bases to process your personal information:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li><strong className="text-white">Consent.</strong> We may process your information if you have given us permission (i.e., consent) to use your personal information for a specific purpose. You can withdraw your consent at any time.</li>
          <li><strong className="text-white">Performance of a Contract.</strong> We may process your personal information when we believe it is necessary to fulfill our contractual obligations to you, including providing our Services or at your request prior to entering into a contract with you.</li>
          <li><strong className="text-white">Legitimate Interests.</strong> We may process your information when we believe it is reasonably necessary to achieve our legitimate business interests and those interests do not outweigh your interests and fundamental rights and freedoms. For example, we may process your personal information for some of the purposes described in order to analyze how our Services are used so we can improve them to engage and retain users, diagnose problems and/or prevent fraudulent activities, and understand how our users use our products and services so we can improve user experience.</li>
          <li><strong className="text-white">Legal Obligations.</strong> We may process your information where we believe it is necessary for compliance with our legal obligations, such as to cooperate with a law enforcement body or regulatory agency, exercise or defend our legal rights, or disclose your information as evidence in litigation in which we are involved.</li>
          <li><strong className="text-white">Vital Interests.</strong> We may process your information where we believe it is necessary to protect your vital interests or the vital interests of a third party, such as situations involving potential threats to the safety of any person.</li>
        </ul>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">If you are located in Canada</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          We may process your information if you have given us specific permission (i.e., express consent) to use your personal information for a specific purpose, or in situations where your permission can be inferred (i.e., implied consent). You can withdraw your consent at any time.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          In some exceptional cases, we may be legally permitted under applicable law to process your information without your consent, including, for example, if collection is clearly in the interests of an individual and consent cannot be obtained in a timely way, for investigations and fraud detection and prevention, for business transactions provided certain conditions are met, if it is contained in a witness statement and the collection is necessary to assess, process, or settle an insurance claim, for identifying injured, ill, or deceased persons and communicating with next of kin, if we have reasonable grounds to believe an individual has been, is, or may be a victim of financial abuse, if it is reasonable to expect collection and use with consent would compromise the availability or the accuracy of the information and the collection is reasonable for purposes related to investigating a breach of an agreement or a contravention of the laws of Canada or a province, if disclosure is required to comply with a subpoena, warrant, court order, or rules of the court relating to the production of records, if it was produced by an individual in the course of their employment, business, or profession and the collection is consistent with the purposes for which the information was produced, if the collection is solely for journalistic, artistic, or literary purposes, or if the information is publicly available and is specified by the regulations.
        </p>

        {/* SECTION 4 */}
        <h2 id="section-4" className="text-2xl font-semibold text-white mt-12 mb-4">4. WHEN AND WITH WHOM DO WE SHARE YOUR PERSONAL INFORMATION?</h2>
        <p className="italic text-gray-400 mb-4"><strong className="text-white not-italic">In Short:</strong> We may share your personal information with specific third-party vendors and service providers who assist us in operating our services.</p>

        <p className="text-gray-300 leading-relaxed mb-4">
          We may need to share your personal information in the following situations:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li><strong className="text-white">Business Transfers.</strong> We may share or transfer your information in connection with, or during negotiations of, any merger, sale of company assets, financing, or acquisition of all or a portion of our business to another company.</li>
          <li><strong className="text-white">Affiliates.</strong> We may share your information with our affiliates, in which case we will require those affiliates to honor this Privacy Notice. Affiliates include our parent company and any subsidiaries, joint venture partners, or other companies that we control or that are under common control with us.</li>
          <li><strong className="text-white">Business Partners.</strong> We may share your information with our business partners to offer you certain products, services, or promotions.</li>
          <li><strong className="text-white">AI Service Providers.</strong> We may share your information with third-party AI service providers who assist us with market analysis and briefing content generation. These providers are bound by data processing agreements and are only permitted to process your data as instructed by us.</li>
          <li><strong className="text-white">Financial Data Providers.</strong> We may share limited information with financial data providers who supply market data, news feeds, and analytics that power our briefing services.</li>
        </ul>

        {/* SECTION 5 */}
        <h2 id="section-5" className="text-2xl font-semibold text-white mt-12 mb-4">5. DO WE USE COOKIES AND OTHER TRACKING TECHNOLOGIES?</h2>
        <p className="italic text-gray-400 mb-4"><strong className="text-white not-italic">In Short:</strong> We may use cookies and similar tracking technologies to collect and store information about your interactions with our services.</p>

        <p className="text-gray-300 leading-relaxed mb-4">
          We may use cookies and similar tracking technologies (like web beacons and pixels) to gather information when you interact with our Services. Some online tracking technologies help us maintain the security of our Services and your account, prevent crashes, fix bugs, save your preferences, and assist with basic site functions.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We also permit third parties and service providers to use online tracking technologies on our Services for analytics and advertising, including to help manage and display advertisements, to tailor advertisements to your interests, or to send abandoned shopping cart reminders (depending on your communication preferences). The third parties and service providers use their technology to provide advertising about products and services tailored to your interests which may appear either on our Services or on other websites.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          Specific information about how we use such technologies and how you can refuse certain cookies is set out in our Cookie Notice. To the extent any personal information is collected by third-party cookies, this Privacy Notice governs how we process that personal information.
        </p>

        {/* SECTION 6 */}
        <h2 id="section-6" className="text-2xl font-semibold text-white mt-12 mb-4">6. DO WE OFFER ARTIFICIAL INTELLIGENCE-BASED PRODUCTS?</h2>
        <p className="italic text-gray-400 mb-4"><strong className="text-white not-italic">In Short:</strong> We use AI-based technologies to enhance your experience. We are committed to using AI responsibly and transparently.</p>

        <p className="text-gray-300 leading-relaxed mb-4">
          As part of our commitment to providing innovative market intelligence, we incorporate artificial intelligence (AI) technologies into our Services. This section provides information about how we use AI and how it relates to your personal information.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">AI Disclosure</h3>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>MarketBrief uses AI to curate, analyze, and summarize market data and news for your daily briefing.</li>
          <li>AI-generated analysis may contain errors; we do not guarantee the accuracy, completeness, or reliability of AI-generated content.</li>
          <li>Briefings are generated by AI and do not constitute expert financial analysis. AI-generated content is not a substitute for professional financial advice.</li>
          <li>Your reading preferences and interaction data may be used to personalize AI-generated content, including sectors, instruments, and themes covered in your briefings.</li>
          <li>Third-party AI service providers may be used to generate and curate content. These providers are bound by data processing agreements that limit their use of your data.</li>
          <li>We do not use your personal data to train AI models. Your data is used solely for the purpose of generating and personalizing your briefings.</li>
        </ul>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Financial Data Disclaimer</h3>
        <div className="p-4 border-2 border-yellow-600 rounded-lg bg-gray-900 mb-6">
          <p className="text-yellow-400 font-bold mb-3">NOT FINANCIAL ADVICE. The information provided through MarketBrief is for informational and educational purposes only. Past performance does not guarantee future results.</p>
          <ul className="list-disc list-inside space-y-2 text-gray-300">
            <li>AXIS TECHNOLOGIES LLC (doing business as MarketBrief) is not a registered investment advisor, broker-dealer, or financial planner.</li>
            <li>All data and analysis provided through MarketBrief is for informational and educational purposes only and does not constitute financial advice.</li>
            <li>MarketBrief does not make recommendations to buy, sell, or hold any security.</li>
            <li>Past performance does not guarantee future results.</li>
            <li>Market data may be delayed and is not guaranteed to be accurate or complete.</li>
            <li>You should consult a qualified financial professional before making any investment decisions.</li>
            <li>AXIS TECHNOLOGIES LLC is not responsible for any trading or financial losses incurred as a result of using our Services.</li>
          </ul>
        </div>

        <p className="text-gray-300 leading-relaxed mb-4">
          By using MarketBrief, you acknowledge that market data and analysis are provided &quot;as is&quot; for general informational purposes. You assume full responsibility for any investment or trading decisions you make.
        </p>

        {/* SECTION 7 */}
        <h2 id="section-7" className="text-2xl font-semibold text-white mt-12 mb-4">7. HOW DO WE HANDLE YOUR SOCIAL LOGINS?</h2>
        <p className="italic text-gray-400 mb-4"><strong className="text-white not-italic">In Short:</strong> If you register or log in using a social media account, we may receive limited profile information from the social media platform.</p>

        <p className="text-gray-300 leading-relaxed mb-4">
          Our Services offer you the ability to register and log in using your third-party social media account details (like your Google, Apple, or GitHub logins). Where you choose to do this, we will receive certain profile information about you from your social media provider. The profile information we receive may vary depending on the social media provider concerned, but will often include your name, email address, and profile picture, as well as other information you choose to make public on such a social media platform.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We will use the information we receive only for the purposes that are described in this Privacy Notice or that are otherwise made clear to you on the relevant Services. Please note that we do not control, and are not responsible for, other uses of your personal information by your third-party social media provider. We recommend that you review their privacy notice to understand how they collect, use, and share your personal information, and how you can set your privacy preferences on their sites and apps.
        </p>

        {/* SECTION 8 */}
        <h2 id="section-8" className="text-2xl font-semibold text-white mt-12 mb-4">8. HOW LONG DO WE KEEP YOUR INFORMATION?</h2>
        <p className="italic text-gray-400 mb-4"><strong className="text-white not-italic">In Short:</strong> We retain your personal information only as long as necessary to fulfill the purposes outlined in this Privacy Notice.</p>

        <p className="text-gray-300 leading-relaxed mb-4">
          We will only keep your personal information for as long as it is necessary for the purposes set out in this Privacy Notice, unless a longer retention period is required or permitted by law (such as tax, accounting, or other legal requirements). No purpose in this notice will require us keeping your personal information for longer than the period of time in which users have an account with us.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          When we have no ongoing legitimate business need to process your personal information, we will either delete or anonymize such information, or, if this is not possible (for example, because your personal information has been stored in backup archives), then we will securely store your personal information and isolate it from any further processing until deletion is possible.
        </p>

        {/* SECTION 9 */}
        <h2 id="section-9" className="text-2xl font-semibold text-white mt-12 mb-4">9. HOW DO WE KEEP YOUR INFORMATION SAFE?</h2>
        <p className="italic text-gray-400 mb-4"><strong className="text-white not-italic">In Short:</strong> We implement technical and organizational security measures to protect your personal information, though no method of transmission over the Internet is 100% secure.</p>

        <p className="text-gray-300 leading-relaxed mb-4">
          We have implemented appropriate and reasonable technical and organizational security measures designed to protect the security of any personal information we process. However, despite our safeguards and efforts to secure your information, no electronic transmission over the Internet or information storage technology can be guaranteed to be 100% secure, so we cannot promise or guarantee that hackers, cybercriminals, or other unauthorized third parties will not be able to defeat our security and improperly collect, access, steal, or modify your information. Although we will do our best to protect your personal information, transmission of personal information to and from our Services is at your own risk. You should only access the Services within a secure environment.
        </p>

        {/* SECTION 10 */}
        <h2 id="section-10" className="text-2xl font-semibold text-white mt-12 mb-4">10. DO WE COLLECT INFORMATION FROM MINORS?</h2>
        <p className="italic text-gray-400 mb-4"><strong className="text-white not-italic">In Short:</strong> We do not knowingly collect data from or market to children under 18 years of age.</p>

        <p className="text-gray-300 leading-relaxed mb-4">
          We do not knowingly collect, solicit data from, or market to children under 18 years of age, nor do we knowingly sell such personal information. By using the Services, you represent that you are at least 18 or that you are the parent or guardian of such a minor and consent to such minor dependent&apos;s use of the Services. If we learn that personal information from users less than 18 years of age has been collected, we will deactivate the account and take reasonable measures to promptly delete such data from our records. If you become aware of any data we may have collected from children under age 18, please contact us at the information provided in Section 15.
        </p>

        {/* SECTION 11 */}
        <h2 id="section-11" className="text-2xl font-semibold text-white mt-12 mb-4">11. WHAT ARE YOUR PRIVACY RIGHTS?</h2>
        <p className="italic text-gray-400 mb-4"><strong className="text-white not-italic">In Short:</strong> Depending on your location, you may have certain rights regarding your personal information, including the right to access, correct, or delete it.</p>

        <p className="text-gray-300 leading-relaxed mb-4">
          In some regions (like the EEA, UK, Switzerland, and Canada), you have certain rights under applicable data protection laws. These may include the right (i) to request access and obtain a copy of your personal information, (ii) to request rectification or erasure, (iii) to restrict the processing of your personal information, (iv) if applicable, to data portability, and (v) not to be subject to automated decision-making. In certain circumstances, you may also have the right to object to the processing of your personal information.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you are a resident in the European Economic Area and you believe we are unlawfully processing your personal information, you also have the right to complain to your <a href="https://ec.europa.eu/justice/data-protection/bodies/authorities/index_en.htm" className="text-blue-400 hover:text-blue-300 underline">Member State data protection authority</a> or <a href="https://ico.org.uk/make-a-complaint/data-protection-complaints/data-protection-complaints/" className="text-blue-400 hover:text-blue-300 underline">UK data protection authority</a>.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you are a resident in Switzerland, you may contact the <a href="https://www.edoeb.admin.ch/edoeb/en/home.html" className="text-blue-400 hover:text-blue-300 underline">Federal Data Protection and Information Commissioner</a>.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Withdrawing your consent:</strong> If we are relying on your consent to process your personal information, you have the right to withdraw your consent at any time. You can withdraw your consent at any time by contacting us using the contact details provided in Section 15. However, please note that this will not affect the lawfulness of the processing before its withdrawal nor will it affect the processing of your personal information conducted in reliance on lawful processing grounds other than consent.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Account Information:</strong> If you would at any time like to review or change the information in your account or terminate your account, you can log in to your account settings and update your user account, or contact us using the contact information provided. Upon your request to terminate your account, we will deactivate or delete your account and information from our active databases. However, we may retain some information in our files to prevent fraud, troubleshoot problems, assist with any investigations, enforce our legal terms, and/or comply with applicable legal requirements.
        </p>

        {/* SECTION 12 */}
        <h2 id="section-12" className="text-2xl font-semibold text-white mt-12 mb-4">12. CONTROLS FOR DO-NOT-TRACK FEATURES</h2>
        <p className="italic text-gray-400 mb-4"><strong className="text-white not-italic">In Short:</strong> We do not currently respond to Do-Not-Track signals, as no uniform standard for such signals has been finalized.</p>

        <p className="text-gray-300 leading-relaxed mb-4">
          Most web browsers and some mobile operating systems and mobile applications include a Do-Not-Track (&quot;DNT&quot;) feature or setting you can activate to signal your privacy preference not to have data about your online browsing activities monitored and collected. At this stage, no uniform technology standard for recognizing and implementing DNT signals has been finalized. As such, we do not currently respond to DNT browser signals or any other mechanism that automatically communicates your choice not to be tracked online. If a standard for online tracking is adopted that we must follow in the future, we will inform you about that practice in a revised version of this Privacy Notice.
        </p>

        {/* SECTION 13 */}
        <h2 id="section-13" className="text-2xl font-semibold text-white mt-12 mb-4">13. DO UNITED STATES RESIDENTS HAVE SPECIFIC PRIVACY RIGHTS?</h2>
        <p className="italic text-gray-400 mb-4"><strong className="text-white not-italic">In Short:</strong> If you are a California resident or resident of certain other US states, you have additional privacy rights regarding your personal information.</p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Categories of Personal Information We Collect</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          We have collected the following categories of personal information in the past twelve (12) months:
        </p>

        <div className="overflow-x-auto mt-4">
          <table className="w-full text-sm border border-gray-700">
            <thead>
              <tr className="bg-gray-800">
                <th className="text-left p-3 border-b border-gray-700 font-semibold text-white">Category</th>
                <th className="text-left p-3 border-b border-gray-700 font-semibold text-white">Examples</th>
                <th className="text-left p-3 border-b border-gray-700 font-semibold text-white">Collected</th>
              </tr>
            </thead>
            <tbody className="text-gray-300">
              <tr className="border-b border-gray-700">
                <td className="p-3 font-semibold text-white">A. Identifiers</td>
                <td className="p-3">Name, alias, postal address, unique personal identifier, online identifier, IP address, email address, account name</td>
                <td className="p-3 font-semibold text-green-400">YES</td>
              </tr>
              <tr className="border-b border-gray-700">
                <td className="p-3 font-semibold text-white">B. Personal information (CA Civil Code &sect;1798.80)</td>
                <td className="p-3">Name, contact information, financial preferences</td>
                <td className="p-3 font-semibold text-green-400">YES</td>
              </tr>
              <tr className="border-b border-gray-700">
                <td className="p-3 font-semibold text-white">C. Protected classification characteristics</td>
                <td className="p-3">Age, gender, race, national origin, disability status</td>
                <td className="p-3">NO</td>
              </tr>
              <tr className="border-b border-gray-700">
                <td className="p-3 font-semibold text-white">D. Commercial information</td>
                <td className="p-3">Subscription history, content reading history, market interest preferences</td>
                <td className="p-3 font-semibold text-green-400">YES</td>
              </tr>
              <tr className="border-b border-gray-700">
                <td className="p-3 font-semibold text-white">E. Biometric information</td>
                <td className="p-3">Fingerprints, voiceprints, face geometry</td>
                <td className="p-3">NO</td>
              </tr>
              <tr className="border-b border-gray-700">
                <td className="p-3 font-semibold text-white">F. Internet or other similar network activity</td>
                <td className="p-3">Browsing history, search history, interaction data</td>
                <td className="p-3">NO</td>
              </tr>
              <tr className="border-b border-gray-700">
                <td className="p-3 font-semibold text-white">G. Geolocation data</td>
                <td className="p-3">Physical location, movements</td>
                <td className="p-3">NO</td>
              </tr>
              <tr className="border-b border-gray-700">
                <td className="p-3 font-semibold text-white">H. Audio, electronic, visual, thermal, olfactory, or similar information</td>
                <td className="p-3">Audio, electronic, visual, thermal recordings</td>
                <td className="p-3">NO</td>
              </tr>
              <tr className="border-b border-gray-700">
                <td className="p-3 font-semibold text-white">I. Professional or employment-related information</td>
                <td className="p-3">Current or past job history, performance evaluations</td>
                <td className="p-3">NO</td>
              </tr>
              <tr className="border-b border-gray-700">
                <td className="p-3 font-semibold text-white">J. Education information</td>
                <td className="p-3">Student records, education history</td>
                <td className="p-3">NO</td>
              </tr>
              <tr className="border-b border-gray-700">
                <td className="p-3 font-semibold text-white">K. Inferences drawn from collected personal information</td>
                <td className="p-3">Inferences drawn from AI market analysis and financial content preferences</td>
                <td className="p-3 font-semibold text-green-400">YES</td>
              </tr>
              <tr className="border-b border-gray-700">
                <td className="p-3 font-semibold text-white">L. Sensitive personal information</td>
                <td className="p-3">Financial data, market portfolio preferences</td>
                <td className="p-3 font-semibold text-green-400">YES</td>
              </tr>
            </tbody>
          </table>
        </div>

        <div className="mt-6 space-y-3 text-sm text-gray-300">
          <p><strong className="text-white">Retention:</strong> We retain each category of personal information for as long as your account is active, plus up to 12 months after account termination, unless a longer retention period is required or permitted by law.</p>
          <p><strong className="text-white">Sources:</strong> We collect personal information directly from you when you create an account or use our services, automatically through your use of the services, and from third-party authentication providers (Google, Apple, GitHub) if you use social login.</p>
          <p><strong className="text-white">Business or Commercial Purpose:</strong> We use and disclose the personal information we collect for the business and commercial purposes described in Sections 2 and 4 of this Privacy Notice.</p>
          <p className="p-3 bg-gray-800 rounded border border-gray-700"><strong className="text-white">No Sale or Sharing:</strong> We have not sold or shared any personal information to third parties for a business or commercial purpose in the preceding twelve (12) months. We do not sell personal information and do not share personal information with third parties for cross-context behavioral advertising.</p>
          <p><strong className="text-white">Categories Disclosed to Third Parties:</strong> In the preceding twelve (12) months, we have disclosed the following categories of personal information to third parties for a business or commercial purpose: <strong>Category A (Identifiers)</strong> — shared with Vercel (hosting) and Stripe (payment processing) as necessary to operate our services.</p>
        </div>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Your Rights Under US State Privacy Laws</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          Depending on which state you live in, you may have additional rights regarding your personal information. These may include:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li><strong className="text-white">Right to Know.</strong> You have the right to request that we disclose certain information to you about our collection and use of your personal information over the past twelve (12) months.</li>
          <li><strong className="text-white">Right to Delete.</strong> You have the right to request that we delete any of your personal information that we collected from you and retained, subject to certain exceptions.</li>
          <li><strong className="text-white">Right to Correct.</strong> You have the right to request that we correct inaccurate personal information that we maintain about you.</li>
          <li><strong className="text-white">Right to Non-Discrimination.</strong> We will not discriminate against you for exercising any of your privacy rights.</li>
          <li><strong className="text-white">Right to Opt Out of Sales.</strong> While we do not sell personal information, you have the right to opt out of the sale of your personal information.</li>
          <li><strong className="text-white">Right to Limit Use of Sensitive Personal Information.</strong> You have the right to direct us to limit our use of your sensitive personal information to only what is necessary to perform the Services.</li>
        </ul>
        <p className="text-gray-300 leading-relaxed mb-4">
          To exercise these rights, please contact us using the information provided in Section 15. We will verify your identity before processing your request and respond within the timeframe required by applicable law.
        </p>

        {/* SECTION 14 */}
        <h2 id="section-14" className="text-2xl font-semibold text-white mt-12 mb-4">14. DO WE MAKE UPDATES TO THIS NOTICE?</h2>
        <p className="italic text-gray-400 mb-4"><strong className="text-white not-italic">In Short:</strong> We may update this Privacy Notice periodically. We will notify you of material changes by updating the date at the top of this notice.</p>

        <p className="text-gray-300 leading-relaxed mb-4">
          We may update this Privacy Notice from time to time. The updated version will be indicated by an updated &quot;Last updated&quot; date at the top of this Privacy Notice. If we make material changes to this Privacy Notice, we may notify you either by prominently posting a notice of such changes or by directly sending you a notification. We encourage you to review this Privacy Notice frequently to be informed of how we are protecting your information.
        </p>

        {/* SECTION 15 */}
        <h2 id="section-15" className="text-2xl font-semibold text-white mt-12 mb-4">15. HOW CAN YOU CONTACT US ABOUT THIS NOTICE?</h2>
        <p className="italic text-gray-400 mb-4"><strong className="text-white not-italic">In Short:</strong> If you have questions or concerns about this Privacy Notice, you may contact us by email or postal mail.</p>

        <p className="text-gray-300 leading-relaxed mb-4">
          If you have questions or comments about this notice, you may contact us by post at:
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">AXIS TECHNOLOGIES LLC</strong><br />
          339 Market St<br />
          Saddle Brook, NJ 07663<br />
          United States
        </p>

        {/* SECTION 16 */}
        <h2 id="section-16" className="text-2xl font-semibold text-white mt-12 mb-4">16. HOW CAN YOU REVIEW, UPDATE, OR DELETE THE DATA WE COLLECT FROM YOU?</h2>
        <p className="italic text-gray-400 mb-4"><strong className="text-white not-italic">In Short:</strong> You have the right to request access to, update, or delete the personal information we hold about you.</p>

        <p className="text-gray-300 leading-relaxed mb-4">
          Based on the applicable laws of your country or state of residence in the US, you may have the right to request access to the personal information we collect from you, details about how we have processed it, correct inaccuracies, or delete your personal information. You may also have the right to withdraw your consent to our processing of your personal information. These rights may be limited in some circumstances by applicable law.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          To request to review, update, or delete your personal information, please contact us using the information provided in Section 15.
        </p>

        <div className="mt-16 pt-8 border-t border-zinc-800 text-gray-500 text-sm">
          <p>&copy; {new Date().getFullYear()} AXIS TECHNOLOGIES LLC. All rights reserved.</p>
        </div>
      </div>
    </div>
  );
}
