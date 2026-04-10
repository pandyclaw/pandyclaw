# MealSwipe Legal Document — Feature Gap Analysis

**Date:** April 8, 2026  
**Auditor:** Build Agent (Claude)  
**Scope:** All features built in current development session vs. 4 legal documents  
**Documents reviewed:**
1. Privacy Policy (last updated April 6, 2026)
2. Terms of Service (last updated April 6, 2026)
3. Community Guidelines (last updated April 7, 2026)
4. DMCA Policy (last updated April 7, 2026)

---

## 1. Features Already Covered

| Feature | Covered By | Notes |
|---------|-----------|-------|
| Community posts (photos, captions, reactions) | Privacy Policy §1, §4; ToS §8, §9; Community Guidelines §1-2 | Well covered |
| Pexels recipe images | Privacy Policy §4 (service provider); ToS §2 (third-party photography) | Explicitly listed with privacy policy link |
| Unsplash recipe images | Privacy Policy §4; ToS §2 | Explicitly listed with privacy policy link |
| TheMealDB recipe images | Privacy Policy §4; ToS §2 | Explicitly listed with privacy policy link |
| MealSwipe Plus subscription ($4.99/mo) | Privacy Policy §1 (purchase records); ToS §5, §6 | Well covered with auto-renewal disclosures |
| Allergen filters (concept) | ToS §7 (prohibited: posting without allergen ID); ToS §18 (disclaimers); Community Guidelines §4 | The obligation to label allergens is covered; the 13-filter feature itself is new |
| Nutrition disclaimer | ToS §18 (cooking safety disclaimer); Privacy Policy §6 (no nutritional accuracy guarantee) | "estimates for guidance only" aligns with existing disclaimers |
| Content moderation (general) | ToS §12; Community Guidelines §§1-17, enforcement section | General moderation authority is well established |
| Dietary preferences stored locally | Privacy Policy §1 ("Information stored locally on your device") | Listed under local-only data |
| Cooking history (local) | Privacy Policy §1 ("Your cooking history" under local storage) | Listed |
| Grocery list (local) | Privacy Policy §1 ("Your grocery list" under local storage) | Listed |
| Meal plans (local) | Privacy Policy §1 ("Your meal plans" under local storage) | Listed |
| IP addresses (general) | Privacy Policy §1 ("Technical data — IP address...") | Mentioned as auto-collected |
| Report button / content reporting | ToS §12; Community Guidelines "Reporting content" section | Well covered |

---

## 2. Features That NEED Legal Updates

### PRIORITY 1 — Legally Required (data collection / third-party disclosure gaps)

#### GAP 1: Waitlist Email Collection via Resend
- **What's missing:** The Privacy Policy does not mention collecting email addresses at all (it says "We do not receive your name, email address" from Apple). The waitlist collects email addresses directly. Resend is not listed as a service provider.
- **Affected docs:** Privacy Policy (§1, §4, §8 retention table), Terms of Service (§1 services description)
- **Legal risk:** HIGH — CAN-SPAM Act requires disclosure of email practices; GDPR/UK GDPR require lawful basis and disclosure for email collection; CCPA requires listing categories of PI collected.

#### GAP 2: Resend as a Third-Party Service Provider
- **What's missing:** Resend is not listed among service providers in Privacy Policy §4. Email addresses are shared with Resend for delivery and audience management.
- **Affected docs:** Privacy Policy §4
- **Legal risk:** HIGH — GDPR Article 13 requires naming processors; CCPA requires disclosing service providers.

#### GAP 3: Referral Tracking Data
- **What's missing:** Referral codes, referral relationships (who referred whom), and referral counts are not mentioned anywhere. This is personal data that creates a social graph.
- **Affected docs:** Privacy Policy §1, §2, §4, §8; Terms of Service §6 (subscription section — referral rewards affect billing)
- **Legal risk:** HIGH — This is new PI collection that creates linkable user records.

