# MealSwipe Legal Deep Audit

**Audit date:** April 8, 2026
**Auditor:** Claude (Build Agent, quadruple-check pass)
**Documents reviewed:**
1. Privacy Policy (`privacy-policy.html`) — Last updated April 6, 2026
2. Terms of Service (`terms-of-service.html`) — Last updated April 6, 2026
3. Community Guidelines (`community-guidelines.html`) — Last updated April 7, 2026
4. DMCA Policy (`dmca-policy.html`) — Last updated April 7, 2026

---

## 1. Document-by-Document Checklist

### A. Privacy Policy

| # | Requirement | Status | Notes |
|---|-------------|--------|-------|
| **CCPA/CPRA** | | | |
| 1 | Opt-out rights | PASS | Section 13 lists right to opt out of targeted advertising, sale, profiling. States "We do not engage in any of these activities." |
| 2 | "Do not sell" declaration | PASS | Section 4: "We do not 'sell' your personal information" — explicitly cites CCPA/CPRA, VCDPA, CPA, CTDPA, UCPA by name. |
| 3 | "Do not share" declaration | PASS | Section 4: "We do not 'share' your personal information for cross-context behavioral advertising." |
| 4 | Right to delete | PASS | Section 13 (right to request deletion) and Section 17 (how to exercise). |
| 5 | Right to know | PASS | Section 13 lists "right to know whether we are processing your personal data." |
| 6 | Authorized agent process | FAIL | **No mention of authorized agent submissions.** CCPA (Cal. Civ. Code 1798.185(a)(7)) requires you accept requests from authorized agents acting on behalf of consumers. The policy should state that consumers may designate an authorized agent and describe verification requirements. |
| 7 | Non-discrimination clause | PASS | Section 13: "Right to non-discrimination for exercising your rights" and "We will not discriminate against you for exercising your rights." |
| 8 | Data retention periods | PASS | Section 8 has a detailed table with specific periods for every data category. |
| 9 | Categories of PI collected + purposes | PASS | Section 13 has full CCPA-compliant categories table (A through L). Section 2 describes purposes. |
| **GDPR** | | | |
| 10 | Legal bases for processing (Art 6) | PASS | Section 3 lists consent, contract performance, legitimate interests, legal obligations, vital interests. |
| 11 | Special categories (Art 9) | PASS | Summary states "We do not intentionally process sensitive personal information." Dietary preferences stay on-device. |
| 12 | Data controller identification | PASS | Section 14 (UK) and opening paragraph identify "AXIS TECHNOLOGIES LLC (d/b/a MealSwipe)" as controller. |
| 13 | DPO or contact | PARTIAL | No DPO is designated. Under GDPR Art 37, a DPO is required only if core activities involve large-scale monitoring or processing of special categories. MealSwipe likely does not trigger this requirement, but the policy should state explicitly that no DPO has been appointed and why, or provide equivalent contact info. Currently privacy@mealswiped.com serves this role implicitly. **Recommend adding a sentence.** |
| 14 | Individual rights (access, rectify, erase, restrict, port, object) | PASS | Section 11 lists all six rights plus withdrawal of consent. |
| 15 | Right to lodge complaint with supervisory authority | PASS | Section 11 ("right to lodge a complaint with your local supervisory authority") and Section 14 UK section names ICO specifically. |
| 16 | Automated decision-making disclosure (Art 22) | PASS | Section 4: "We do not use your personal information for any automated decision-making, including profiling, that produces legal effects." |
| 17 | Data breach notification (Art 33/34) | PARTIAL | Section 14 (Republic of Korea) mentions breach notification to PIPC. **No explicit GDPR Art 33/34 commitment** (notify supervisory authority within 72 hours, notify individuals without undue delay for high-risk breaches). The Korea mention is not sufficient. **Should add GDPR-specific breach notification commitment.** |
| 18 | International transfer mechanism (SCCs, adequacy, consent) | PARTIAL | Section 4 mentions Supabase's DPA meets GDPR requirements. ToS Section 13 says users "expressly consent to have your data transferred to and processed in the United States." **Consent as a transfer mechanism is a derogation under Art 49 and is disfavored by the EDPB for systematic transfers.** Supabase's DPA likely includes SCCs, but the Privacy Policy should explicitly state the transfer mechanism (e.g., "Supabase has executed Standard Contractual Clauses (SCCs) approved by the European Commission"). **Recommend making this explicit.** |
| 19 | EU representative (Art 27) | FAIL | **No EU representative appointed or mentioned.** Art 27 requires controllers not established in the EU who process EU residents' data to designate an EU representative, unless processing is occasional, does not include large-scale processing of special categories, and is unlikely to result in a risk to rights/freedoms. A recipe app with community features and ongoing data processing likely does not qualify for the exemption. **Must appoint or explicitly address.** |
| **UK GDPR** | | | |
| 20 | UK-specific provisions | PASS | Section 14 has dedicated UK subsection identifying controller and ICO complaint rights. |
| 21 | ICO reference | PASS | Links to ico.org.uk. |
| **COPPA** | | | |
| 22 | Age restriction (under 13) | PASS | Section 10: "not directed to, and we do not knowingly collect personal information from, children under the age of 13." |
| 23 | Parental consent process | PARTIAL | Section 10 mentions deactivation and deletion if underage data collected. References Apple parental controls. Does not describe a parental consent mechanism. **However, since the app prohibits under-13 use entirely (rather than permitting it with parental consent), a consent mechanism is not required — the approach is compliant.** |
| 24 | Deletion of children's data | PASS | Section 10: "take reasonable measures to promptly delete such data." |
| **CalOPPA** | | | |
| 25 | Conspicuous posting | PASS | Linked from app, hosted at canonical URL. |
| 26 | Effective date | PASS | "Last updated: April 6, 2026" at top. |
| 27 | Change notification | PASS | Section 15 describes update process, "Last updated" date changes, possible in-app notification for material changes. |
| **State-specific (VA, CO, CT, UT, TX, etc.)** | | | |
| 28 | Multi-state coverage | PASS | Section 13 "In Short" explicitly names California, Colorado, Connecticut, Delaware, Florida, Indiana, Iowa, Kentucky, Minnesota, Montana, Nebraska, New Hampshire, New Jersey, Oregon, Rhode Island, Tennessee, Texas, Utah, Virginia. Comprehensive. |
| 29 | State-specific opt-out categories | PASS | Right to opt out of targeted advertising, sale, profiling listed. States they don't engage in any. |
| **Apple App Store** | | | |
| 30 | Privacy policy link | PASS | Available at mealswiped.com/privacy-policy.html for App Store listing. |
| 31 | Apple privacy disclosures | PASS | Section 5 addresses ATT, no third-party advertising SDKs. |
| 32 | ATT disclosure | PASS | Section 12: "MealSwipe does not use third-party advertising trackers and therefore does not present an ATT prompt." |
| **Third-party services** | | | |
| 33 | Supabase disclosed | PASS | Named in Sections 1, 4, 5, 7, 9. DPA linked. |
| 34 | Apple disclosed | PASS | Named in Sections 1, 4, 5. Privacy policy linked. |
| 35 | Pexels disclosed | PASS | Named in Section 4. Privacy policy linked. |
| 36 | Wikimedia disclosed | PASS | Named in Section 4. Privacy policy linked. |
| 37 | Unsplash disclosed | FAIL | **Unsplash is mentioned in the Terms of Service (Section 2 — "Third-party photography and attribution" names Unsplash) but is NOT listed as a third-party service provider in the Privacy Policy Section 4.** If Unsplash API is called from the app (even for images), this should be disclosed. |
| 38 | TheMealDB disclosed | FAIL | **TheMealDB is named in ToS Section 2 as an image source but NOT listed in Privacy Policy Section 4.** If the app makes API calls to TheMealDB, this is a data sharing relationship that should be disclosed. |
| 39 | Analytics providers | PASS | States no analytics SDKs that share data with ad networks. No third-party analytics mentioned (consistent with minimal data approach). |
| 40 | AI providers | PASS | Section 6 states AI tooling is internal only, no personal data sent to AI providers. |
| **Data retention** | | | |
| 41 | Specific periods | PASS | Table in Section 8 with exact periods for each category. |
| **Security** | | | |
| 42 | Measures described | PASS | Section 9 lists TLS, RLS, security-definer functions, least-privilege, reputable providers. |
| **Contact** | | | |
| 43 | Email provided | PASS | privacy@mealswiped.com (primary), hello@mealswiped.com (general). |
| 44 | Physical address | PARTIAL | **Physical address appears in Terms of Service (339 Market St, Saddle Brook, NJ 07663) but NOT in the Privacy Policy.** Some regulations (CalOPPA, GDPR Art 13) require the controller's address in the privacy policy itself. **Recommend adding the physical address to Section 16 of the Privacy Policy.** |
| 45 | GPC/DNT handling | PASS | Section 12 addresses both DNT and GPC signals. |

