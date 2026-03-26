import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Privacy Policy — SignalBridge",
  description: "Privacy Policy for SignalBridge by Axis Technologies LLC",
};

export default function PrivacyPolicy() {
  return (
    <div className="min-h-screen bg-zinc-950 text-gray-300">
      <div className="max-w-4xl mx-auto px-6 py-16">
        <h1 className="text-4xl font-bold text-white mb-2">Privacy Policy</h1>
        <p className="text-gray-400 mb-12">Last updated: March 25, 2026</p>

        <p className="text-gray-300 leading-relaxed mb-4">
          This Privacy Notice for <strong className="text-white">AXIS TECHNOLOGIES LLC</strong> (doing
          business as SignalBridge) (&quot;we,&quot; &quot;us,&quot; or &quot;our&quot;), describes how and
          why we might collect, store, use, and/or share (&quot;process&quot;) your information when you
          use our services (&quot;Services&quot;), such as when you:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>
            Visit our website at{" "}
            <a
              href="https://signalbridge.vercel.app"
              className="text-blue-400 hover:text-blue-300 underline"
            >
              https://signalbridge.vercel.app
            </a>
            , or any website of ours that links to this Privacy Notice
          </li>
          <li>Download and use our mobile application (SignalBridge)</li>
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

        {/* TABLE OF CONTENTS */}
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
            <li><a href="#section-13" className="hover:text-blue-300 underline">FINANCIAL DATA AND TRADING SIGNALS</a></li>
            <li><a href="#section-14" className="hover:text-blue-300 underline">DO WE MAKE UPDATES TO THIS NOTICE?</a></li>
            <li><a href="#section-15" className="hover:text-blue-300 underline">HOW CAN YOU CONTACT US ABOUT THIS NOTICE?</a></li>
            <li><a href="#section-16" className="hover:text-blue-300 underline">HOW CAN YOU REVIEW, UPDATE, OR DELETE THE DATA WE COLLECT FROM YOU?</a></li>
          </ol>
        </div>

        {/* SECTION 1 */}
        <section id="section-1">
          <h2 className="text-2xl font-semibold text-white mt-12 mb-4">
            1. WHAT INFORMATION DO WE COLLECT?
          </h2>

          <h3 className="text-xl font-semibold text-white mt-8 mb-3">
            Personal information you disclose to us
          </h3>
          <p className="text-gray-300 leading-relaxed mb-4">
            <strong className="text-white">In Short:</strong> We collect personal information that you
            provide to us.
          </p>
          <p className="text-gray-300 leading-relaxed mb-4">
            We collect personal information that you voluntarily provide to us when you register on the
            Services, express an interest in obtaining information about us or our products and Services,
            when you participate in activities on the Services, or otherwise when you contact us.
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
            <li>Signal alert preferences and watchlist data</li>
            <li>Trading signal interaction history</li>
          </ul>

          <p className="text-gray-300 leading-relaxed mb-4">
            <strong className="text-white">Sensitive Information.</strong> When necessary, with your
            consent or as otherwise permitted by applicable law, we process the following categories of
            sensitive information: financial data (payment information for subscription services).
          </p>

          <p className="text-gray-300 leading-relaxed mb-4">
            <strong className="text-white">Payment Data.</strong> We may collect data necessary to
            process your payment if you choose to make purchases, such as your payment instrument number
            and the security code associated with your payment instrument. All payment data is handled
            and stored by Stripe. You may find their privacy notice link(s) here:{" "}
            <a
              href="https://stripe.com/privacy"
              className="text-blue-400 hover:text-blue-300 underline"
            >
              https://stripe.com/privacy
            </a>
            .
          </p>

          <p className="text-gray-300 leading-relaxed mb-4">
            <strong className="text-white">Social Media Login Data.</strong> We may provide you with the
            option to register with us using your existing social media account details, like your
            Facebook, X, or other social media account. If you choose to register in this way, we will
            collect certain profile information about you from the social media provider, as described in
            the section called &quot;HOW DO WE HANDLE YOUR SOCIAL LOGINS?&quot; below.
          </p>

          <p className="text-gray-300 leading-relaxed mb-4">
            <strong className="text-white">Application Data.</strong> If you use our application(s), we
            also may collect the following information if you choose to provide us with access or
            permission:
          </p>
          <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
            <li>
              <em>Push Notifications.</em> We may request to send you push notifications regarding your
              account or certain features of the application(s), including trading signal alerts. If you wish to
              opt out from receiving these types of communications, you may turn them off in your
              device&apos;s settings.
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
            We automatically collect certain information when you visit, use, or navigate the Services.
            This information does not reveal your specific identity (like your name or contact
            information) but may include device and usage information, such as your IP address, browser
            and device characteristics, operating system, language preferences, referring URLs, device
            name, country, location, information about how and when you use our Services, and other
            technical information. This information is primarily needed to maintain the security and
            operation of our Services, and for our internal analytics and reporting purposes.
          </p>
          <p className="text-gray-300 leading-relaxed mb-4">
            Like many businesses, we also collect information through cookies and similar technologies.
            The information we collect includes:
          </p>
          <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
            <li>
              <em>Log and Usage Data.</em> Log and usage data is service-related, diagnostic, usage, and
              performance information our servers automatically collect when you access or use our
              Services and which we record in log files. This log data may include your IP address,
              device information, browser type and settings, and information about your activity in the
              Services (such as the date/time stamps associated with your usage, pages and files viewed,
              searches, and other actions you take such as which features you use), device event
              information (such as system activity, error reports, and hardware settings).
            </li>
            <li>
              <em>Device Data.</em> We collect device data such as information about your computer,
              phone, tablet, or other device you use to access the Services. Depending on the device
              used, this device data may include information such as your IP address (or proxy server),
              device and application identification numbers, location, browser type, hardware model,
              Internet service provider and/or mobile carrier, operating system, and system
              configuration information.
            </li>
            <li>
              <em>Location Data.</em> We collect location data such as information about your
              device&apos;s location, which can be either precise or imprecise. How much information we
              collect depends on the type and settings of the device you use to access the Services. For
              example, we may use GPS and other technologies to collect geolocation data that tells us
              your current location (based on your IP address). You can opt out of allowing us to
              collect this information either by refusing access to the information or by disabling your
              Location setting on your device.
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
                  <th className="border border-zinc-700 px-4 py-3 text-left text-white font-semibold">
                    Category
                  </th>
                  <th className="border border-zinc-700 px-4 py-3 text-left text-white font-semibold">
                    Examples
                  </th>
                  <th className="border border-zinc-700 px-4 py-3 text-center text-white font-semibold">
                    Collected
                  </th>
                </tr>
              </thead>
              <tbody className="bg-zinc-950">
                <tr>
                  <td className="border border-zinc-700 px-4 py-3 text-gray-300">A. Identifiers</td>
                  <td className="border border-zinc-700 px-4 py-3 text-gray-300">
                    Contact details, such as real name, alias, postal address, telephone or mobile
                    contact number, unique personal identifier, online identifier, Internet Protocol
                    address, email address, and account name
                  </td>
                  <td className="border border-zinc-700 px-4 py-3 text-center text-gray-300">Yes</td>
                </tr>
                <tr>
                  <td className="border border-zinc-700 px-4 py-3 text-gray-300">
                    B. Personal information as defined in the California Customer Records statute
                  </td>
                  <td className="border border-zinc-700 px-4 py-3 text-gray-300">
                    Name, contact information, education, employment, employment history, and financial
                    information
                  </td>
                  <td className="border border-zinc-700 px-4 py-3 text-center text-gray-300">Yes</td>
                </tr>
                <tr>
                  <td className="border border-zinc-700 px-4 py-3 text-gray-300">
                    C. Protected classification characteristics under state or federal law
                  </td>
                  <td className="border border-zinc-700 px-4 py-3 text-gray-300">
                    Gender, age, date of birth, race and ethnicity, national origin, marital status, and
                    other demographic data
                  </td>
                  <td className="border border-zinc-700 px-4 py-3 text-center text-gray-300">No</td>
                </tr>
                <tr>
                  <td className="border border-zinc-700 px-4 py-3 text-gray-300">
                    D. Commercial information
                  </td>
                  <td className="border border-zinc-700 px-4 py-3 text-gray-300">
                    Transaction information, purchase history, financial details, and payment information
                  </td>
                  <td className="border border-zinc-700 px-4 py-3 text-center text-gray-300">Yes</td>
                </tr>
                <tr>
                  <td className="border border-zinc-700 px-4 py-3 text-gray-300">
                    E. Biometric information
                  </td>
                  <td className="border border-zinc-700 px-4 py-3 text-gray-300">
                    Fingerprints, faceprints, voiceprints, iris or retina scans, keystroke, gait, or
                    other physical patterns
                  </td>
                  <td className="border border-zinc-700 px-4 py-3 text-center text-gray-300">No</td>
                </tr>
                <tr>
                  <td className="border border-zinc-700 px-4 py-3 text-gray-300">
                    F. Internet or other similar network activity
                  </td>
                  <td className="border border-zinc-700 px-4 py-3 text-gray-300">
                    Browsing history, search history, online behavior, interest data, and interactions
                    with our and other websites, applications, systems, and advertisements
                  </td>
                  <td className="border border-zinc-700 px-4 py-3 text-center text-gray-300">Yes</td>
                </tr>
                <tr>
                  <td className="border border-zinc-700 px-4 py-3 text-gray-300">
                    G. Geolocation data
                  </td>
                  <td className="border border-zinc-700 px-4 py-3 text-gray-300">Device location</td>
                  <td className="border border-zinc-700 px-4 py-3 text-center text-gray-300">Yes</td>
                </tr>
                <tr>
                  <td className="border border-zinc-700 px-4 py-3 text-gray-300">
                    H. Audio, electronic, visual, thermal, olfactory, or similar information
                  </td>
                  <td className="border border-zinc-700 px-4 py-3 text-gray-300">
                    Images and audio, video or call recordings created in connection with our business
                    activities
                  </td>
                  <td className="border border-zinc-700 px-4 py-3 text-center text-gray-300">No</td>
                </tr>
                <tr>
                  <td className="border border-zinc-700 px-4 py-3 text-gray-300">
                    I. Professional or employment-related information
                  </td>
                  <td className="border border-zinc-700 px-4 py-3 text-gray-300">
                    Business contact details in order to provide you our Services at a business level or
                    job title, work history, and professional qualifications
                  </td>
                  <td className="border border-zinc-700 px-4 py-3 text-center text-gray-300">No</td>
                </tr>
                <tr>
                  <td className="border border-zinc-700 px-4 py-3 text-gray-300">
                    J. Education information
                  </td>
                  <td className="border border-zinc-700 px-4 py-3 text-gray-300">
                    Student records and directory information
                  </td>
                  <td className="border border-zinc-700 px-4 py-3 text-center text-gray-300">No</td>
                </tr>
                <tr>
                  <td className="border border-zinc-700 px-4 py-3 text-gray-300">
                    K. Inferences drawn from collected personal information
                  </td>
                  <td className="border border-zinc-700 px-4 py-3 text-gray-300">
                    Inferences drawn from any of the collected personal information listed above to
                    create a profile or summary about, for example, an individual&apos;s preferences and
                    characteristics
                  </td>
                  <td className="border border-zinc-700 px-4 py-3 text-center text-gray-300">Yes</td>
                </tr>
                <tr>
                  <td className="border border-zinc-700 px-4 py-3 text-gray-300">
                    L. Sensitive personal information
                  </td>
                  <td className="border border-zinc-700 px-4 py-3 text-gray-300">
                    Account login information, financial account information
                  </td>
                  <td className="border border-zinc-700 px-4 py-3 text-center text-gray-300">Yes</td>
                </tr>
              </tbody>
            </table>
          </div>

          <p className="text-gray-300 leading-relaxed mb-4">
            We will use and retain the collected personal information as needed to provide the Services
            or for as long as the user has an account with us, and for up to 5 years after the user
            terminates their account, unless a longer retention period is required or permitted by law
            (such as tax, accounting, or other legal requirements).
          </p>
        </section>

        {/* SECTION 2 */}
        <section id="section-2">
          <h2 className="text-2xl font-semibold text-white mt-12 mb-4">
            2. HOW DO WE PROCESS YOUR INFORMATION?
          </h2>
          <p className="text-gray-300 leading-relaxed mb-4">
            <strong className="text-white">In Short:</strong> We process your information to provide,
            improve, and administer our Services, communicate with you, for security and fraud
            prevention, and to comply with law. We may also process your information for other purposes
            with your consent.
          </p>
          <p className="text-gray-300 leading-relaxed mb-4">
            We process your personal information for a variety of reasons, depending on how you interact
            with our Services, including:
          </p>
          <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
            <li>
              <strong className="text-white">
                To facilitate account creation and authentication and otherwise manage user accounts.
              </strong>{" "}
              We may process your information so you can create and log in to your account, as well as
              keep your account in working order.
            </li>
            <li>
              <strong className="text-white">
                To deliver and facilitate delivery of services to the user.
              </strong>{" "}
              We may process your information to provide you with the requested service, including
              delivering real-time trading signal alerts and aggregated market data.
            </li>
            <li>
              <strong className="text-white">
                To respond to user inquiries/offer support to users.
              </strong>{" "}
              We may process your information to respond to your inquiries and solve any potential issues
              you might have with the requested service.
            </li>
            <li>
              <strong className="text-white">To send administrative information to you.</strong> We may
              process your information to send you details about our products and services, changes to
              our terms and policies, and other similar information.
            </li>
            <li>
              <strong className="text-white">To fulfill and manage your orders.</strong> We may process
              your information to fulfill and manage your orders, payments, returns, and exchanges made
              through the Services.
            </li>
            <li>
              <strong className="text-white">To enable user-to-user communications.</strong> We may
              process your information if you choose to use any of our offerings that allow for
              communication with another user.
            </li>
            <li>
              <strong className="text-white">To request feedback.</strong> We may process your
              information when necessary to request feedback and to contact you about your use of our
              Services.
            </li>
            <li>
              <strong className="text-white">
                To protect our Services.
              </strong>{" "}
              We may process your information as part of our efforts to keep our Services safe and
              secure, including fraud monitoring and prevention.
            </li>
            <li>
              <strong className="text-white">
                To identify usage trends.
              </strong>{" "}
              We may process information about how you use our Services to better understand how they are
              being used so we can improve them.
            </li>
            <li>
              <strong className="text-white">
                To save or protect an individual&apos;s vital interest.
              </strong>{" "}
              We may process your information when necessary to save or protect an individual&apos;s
              vital interest, such as to prevent harm.
            </li>
          </ul>
        </section>

        {/* SECTION 3 */}
        <section id="section-3">
          <h2 className="text-2xl font-semibold text-white mt-12 mb-4">
            3. WHAT LEGAL BASES DO WE RELY ON TO PROCESS YOUR PERSONAL INFORMATION?
          </h2>
          <p className="text-gray-300 leading-relaxed mb-4">
            <strong className="text-white">In Short:</strong> We only process your personal information
            when we believe it is necessary and we have a valid legal reason (i.e., legal basis) to do
            so under applicable law, like with your consent, to comply with laws, to provide you with
            services to enter into or fulfill our contractual obligations, to protect your rights, or to
            fulfill our legitimate business interests.
          </p>
          <p className="text-gray-300 leading-relaxed mb-4">
            The General Data Protection Regulation (GDPR) and UK GDPR require us to explain the valid
            legal bases we rely on in order to process your personal information. As such, we may rely on
            the following legal bases to process your personal information:
          </p>
          <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
            <li>
              <strong className="text-white">Consent.</strong> We may process your information if you
              have given us permission (i.e., consent) to use your personal information for a specific
              purpose. You can withdraw your consent at any time.
            </li>
            <li>
              <strong className="text-white">Performance of a Contract.</strong> We may process your
              personal information when we believe it is necessary to fulfill our contractual obligations
              to you, including providing our Services or at your request prior to entering into a
              contract with you.
            </li>
            <li>
              <strong className="text-white">Legitimate Interests.</strong> We may process your
              information when we believe it is reasonably necessary to achieve our legitimate business
              interests and those interests do not outweigh your interests and fundamental rights and
              freedoms.
            </li>
            <li>
              <strong className="text-white">Legal Obligations.</strong> We may process your information
              where we believe it is necessary for compliance with our legal obligations, such as to
              cooperate with a law enforcement body or regulatory agency, exercise or defend our legal
              rights, or disclose your information as evidence in litigation in which we are involved.
            </li>
            <li>
              <strong className="text-white">Vital Interests.</strong> We may process your information
              where we believe it is necessary to protect your vital interests or the vital interests of
              a third party, such as situations involving potential threats to the safety of any person.
            </li>
          </ul>
        </section>

        {/* SECTION 4 */}
        <section id="section-4">
          <h2 className="text-2xl font-semibold text-white mt-12 mb-4">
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
              information in connection with, or during negotiations of, any merger, sale of company
              assets, financing, or acquisition of all or a portion of our business to another company.
            </li>
            <li>
              <strong className="text-white">When we use Google Analytics.</strong> We may share your
              information with Google Analytics to track and analyze the use of the Services. To opt out
              of being tracked by Google Analytics across the Services, visit{" "}
              <a
                href="https://tools.google.com/dlpage/gaoptout"
                className="text-blue-400 hover:text-blue-300 underline"
              >
                https://tools.google.com/dlpage/gaoptout
              </a>
              .
            </li>
            <li>
              <strong className="text-white">Affiliates.</strong> We may share your information with our
              affiliates, in which case we will require those affiliates to honor this Privacy Notice.
              Affiliates include our parent company and any subsidiaries, joint venture partners, or
              other companies that we control or that are under common control with us.
            </li>
            <li>
              <strong className="text-white">Business Partners.</strong> We may share your information
              with our business partners to offer you certain products, services, or promotions.
            </li>
            <li>
              <strong className="text-white">Other Users.</strong> When you share personal information
              (for example, by posting comments, contributions, or other content to the Services) or
              otherwise interact with public areas of the Services, such personal information may be
              viewed by all users and may be publicly made available outside the Services in perpetuity.
            </li>
          </ul>
        </section>

        {/* SECTION 5 */}
        <section id="section-5">
          <h2 className="text-2xl font-semibold text-white mt-12 mb-4">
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
            Services for analytics and advertising, including to help manage and display advertisements,
            to tailor advertisements to your interests, or to send abandoned shopping cart reminders
            (depending on your communication preferences). The third parties and service providers use
            their technology to provide advertising about products and services tailored to your
            interests which may appear either on our Services or on other websites.
          </p>
          <p className="text-gray-300 leading-relaxed mb-4">
            Specific information about how we use such technologies and how you can refuse certain
            cookies is set out in our Cookie Notice. Google Analytics may also be used. To opt out, visit{" "}
            <a
              href="https://tools.google.com/dlpage/gaoptout"
              className="text-blue-400 hover:text-blue-300 underline"
            >
              https://tools.google.com/dlpage/gaoptout
            </a>
            .
          </p>
        </section>

        {/* SECTION 6 */}
        <section id="section-6">
          <h2 className="text-2xl font-semibold text-white mt-12 mb-4">
            6. HOW DO WE HANDLE YOUR SOCIAL LOGINS?
          </h2>
          <p className="text-gray-300 leading-relaxed mb-4">
            <strong className="text-white">In Short:</strong> If you choose to register or log in to our
            Services using a social media account, we may have access to certain information about you.
          </p>
          <p className="text-gray-300 leading-relaxed mb-4">
            Our Services offer you the ability to register and log in using your third-party social media
            account details (like your Facebook or X logins). Where you choose to do this, we will
            receive certain profile information about you from your social media provider. The profile
            information we receive may vary depending on the social media provider concerned, but will
            often include your name, email address, friends list, and profile picture, as well as other
            information you choose to make public on such a social media platform.
          </p>
          <p className="text-gray-300 leading-relaxed mb-4">
            We will use the information we receive only for the purposes that are described in this
            Privacy Notice or that are otherwise made clear to you on the relevant Services. Please note
            that we do not control, and are not responsible for, other uses of your personal information
            by your third-party social media provider. We recommend that you review their privacy notice
            to understand how they collect, use, and share your personal information, and how you can set
            your privacy preferences on their sites and apps.
          </p>
        </section>

        {/* SECTION 7 */}
        <section id="section-7">
          <h2 className="text-2xl font-semibold text-white mt-12 mb-4">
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
            users have an account with us.
          </p>
          <p className="text-gray-300 leading-relaxed mb-4">
            When we have no ongoing legitimate business need to process your personal information, we
            will either delete or anonymize such information, or, if this is not possible (for example,
            because your personal information has been stored in backup archives), then we will securely
            store your personal information and isolate it from any further processing until deletion is
            possible.
          </p>
        </section>

        {/* SECTION 8 */}
        <section id="section-8">
          <h2 className="text-2xl font-semibold text-white mt-12 mb-4">
            8. HOW DO WE KEEP YOUR INFORMATION SAFE?
          </h2>
          <p className="text-gray-300 leading-relaxed mb-4">
            <strong className="text-white">In Short:</strong> We aim to protect your personal
            information through a system of organizational and technical security measures.
          </p>
          <p className="text-gray-300 leading-relaxed mb-4">
            We have implemented appropriate and reasonable technical and organizational security measures
            designed to protect the security of any personal information we process. However, despite our
            safeguards and efforts to secure your information, no electronic transmission over the
            Internet or information storage technology can be guaranteed to be 100% secure, so we cannot
            promise or guarantee that hackers, cybercriminals, or other unauthorized third parties will
            not be able to defeat our security and improperly collect, access, steal, or modify your
            information. Although we will do our best to protect your personal information, transmission
            of personal information to and from our Services is at your own risk. You should only access
            the Services within a secure environment.
          </p>
        </section>

        {/* SECTION 9 */}
        <section id="section-9">
          <h2 className="text-2xl font-semibold text-white mt-12 mb-4">
            9. DO WE COLLECT INFORMATION FROM MINORS?
          </h2>
          <p className="text-gray-300 leading-relaxed mb-4">
            <strong className="text-white">In Short:</strong> We do not knowingly collect data from or
            market to children under 18 years of age.
          </p>
          <p className="text-gray-300 leading-relaxed mb-4">
            We do not knowingly collect, solicit data from, or market to children under 18 years of age,
            nor do we knowingly sell such personal information. By using the Services, you represent that
            you are at least 18 or that you are the parent or guardian of such a minor and consent to
            such minor dependent&apos;s use of the Services. If we learn that personal information from
            users less than 18 years of age has been collected, we will deactivate the account and take
            reasonable measures to promptly delete such data from our records. If you become aware of any
            data we may have collected from children under age 18, please contact us at{" "}
            <a
              href="mailto:axistechsupport@gmail.com"
              className="text-blue-400 hover:text-blue-300 underline"
            >
              axistechsupport@gmail.com
            </a>
            .
          </p>
        </section>

        {/* SECTION 10 */}
        <section id="section-10">
          <h2 className="text-2xl font-semibold text-white mt-12 mb-4">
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
            applicable data protection laws. These may include the right (i) to request access and obtain
            a copy of your personal information, (ii) to request rectification or erasure; (iii) to
            restrict the processing of your personal information; (iv) if applicable, to data
            portability; and (v) not to be subject to automated decision-making. In certain
            circumstances, you may also have the right to object to the processing of your personal
            information.
          </p>
          <p className="text-gray-300 leading-relaxed mb-4">
            If you are a resident in the European Economic Area and you believe we are unlawfully
            processing your personal information, you also have the right to complain to your{" "}
            <a
              href="https://ec.europa.eu/justice/data-protection/bodies/authorities/index_en.htm"
              className="text-blue-400 hover:text-blue-300 underline"
            >
              Member State data protection authority
            </a>{" "}
            or{" "}
            <a
              href="https://ico.org.uk/make-a-complaint/data-protection-complaints/data-protection-complaints/"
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
            consent at any time. You can withdraw your consent at any time by contacting us using the
            contact details provided in the section &quot;HOW CAN YOU CONTACT US ABOUT THIS
            NOTICE?&quot; below.
          </p>
          <p className="text-gray-300 leading-relaxed mb-4">
            However, please note that this will not affect the lawfulness of the processing before its
            withdrawal nor, when applicable law allows, will it affect the processing of your personal
            information conducted in reliance on lawful processing grounds other than consent.
          </p>

          <h3 className="text-xl font-semibold text-white mt-8 mb-3">Account Information</h3>
          <p className="text-gray-300 leading-relaxed mb-4">
            If you would at any time like to review or change the information in your account or
            terminate your account, you can:
          </p>
          <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
            <li>Log in to your account settings and update your user account.</li>
            <li>Contact us using the contact information provided.</li>
          </ul>
          <p className="text-gray-300 leading-relaxed mb-4">
            Upon your request to terminate your account, we will deactivate or delete your account and
            information from our active databases. However, we may retain some information in our files
            to prevent fraud, troubleshoot problems, assist with any investigations, enforce our legal
            terms and/or comply with applicable legal requirements.
          </p>
          <p className="text-gray-300 leading-relaxed mb-4">
            <strong className="text-white">Cookies and similar technologies:</strong> Most Web browsers
            are set to accept cookies by default. If you prefer, you can usually choose to set your
            browser to remove cookies and to reject cookies. If you choose to remove cookies or reject
            cookies, this could affect certain features or services of our Services.
          </p>
          <p className="text-gray-300 leading-relaxed mb-4">
            If you have questions or comments about your privacy rights, you may email us at{" "}
            <a
              href="mailto:axistechsupport@gmail.com"
              className="text-blue-400 hover:text-blue-300 underline"
            >
              axistechsupport@gmail.com
            </a>
            .
          </p>
        </section>

        {/* SECTION 11 */}
        <section id="section-11">
          <h2 className="text-2xl font-semibold text-white mt-12 mb-4">
            11. CONTROLS FOR DO-NOT-TRACK FEATURES
          </h2>
          <p className="text-gray-300 leading-relaxed mb-4">
            Most web browsers and some mobile operating systems and mobile applications include a
            Do-Not-Track (&quot;DNT&quot;) feature or setting you can activate to signal your privacy
            preference not to have data about your online browsing activities monitored and collected. At
            this stage, no uniform technology standard for recognizing and implementing DNT signals has
            been finalized. As such, we do not currently respond to DNT browser signals or any other
            mechanism that automatically communicates your choice not to be tracked online. If a standard
            for online tracking is adopted that we must follow in the future, we will inform you about
            that practice in a revised version of this Privacy Notice.
          </p>
          <p className="text-gray-300 leading-relaxed mb-4">
            California law requires us to let you know how we respond to web browser DNT signals.
            Because there currently is not an industry or legal standard for recognizing or honoring DNT
            signals, we do not respond to them at this time.
          </p>
        </section>

        {/* SECTION 12 */}
        <section id="section-12">
          <h2 className="text-2xl font-semibold text-white mt-12 mb-4">
            12. DO UNITED STATES RESIDENTS HAVE SPECIFIC PRIVACY RIGHTS?
          </h2>
          <p className="text-gray-300 leading-relaxed mb-4">
            <strong className="text-white">In Short:</strong> If you are a resident of California,
            Colorado, Connecticut, Delaware, Florida, Indiana, Iowa, Kentucky, Maryland, Minnesota,
            Montana, Nebraska, New Hampshire, New Jersey, Oregon, Tennessee, Texas, Utah, or Virginia,
            you may have the right to request access to and receive details about the personal
            information we maintain about you and how we have processed it, correct inaccuracies, get a
            copy of, or delete your personal information. You may also have the right to withdraw your
            consent to our processing of your personal information. These rights may be limited in some
            circumstances by applicable law.
          </p>

          <h3 className="text-xl font-semibold text-white mt-8 mb-3">
            Categories of Personal Information We Collect
          </h3>
          <p className="text-gray-300 leading-relaxed mb-4">
            We have collected the following categories of personal information in the past twelve (12)
            months. Please see the table in Section 1 for specific categories and examples.
          </p>

          <h3 className="text-xl font-semibold text-white mt-8 mb-3">
            California Residents — Your CCPA/CPRA Rights
          </h3>
          <p className="text-gray-300 leading-relaxed mb-4">
            California Civil Code Section 1798.83, also known as the &quot;Shine The Light&quot; law,
            permits our users who are California residents to request and obtain from us, once a year and
            free of charge, information about categories of personal information (if any) we disclosed to
            third parties for direct marketing purposes and the names and addresses of all third parties
            with which we shared personal information in the immediately preceding calendar year. If you
            are a California resident and would like to make such a request, please submit your request
            in writing to us using the contact information provided below.
          </p>
          <p className="text-gray-300 leading-relaxed mb-4">
            If you are under 18 years of age, reside in California, and have a registered account with
            the Services, you have the right to request removal of unwanted data that you publicly post
            on the Services. To request removal of such data, please contact us using the contact
            information provided below and include the email address associated with your account and a
            statement that you reside in California. We will make sure the data is not publicly displayed
            on the Services, but please be aware that the data may not be completely or comprehensively
            removed from all our systems (e.g., backups, etc.).
          </p>
          <p className="text-gray-300 leading-relaxed mb-4">
            Under the CCPA/CPRA, California residents have the following rights:
          </p>
          <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
            <li>
              <strong className="text-white">Right to Know.</strong> You have the right to request that
              we disclose what personal information we have collected, used, disclosed, and sold about
              you in the past 12 months.
            </li>
            <li>
              <strong className="text-white">Right to Delete.</strong> You have the right to request
              that we delete the personal information we have collected from you, subject to certain
              exceptions.
            </li>
            <li>
              <strong className="text-white">Right to Correct.</strong> You have the right to request
              that we correct inaccurate personal information that we maintain about you.
            </li>
            <li>
              <strong className="text-white">Right to Opt-Out of Sale or Sharing.</strong> You have the
              right to opt out of the &quot;sale&quot; or &quot;sharing&quot; of your personal
              information to third parties. We do not sell your personal information. We do not share
              your personal information for cross-context behavioral advertising purposes.
            </li>
            <li>
              <strong className="text-white">Right to Limit Use of Sensitive Personal Information.</strong>{" "}
              You have the right to limit the use and disclosure of your sensitive personal information
              to only what is necessary to perform the Services or provide the goods you requested.
            </li>
            <li>
              <strong className="text-white">Right to Non-Discrimination.</strong> You have the right
              not to receive discriminatory treatment for exercising any of your CCPA/CPRA rights. We
              will not discriminate against you for exercising any of your rights.
            </li>
          </ul>

          <p className="text-gray-300 leading-relaxed mb-4">
            <strong className="text-white">CCPA Metrics Disclosure:</strong> In accordance with CCPA
            requirements, we will disclose metrics regarding consumer requests received, complied with
            (in whole or in part), and denied during the previous calendar year. This includes the number
            of requests to know, requests to delete, requests to opt-out, and the median number of days
            within which we substantively responded to each type of request. These metrics will be made
            available by March 1 of each year for the prior calendar year and can be requested by
            contacting us at the email address provided in this notice.
          </p>

          <p className="text-gray-300 leading-relaxed mb-4">
            <strong className="text-white">Do Not Sell or Share My Personal Information:</strong> We do
            not sell your personal information to third parties. We do not share your personal
            information with third parties for cross-context behavioral advertising. If we ever change
            this practice, we will update this Privacy Notice and provide a clear opt-out mechanism. You
            may submit a &quot;Do Not Sell or Share&quot; request at any time by contacting us at{" "}
            <a
              href="mailto:axistechsupport@gmail.com"
              className="text-blue-400 hover:text-blue-300 underline"
            >
              axistechsupport@gmail.com
            </a>
            .
          </p>

          <h3 className="text-xl font-semibold text-white mt-8 mb-3">
            Minnesota Residents
          </h3>
          <p className="text-gray-300 leading-relaxed mb-4">
            Minnesota residents have the right to request access to, correction of, and deletion of
            their personal information. You also have the right to obtain a copy of your personal data in
            a portable format. Minnesota residents may exercise these rights by contacting us using the
            information provided in Section 15.
          </p>

          <h3 className="text-xl font-semibold text-white mt-8 mb-3">
            Delaware Residents
          </h3>
          <p className="text-gray-300 leading-relaxed mb-4">
            Under the Delaware Personal Data Privacy Act, Delaware residents have the right to access,
            correct, delete, and obtain a copy of their personal data. You also have the right to opt
            out of the processing of personal data for purposes of targeted advertising, the sale of
            personal data, or profiling in furtherance of decisions that produce legal or similarly
            significant effects. To exercise these rights, contact us using the information in Section 15.
          </p>

          <h3 className="text-xl font-semibold text-white mt-8 mb-3">
            Maryland Residents
          </h3>
          <p className="text-gray-300 leading-relaxed mb-4">
            Under the Maryland Online Consumer Protection Act and the Maryland Personal Information
            Protection Act, Maryland residents have the right to know what personal information is
            collected, to access and correct that information, and to request deletion of personal data.
            Maryland residents may exercise these rights by contacting us at the information provided
            below.
          </p>

          <h3 className="text-xl font-semibold text-white mt-8 mb-3">
            Oregon Residents
          </h3>
          <p className="text-gray-300 leading-relaxed mb-4">
            Under the Oregon Consumer Privacy Act, Oregon residents have the right to know what personal
            data is collected, to access their data, to request correction or deletion, and to obtain a
            copy in a portable format. Oregon residents also have the right to opt out of the sale of
            personal data, targeted advertising, and profiling. To exercise these rights, please contact
            us using the details in Section 15.
          </p>

          <h3 className="text-xl font-semibold text-white mt-8 mb-3">
            Connecticut Residents
          </h3>
          <p className="text-gray-300 leading-relaxed mb-4">
            Under the Connecticut Data Privacy Act (CTDPA), Connecticut residents have the right to
            access, correct, and delete their personal data, as well as the right to data portability.
            You may also opt out of the processing of personal data for targeted advertising, the sale
            of personal data, or profiling that produces legal or similarly significant effects.
            Connecticut residents may exercise their rights by contacting us at the information provided
            in Section 15.
          </p>

          <h3 className="text-xl font-semibold text-white mt-8 mb-3">
            Florida Residents
          </h3>
          <p className="text-gray-300 leading-relaxed mb-4">
            Under the Florida Digital Bill of Rights, Florida residents have the right to access,
            correct, and delete their personal data. You may also opt out of the sale of personal data,
            targeted advertising, and certain profiling activities. Florida residents have the right to
            obtain a copy of personal data in a portable and readily usable format. To exercise these
            rights, contact us using the information in Section 15.
          </p>

          <h3 className="text-xl font-semibold text-white mt-8 mb-3">
            Exercising Your Rights
          </h3>
          <p className="text-gray-300 leading-relaxed mb-4">
            To exercise any of the rights described above, you may submit a verifiable consumer request
            to us by emailing{" "}
            <a
              href="mailto:axistechsupport@gmail.com"
              className="text-blue-400 hover:text-blue-300 underline"
            >
              axistechsupport@gmail.com
            </a>
            . We will respond to your request within 45 days. If we require more time (up to 90 days),
            we will inform you of the reason and extension period in writing. We do not charge a fee to
            process or respond to your verifiable consumer request unless it is excessive, repetitive, or
            manifestly unfounded. If we determine that the request warrants a fee, we will tell you why
            we made that decision and provide you with a cost estimate before completing your request.
          </p>
        </section>

        {/* SECTION 13 */}
        <section id="section-13">
          <h2 className="text-2xl font-semibold text-white mt-12 mb-4">
            13. FINANCIAL DATA AND TRADING SIGNALS
          </h2>
          <p className="text-gray-300 leading-relaxed mb-4">
            <strong className="text-white">In Short:</strong> SignalBridge provides trading signal
            aggregation for informational purposes only. We are not a financial advisor, broker-dealer,
            or investment advisor.
          </p>
          <p className="text-gray-300 leading-relaxed mb-4">
            SignalBridge aggregates trading signals from third-party sources for informational purposes
            only. The signals, data, analysis, and other information provided through the Services are
            intended to be used as one of many tools in your investment research process.
          </p>
          <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
            <li>
              Trading signals provided through SignalBridge are <strong className="text-white">NOT
              financial advice</strong> and should not be relied upon as the sole basis for investment
              decisions. You should conduct your own research and due diligence before making any
              trading or investment decisions.
            </li>
            <li>
              We do <strong className="text-white">not</strong> collect or store your brokerage account
              credentials. SignalBridge does not connect to or interact with your brokerage or trading
              accounts in any way.
            </li>
            <li>
              Signal alert preferences, watchlist data, and your interaction history with trading signals
              are stored solely to provide and improve the Services. This data is used to personalize
              your signal feed and alert preferences.
            </li>
            <li>
              <strong className="text-white">Past performance of any signal, strategy, or trading
              approach does not guarantee future results.</strong> Markets are inherently unpredictable,
              and all trading involves substantial risk of loss, including the potential loss of your
              entire investment.
            </li>
            <li>
              You should consult with a qualified financial advisor before making any investment
              decisions. Nothing in the Services should be construed as personalized investment advice
              tailored to your specific financial situation.
            </li>
            <li>
              We are <strong className="text-white">not registered</strong> as a broker-dealer,
              investment advisor, or in any similar capacity with any federal or state regulatory
              authority. We do not provide personalized investment recommendations.
            </li>
            <li>
              Financial data, market data, and trading signals displayed through the Services may be
              delayed and are <strong className="text-white">not guaranteed to be accurate or
              real-time</strong>. Data is sourced from third-party providers, and we make no
              representations or warranties regarding the accuracy, completeness, or timeliness of such
              data.
            </li>
          </ul>
          <div className="bg-zinc-900 border border-yellow-600/50 rounded-lg p-6 mb-4">
            <p className="text-gray-300 leading-relaxed font-semibold">
              NOT FINANCIAL ADVICE. For informational purposes only. Past performance does not guarantee
              future results. Trading involves substantial risk of loss. You are solely responsible for
              your own trading and investment decisions.
            </p>
          </div>
        </section>

        {/* SECTION 14 */}
        <section id="section-14">
          <h2 className="text-2xl font-semibold text-white mt-12 mb-4">
            14. DO WE MAKE UPDATES TO THIS NOTICE?
          </h2>
          <p className="text-gray-300 leading-relaxed mb-4">
            <strong className="text-white">In Short:</strong> Yes, we will update this notice as
            necessary to stay compliant with relevant laws.
          </p>
          <p className="text-gray-300 leading-relaxed mb-4">
            We may update this Privacy Notice from time to time. The updated version will be indicated by
            an updated &quot;Last updated&quot; date at the top of this Privacy Notice. If we make
            material changes to this Privacy Notice, we may notify you either by prominently posting a
            notice of such changes or by directly sending you a notification. We encourage you to review
            this Privacy Notice frequently to be informed of how we are protecting your information.
          </p>
        </section>

        {/* SECTION 15 */}
        <section id="section-15">
          <h2 className="text-2xl font-semibold text-white mt-12 mb-4">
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
        </section>

        {/* SECTION 16 */}
        <section id="section-16">
          <h2 className="text-2xl font-semibold text-white mt-12 mb-4">
            16. HOW CAN YOU REVIEW, UPDATE, OR DELETE THE DATA WE COLLECT FROM YOU?
          </h2>
          <p className="text-gray-300 leading-relaxed mb-4">
            Based on the applicable laws of your country or state of residence in the US, you may have
            the right to request access to the personal information we collect from you, details about
            how we have processed it, correct inaccuracies, or delete your personal information. You may
            also have the right to withdraw your consent to our processing of your personal information.
            These rights may be limited in some circumstances by applicable law.
          </p>
          <p className="text-gray-300 leading-relaxed mb-4">
            To request to review, update, or delete your personal information, please email us at{" "}
            <a
              href="mailto:axistechsupport@gmail.com"
              className="text-blue-400 hover:text-blue-300 underline"
            >
              axistechsupport@gmail.com
            </a>
            .
          </p>
          <p className="text-gray-300 leading-relaxed mb-4">
            We will respond to your request within 30 days.
          </p>
        </section>

        {/* Footer */}
        <div className="mt-16 pt-8 border-t border-zinc-800">
          <p className="text-gray-500 text-sm text-center">
            &copy; {new Date().getFullYear()} Axis Technologies LLC. All rights reserved.
          </p>
        </div>
      </div>
    </div>
  );
}