#### GAP 4: IP Address Collection for Rate Limiting (Waitlist Specific)
- **What's missing:** While IP addresses are mentioned generally in Privacy Policy §1, the specific use of IP addresses for rate limiting on the waitlist API (20/hr/IP) is not disclosed. The waitlist is a web endpoint, not the mobile app — the Privacy Policy frames everything as mobile-only.
- **Affected docs:** Privacy Policy §1, §5 (cookies section says "MealSwipe is a mobile application" — now there's a website too)
- **Legal risk:** MEDIUM — The website/waitlist changes the scope of the privacy policy.

#### GAP 5: Post Status Tracking in Supabase (published/flagged/hidden)
- **What's missing:** The moderation system now tracks post status states server-side. Flagged posts go into a `flagged_posts_review` admin view. This is moderation metadata stored about users.
- **Affected docs:** Privacy Policy §1, §8 (retention); ToS §12 (content moderation — should mention automated flagging)
- **Legal risk:** MEDIUM — GDPR requires transparency about automated processing; users should know posts can be auto-flagged.

#### GAP 6: MealSwipe Pro Tier ($9.99/mo)
- **What's missing:** The ToS §6 only references "MealSwipe Plus." If Pro is a separate tier, it needs its own pricing disclosure and subscription terms, or the section needs to be generalized to cover all tiers.
- **Affected docs:** Terms of Service §6
- **Legal risk:** MEDIUM — FTC ROSCA and NJ auto-renewal laws require clear disclosure of all subscription tiers.

### PRIORITY 2 — Strongly Recommended (moderation / safety transparency)

#### GAP 7: Automated Spam Detection and User Restriction System
- **What's missing:** The spam detection system auto-flags posts and restricts users with escalating timeouts (24h/7d/30d). This is automated decision-making that affects user access. Neither the ToS nor Community Guidelines describe automated enforcement or restriction durations.
- **Affected docs:** Community Guidelines (enforcement section); ToS §12; Privacy Policy §2 (automated decision-making — currently says "We do not use... automated decision-making")
- **Legal risk:** MEDIUM-HIGH — The Privacy Policy explicitly states no automated decision-making. The spam system contradicts this. GDPR Article 22 gives users the right not to be subject to decisions based solely on automated processing.

#### GAP 8: Content Filter on Ingredient Names
- **What's missing:** Custom recipe ingredient names are now filtered through a content filter. This is automated content moderation not described in the guidelines.
- **Affected docs:** Community Guidelines; ToS §12
- **Legal risk:** LOW-MEDIUM — Good to disclose for transparency.

#### GAP 9: Referral Rewards (Free Plus/Pro Time)
- **What's missing:** Referral rewards that grant free subscription time are not in ToS §6. There are no terms governing how referral credits work, expire, or can be revoked.
- **Affected docs:** Terms of Service §6
- **Legal risk:** MEDIUM — FTC endorsement guidelines; state referral/incentive regulations.

#### GAP 10: Allergen Incomplete Warning
- **What's missing:** The app now shows a warning when some ingredients didn't resolve against the canonical list. This is a good-faith safety feature but should be referenced in disclaimers to make clear it's not comprehensive.
- **Affected docs:** Terms of Service §18
- **Legal risk:** LOW — Already partially covered by existing disclaimers but explicit mention strengthens defense.

### PRIORITY 3 — Nice-to-Have (completeness / future-proofing)

#### GAP 11: Marketing Website Third-Party Services (ESRI/ArcGIS, CartoDB, MapLibre, Vercel, Cloudflare)
- **What's missing:** The marketing website uses map tiles (ESRI, CartoDB), MapLibre GL, and is hosted on Vercel behind Cloudflare. None of these are disclosed. The Privacy Policy is framed as mobile-app-only.
- **Affected docs:** Privacy Policy §4, §5
- **Legal risk:** LOW-MEDIUM — If the website sets cookies or collects analytics, this needs disclosure. Cloudflare sets cookies.

#### GAP 12: Pantry Data (1,541 Canonical Ingredients)
- **What's missing:** While local storage is mentioned generically, "pantry data" is not in the list of locally stored items in Privacy Policy §1.
- **Affected docs:** Privacy Policy §1 (local storage list)
- **Legal risk:** LOW — It's local-only, but completeness is good.

#### GAP 13: Seed Interactions (Reactions/Replies/Reposts on Seed Content)
- **What's missing:** Seed community content interactions stored in UserDefaults are not mentioned. These are local-only.
- **Affected docs:** Privacy Policy §1 (local storage list)
- **Legal risk:** LOW — Local-only data.

#### GAP 14: Meal Prep Modes
- **What's missing:** User's preferred prep mode stored locally is not in the local storage list.
- **Affected docs:** Privacy Policy §1
- **Legal risk:** LOW — Local-only.

#### GAP 15: "Wrong Photo" Reports
- **What's missing:** Recipe IDs stored in UserDefaults for wrong-photo reports are not mentioned.
- **Affected docs:** Privacy Policy §1
- **Legal risk:** LOW — Local-only.

#### GAP 16: Cuisine Badges (Planned)
- **What's missing:** Achievement system not yet built but planned. Cook history for badges would be local.
- **Affected docs:** None needed until implemented; ToS §1 could mention gamification features.
- **Legal risk:** NONE currently — address when built.

#### GAP 17: Honeypot Anti-Spam Field
- **What's missing:** Hidden form field on waitlist for bot detection. Not disclosed.
- **Affected docs:** Privacy Policy §5 (tracking technologies)
- **Legal risk:** LOW — Honeypots don't collect real user data, but completeness is good.

#### GAP 18: Text Length Limits and Rate Limiting (In-App)
- **What's missing:** Caption 500 chars, reply 300 chars, pantry 50 chars limits, 30s post cooldown.
- **Affected docs:** None required — these are UX constraints, not legal issues.
- **Legal risk:** NONE.

---

## 3. Exact Text to Add

### FOR PRIVACY POLICY

#### Addition A: Waitlist and Email Collection (add to §1 after "Support communications" bullet)

```html
<li><strong>Waitlist and email communications</strong> — if you join the MealSwipe waitlist via our website (mealswiped.com), we collect your <strong>email address</strong> and the <strong>IP address</strong> from which the signup request originates. Your email address is stored with our email service provider, Resend, in a dedicated audience list. We use your email address to (a) confirm your waitlist position, (b) notify you when access becomes available, and (c) send you referral-related notifications if you participate in our referral program. Your IP address is used solely for rate limiting (to prevent abuse) and is not stored beyond the server request lifecycle. You may unsubscribe from waitlist emails at any time using the unsubscribe link in every email we send.</li>
```

#### Addition B: Referral Data (add to §1 after the new waitlist bullet)

```html
<li><strong>Referral information</strong> — if you participate in the MealSwipe referral program, we collect and store your <strong>unique referral code</strong>, the <strong>referral codes of users who referred you</strong> (or whom you referred), and your <strong>referral count</strong> (how many users signed up using your code). This information is used to determine eligibility for referral rewards such as complimentary subscription time. Referral data is associated with your email address and, once you create an account, your user profile.</li>
```

#### Addition C: Local Storage Update (add to §1 local storage list)

```html
<li>Your pantry inventory (ingredient selections)</li>
<li>Your preferred meal prep mode</li>
<li>Your interactions with seed community content (reactions, replies)</li>
<li>Recipe IDs you have reported as having incorrect photos</li>
```

#### Addition D: Resend as Service Provider (add to §4 service provider list, after Supabase)

```html
<li><strong>Resend Inc.</strong> — email delivery and audience management for our waitlist and referral notifications. Resend processes the email addresses of waitlist subscribers on our behalf. <a href="https://resend.com/legal/privacy-policy" target="_blank">Resend Privacy Policy</a></li>
```

#### Addition E: Website Services (add to §4 service provider list)

```html
<li><strong>Vercel Inc.</strong> — hosting for our marketing website (mealswiped.com). Vercel may collect standard web server logs including IP addresses and request metadata. <a href="https://vercel.com/legal/privacy-policy" target="_blank">Vercel Privacy Policy</a></li>
<li><strong>Cloudflare Inc.</strong> — DNS, CDN, and DDoS protection for our website. Cloudflare may process IP addresses and set performance cookies. <a href="https://www.cloudflare.com/privacypolicy/" target="_blank">Cloudflare Privacy Policy</a></li>
```

#### Addition F: Marketing Website Map Services (add to §4 service provider list)

```html
<li><strong>ESRI / ArcGIS</strong> — satellite map tile imagery displayed on our marketing website. No personal information is shared; tiles are fetched by the visitor's browser directly from ESRI's servers.</li>
<li><strong>CARTO (CartoDB)</strong> — map label tile imagery displayed on our marketing website. No personal information is shared; tiles are fetched by the visitor's browser directly from CARTO's servers.</li>
```

#### Addition G: Retention for Waitlist/Referral Data (add row to §8 retention table)

```html
<tr>
  <td>Waitlist email address and referral data</td>
  <td>Until you unsubscribe from the waitlist or request deletion. If you convert to an active user, referral data is retained for the duration of your account for reward eligibility tracking.</td>
</tr>
```

#### Addition H: Fix Automated Decision-Making Statement (modify existing text in §4)

**Current text (in §4):**
> We do not use your personal information for any automated decision-making, including profiling, that produces legal effects concerning you or similarly significantly affects you

**Replace with:**

```html
<p>
  <strong>Automated decision-making.</strong> We do not use your personal information for automated decision-making
  that produces legal effects concerning you or similarly significantly affects you within the meaning of Article 22
  of the EU General Data Protection Regulation (GDPR) or analogous provisions of state law. However, we do employ
  <strong>automated content moderation</strong> tools that may automatically flag or temporarily restrict posts that
  our systems identify as potential spam or policy violations. These automated actions are subject to human review,
  and you may appeal any automated moderation decision by contacting
  <a href="mailto:report@mealswiped.com">report@mealswiped.com</a>. Automated moderation does not constitute
  "solely automated" decision-making under GDPR Article 22 because all flagged content is reviewed by a human
  moderator before permanent action is taken.
</p>
```

#### Addition I: Website Scope (add to the introductory "when you use our services" list)

```html
<li>Visit our marketing website at mealswiped.com, including joining the waitlist or using a referral link</li>
```

#### Addition J: CCPA Table Update (modify §13 table)

In the identifiers row (Category A), update:
```
Device ID, anonymous user ID, email address (waitlist), referral code
```

---

### FOR TERMS OF SERVICE

#### Addition K: Expand Subscription Section for Pro Tier (modify ToS §6 heading and first paragraph)

**Current heading:** `Subscriptions (MealSwipe Plus)`

**Replace with:**

```html
<h2 id="sec6">6. Subscriptions (MealSwipe Plus and MealSwipe Pro)</h2>

<h3>Subscription Tiers</h3>
<p>
  The Services offer the following paid subscription tiers, each processed exclusively through the Apple App Store:
</p>
<ul>
  <li><strong>MealSwipe Plus</strong> — USD $4.99 per month (or the then-current price displayed on the App Store).</li>
  <li><strong>MealSwipe Pro</strong> — USD $9.99 per month (or the then-current price displayed on the App Store).</li>
</ul>
<p>
  All subscription terms in this Section 6 — including auto-renewal disclosures, cancellation procedures, fee changes,
  and free trials — apply equally to all subscription tiers unless otherwise specified.
</p>
```

#### Addition L: Referral Program Terms (add new subsection to ToS §6, after "Free trials")

```html
<h3>Referral Program</h3>
<p>
  We may offer a referral program that allows you to earn complimentary subscription time by referring new users to
  MealSwipe. If a referral program is active, the following terms apply:
</p>
<ul>
  <li>Referral rewards are granted at our sole discretion and may be modified, suspended, or terminated at any time
  without notice.</li>
  <li>You may not create multiple accounts, use fake email addresses, or employ any other fraudulent means to earn
  referral rewards. Any referral rewards obtained through fraud will be revoked and your account may be terminated.</li>
  <li>Referral rewards are non-transferable and have no cash value. They cannot be exchanged for money or applied to
  any account other than your own.</li>
  <li>Complimentary subscription time earned through referrals begins when credited to your account and expires at the
  end of the credited period. If you have an active paid subscription, referral time will be applied after your current
  billing period ends.</li>
  <li>We reserve the right to set and change the reward amounts (e.g., days of free Plus or Pro access per referral),
  the maximum number of referrals that earn rewards, and any other program parameters.</li>
  <li>The referral program is governed by the Federal Trade Commission's guidelines on endorsements and testimonials
  (16 C.F.R. Part 255). You must not make false or misleading claims about MealSwipe when sharing your referral code.</li>
</ul>
```

#### Addition M: Automated Moderation Disclosure (add to ToS §12, after the existing "Reporting Objectionable Content" subsection)

```html
<h3>Automated Content Moderation</h3>
<p>
  In addition to human review of reported content, we employ automated systems to detect and act on potential violations
  of these Legal Terms and our Community Guidelines. These automated systems may:
</p>
<ul>
  <li>Automatically flag posts that match patterns associated with spam, promotional content, or policy violations;</li>
  <li>Temporarily restrict a user's ability to post if the system detects a pattern of policy-violating behavior;</li>
  <li>Filter ingredient names and other user-submitted text for prohibited content.</li>
</ul>
<p>
  Automated restrictions are temporary and escalating: a first restriction may last 24 hours, a second restriction
  within a defined period may last 7 days, and subsequent restrictions may last 30 days. All automated flags and
  restrictions are subject to human review. If you believe an automated action was taken in error, you may appeal by
  emailing <a href="mailto:report@mealswiped.com">report@mealswiped.com</a> with the subject line "Appeal."
</p>
```

#### Addition N: Allergen Filter Disclaimer (add to ToS §18, after the existing allergen bullet)

```html
<li><strong>MealSwipe's allergen filter feature is an assistive tool, not a guarantee.</strong> The allergen filters
analyze recipe ingredients against a canonical database of approximately 1,500 ingredients. Some ingredients may not
resolve against this database, in which case a warning is displayed. The filters do not account for cross-contamination,
unlisted sub-ingredients, manufacturer formulation changes, or allergens introduced through ingredient substitutions.
<strong>You must independently verify all ingredients against your specific allergies and dietary restrictions.</strong>
Never rely solely on MealSwipe's allergen filters to determine whether a food is safe for you to consume.</li>
```

#### Addition O: Services Description Update (modify ToS §1, second paragraph)

**Add to the end of the existing services list:**

```html
<p>
  The Services also include a marketing website at mealswiped.com, which may offer a waitlist, referral program,
  and informational content about MealSwipe. These Legal Terms apply to your use of the website in addition to
  the mobile application.
</p>
```

---

### FOR COMMUNITY GUIDELINES

#### Addition P: Automated Moderation Transparency (add new section before "What happens if you break the rules")

```html
<h2>Automated moderation</h2>

<p>
  To keep the community safe at scale, we use automated systems alongside human moderators. Our automated tools may:
</p>

<ul>
  <li>Flag posts that match patterns associated with spam, promotional content, or repetitive behavior</li>
  <li>Filter ingredient names in custom recipes for inappropriate content</li>
  <li>Temporarily restrict posting privileges if our systems detect a pattern of rule violations</li>
</ul>

<p>
  Automated restrictions are temporary (typically 24 hours for a first occurrence). Every automated flag is reviewed
  by a human moderator. If your post was flagged or your posting was restricted by mistake, email
  <a href="mailto:report@mealswiped.com">report@mealswiped.com</a> with the subject line "Appeal" and we will review
  it within 24 hours.
</p>
```

#### Addition Q: Referral Abuse Rule (add to "Play fair" section, after rule 14)

```html
<div class="rule">
  <strong>15. Don't game the referral program.</strong> If MealSwipe offers a referral program, don't create fake
  accounts, use disposable email addresses, or misrepresent MealSwipe to earn referral rewards. Fraudulent referral
  activity may result in revocation of rewards and suspension of your account.
</div>
```

*Note: This would require renumbering rules 15-17 to 16-18.*

---

### FOR DMCA POLICY

No changes required. The DMCA policy is narrowly scoped to copyright takedowns and counter-notifications. None of the new features affect its scope. The existing coverage of repeat infringers, Section 230 safe harbor, and designated agent information remains complete and accurate.

---

## 4. Priority Summary

| Priority | Gap | Risk Level | Action |
|----------|-----|-----------|--------|
| **P1 — Do before launch** | GAP 1: Waitlist email collection | HIGH | Add to Privacy Policy §1, §4, §8 |
| **P1 — Do before launch** | GAP 2: Resend as service provider | HIGH | Add to Privacy Policy §4 |
| **P1 — Do before launch** | GAP 3: Referral tracking data | HIGH | Add to Privacy Policy §1, §2, §4, §8 |
| **P1 — Do before launch** | GAP 7: Fix automated decision-making statement | HIGH | Modify Privacy Policy §4 (contradicts current statement) |
| **P1 — Do before launch** | GAP 6: MealSwipe Pro tier in ToS | MEDIUM | Update ToS §6 |
| **P1 — Do before launch** | GAP 9: Referral reward terms | MEDIUM | Add to ToS §6 |
| **P2 — Before wide release** | GAP 4: Website scope in Privacy Policy | MEDIUM | Add website to PP scope |
| **P2 — Before wide release** | GAP 5: Post status tracking disclosure | MEDIUM | Covered by automated moderation additions |
| **P2 — Before wide release** | GAP 8: Content filter on ingredients | LOW-MEDIUM | Add to Community Guidelines + ToS §12 |
| **P2 — Before wide release** | GAP 10: Allergen filter disclaimer | LOW | Strengthen ToS §18 |
| **P2 — Before wide release** | GAP 11: Website third-party services | LOW-MEDIUM | Add Vercel, Cloudflare, map services to PP §4 |
| **P3 — Completeness** | GAP 12: Pantry data in local list | LOW | Add to PP §1 local storage |
| **P3 — Completeness** | GAP 13-15: Other local storage items | LOW | Add to PP §1 local storage |
| **P3 — Completeness** | GAP 16: Cuisine badges | NONE | Address when built |
| **P3 — Completeness** | GAP 17: Honeypot field | LOW | Optional mention in PP §5 |
| **P3 — Completeness** | GAP 18: Text/rate limits | NONE | No legal doc needed |

---

## Key Findings

1. **The biggest legal exposure is the waitlist/email collection + Resend.** The current Privacy Policy explicitly says "We do not receive your name, email address" — collecting emails via the waitlist directly contradicts this. This must be fixed before the waitlist goes live or immediately if it's already live.

2. **The automated decision-making statement is now false.** The Privacy Policy says "We do not use your personal information for any automated decision-making." The spam detection system with auto-flagging and auto-restriction contradicts this. Under GDPR Article 22, this is a compliance gap.

3. **The Privacy Policy is scoped to a mobile app only.** Multiple statements assume mobile-only (e.g., "MealSwipe is a mobile application and does not use browser cookies"). The marketing website with waitlist, Cloudflare, and map services changes this scope.

4. **Referral program has zero legal coverage.** No terms for how rewards work, can be revoked, or prohibitions on fraud. The FTC requires clear terms for referral incentive programs.

5. **MealSwipe Pro ($9.99/mo) is not in the ToS.** Only "MealSwipe Plus" is referenced. ROSCA and NJ auto-renewal law require clear disclosure of all subscription tiers and pricing.

6. **The DMCA Policy and Community Guidelines are in good shape.** Only minor additions needed for automated moderation transparency and referral abuse prevention.
