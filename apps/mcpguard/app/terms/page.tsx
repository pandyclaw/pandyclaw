import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Terms of Service — MCPGuard",
  description: "Terms of Service for MCPGuard by Axis Technologies LLC",
};

export default function TermsOfService() {
  return (
    <div className="min-h-screen bg-zinc-950 text-gray-300">
      <div className="max-w-4xl mx-auto px-6 py-16">
        <h1 className="text-4xl font-bold text-white mb-2">Terms of Service</h1>
        <p className="text-gray-400 mb-12">Last updated: March 25, 2026</p>

        <p className="text-gray-300 leading-relaxed mb-4">
          These Terms of Service (&quot;Terms&quot;) constitute a legally binding agreement between you
          (&quot;you&quot; or &quot;your&quot;) and <strong className="text-white">AXIS TECHNOLOGIES LLC</strong>{" "}
          (&quot;Company,&quot; &quot;we,&quot; &quot;us,&quot; or &quot;our&quot;), concerning your access
          to and use of the{" "}
          <a
            href="https://mcpguard.vercel.app"
            className="text-blue-400 hover:text-blue-300 underline"
          >
            https://mcpguard.vercel.app
          </a>{" "}
          website and the MCPGuard application (collectively, the &quot;Services&quot;).
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          By accessing or using our Services, you agree that you have read, understood, and agree to be
          bound by all of these Terms. IF YOU DO NOT AGREE WITH ALL OF THESE TERMS, THEN YOU ARE
          EXPRESSLY PROHIBITED FROM USING THE SERVICES AND YOU MUST DISCONTINUE USE IMMEDIATELY.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We reserve the right, in our sole discretion, to make changes or modifications to these Terms at
          any time and for any reason. We will alert you about any changes by updating the &quot;Last
          updated&quot; date of these Terms, and you waive any right to receive specific notice of each
          such change. It is your responsibility to periodically review these Terms to stay informed of
          updates. You will be subject to, and will be deemed to have been made aware of and to have
          accepted, the changes in any revised Terms by your continued use of the Services after the date
          such revised Terms are posted.
        </p>

        {/* Section 1 */}
        <h2 className="text-2xl font-semibold text-white mt-12 mb-4">1. AGREEMENT TO TERMS</h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          By accessing or using the Services, you represent that you are at least 18 years of age and
          have the legal capacity to enter into these Terms. If you are accessing or using the Services
          on behalf of a company, organization, or other entity, you represent and warrant that you have
          the authority to bind that entity to these Terms, in which case &quot;you&quot; and
          &quot;your&quot; will refer to that entity.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          These Terms constitute the entire agreement between you and us regarding your use of the
          Services and supersede all prior and contemporaneous agreements, proposals, or representations,
          written or oral, concerning the subject matter herein. Any ambiguities in the interpretation of
          these Terms shall not be construed against the drafting party.
        </p>

        {/* Section 2 */}
        <h2 className="text-2xl font-semibold text-white mt-12 mb-4">2. DESCRIPTION OF SERVICE</h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          MCPGuard is a security scanner for MCP (Model Context Protocol) server endpoints. The Service
          allows users to submit MCP server endpoint URLs for security analysis and receive informational
          scan results regarding the security posture of those endpoints.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          The Services are intended to provide informational security assessments only. MCPGuard does not
          perform penetration testing, exploit known vulnerabilities, or guarantee the security of any
          scanned endpoint. Security scans are informational only and do not guarantee server security.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We reserve the right to modify, suspend, or discontinue the Services (or any part thereof) at
          any time, with or without notice. We shall not be liable to you or any third party for any
          modification, suspension, or discontinuation of the Services.
        </p>

        {/* Section 3 */}
        <h2 className="text-2xl font-semibold text-white mt-12 mb-4">3. USER ACCOUNTS</h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          To access certain features of the Services, you may be required to create an account. You agree
          to provide accurate, current, and complete information during the registration process and to
          update such information to keep it accurate, current, and complete. You are responsible for
          safeguarding your account credentials and for all activity that occurs under your account.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          You agree to notify us immediately of any unauthorized use of your account or any other breach
          of security. We will not be liable for any loss or damage arising from your failure to comply
          with this section. We reserve the right to disable any user account at any time in our sole
          discretion for any or no reason, including if, in our opinion, you have violated any provision
          of these Terms.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          You may not use as a username the name of another person or entity or that is not lawfully
          available for use, a name or trademark that is subject to any rights of another person or entity
          other than you without appropriate authorization, or a name that is otherwise offensive, vulgar,
          or obscene.
        </p>

        {/* Section 4 */}
        <h2 className="text-2xl font-semibold text-white mt-12 mb-4">4. INTELLECTUAL PROPERTY RIGHTS</h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          Unless otherwise indicated, the Services and all source code, databases, functionality,
          software, website designs, audio, video, text, photographs, and graphics on the Services
          (collectively, the &quot;Content&quot;) and the trademarks, service marks, and logos contained
          therein (the &quot;Marks&quot;) are owned or controlled by us or licensed to us, and are
          protected by copyright and trademark laws and various other intellectual property rights and
          unfair competition laws of the United States, international copyright laws, and international
          conventions.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          The Content and the Marks are provided on the Services &quot;AS IS&quot; for your information
          and personal use only. Except as expressly provided in these Terms, no part of the Services and
          no Content or Marks may be copied, reproduced, aggregated, republished, uploaded, posted,
          publicly displayed, encoded, translated, transmitted, distributed, sold, licensed, or otherwise
          exploited for any commercial purpose whatsoever, without our express prior written permission.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          Provided that you are eligible to use the Services, you are granted a limited license to access
          and use the Services and to download or print a copy of any portion of the Content to which you
          have properly gained access solely for your personal, non-commercial use. We reserve all rights
          not expressly granted to you in and to the Services, the Content, and the Marks.
        </p>

        {/* Section 5 */}
        <h2 className="text-2xl font-semibold text-white mt-12 mb-4">5. USER REPRESENTATIONS</h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          By using the Services, you represent and warrant that:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>All registration information you submit will be true, accurate, current, and complete.</li>
          <li>You will maintain the accuracy of such information and promptly update such registration information as necessary.</li>
          <li>You have the legal capacity and you agree to comply with these Terms.</li>
          <li>You are not a minor in the jurisdiction in which you reside.</li>
          <li>You will not access the Services through automated or non-human means, whether through a bot, script, or otherwise, unless expressly permitted.</li>
          <li>You will not use the Services for any illegal or unauthorized purpose.</li>
          <li>Your use of the Services will not violate any applicable law or regulation.</li>
          <li>You have proper authorization to scan any MCP server endpoints you submit to the Services.</li>
          <li>You will not use scan results for malicious purposes or to exploit vulnerabilities in third-party systems.</li>
        </ul>

        {/* Section 6 */}
        <h2 className="text-2xl font-semibold text-white mt-12 mb-4">6. PROHIBITED ACTIVITIES</h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          You may not access or use the Services for any purpose other than that for which we make the
          Services available. The Services may not be used in connection with any commercial endeavors
          except those that are specifically endorsed or approved by us.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          As a user of the Services, you agree not to:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>Systematically retrieve data or other content from the Services to create or compile, directly or indirectly, a collection, compilation, database, or directory without written permission from us.</li>
          <li>Trick, defraud, or mislead us and other users, especially in any attempt to learn sensitive account information such as user passwords.</li>
          <li>Circumvent, disable, or otherwise interfere with security-related features of the Services, including features that prevent or restrict the use or copying of any Content or enforce limitations on the use of the Services and/or the Content contained therein.</li>
          <li>Disparage, tarnish, or otherwise harm, in our opinion, us and/or the Services.</li>
          <li>Use any information obtained from the Services in order to harass, abuse, or harm another person.</li>
          <li>Make improper use of our support services or submit false reports of abuse or misconduct.</li>
          <li>Use the Services in a manner inconsistent with any applicable laws or regulations.</li>
          <li>Engage in unauthorized framing of or linking to the Services.</li>
          <li>Upload or transmit (or attempt to upload or to transmit) viruses, Trojan horses, or other material, including excessive use of capital letters and spamming, that interferes with any party&apos;s uninterrupted use and enjoyment of the Services or modifies, impairs, disrupts, alters, or interferes with the use, features, functions, operation, or maintenance of the Services.</li>
          <li>Engage in any automated use of the system, such as using scripts to send comments or messages, or using any data mining, robots, or similar data gathering and extraction tools.</li>
          <li>Delete the copyright or other proprietary rights notice from any Content.</li>
          <li>Attempt to impersonate another user or person or use the username of another user.</li>
          <li>Upload or transmit (or attempt to upload or to transmit) any material that acts as a passive or active information collection or transmission mechanism, including without limitation, clear graphics interchange formats (&quot;gifs&quot;), 1x1 pixels, web bugs, cookies, or other similar devices.</li>
          <li>Interfere with, disrupt, or create an undue burden on the Services or the networks or services connected to the Services.</li>
          <li>Harass, annoy, intimidate, or threaten any of our employees or agents engaged in providing any portion of the Services to you.</li>
          <li>Attempt to bypass any measures of the Services designed to prevent or restrict access to the Services, or any portion of the Services.</li>
          <li>Copy or adapt the Services&apos; software, including but not limited to Flash, PHP, HTML, JavaScript, or other code.</li>
          <li>Except as permitted by applicable law, decipher, decompile, disassemble, or reverse engineer any of the software comprising or in any way making up a part of the Services.</li>
          <li>Except as may be the result of standard search engine or Internet browser usage, use, launch, develop, or distribute any automated system, including without limitation, any spider, robot, cheat utility, scraper, or offline reader that accesses the Services.</li>
          <li>Use a buying agent or purchasing agent to make purchases on the Services.</li>
          <li>Make any unauthorized use of the Services, including collecting usernames and/or email addresses of users by electronic or other means for the purpose of sending unsolicited email, or creating user accounts by automated means or under false pretenses.</li>
          <li>Use the Services as part of any effort to compete with us or otherwise use the Services and/or the Content for any revenue-generating endeavor or commercial enterprise without our express written consent.</li>
        </ul>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">
          Security-Specific Prohibitions
        </h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          In addition to the general prohibitions above, you specifically agree not to:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>Scan MCP server endpoints that you do not own or for which you do not have explicit written authorization to scan. Unauthorized scanning may constitute a violation of the Computer Fraud and Abuse Act (CFAA) and similar laws.</li>
          <li>Use scan results obtained through MCPGuard for malicious purposes, including but not limited to exploiting discovered vulnerabilities, launching attacks against scanned endpoints, or selling vulnerability information to malicious actors.</li>
          <li>Attempt to circumvent, bypass, or otherwise defeat any rate limits, usage quotas, or other restrictions imposed on the scanning functionality of the Services.</li>
          <li>Use the Services to conduct reconnaissance or gather intelligence for the purpose of planning or executing cyberattacks.</li>
          <li>Submit scan requests designed to overwhelm, disrupt, or cause denial-of-service conditions on target MCP server endpoints.</li>
          <li>Misrepresent scan results or present them as a formal security certification, audit, or guarantee.</li>
        </ul>

        {/* Section 7 */}
        <h2 className="text-2xl font-semibold text-white mt-12 mb-4">7. USER GENERATED CONTRIBUTIONS</h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          The Services may invite you to chat, contribute to, or participate in blogs, message boards,
          online forums, and other functionality, and may provide you with the opportunity to create,
          submit, post, display, transmit, perform, publish, distribute, or broadcast content and
          materials to us or on the Services, including but not limited to text, writings, video, audio,
          photographs, graphics, comments, suggestions, or personal information or other material
          (collectively, &quot;Contributions&quot;).
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          Contributions may be viewable by other users of the Services and through third-party websites.
          As such, any Contributions you transmit may be treated as non-confidential and non-proprietary.
          When you create or make available any Contributions, you thereby represent and warrant that your
          Contributions are not illegal, do not violate any third party&apos;s rights, and are in
          compliance with applicable law and these Terms.
        </p>

        {/* Section 8 */}
        <h2 className="text-2xl font-semibold text-white mt-12 mb-4">8. CONTRIBUTION LICENSE</h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          By posting your Contributions to any part of the Services, you automatically grant, and you
          represent and warrant that you have the right to grant, to us an unrestricted, unlimited,
          irrevocable, perpetual, non-exclusive, transferable, royalty-free, fully-paid, worldwide right,
          and license to host, use, copy, reproduce, disclose, sell, resell, publish, broadcast, retitle,
          archive, store, cache, publicly perform, publicly display, reformat, translate, transmit,
          excerpt (in whole or in part), and distribute such Contributions for any purpose, commercial,
          advertising, or otherwise, and to prepare derivative works of, or incorporate into other works,
          such Contributions, and grant and authorize sublicenses of the foregoing.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          This license includes our use of your name, company name, and franchise name, as applicable, and
          any of the trademarks, service marks, trade names, logos, and personal and commercial images you
          provide. You waive all moral rights in your Contributions, and you warrant that moral rights
          have not otherwise been asserted in your Contributions.
        </p>

        {/* Section 9 */}
        <h2 className="text-2xl font-semibold text-white mt-12 mb-4">9. APP-SPECIFIC DISCLAIMERS</h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          MCPGuard provides security scanning services for MCP (Model Context Protocol) server endpoints.
          The following disclaimers apply specifically to the security scanning functionality of the
          Services:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>
            <strong className="text-white">Security scans are informational only and do not guarantee server security.</strong>{" "}
            Scan results represent a point-in-time assessment and may not detect all vulnerabilities,
            misconfigurations, or security issues present on a scanned endpoint.
          </li>
          <li>
            <strong className="text-white">MCPGuard does not perform penetration testing or exploit vulnerabilities.</strong>{" "}
            Our scans are non-invasive and designed to identify potential security concerns without
            attempting to exploit them. The absence of detected vulnerabilities does not mean a server
            is secure.
          </li>
          <li>
            <strong className="text-white">You are solely responsible for the security of your systems.</strong>{" "}
            MCPGuard is a tool to assist in your security assessment efforts, but it does not replace
            professional security audits, penetration testing, or ongoing security monitoring.
          </li>
          <li>
            <strong className="text-white">Scan results should not be relied upon as the sole basis for security decisions.</strong>{" "}
            We strongly recommend using scan results as one component of a comprehensive security
            assessment strategy that includes professional security consulting, penetration testing, and
            regular security reviews.
          </li>
          <li>
            We make no representations or warranties regarding the accuracy, completeness, or reliability
            of scan results. Security landscapes evolve rapidly, and new vulnerabilities may be discovered
            after a scan is performed.
          </li>
          <li>
            You acknowledge that submitting endpoints for scanning may generate network traffic to those
            endpoints and you accept full responsibility for any consequences arising from such scanning
            activity.
          </li>
        </ul>

        {/* Section 10 */}
        <h2 className="text-2xl font-semibold text-white mt-12 mb-4">10. DISCLAIMER OF WARRANTIES</h2>
        <p className="text-gray-300 leading-relaxed mb-4 uppercase font-semibold">
          THE SERVICES ARE PROVIDED ON AN &quot;AS-IS&quot; AND &quot;AS-AVAILABLE&quot; BASIS. YOU AGREE
          THAT YOUR USE OF THE SERVICES WILL BE AT YOUR SOLE RISK. TO THE FULLEST EXTENT PERMITTED BY
          LAW, WE DISCLAIM ALL WARRANTIES, EXPRESS OR IMPLIED, IN CONNECTION WITH THE SERVICES AND YOUR
          USE THEREOF, INCLUDING, WITHOUT LIMITATION, THE IMPLIED WARRANTIES OF MERCHANTABILITY, FITNESS
          FOR A PARTICULAR PURPOSE, AND NON-INFRINGEMENT. WE MAKE NO WARRANTIES OR REPRESENTATIONS ABOUT
          THE ACCURACY OR COMPLETENESS OF THE SERVICES&apos; CONTENT OR THE CONTENT OF ANY WEBSITES OR
          MOBILE APPLICATIONS LINKED TO THE SERVICES AND WE WILL ASSUME NO LIABILITY OR RESPONSIBILITY
          FOR ANY (1) ERRORS, MISTAKES, OR INACCURACIES OF CONTENT AND MATERIALS, (2) PERSONAL INJURY OR
          PROPERTY DAMAGE, OF ANY NATURE WHATSOEVER, RESULTING FROM YOUR ACCESS TO AND USE OF THE
          SERVICES, (3) ANY UNAUTHORIZED ACCESS TO OR USE OF OUR SECURE SERVERS AND/OR ANY AND ALL
          PERSONAL INFORMATION AND/OR FINANCIAL INFORMATION STORED THEREIN, (4) ANY INTERRUPTION OR
          CESSATION OF TRANSMISSION TO OR FROM THE SERVICES, (5) ANY BUGS, VIRUSES, TROJAN HORSES, OR
          THE LIKE WHICH MAY BE TRANSMITTED TO OR THROUGH THE SERVICES BY ANY THIRD PARTY, AND/OR (6)
          ANY ERRORS OR OMISSIONS IN ANY CONTENT AND MATERIALS OR FOR ANY LOSS OR DAMAGE OF ANY KIND
          INCURRED AS A RESULT OF THE USE OF ANY CONTENT POSTED, TRANSMITTED, OR OTHERWISE MADE AVAILABLE
          VIA THE SERVICES. WE DO NOT WARRANT, ENDORSE, GUARANTEE, OR ASSUME RESPONSIBILITY FOR ANY
          PRODUCT OR SERVICE ADVERTISED OR OFFERED BY A THIRD PARTY THROUGH THE SERVICES, ANY HYPERLINKED
          WEBSITE, OR ANY WEBSITE OR MOBILE APPLICATION FEATURED IN ANY BANNER OR OTHER ADVERTISING, AND
          WE WILL NOT BE A PARTY TO OR IN ANY WAY BE RESPONSIBLE FOR MONITORING ANY TRANSACTION BETWEEN
          YOU AND ANY THIRD-PARTY PROVIDERS OF PRODUCTS OR SERVICES. AS WITH THE PURCHASE OF A PRODUCT OR
          SERVICE THROUGH ANY MEDIUM OR IN ANY ENVIRONMENT, YOU SHOULD USE YOUR BEST JUDGMENT AND
          EXERCISE CAUTION WHERE APPROPRIATE.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4 uppercase font-semibold">
          WITHOUT LIMITING THE FOREGOING, WE SPECIFICALLY DISCLAIM ANY WARRANTY THAT SECURITY SCAN
          RESULTS ARE ACCURATE, COMPLETE, OR RELIABLE, OR THAT THE SERVICES WILL DETECT ALL
          VULNERABILITIES OR SECURITY ISSUES. THE SECURITY SCANNING FUNCTIONALITY IS PROVIDED FOR
          INFORMATIONAL PURPOSES ONLY AND SHOULD NOT BE RELIED UPON AS A SUBSTITUTE FOR PROFESSIONAL
          SECURITY ASSESSMENT.
        </p>

        {/* Section 11 */}
        <h2 className="text-2xl font-semibold text-white mt-12 mb-4">11. LIMITATION OF LIABILITY</h2>
        <p className="text-gray-300 leading-relaxed mb-4 uppercase font-semibold">
          IN NO EVENT WILL WE OR OUR DIRECTORS, EMPLOYEES, OR AGENTS BE LIABLE TO YOU OR ANY THIRD PARTY
          FOR ANY DIRECT, INDIRECT, CONSEQUENTIAL, EXEMPLARY, INCIDENTAL, SPECIAL, OR PUNITIVE DAMAGES,
          INCLUDING LOST PROFIT, LOST REVENUE, LOSS OF DATA, OR OTHER DAMAGES ARISING FROM YOUR USE OF
          THE SERVICES, EVEN IF WE HAVE BEEN ADVISED OF THE POSSIBILITY OF SUCH DAMAGES. NOTWITHSTANDING
          ANYTHING TO THE CONTRARY CONTAINED HEREIN, OUR LIABILITY TO YOU FOR ANY CAUSE WHATSOEVER AND
          REGARDLESS OF THE FORM OF THE ACTION, WILL AT ALL TIMES BE LIMITED TO THE LESSER OF THE AMOUNT
          PAID, IF ANY, BY YOU TO US DURING THE SIX (6) MONTH PERIOD PRIOR TO ANY CAUSE OF ACTION
          ARISING OR ONE HUNDRED DOLLARS ($100.00). CERTAIN US STATE LAWS AND INTERNATIONAL LAWS DO NOT
          ALLOW LIMITATIONS ON IMPLIED WARRANTIES OR THE EXCLUSION OR LIMITATION OF CERTAIN DAMAGES. IF
          THESE LAWS APPLY TO YOU, SOME OR ALL OF THE ABOVE DISCLAIMERS OR LIMITATIONS MAY NOT APPLY TO
          YOU, AND YOU MAY HAVE ADDITIONAL RIGHTS.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4 uppercase font-semibold">
          WITHOUT LIMITING THE FOREGOING, WE SHALL NOT BE LIABLE FOR ANY DAMAGES ARISING FROM OR RELATED
          TO (A) SECURITY SCAN RESULTS, INCLUDING BUT NOT LIMITED TO DAMAGES CAUSED BY RELIANCE ON SCAN
          RESULTS, FAILURE TO DETECT VULNERABILITIES, OR INACCURATE SCAN RESULTS; (B) YOUR SCANNING OF
          ENDPOINTS WITHOUT PROPER AUTHORIZATION; OR (C) ANY THIRD-PARTY ACTIONS TAKEN BASED ON SCAN
          RESULTS YOU SHARED OR MADE AVAILABLE.
        </p>

        {/* Section 12 */}
        <h2 className="text-2xl font-semibold text-white mt-12 mb-4">12. INDEMNIFICATION</h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          You agree to defend, indemnify, and hold us harmless, including our subsidiaries, affiliates,
          and all of our respective officers, agents, partners, and employees, from and against any loss,
          damage, liability, claim, or demand, including reasonable attorneys&apos; fees and expenses,
          made by any third party due to or arising out of: (1) your Contributions; (2) use of the
          Services; (3) breach of these Terms; (4) any breach of your representations and warranties set
          forth in these Terms; (5) your violation of the rights of a third party, including but not
          limited to intellectual property rights; (6) any overt harmful act toward any other user of the
          Services with whom you connected via the Services; or (7) your scanning of any endpoint without
          proper authorization.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          Notwithstanding the foregoing, we reserve the right, at your expense, to assume the exclusive
          defense and control of any matter for which you are required to indemnify us, and you agree to
          cooperate, at your expense, with our defense of such claims. We will use reasonable efforts to
          notify you of any such claim, action, or proceeding which is subject to this indemnification
          upon becoming aware of it.
        </p>

        {/* Section 13 */}
        <h2 className="text-2xl font-semibold text-white mt-12 mb-4">13. GOVERNING LAW</h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          These Terms shall be governed by and defined following the laws of the State of New Jersey. AXIS
          TECHNOLOGIES LLC and yourself irrevocably consent that the courts of New Jersey shall have
          exclusive jurisdiction to resolve any dispute which may arise in connection with these Terms.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you are a consumer residing in the European Union, you may also be entitled to invoke the
          mandatory consumer protection laws of your country of residence, and you may bring legal
          proceedings in the courts of New Jersey or the courts of the country in which you are domiciled.
          If you reside in a jurisdiction outside the United States, you agree that any disputes shall be
          resolved under New Jersey law and in New Jersey courts, to the fullest extent permitted by the
          laws of your jurisdiction.
        </p>

        {/* Section 14 */}
        <h2 className="text-2xl font-semibold text-white mt-12 mb-4">14. DISPUTE RESOLUTION</h2>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Binding Arbitration</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          Any dispute arising out of or in connection with these Terms, including any question regarding
          its existence, validity, or termination, shall be referred to and finally resolved by binding
          arbitration administered by the American Arbitration Association (&quot;AAA&quot;) in accordance
          with the AAA&apos;s Commercial Arbitration Rules then in effect. The arbitration shall be
          conducted by a single arbitrator. The seat, or legal place, of arbitration shall be Saddle
          Brook, New Jersey. The language of the arbitration shall be English. The arbitrator&apos;s
          decision shall be final and binding, and judgment on the award rendered by the arbitrator may be
          entered in any court having jurisdiction thereof.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Individual Claims Only</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          You agree that any arbitration or proceeding shall be limited to the dispute between us and you
          individually. To the fullest extent permitted by law: (a) no arbitration shall be joined with
          any other proceeding; (b) there is no right or authority for any dispute to be arbitrated on a
          class-action basis or to utilize class action procedures; and (c) there is no right or authority
          for any dispute to be brought in a purported representative capacity on behalf of the general
          public or any other persons. YOU AGREE THAT YOU MAY BRING CLAIMS AGAINST US ONLY IN YOUR
          INDIVIDUAL CAPACITY AND NOT AS A PLAINTIFF OR CLASS MEMBER IN ANY PURPORTED CLASS OR
          REPRESENTATIVE PROCEEDING.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Exceptions</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          Notwithstanding the foregoing, either party may seek injunctive or other equitable relief in any
          court of competent jurisdiction to prevent the actual or threatened infringement,
          misappropriation, or violation of a party&apos;s copyrights, trademarks, trade secrets,
          patents, or other intellectual property rights.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Opt-Out</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          You have the right to opt out of binding arbitration within 30 days of first accepting these
          Terms by sending written notice of your decision to opt out to{" "}
          <a
            href="mailto:axistechsupport@gmail.com"
            className="text-blue-400 hover:text-blue-300 underline"
          >
            axistechsupport@gmail.com
          </a>{" "}
          with the subject line &quot;ARBITRATION OPT-OUT.&quot; Your notice must include your name,
          address, email address, and an unequivocal statement that you want to opt out of this
          arbitration agreement. If you opt out of the arbitration provision, all other provisions of
          these Terms will continue to apply.
        </p>

        {/* Section 15 */}
        <h2 className="text-2xl font-semibold text-white mt-12 mb-4">15. CORRECTIONS</h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          There may be information on the Services that contains typographical errors, inaccuracies, or
          omissions, including descriptions, pricing, availability, and various other information. We
          reserve the right to correct any errors, inaccuracies, or omissions and to change or update the
          information on the Services at any time, without prior notice.
        </p>

        {/* Section 16 */}
        <h2 className="text-2xl font-semibold text-white mt-12 mb-4">16. MODIFICATIONS AND INTERRUPTIONS</h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          We reserve the right to change, modify, or remove the contents of the Services at any time or
          for any reason at our sole discretion without notice. However, we have no obligation to update
          any information on our Services. We will not be liable to you or any third party for any
          modification, price change, suspension, or discontinuance of the Services.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We cannot guarantee the Services will be available at all times. We may experience hardware,
          software, or other problems or need to perform maintenance related to the Services, resulting in
          interruptions, delays, or errors. We reserve the right to change, revise, update, suspend,
          discontinue, or otherwise modify the Services at any time or for any reason without notice to
          you. You agree that we have no liability whatsoever for any loss, damage, or inconvenience
          caused by your inability to access or use the Services during any downtime or discontinuance of
          the Services. Nothing in these Terms will be construed to obligate us to maintain and support
          the Services or to supply any corrections, updates, or releases in connection therewith.
        </p>

        {/* Section 17 */}
        <h2 className="text-2xl font-semibold text-white mt-12 mb-4">17. TERM AND TERMINATION</h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          These Terms shall remain in full force and effect while you use the Services. WITHOUT LIMITING
          ANY OTHER PROVISION OF THESE TERMS, WE RESERVE THE RIGHT TO, IN OUR SOLE DISCRETION AND
          WITHOUT NOTICE OR LIABILITY, DENY ACCESS TO AND USE OF THE SERVICES (INCLUDING BLOCKING CERTAIN
          IP ADDRESSES), TO ANY PERSON FOR ANY REASON OR FOR NO REASON, INCLUDING WITHOUT LIMITATION FOR
          BREACH OF ANY REPRESENTATION, WARRANTY, OR COVENANT CONTAINED IN THESE TERMS OR OF ANY
          APPLICABLE LAW OR REGULATION. WE MAY TERMINATE YOUR USE OR PARTICIPATION IN THE SERVICES OR
          DELETE YOUR ACCOUNT AND ANY CONTENT OR INFORMATION THAT YOU POSTED AT ANY TIME, WITHOUT WARNING,
          IN OUR SOLE DISCRETION.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          If we terminate or suspend your account for any reason, you are prohibited from registering and
          creating a new account under your name, a fake or borrowed name, or the name of any third party,
          even if you may be acting on behalf of the third party. In addition to terminating or suspending
          your account, we reserve the right to take appropriate legal action, including without limitation
          pursuing civil, criminal, and injunctive redress.
        </p>

        {/* Section 18 */}
        <h2 className="text-2xl font-semibold text-white mt-12 mb-4">18. CONTACT US</h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          In order to resolve a complaint regarding the Services or to receive further information
          regarding use of the Services, please contact us at:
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

        <div className="mt-16 pt-8 border-t border-zinc-800">
          <p className="text-gray-500 text-sm">
            &copy; {new Date().getFullYear()} AXIS TECHNOLOGIES LLC. All rights reserved.
          </p>
        </div>
      </div>
    </div>
  );
}