### B. Terms of Service

| # | Requirement | Status | Notes |
|---|-------------|--------|-------|
| **Arbitration** | | | |
| 1 | Binding arbitration clause | PASS | Section 17, detailed and prominent. |
| 2 | 30-day opt-out window | PASS | "Thirty-Day Right to Opt Out" subsection. Includes instructions (email legal@mealswiped.com). |
| 3 | Class action waiver | PASS | "Restrictions" subsection — no class-action basis, no representative capacity. |
| 4 | Small claims exception | FAIL | **No small claims court exception.** Most enforceable arbitration clauses (and AAA Consumer Rules) carve out disputes that qualify for small claims court. This is a best-practice gap and may affect enforceability in some jurisdictions. **Recommend adding.** |
| 5 | Arbitration provider named | PASS | AAA (American Arbitration Association) with Consumer Rules. |
| 6 | Governing law | PASS | New Jersey. Bergen County venue. |
| 7 | Jury trial waiver | PASS | Explicitly stated in the callout and arbitration section. |
| 8 | Fee-shifting for excessive costs | PASS | "If such costs are determined by the arbitrator to be excessive, we will pay all arbitration fees and expenses." |
| 9 | Informal negotiation period | PASS | 30 days before arbitration. |
| 10 | IP/injunctive relief exceptions | PASS | Exceptions subsection lists IP disputes, theft/piracy/privacy, injunctive relief. |
| **Apple EULA** | | | |
| 11 | Apple as third-party beneficiary | PASS | Section 10 item 9. |
| 12 | Maintenance/support responsibility | PASS | Section 10 item 4 (Apple has no obligation). |
| 13 | Warranty allocation | PASS | Section 10 item 5 (Apple refund only, no other warranty obligation). |
| 14 | IP infringement responsibility | PASS | Section 10 item 7 (Company, not Apple, responsible). |
| 15 | Export compliance | PASS | Section 10 item 8 (not in embargoed country, not on prohibited list). |
| 16 | Usage Rules compliance | PASS | Section 10 item 2. |
| **Subscription terms** | | | |
| 17 | Auto-renewal disclosure | PASS | Section 6 — bold, prominent, all-caps header. |
| 18 | Cancellation process | PASS | Section 6 — specific iOS path (Settings > [name] > Subscriptions > MealSwipe). |
| 19 | ROSCA compliance | PASS | Section 6 explicitly cites ROSCA (15 U.S.C. 8401 et seq.) and NJ auto-renewal laws. |
| 20 | Refund policy | PASS | "No refunds or credits for partial subscription periods." Directs to Apple Support for refund requests. |
| 21 | Free trial terms | PASS | Section 6 — auto-convert to paid, price stated at activation. |
| 22 | Fee change notification | PASS | Section 6 — advance notice, continued use = acceptance. |
| **User-generated content** | | | |
| 23 | License grant from user | PASS | Section 9 — broad, perpetual, worldwide, royalty-free, sublicensable license. |
| 24 | Right to remove | PASS | Section 9 — right to edit, redact, re-categorize, pre-screen, delete. |
| 25 | User representations/warranties | PASS | Section 8 — 13 detailed representations including IP, safety, allergens, CSAM. |
| 26 | User retains ownership | PASS | Section 9 — "We do not assert any ownership over your Contributions." |
| 27 | Moral rights waiver | PASS | Section 9 — explicit waiver. |
| **Limitation of liability** | | | |
| 28 | Cap stated | PASS | Lesser of (a) amount paid in prior 6 months, or (b) $99.99. |
| 29 | Consequential damages waiver | PASS | Section 19 — comprehensive list including lost profit, lost revenue, loss of data. |
| 30 | Cooking-specific damages | PASS | Section 19 — "injury, illness, allergic reaction, food poisoning, burns, cuts, fire" expressly included. |
| 31 | NJ consumer protection carve-outs | PASS | Section 19 — preserves NJ Consumer Fraud Act and Truth-in-Consumer Contract Act rights. Carves out gross negligence/willful misconduct and death/personal injury where exclusion is prohibited by law. |
| **Indemnification** | | | |
| 32 | User indemnifies company | PASS | Section 20 — 7 grounds including cooking-related injury and Contributions. |
| 33 | Company control of defense | PASS | Section 20 — company can assume exclusive defense at user's expense. |
| **Termination** | | | |
| 34 | Right to terminate | PASS | Section 14 — sole discretion, without notice or liability. |
| 35 | Effect on user data | PARTIAL | Section 14 discusses account termination and ban on new accounts. Section 21 (User Data) addresses data generally. **However, there is no explicit statement about what happens to the user's data upon termination** (e.g., "upon termination, your Contributions will be removed and your data will be handled per the Privacy Policy"). The Privacy Policy covers deletion mechanics, but the ToS should cross-reference. **Recommend adding.** |
| **Cooking safety** | | | |
| 36 | Food safety warnings | PASS | Section 18 — exhaustive, detailed, multi-paragraph disclaimer with specific risks enumerated. |
| 37 | Assumption of risk | PASS | "You expressly and knowingly assume all risk" — explicit common-law assumption of risk. |
| 38 | Allergy disclaimer | PASS | Section 18 — multiple references to allergens, incomplete ingredient lists, substitutions introducing allergens. |
| 39 | USDA temperature reference | PASS | Section 18 — links to fsis.usda.gov safe temperature chart. |
| 40 | "Not medical advice" | PASS | Section 18 — "not a substitute for professional culinary training, medical advice, dietary counseling." |
| 41 | Informational content is not a product | PASS | Section 18 — cites Winter v. G.P. Putnam's Sons. |
| **Section 230** | | | |
| 42 | Safe harbor claimed | PASS | Section 18 — explicit 47 U.S.C. 230(c)(1) and (c)(2) invocation. |
| **Intellectual property** | | | |
| 43 | Company IP ownership | PASS | Section 2. |
| 44 | Recipe copyright addressed | PARTIAL | Community Guidelines Rule 11 notes "A recipe's list of ingredients is generally not copyrightable, but the written instructions, headnote, and photographs often are." **The ToS itself does not address the copyrightability of recipes.** This is adequately covered by the cross-referenced Community Guidelines and the broad IP provisions. Minor gap only. |
| 45 | Third-party image attribution | PASS | Section 2 — Pexels, Wikimedia, Unsplash, TheMealDB named. |
| **Age restrictions** | | | |
| 46 | Minimum age stated | PASS | Opening: "at least 13 years old." |
| 47 | Consistent with privacy policy | PASS | Privacy Policy Section 10 also says under-13 prohibited. |
| **Standard clauses** | | | |
| 48 | Severability | PASS | Section 16 and Section 24. |
| 49 | Entire agreement | PASS | Section 24. |
| 50 | Assignment | PASS | Section 24 — company may assign, user may not (implied). |
| 51 | Force majeure | PASS | Section 24 — "not responsible or liable for any loss, damage, delay, or failure to act caused by any cause beyond our reasonable control." |
| 52 | No waiver | PASS | Section 24 — "failure to exercise or enforce any right or provision shall not operate as a waiver." |
| 53 | Modification notice | PASS | Opening section — "Last updated" date changes, right to modify at any time. |
| 54 | Electronic communications consent | PASS | Section 22. |
| 55 | California complaint info | PASS | Section 23 — CA DCA contact info. |

