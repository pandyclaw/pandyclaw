import type { Metadata } from "next";

export const metadata: Metadata = {
  title: "Terms of Service — ReviewBot",
  description: "Terms of Service for ReviewBot by Axis Technologies LLC",
};

export default function TermsOfService() {
  return (
    <div className="min-h-screen bg-zinc-950 text-gray-300">
      <div className="max-w-4xl mx-auto px-6 py-16">
        <h1 className="text-4xl font-bold text-white mb-2">Terms of Service</h1>
        <p className="text-gray-400 mb-12">Last updated: March 25, 2026</p>

        {/* TABLE OF CONTENTS */}
        <h2 className="text-2xl font-semibold text-white mt-12 mb-4">Table of Contents</h2>
        <ol className="list-decimal list-inside space-y-2 mb-4 text-gray-300">
          <li><a href="#section-1" className="text-blue-400 hover:text-blue-300 underline">AGREEMENT TO TERMS</a></li>
          <li><a href="#section-2" className="text-blue-400 hover:text-blue-300 underline">DESCRIPTION OF SERVICE</a></li>
          <li><a href="#section-3" className="text-blue-400 hover:text-blue-300 underline">USER ACCOUNTS</a></li>
          <li><a href="#section-4" className="text-blue-400 hover:text-blue-300 underline">INTELLECTUAL PROPERTY RIGHTS</a></li>
          <li><a href="#section-5" className="text-blue-400 hover:text-blue-300 underline">USER REPRESENTATIONS</a></li>
          <li><a href="#section-6" className="text-blue-400 hover:text-blue-300 underline">PROHIBITED ACTIVITIES</a></li>
          <li><a href="#section-7" className="text-blue-400 hover:text-blue-300 underline">USER GENERATED CONTRIBUTIONS</a></li>
          <li><a href="#section-8" className="text-blue-400 hover:text-blue-300 underline">CONTRIBUTION LICENSE</a></li>
          <li><a href="#section-9" className="text-blue-400 hover:text-blue-300 underline">APP-SPECIFIC DISCLAIMERS</a></li>
          <li><a href="#section-10" className="text-blue-400 hover:text-blue-300 underline">DISCLAIMER OF WARRANTIES</a></li>
          <li><a href="#section-11" className="text-blue-400 hover:text-blue-300 underline">LIMITATION OF LIABILITY</a></li>
          <li><a href="#section-12" className="text-blue-400 hover:text-blue-300 underline">INDEMNIFICATION</a></li>
          <li><a href="#section-13" className="text-blue-400 hover:text-blue-300 underline">GOVERNING LAW</a></li>
          <li><a href="#section-14" className="text-blue-400 hover:text-blue-300 underline">DISPUTE RESOLUTION</a></li>
          <li><a href="#section-15" className="text-blue-400 hover:text-blue-300 underline">CORRECTIONS</a></li>
          <li><a href="#section-16" className="text-blue-400 hover:text-blue-300 underline">MODIFICATIONS AND INTERRUPTIONS</a></li>
          <li><a href="#section-17" className="text-blue-400 hover:text-blue-300 underline">TERM AND TERMINATION</a></li>
          <li><a href="#section-18" className="text-blue-400 hover:text-blue-300 underline">CONTACT US</a></li>
        </ol>

        {/* SECTION 1 */}
        <h2 id="section-1" className="text-2xl font-semibold text-white mt-12 mb-4">
          1. AGREEMENT TO TERMS
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          These Terms of Service constitute a legally binding agreement made between you, whether personally or on behalf of an entity (&quot;you&quot;), and <strong className="text-white">AXIS TECHNOLOGIES LLC</strong> (&quot;Company,&quot; &quot;we,&quot; &quot;us,&quot; or &quot;our&quot;), concerning your access to and use of the{" "}
          <a href="https://reviewbot.vercel.app" className="text-blue-400 hover:text-blue-300 underline">
            https://reviewbot.vercel.app
          </a>{" "}
          website and the ReviewBot application (collectively, the &quot;Services&quot;).
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          You agree that by accessing the Services, you have read, understood, and agreed to be bound by all of these Terms of Service. IF YOU DO NOT AGREE WITH ALL OF THESE TERMS OF SERVICE, THEN YOU ARE EXPRESSLY PROHIBITED FROM USING THE SERVICES AND YOU MUST DISCONTINUE USE IMMEDIATELY.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          Supplemental terms and conditions or documents that may be posted on the Services from time to time are hereby expressly incorporated herein by reference. We reserve the right, in our sole discretion, to make changes or modifications to these Terms of Service from time to time. We will alert you about any changes by updating the &quot;Last updated&quot; date of these Terms of Service, and you waive any right to receive specific notice of each such change. Please ensure that you check the applicable Terms every time you use our Services so that you understand which Terms apply. You will be subject to, and will be deemed to have been made aware of and to have accepted, the changes in any revised Terms of Service by your continued use of the Services after the date such revised Terms of Service are posted.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          The Services are intended for users who are at least 18 years old. Persons under the age of 18 are not permitted to use or register for the Services.
        </p>

        {/* SECTION 2 */}
        <h2 id="section-2" className="text-2xl font-semibold text-white mt-12 mb-4">
          2. DESCRIPTION OF SERVICE
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          ReviewBot is an AI-powered business review response generator for drafting professional replies. The Service enables users to submit business reviews and receive AI-generated response suggestions that can be used as a starting point for crafting professional responses to customer reviews.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          The Service utilizes artificial intelligence technology powered by Anthropic Claude to analyze review text and generate suggested responses. These AI-generated responses are intended as drafts and suggestions only, and should always be reviewed, edited, and customized by the user before being posted or shared publicly.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We reserve the right to modify, suspend, or discontinue any part of the Services at any time without notice. We shall not be liable to you or any third party for any modification, suspension, or discontinuance of the Services.
        </p>

        {/* SECTION 3 */}
        <h2 id="section-3" className="text-2xl font-semibold text-white mt-12 mb-4">
          3. USER ACCOUNTS
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you create an account on the Services, you are responsible for maintaining the security of your account and you are fully responsible for all activities that occur under the account and any other actions taken in connection with the account. You must immediately notify us of any unauthorized uses of your account or any other breaches of security. We will not be liable for any acts or omissions by you, including any damages of any kind incurred as a result of such acts or omissions.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          You may not use as a username the name of another person or entity or that is not lawfully available for use, a name or trademark that is subject to any rights of another person or entity other than you without appropriate authorization, or a name that is otherwise offensive, vulgar, or obscene. You are responsible for keeping your password confidential and for all activity on your account.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We reserve the right to remove, reclaim, or change a username you select if we determine, in our sole discretion, that such username is inappropriate, obscene, or otherwise objectionable, or if the account appears to be in violation of these Terms.
        </p>

        {/* SECTION 4 */}
        <h2 id="section-4" className="text-2xl font-semibold text-white mt-12 mb-4">
          4. INTELLECTUAL PROPERTY RIGHTS
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          Unless otherwise indicated, the Services and all source code, databases, functionality, software, website designs, audio, video, text, photographs, and graphics on the Services (collectively, the &quot;Content&quot;) and the trademarks, service marks, and logos contained therein (the &quot;Marks&quot;) are owned or controlled by us or licensed to us, and are protected by copyright and trademark laws and various other intellectual property rights and unfair competition laws of the United States, international copyright laws, and international conventions.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          The Content and the Marks are provided on the Services &quot;AS IS&quot; for your information and personal use only. Except as expressly provided in these Terms of Service, no part of the Services and no Content or Marks may be copied, reproduced, aggregated, republished, uploaded, posted, publicly displayed, encoded, translated, transmitted, distributed, sold, licensed, or otherwise exploited for any commercial purpose whatsoever, without our express prior written permission.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          Provided that you are eligible to use the Services, you are granted a limited license to access and use the Services and to download or print a copy of any portion of the Content to which you have properly gained access solely for your personal, non-commercial use. We reserve all rights not expressly granted to you in and to the Services, Content, and Marks.
        </p>

        {/* SECTION 5 */}
        <h2 id="section-5" className="text-2xl font-semibold text-white mt-12 mb-4">
          5. USER REPRESENTATIONS
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          By using the Services, you represent and warrant that:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>All registration information you submit will be true, accurate, current, and complete.</li>
          <li>You will maintain the accuracy of such information and promptly update such registration information as necessary.</li>
          <li>You have the legal capacity and you agree to comply with these Terms of Service.</li>
          <li>You are not a minor in the jurisdiction in which you reside.</li>
          <li>You will not access the Services through automated or non-human means, whether through a bot, script, or otherwise, except as expressly permitted.</li>
          <li>You will not use the Services for any illegal or unauthorized purpose.</li>
          <li>Your use of the Services will not violate any applicable law or regulation.</li>
          <li>You will review and edit all AI-generated content before posting or publishing it publicly.</li>
        </ul>
        <p className="text-gray-300 leading-relaxed mb-4">
          If you provide any information that is untrue, inaccurate, not current, or incomplete, we have the right to suspend or terminate your account and refuse any and all current or future use of the Services (or any portion thereof).
        </p>

        {/* SECTION 6 */}
        <h2 id="section-6" className="text-2xl font-semibold text-white mt-12 mb-4">
          6. PROHIBITED ACTIVITIES
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          You may not access or use the Services for any purpose other than that for which we make the Services available. The Services may not be used in connection with any commercial endeavors except those that are specifically endorsed or approved by us. As a user of the Services, you agree not to:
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
          <li>Upload or transmit (or attempt to upload or to transmit) any material that acts as a passive or active information collection or transmission mechanism, including without limitation, clear graphics interchange formats, 1x1 pixels, web bugs, cookies, or other similar devices.</li>
          <li>Interfere with, disrupt, or create an undue burden on the Services or the networks or services connected to the Services.</li>
          <li>Harass, annoy, intimidate, or threaten any of our employees or agents engaged in providing any portion of the Services to you.</li>
          <li>Attempt to bypass any measures of the Services designed to prevent or restrict access to the Services, or any portion of the Services.</li>
          <li>Copy or adapt the Services&apos; software, including but not limited to Flash, PHP, HTML, JavaScript, or other code.</li>
          <li>Except as permitted by applicable law, decipher, decompile, disassemble, or reverse engineer any of the software comprising or in any way making up a part of the Services.</li>
          <li>Use the AI-generated content to create fake, misleading, or fraudulent reviews or responses.</li>
          <li>Use the Services to generate content that is defamatory, obscene, threatening, harassing, or that violates any third party&apos;s rights.</li>
          <li>Resell, redistribute, or sublicense the AI-generated content as a standalone service or product.</li>
        </ul>

        {/* SECTION 7 */}
        <h2 id="section-7" className="text-2xl font-semibold text-white mt-12 mb-4">
          7. USER GENERATED CONTRIBUTIONS
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          The Services may invite you to chat, contribute to, or participate in blogs, message boards, online forums, and other functionality, and may provide you with the opportunity to create, submit, post, display, transmit, perform, publish, distribute, or broadcast content and materials to us or on the Services, including but not limited to text, writings, video, audio, photographs, graphics, comments, suggestions, or personal information or other material (collectively, &quot;Contributions&quot;). Contributions may be viewable by other users of the Services and through third-party websites.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          When you create or make available any Contributions, you thereby represent and warrant that:
        </p>
        <ul className="list-disc list-inside space-y-2 mb-4 text-gray-300">
          <li>The creation, distribution, transmission, public display, or performance, and the accessing, downloading, or copying of your Contributions do not and will not infringe the proprietary rights, including but not limited to the copyright, patent, trademark, trade secret, or moral rights of any third party.</li>
          <li>You are the creator and owner of or have the necessary licenses, rights, consents, releases, and permissions to use and to authorize us, the Services, and other users of the Services to use your Contributions in any manner contemplated by the Services and these Terms of Service.</li>
          <li>Your Contributions are not false, inaccurate, or misleading.</li>
          <li>Your Contributions are not unsolicited or unauthorized advertising, promotional materials, pyramid schemes, chain letters, spam, mass mailings, or other forms of solicitation.</li>
          <li>Your Contributions are not obscene, lewd, lascivious, filthy, violent, harassing, libelous, slanderous, or otherwise objectionable (as determined by us).</li>
          <li>Your Contributions do not violate any applicable law, regulation, or rule.</li>
          <li>Your Contributions do not violate the privacy or publicity rights of any third party.</li>
          <li>Your Contributions do not otherwise violate, or link to material that violates, any provision of these Terms of Service, or any applicable law or regulation.</li>
        </ul>

        {/* SECTION 8 */}
        <h2 id="section-8" className="text-2xl font-semibold text-white mt-12 mb-4">
          8. CONTRIBUTION LICENSE
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          By posting your Contributions to any part of the Services, you automatically grant, and you represent and warrant that you have the right to grant, to us an unrestricted, unlimited, irrevocable, perpetual, non-exclusive, transferable, royalty-free, fully paid, worldwide right, and license to host, use, copy, reproduce, disclose, sell, resell, publish, broadcast, retitle, archive, store, cache, publicly perform, publicly display, reformat, translate, transmit, excerpt (in whole or in part), and distribute such Contributions for any purpose, commercial, advertising, or otherwise, and to prepare derivative works of, or incorporate into other works, such Contributions, and grant and authorize sublicenses of the foregoing.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          This license includes our use of your name, company name, and franchise name, as applicable, and any of the trademarks, service marks, trade names, logos, and personal and commercial images you provide. You waive all moral rights in your Contributions, and you warrant that moral rights have not otherwise been asserted in your Contributions.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We do not assert any ownership over your Contributions. You retain full ownership of all of your Contributions and any intellectual property rights or other proprietary rights associated with your Contributions. We are not liable for any statements or representations in your Contributions provided by you in any area on the Services. You are solely responsible for your Contributions to the Services and you expressly agree to exonerate us from any and all responsibility and to refrain from any legal action against us regarding your Contributions.
        </p>

        {/* SECTION 9 */}
        <h2 id="section-9" className="text-2xl font-semibold text-white mt-12 mb-4">
          9. APP-SPECIFIC DISCLAIMERS
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">AI-Generated Content Disclaimer:</strong> AI-generated responses should be reviewed and edited before posting. The AI-generated content provided by ReviewBot is intended solely as a starting point for drafting review responses. You are solely responsible for reviewing, editing, and ensuring the accuracy, appropriateness, and compliance of any content before posting it publicly or sharing it with others.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">No Guarantee of Accuracy:</strong> AI-generated content is provided &quot;as is&quot; without any warranties of any kind. AI-generated responses may contain errors, inaccuracies, inappropriate language, or content that does not reflect your business&apos;s voice, policies, values, or specific circumstances. The AI may misinterpret the tone, context, or intent of the original review.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Human Review Required:</strong> You acknowledge and agree that all AI-generated content should not be used without human review. You are solely responsible for any consequences arising from posting AI-generated content without adequate review and editing. We strongly recommend that all AI-generated responses be reviewed by a qualified individual familiar with your business before being posted or sent.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">No Professional Advice:</strong> The AI-generated content does not constitute legal, professional, or business advice. If a customer review raises legal concerns (such as allegations of discrimination, safety issues, or threats), you should consult with a qualified professional before responding.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">Third-Party AI Services:</strong> ReviewBot uses third-party AI services (Anthropic Claude) to generate responses. We do not control and are not responsible for the AI model&apos;s outputs. The availability and quality of AI-generated responses may vary and are subject to the capabilities and limitations of the underlying AI technology.
        </p>

        {/* SECTION 10 */}
        <h2 id="section-10" className="text-2xl font-semibold text-white mt-12 mb-4">
          10. DISCLAIMER OF WARRANTIES
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4 uppercase font-semibold">
          THE SERVICES ARE PROVIDED ON AN &quot;AS-IS&quot; AND &quot;AS-AVAILABLE&quot; BASIS. YOU AGREE THAT YOUR USE OF THE SERVICES WILL BE AT YOUR SOLE RISK. TO THE FULLEST EXTENT PERMITTED BY LAW, WE DISCLAIM ALL WARRANTIES, EXPRESS OR IMPLIED, IN CONNECTION WITH THE SERVICES AND YOUR USE THEREOF, INCLUDING, WITHOUT LIMITATION, THE IMPLIED WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE, AND NON-INFRINGEMENT. WE MAKE NO WARRANTIES OR REPRESENTATIONS ABOUT THE ACCURACY OR COMPLETENESS OF THE SERVICES&apos; CONTENT OR THE CONTENT OF ANY WEBSITES OR MOBILE APPLICATIONS LINKED TO THE SERVICES AND WE WILL ASSUME NO LIABILITY OR RESPONSIBILITY FOR ANY (1) ERRORS, MISTAKES, OR INACCURACIES OF CONTENT AND MATERIALS, (2) PERSONAL INJURY OR PROPERTY DAMAGE, OF ANY NATURE WHATSOEVER, RESULTING FROM YOUR ACCESS TO AND USE OF THE SERVICES, (3) ANY UNAUTHORIZED ACCESS TO OR USE OF OUR SECURE SERVERS AND/OR ANY AND ALL PERSONAL INFORMATION AND/OR FINANCIAL INFORMATION STORED THEREIN, (4) ANY INTERRUPTION OR CESSATION OF TRANSMISSION TO OR FROM THE SERVICES, (5) ANY BUGS, VIRUSES, TROJAN HORSES, OR THE LIKE WHICH MAY BE TRANSMITTED TO OR THROUGH THE SERVICES BY ANY THIRD PARTY, AND/OR (6) ANY ERRORS OR OMISSIONS IN ANY CONTENT AND MATERIALS OR FOR ANY LOSS OR DAMAGE OF ANY KIND INCURRED AS A RESULT OF THE USE OF ANY CONTENT POSTED, TRANSMITTED, OR OTHERWISE MADE AVAILABLE VIA THE SERVICES, INCLUDING BUT NOT LIMITED TO AI-GENERATED CONTENT. WE DO NOT WARRANT, ENDORSE, GUARANTEE, OR ASSUME RESPONSIBILITY FOR ANY PRODUCT OR SERVICE ADVERTISED OR OFFERED BY A THIRD PARTY THROUGH THE SERVICES, ANY HYPERLINKED WEBSITE, OR ANY WEBSITE OR MOBILE APPLICATION FEATURED IN ANY BANNER OR OTHER ADVERTISING, AND WE WILL NOT BE A PARTY TO OR IN ANY WAY BE RESPONSIBLE FOR MONITORING ANY TRANSACTION BETWEEN YOU AND ANY THIRD-PARTY PROVIDERS OF PRODUCTS OR SERVICES.
        </p>

        {/* SECTION 11 */}
        <h2 id="section-11" className="text-2xl font-semibold text-white mt-12 mb-4">
          11. LIMITATION OF LIABILITY
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4 uppercase font-semibold">
          IN NO EVENT WILL WE OR OUR DIRECTORS, EMPLOYEES, OR AGENTS BE LIABLE TO YOU OR ANY THIRD PARTY FOR ANY DIRECT, INDIRECT, CONSEQUENTIAL, EXEMPLARY, INCIDENTAL, SPECIAL, OR PUNITIVE DAMAGES, INCLUDING LOST PROFIT, LOST REVENUE, LOSS OF DATA, OR OTHER DAMAGES ARISING FROM YOUR USE OF THE SERVICES, EVEN IF WE HAVE BEEN ADVISED OF THE POSSIBILITY OF SUCH DAMAGES. NOTWITHSTANDING ANYTHING TO THE CONTRARY CONTAINED HEREIN, OUR LIABILITY TO YOU FOR ANY CAUSE WHATSOEVER AND REGARDLESS OF THE FORM OF THE ACTION, WILL AT ALL TIMES BE LIMITED TO THE LESSER OF THE AMOUNT PAID, IF ANY, BY YOU TO US DURING THE SIX (6) MONTH PERIOD PRIOR TO ANY CAUSE OF ACTION ARISING OR ONE HUNDRED DOLLARS ($100.00). CERTAIN US STATE LAWS AND INTERNATIONAL LAWS DO NOT ALLOW LIMITATIONS ON IMPLIED WARRANTIES OR THE EXCLUSION OR LIMITATION OF CERTAIN DAMAGES. IF THESE LAWS APPLY TO YOU, SOME OR ALL OF THE ABOVE DISCLAIMERS OR LIMITATIONS MAY NOT APPLY TO YOU, AND YOU MAY HAVE ADDITIONAL RIGHTS.
        </p>

        {/* SECTION 12 */}
        <h2 id="section-12" className="text-2xl font-semibold text-white mt-12 mb-4">
          12. INDEMNIFICATION
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          You agree to defend, indemnify, and hold us harmless, including our subsidiaries, affiliates, and all of our respective officers, agents, partners, and employees, from and against any loss, damage, liability, claim, or demand, including reasonable attorneys&apos; fees and expenses, made by any third party due to or arising out of: (1) your Contributions; (2) use of the Services; (3) breach of these Terms of Service; (4) any breach of your representations and warranties set forth in these Terms of Service; (5) your violation of the rights of a third party, including but not limited to intellectual property rights; (6) any overt harmful act toward any other user of the Services with whom you connected via the Services; or (7) your use or misuse of AI-generated content, including posting AI-generated responses without adequate human review.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          Notwithstanding the foregoing, we reserve the right, at your expense, to assume the exclusive defense and control of any matter for which you are required to indemnify us, and you agree to cooperate, at your expense, with our defense of such claims. We will use reasonable efforts to notify you of any such claim, action, or proceeding which is subject to this indemnification upon becoming aware of it.
        </p>

        {/* SECTION 13 */}
        <h2 id="section-13" className="text-2xl font-semibold text-white mt-12 mb-4">
          13. GOVERNING LAW
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          These Terms shall be governed by and defined following the laws of the State of New Jersey, United States. AXIS TECHNOLOGIES LLC and yourself irrevocably consent that the courts of New Jersey shall have exclusive jurisdiction to resolve any dispute which may arise in connection with these Terms, subject to the arbitration provisions set forth in Section 14 below.
        </p>

        {/* SECTION 14 */}
        <h2 id="section-14" className="text-2xl font-semibold text-white mt-12 mb-4">
          14. DISPUTE RESOLUTION
        </h2>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Binding Arbitration</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          Any dispute arising out of or in connection with these Terms of Service, including any question regarding its existence, validity, or termination, shall be referred to and finally resolved by binding arbitration administered by the American Arbitration Association (&quot;AAA&quot;) in accordance with the AAA&apos;s Commercial Arbitration Rules and Mediation Procedures then in effect. The arbitration shall be conducted by a single arbitrator. The place of arbitration shall be in Bergen County, New Jersey, unless otherwise mutually agreed by the parties. The language of the arbitration shall be English. The arbitrator&apos;s award shall be final and binding on all parties, and judgment on the award rendered by the arbitrator may be entered in any court having jurisdiction thereof.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Individual Claims Only</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          YOU AND THE COMPANY AGREE THAT EACH MAY BRING CLAIMS AGAINST THE OTHER ONLY IN YOUR OR ITS INDIVIDUAL CAPACITY AND NOT AS A PLAINTIFF OR CLASS MEMBER IN ANY PURPORTED CLASS OR REPRESENTATIVE PROCEEDING. Unless both you and the Company agree otherwise, the arbitrator may not consolidate or join more than one person&apos;s or party&apos;s claims and may not otherwise preside over any form of a consolidated, representative, or class proceeding. The arbitrator may award relief only in favor of the individual party seeking relief and only to the extent necessary to provide relief warranted by that party&apos;s individual claim. If this specific provision is found to be unenforceable, then the entirety of this dispute resolution section shall be null and void.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">No Class Actions</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          TO THE FULLEST EXTENT PERMITTED BY APPLICABLE LAW, YOU AND THE COMPANY EACH WAIVE THE RIGHT TO A TRIAL BY JURY AND THE RIGHT TO PARTICIPATE IN A CLASS ACTION, COLLECTIVE ACTION, PRIVATE ATTORNEY GENERAL ACTION, OR OTHER REPRESENTATIVE PROCEEDING OF ANY KIND. This class action waiver is an essential part of this arbitration agreement and may not be severed from it.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Opt-Out Right</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          You have the right to opt out of binding arbitration within thirty (30) days of the date you first accepted these Terms of Service by sending written notice of your decision to opt out to:{" "}
          <a href="mailto:axistechsupport@gmail.com" className="text-blue-400 hover:text-blue-300 underline">
            axistechsupport@gmail.com
          </a>{" "}
          with the subject line &quot;Arbitration Opt-Out.&quot; Your notice must include your name, mailing address, and a clear statement that you wish to opt out of binding arbitration. If you opt out of binding arbitration, all other provisions of these Terms of Service will continue to apply.
        </p>

        <h3 className="text-xl font-semibold text-white mt-8 mb-3">Exceptions to Arbitration</h3>
        <p className="text-gray-300 leading-relaxed mb-4">
          Notwithstanding the foregoing, either party may seek injunctive or other equitable relief in any court of competent jurisdiction to prevent the actual or threatened infringement, misappropriation, or violation of a party&apos;s copyrights, trademarks, trade secrets, patents, or other intellectual property rights. Additionally, claims arising under consumer protection statutes that prohibit pre-dispute arbitration may be exempted.
        </p>

        {/* SECTION 15 */}
        <h2 id="section-15" className="text-2xl font-semibold text-white mt-12 mb-4">
          15. CORRECTIONS
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          There may be information on the Services that contains typographical errors, inaccuracies, or omissions, including descriptions, pricing, availability, and various other information. We reserve the right to correct any errors, inaccuracies, or omissions and to change or update the information on the Services at any time, without prior notice.
        </p>

        {/* SECTION 16 */}
        <h2 id="section-16" className="text-2xl font-semibold text-white mt-12 mb-4">
          16. MODIFICATIONS AND INTERRUPTIONS
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          We reserve the right to change, modify, or remove the contents of the Services at any time or for any reason at our sole discretion without notice. However, we have no obligation to update any information on our Services. We will not be liable to you or any third party for any modification, price change, suspension, or discontinuance of the Services.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          We cannot guarantee the Services will be available at all times. We may experience hardware, software, or other problems or need to perform maintenance related to the Services, resulting in interruptions, delays, or errors. We reserve the right to change, revise, update, suspend, discontinue, or otherwise modify the Services at any time or for any reason without notice to you. You agree that we have no liability whatsoever for any loss, damage, or inconvenience caused by your inability to access or use the Services during any downtime or discontinuance of the Services. Nothing in these Terms of Service will be construed to obligate us to maintain and support the Services or to supply any corrections, updates, or releases in connection therewith.
        </p>

        {/* SECTION 17 */}
        <h2 id="section-17" className="text-2xl font-semibold text-white mt-12 mb-4">
          17. TERM AND TERMINATION
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          These Terms of Service shall remain in full force and effect while you use the Services. WITHOUT LIMITING ANY OTHER PROVISION OF THESE TERMS OF SERVICE, WE RESERVE THE RIGHT TO, IN OUR SOLE DISCRETION AND WITHOUT NOTICE OR LIABILITY, DENY ACCESS TO AND USE OF THE SERVICES (INCLUDING BLOCKING CERTAIN IP ADDRESSES), TO ANY PERSON FOR ANY REASON OR FOR NO REASON, INCLUDING WITHOUT LIMITATION FOR BREACH OF ANY REPRESENTATION, WARRANTY, OR COVENANT CONTAINED IN THESE TERMS OF SERVICE OR OF ANY APPLICABLE LAW OR REGULATION. WE MAY TERMINATE YOUR USE OR PARTICIPATION IN THE SERVICES OR DELETE YOUR ACCOUNT AND ANY CONTENT OR INFORMATION THAT YOU POSTED AT ANY TIME, WITHOUT WARNING, IN OUR SOLE DISCRETION.
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          If we terminate or suspend your account for any reason, you are prohibited from registering and creating a new account under your name, a fake or borrowed name, or the name of any third party, even if you may be acting on behalf of the third party. In addition to terminating or suspending your account, we reserve the right to take appropriate legal action, including without limitation pursuing civil, criminal, and injunctive redress.
        </p>

        {/* SECTION 18 */}
        <h2 id="section-18" className="text-2xl font-semibold text-white mt-12 mb-4">
          18. CONTACT US
        </h2>
        <p className="text-gray-300 leading-relaxed mb-4">
          In order to resolve a complaint regarding the Services or to receive further information regarding use of the Services, please contact us at:
        </p>
        <p className="text-gray-300 leading-relaxed mb-4">
          <strong className="text-white">AXIS TECHNOLOGIES LLC</strong><br />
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