### C. Community Guidelines

| # | Requirement | Status | Notes |
|---|-------------|--------|-------|
| **Prohibited content** | | | |
| 1 | Sexual content | PASS | Rule 16 — "No sexual content or nudity." Family-friendly, App Store rating referenced. |
| 2 | Violent content | PASS | Rule 6 — threats of violence prohibited. |
| 3 | Hateful/discriminatory content | PASS | Rule 7 — comprehensive hate speech prohibition covering race, ethnicity, national origin, religion, caste, sexual orientation, gender identity, disability, medical condition. |
| 4 | Harassment | PASS | Rule 6 — five specific examples including pile-ons, repeated contact. |
| 5 | Spam | PASS | Rule 12 — no spam, no promotional content, no multiple accounts for inflating metrics. |
| 6 | Illegal content | PASS | Rule 15. |
| **Food safety** | | | |
| 7 | Unsafe cooking practices | PASS | Rule 3 — five specific examples (undercooked meat, unsafe canning, raw milk for at-risk, foraged mushrooms, toxic ingredients). |
| 8 | Allergen requirements | PASS | Rule 4 — lists 8 major allergens. |
| 9 | No medical/health claims | PASS | Rule 5. |
| **IP rules** | | | |
| 10 | Don't post others' recipes | PASS | Rule 11 — don't copy word-for-word from cookbooks/magazines/websites. |
| 11 | Attribution guidance | PASS | Rule 11 — credit and rewrite in own words. |
| 12 | Copyright photos | PASS | Rule 11 — notes photographs are copyrightable. |
| **Reporting** | | | |
| 13 | In-app mechanism | PASS | "Tap the ••• menu on the post and choose Report." |
| 14 | Report categories | PASS | 10 categories listed including harassment, food safety, allergens, spam, sexual content, impersonation, privacy, copyright, health misinfo, other. |
| 15 | Email fallback | PASS | report@mealswiped.com. |
| 16 | Review timeline | PASS | "We review every report within 24 hours." |
| **Enforcement** | | | |
| 17 | Tiered enforcement | PASS | Remove post, warning, temporary suspension, permanent ban, legal reporting. |
| 18 | Escalation for severe violations | PASS | "For serious violations... we skip straight to permanent bans and legal reporting." |
| 19 | Minor first-time violation leniency | PASS | "For minor first-time violations... we'll usually just ask you to fix it." |
| **Appeals** | | | |
| 20 | Appeals process | PASS | Email report@mealswiped.com with subject "Appeal." 7-day review. Restoration if granted. |
| **CSAM/NCMEC** | | | |
| 21 | Explicit reporting commitment | PASS | Rule 10 — "reported to the National Center for Missing & Exploited Children (NCMEC) as required by law." |
| **Cultural sensitivity** | | | |
| 22 | Respectful cooking discourse | PASS | Rule 8 — "Respect cultural dishes." Fusion welcome, contempt not. |
| **Impersonation** | | | |
| 23 | Prohibition | PASS | Rule 13 — covers celebrity chefs, restaurants, users, brands. Parody/fan accounts OK if clearly labeled. |
| **Other** | | | |
| 24 | Honesty about authorship | PASS | Rule 2 — no passing off others' food, no stock photos, no AI-generated images. |
| 25 | Self-harm/eating disorders | PASS | Rule 17 — includes helpline number and link. |
| 26 | Privacy/doxxing | PASS | Rule 9. |
| 27 | Report system abuse | PASS | Rule 14. |
| 28 | Incorporated into ToS | PASS | Footer and text confirm incorporation by reference. |

### D. DMCA Policy

| # | Requirement | Status | Notes |
|---|-------------|--------|-------|
| **Designated agent** | | | |
| 1 | Name | PASS | "AXIS TECHNOLOGIES LLC (d/b/a MealSwipe)" |
| 2 | Address | PASS | 339 Market St, Saddle Brook, NJ 07663 |
| 3 | Email | PASS | legal@mealswiped.com |
| 4 | Phone | FAIL | **No phone number listed for the designated agent.** 17 U.S.C. 512(c)(2) requires the agent's "telephone number" in the designation filed with the Copyright Office. While the Copyright Office directory entry may include the phone number, the policy itself should also list it. **Must add.** |
| **Takedown process** | | | |
| 5 | 6 elements per 512(c)(3) | PASS | All six elements listed verbatim. |
| 6 | Prompt removal | PASS | Section 3 — "promptly remove or disable access." |
| 7 | Notification to user | PASS | Section 3 — notify user, provide copy of notice (redacted). |
| **Counter-notification** | | | |
| 8 | 4 elements per 512(g)(3) | PASS | All four elements listed. |
| 9 | Timeline (10-14 business days) | PASS | Section 4 — "within 10 to 14 business days," cites 512(g)(2)(C). |
| 10 | Court order window (10 business days) | PASS | "Unless that party files an action seeking a court order against you within 10 business days." |
| 11 | Consent to jurisdiction | PASS | Element 4 — Federal District Court, District of New Jersey. |
| **Repeat infringer policy** | | | |
| 12 | Policy exists per 512(i) | PASS | Section 5 — cites 512(i)(1)(A) explicitly. |
| 13 | Strike system | PASS | 3-strike system: warning, suspension, permanent termination. |
| 14 | Counter-notification credit | PASS | "Unless the user successfully submits a counter-notification that results in the content being restored." |
| 15 | Willful infringement escalation | PASS | Immediate termination for willful infringers. |
| **512(f) warning** | | | |
| 16 | False claims warning | PASS | Section 2 callout — detailed 512(f) warning for takedowns. |
| 17 | False counter-notification warning | PASS | Section 4 callout — detailed 512(f) warning for counter-notifications. |
| **Good faith belief** | | | |
| 18 | Required in takedown notice | PASS | Element 5. |
| 19 | Required in counter-notification | PASS | Element 3. |
| **Copyright Office registration** | | | |
| 20 | Stated | PASS | Section 1 — "registered with the U.S. Copyright Office's DMCA Designated Agent Directory." Notes 3-year renewal per 37 C.F.R. 201.38(c). |
| **Section 230** | | | |
| 21 | Good-faith moderation | PASS | Section 6 — cites 47 U.S.C. 230(c)(2). |
| **Other** | | | |
| 22 | Not legal advice disclaimer | PASS | Section 7. |
| 23 | Contact information | PASS | Section 8. |

---

## 2. Cross-Document Consistency Check

| Check | Status | Notes |
|-------|--------|-------|
| Company name consistency | PARTIAL | Privacy Policy footer has a redundancy: "AXIS TECHNOLOGIES LLC (d/b/a MealSwipe) · d/b/a MealSwipe · All rights reserved" — the "d/b/a MealSwipe" appears twice. ToS footer: "AXIS TECHNOLOGIES LLC (d/b/a MealSwipe) · All rights reserved." Community Guidelines: "AXIS TECHNOLOGIES LLC · d/b/a MealSwipe · All rights reserved." DMCA: same as Community Guidelines. **Minor inconsistency in footer formatting. Privacy Policy footer has a typo/redundancy.** |
| Contact emails consistent | PASS | All four documents use the same email scheme: hello@mealswiped.com (general), privacy@mealswiped.com (privacy), legal@mealswiped.com (DMCA/legal), report@mealswiped.com (content reports). |
| Effective dates | PASS | All documents have "Last updated" dates. Privacy Policy and ToS: April 6, 2026. Community Guidelines and DMCA: April 7, 2026. Dates are close and reasonable. |
| Age restriction consistency | PASS | ToS: "at least 13 years old." Privacy Policy Section 10: "children under the age of 13." Consistent. |
| Data deletion consistency | PASS | ToS Section 4 (in-app deletion, 30-day email processing) matches Privacy Policy Section 17. Both reference Settings > Account > Delete Account. |
| DMCA cross-references | PASS | Community Guidelines Rule 11 references legal@mealswiped.com for DMCA. ToS Section 12 has full DMCA agent info. DMCA Policy Section 1 matches. All consistent (same address, same email). |
| Reporting mechanism consistency | PASS | Community Guidelines and ToS Section 12 both describe the in-app Report button and report@mealswiped.com. Both commit to 24-hour review. |
| Appeals consistency | PARTIAL | Community Guidelines: 7-day appeal review. Privacy Policy Section 17: 45-day appeal review for data requests. **These are different processes (content appeal vs. data rights appeal) so different timelines are acceptable, but the user might find this confusing.** Not a legal issue. |
| Third-party services alignment | FAIL | **ToS Section 2 names Unsplash and TheMealDB as image sources. Privacy Policy Section 4 does NOT list these as third-party service providers.** This is an inconsistency. If data flows to these services (API calls), they must be in the Privacy Policy. |
| Community Guidelines integration | PASS | Community Guidelines footer: "incorporated by reference into our Terms of Service." ToS references Community Guidelines in multiple places. |
| Section cross-references | PARTIAL | Community Guidelines "Reporting content" section references "Section 12 of our Terms of Service" for copyright. ToS Section 12 is indeed "Services Management and Content Moderation" which includes DMCA. **This is correct.** Privacy Policy Section 6 references "Section 1 of the Terms of Service" for cooking-safety disclaimers — but the cooking safety section is actually **Section 18** of the ToS, not Section 1. Section 1 is "Our Services" which has a brief cooking disclaimer but the full disclaimer is in Section 18. **This cross-reference is misleading but not broken — Section 1 does contain a cooking disclaimer sentence.** |
| Physical address consistency | PASS (where present) | ToS and DMCA both use "339 Market St, Saddle Brook, NJ 07663." Privacy Policy omits it entirely. |

---

## 3. Competitor Comparison

> **Note:** Direct web scraping of competitor legal pages was not performed in this audit. The comparison below is based on standard industry practices for recipe/meal-planning apps and known regulatory requirements.

| Clause / Feature | MealSwipe | Industry Standard (Yummly, Mealime, Paprika, Whisk) | Assessment |
|-----------------|-----------|------------------------------------------------------|------------|
| Cooking safety disclaimer | Exhaustive, cites case law (Winter v. G.P. Putnam's Sons), USDA temperatures, express assumption of risk | Most competitors have minimal or no cooking disclaimers | **MealSwipe is significantly stronger** |
| Section 230 safe harbor | Explicitly invoked with both 230(c)(1) and 230(c)(2) | Rarely explicitly stated in recipe app ToS | **MealSwipe is stronger** |
| DMCA policy | Standalone page, full 512 compliance, designated agent, 3-strike policy | Most have basic DMCA section within ToS only | **MealSwipe is stronger** |
| Community guidelines | 17 rules, food safety rules, NCMEC commitment, tiered enforcement, appeals | Mealime/Paprika lack community features; Yummly/Whisk have basic guidelines | **MealSwipe is stronger** |
| CCPA/CPRA compliance | Full categories table, all rights listed, multi-state coverage | Varies — major apps (Yummly/Samsung) are comprehensive; smaller apps often lack detail | **MealSwipe is comparable to large competitors** |
| GDPR compliance | Legal bases, UK section, ICO reference, automated decision-making | Large competitors have full GDPR sections; smaller apps often omit | **MealSwipe is good but missing EU rep (Art 27) and breach notification** |
| Arbitration 30-day opt-out | Present | Standard in well-drafted consumer ToS | **MealSwipe is at parity** |
| Small claims exception | Missing | Most enforceable arbitration clauses include this | **MealSwipe gap** |
| Authorized agent (CCPA) | Missing | Major competitors include this | **MealSwipe gap** |
| Allergen warnings | Extensive (in ToS, Community Guidelines, and Privacy Policy) | Most recipe apps have minimal allergen disclaimers | **MealSwipe is significantly stronger** |
| Subscription transparency (ROSCA) | Explicitly cites ROSCA, NJ auto-renewal laws | Most apps rely on Apple's disclosure only | **MealSwipe is stronger** |
| NJ consumer protection preservation | Explicitly preserves NJ CFA and TCCWNA rights | Rarely seen | **MealSwipe is notably stronger** |
| Data retention table | Specific periods for each category | Mixed — some competitors have vague retention language | **MealSwipe is stronger** |
| Recipe copyright nuance | Addressed in Community Guidelines (ingredients not copyrightable, instructions may be) | Rarely addressed | **MealSwipe is stronger** |

---

## 4. Critical Issues (Must Fix Before App Store Submission)

### CRITICAL-1: EU Representative (Art 27 GDPR)
**Document:** Privacy Policy
**Issue:** No EU representative designated. If MealSwipe is available to EU users (which it is, via the App Store), and the company is not established in the EU, Art 27 requires designation of an EU representative unless narrow exemptions apply.
**Fix:** Either (a) appoint an EU representative service (several companies offer this for ~$100-200/year, e.g., DataRep, EDPO) and add their details to the Privacy Policy, OR (b) add a paragraph explaining why the exemption under Art 27(2) applies (occasional processing, no large-scale special categories, low risk) — though this is a harder argument for a community app with ongoing processing.
**Risk if not fixed:** GDPR fine (up to 10M EUR / 2% turnover), and app could be challenged by EU DPAs.

### CRITICAL-2: DMCA Designated Agent Phone Number
**Document:** DMCA Policy
**Issue:** No phone number listed for the designated agent. The Copyright Office form and 512(c)(2) require a phone number.
**Fix:** Add a phone number to the designated agent block in Section 1.
**Risk if not fixed:** The designated agent registration with the Copyright Office may be invalid or incomplete, which could undermine the DMCA safe harbor.

### CRITICAL-3: Unsplash and TheMealDB Missing from Privacy Policy
**Documents:** Privacy Policy (missing), Terms of Service (present)
**Issue:** ToS Section 2 identifies Unsplash and TheMealDB as image sources, but the Privacy Policy Section 4 does not list them as third-party service providers. If the app makes API calls to these services, user data (IP address, request headers) may flow to them.
**Fix:** Add Unsplash and TheMealDB to the third-party service providers list in Privacy Policy Section 4, with links to their privacy policies and a description of what data is shared (e.g., "recipe name search query; no personal information is intentionally transmitted").
**Risk if not fixed:** GDPR Art 13(1)(e) and CCPA disclosure requirements not fully met.

---

## 5. Recommended Improvements (Nice-to-Have)

### REC-1: CCPA Authorized Agent Process
**Document:** Privacy Policy Section 13
**Issue:** No mention of authorized agents.
**Fix:** Add: "You may designate an authorized agent to submit a request on your behalf. The authorized agent must provide written authorization signed by you, or a power of attorney. We may require you to verify your identity directly with us before we fulfill the agent's request."

### REC-2: GDPR Data Breach Notification Commitment
**Document:** Privacy Policy
**Issue:** No explicit Art 33/34 commitment for EU users.
**Fix:** Add a sentence in Section 14 (or a new subsection under "European Economic Area"): "In the event of a personal data breach that is likely to result in a risk to your rights and freedoms, we will notify the competent supervisory authority within 72 hours of becoming aware of the breach, and will notify you without undue delay where the breach is likely to result in a high risk to your rights and freedoms, as required by Articles 33 and 34 of the GDPR."

### REC-3: International Transfer Mechanism (SCCs)
**Document:** Privacy Policy Section 4 / Section 14
**Issue:** Transfer to US relies on consent (derogation). Supabase's DPA includes SCCs, but this isn't stated.
**Fix:** Add: "For transfers of personal data from the EU/EEA/UK to the United States, our service provider Supabase has executed Standard Contractual Clauses (SCCs) approved by the European Commission (Decision 2021/914). A copy of the relevant SCCs is available upon request."

### REC-4: Small Claims Court Exception in Arbitration
**Document:** Terms of Service Section 17
**Issue:** No carve-out for small claims court.
**Fix:** Add to the "Exceptions" subsection: "(d) any Dispute that qualifies for small claims court in Bergen County, New Jersey, or the county of your residence, so long as the Dispute remains in small claims court and proceeds on an individual (non-class, non-representative) basis."

### REC-5: Physical Address in Privacy Policy
**Document:** Privacy Policy Section 16
**Issue:** No physical address (present only in ToS and DMCA).
**Fix:** Add the business address (339 Market St, Saddle Brook, NJ 07663) to Section 16 contact information.

### REC-6: DPO Clarification
**Document:** Privacy Policy
**Issue:** No statement about whether a DPO has been appointed.
**Fix:** Add: "We have not appointed a Data Protection Officer (DPO) as our processing activities do not meet the thresholds requiring one under Art 37 of the GDPR. For all data protection inquiries, contact privacy@mealswiped.com."

### REC-7: Privacy Policy Footer Redundancy
**Document:** Privacy Policy
**Issue:** Footer reads "AXIS TECHNOLOGIES LLC (d/b/a MealSwipe) · d/b/a MealSwipe · All rights reserved" — "d/b/a MealSwipe" appears twice.
**Fix:** Change to "AXIS TECHNOLOGIES LLC · d/b/a MealSwipe · All rights reserved" (matching Community Guidelines and DMCA format).

### REC-8: Termination Data Handling Cross-Reference
**Document:** Terms of Service Section 14
**Issue:** No explicit statement about what happens to user data upon account termination.
**Fix:** Add: "Upon termination, your personal data will be handled in accordance with our Privacy Policy. You may request deletion of your data prior to termination by contacting privacy@mealswiped.com."

### REC-9: Privacy Policy Section 6 Cross-Reference
**Document:** Privacy Policy Section 6
**Issue:** References "Section 1 of the Terms of Service" for cooking-safety disclaimers. The full cooking disclaimer is in Section 18, not Section 1.
**Fix:** Change to "Section 18 of the Terms of Service" or "Sections 1 and 18 of the Terms of Service."

---

## 6. Overall Assessment

### Verdict: NEAR SHIP-READY — Fix 3 Critical Issues

**Strengths:**
- The cooking safety disclaimer (ToS Section 18) is exceptionally thorough — likely the strongest in the recipe app category. The Winter v. G.P. Putnam's Sons citation, express assumption of risk language, and detailed USDA temperature guidance are well above industry standard.
- The DMCA policy is a proper standalone document with full statutory compliance (minus the phone number).
- Community Guidelines are comprehensive with 17 rules, NCMEC commitment, tiered enforcement, and appeals.
- CCPA/CPRA coverage is excellent with the full categories table and multi-state enumeration.
- ROSCA compliance is explicitly cited — unusual and commendable.
- NJ consumer protection law carve-outs in the limitation of liability section show careful draftsmanship.
- Section 230 is explicitly invoked in both the ToS and DMCA policy.

**What's blocking App Store submission:**
1. **CRITICAL-1** (EU Representative) — Moderate risk. If Apple's review team doesn't check this, it won't block submission. But a GDPR regulator could challenge it post-launch. Fix before or immediately after launch.
2. **CRITICAL-2** (DMCA phone number) — Easy fix, 2 minutes. Do this now.
3. **CRITICAL-3** (Unsplash/TheMealDB in Privacy Policy) — Easy fix, 10 minutes. Do this now.

**Realistically, none of these 3 issues will cause Apple to reject the app.** Apple's App Store Review checks for (a) privacy policy link exists, (b) account deletion available, (c) subscription terms clear, and (d) ATT handled properly — all of which pass. The critical issues are regulatory compliance items that matter for legal defensibility, not App Store review gates.

**Bottom line:** These are very well-drafted legal documents that are well above average for an indie app. The 3 critical items and 9 recommendations are genuine improvements, but the documents are already in the top tier of what I see in the recipe app space. Fix CRITICAL-2 and CRITICAL-3 (easy, fast), plan CRITICAL-1 (needs an EU rep service), and you're ship-ready.
