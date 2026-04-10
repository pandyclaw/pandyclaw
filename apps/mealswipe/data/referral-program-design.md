# MealSwipe Referral Program Design

**Prepared:** April 8, 2026
**Status:** Pre-launch design document
**Key assumption:** Zero variable costs per user (free Vercel hosting, free Supabase tier). Giving away Plus/Pro status costs nothing.

---

## 1. Market Research Findings

### 1.1 What Works: Landmark Referral Programs

**Dropbox (2008-2010) — The Gold Standard**
- Grew from 100K to 4M users in 15 months (3,900% growth)
- Mechanism: Double-sided reward (500MB free storage for both referrer and referee, up to 16GB)
- Viral coefficient: K = 0.66-0.83 (each user brought ~0.7 additional users)
- 35% of daily signups came from referrals
- Referred users had 18% higher retention and spent 25% more than paid-acquired users
- Key insight: The reward (storage) made the product itself better, not just a random bonus
- Sources: GrowSurf, Stratrix, ReferralRock

**Robinhood (2013-2014) — Pre-Launch Waitlist King**
- 10,000 signups in 24 hours, 50,000 in first week, 1 million by launch
- Mechanism: Referral-powered waitlist. Refer friends = move up in line for early access
- Each user brought an average of 3 additional signups
- Gamified with real-time position tracking ("You are #47,291")
- Zero ad spend. Entirely organic/referral growth
- Key insight: FOMO + position visibility + competitive motivation drove viral loops
- Sources: QueueForm, Prefinery, Viral Loops, Waitlister

**Harry's (2013) — Pre-Launch Tiered Milestones**
- 100,000 emails in one week, 77% from referrals
- Two-page microsite: splash page (email signup) then referral page (share + track)
- Milestone tiers: 5 referrals = free shave cream, 10 = free razor, 25 = premium razor, 50 = year of free shaving
- Over 200 people hit the 50-referral tier
- Pre-written share messages for email and social; tagline: "Shaving is evolving. Don't leave your friends behind."
- Key insight: Escalating but attainable tiers. They originally considered a 1,000-referral tier and scrapped it because it would discourage participation.
- Sources: Tim Ferriss blog, ReferralRock, Waitlister

**Morning Brew — Milestone Gamification at Scale**
- Grew from 100K to 2.5M subscribers; referrals contributed 30% of all growth
- Tier structure: 3 referrals = stickers, 10 = t-shirt, 25 = hoodie, 50 = exclusive events
- Leaderboard-style presentation drove 50-60% increase in monthly referral volume
- Key insight: Tiers tell a story of progression. Each level = a status symbol.
- Sources: GrowSurf, Waitlister

**Superhuman — Exclusivity as Growth Engine**
- 180,000+ person waitlist (peaked at 450,000) while charging $30/month
- Invite-only system with high-touch 1:1 onboarding for every user
- Referral priority: users could bump friends up the waitlist
- "Whale" referrers garnered 300+ referrals each through social media
- Key insight: Artificial scarcity + quality curation = intense demand. People want what they cannot easily have.
- Sources: How They Grow, First Round Review, Waitlister

**Duolingo — What Did NOT Work**
- Tried an Uber-style referral program offering a free month of Super Duolingo
- Failed because their best/most active users already had the premium subscription, so the reward excluded the exact people they needed as referrers
- Key lesson for MealSwipe: Make sure your reward is valuable to power users, not just free-tier users. Since MealSwipe's power users would already have Pro, the reward must be something ELSE or the referral unlock must stack (e.g., lifetime extension, exclusive content).
- Sources: Lenny's Newsletter (Jorge Mazal, former VP Product at Duolingo)

### 1.2 Recipe App Landscape

- Yummly integrated Google App Invites for referral tracking and attribution (Google Analytics integration)
- Mealime (4.5M+ downloads, 4.8 stars) grew primarily through word-of-mouth; no aggressive referral program but strong community engagement
- Recipe app market projected at $6.7B in 2026, growing at 9.6% CAGR
- No recipe app has deployed a Harry's/Robinhood-style pre-launch referral waitlist. This is an open lane.
- Sources: AppSamurai (Yummly case study), Econ Market Research, Straits Research

### 1.3 2025-2026 Benchmarks

| Metric | Value | Source |
|---|---|---|
| Mobile referral share-to-install conversion | 12-20% | Branch |
| Referred user Day-30 retention vs paid | +37% higher | AppsFlyer |
| Referred users first-week engagement | +25% more actions | Mixpanel |
| Median referral conversion (ecommerce) | 3-5% | ReferralCandy Q1 2026 |
| Top-quartile referral conversion | 8%+ | ReferralCandy Q1 2026 |
| Food & Beverage referral conversion | 4.8% median, 9.1% top quartile | ReferralCandy Q1 2026 |
| Referral program ROI | 3-6x marketing spend | Adjust 2025 |
| Referral CPA vs paid iOS install | $0.50-1.50 vs $3.50-5.00+ | AppsFlyer |
| Leaderboards increase referral activity | 62% of consumers report more referrals | Waitlister |
| One-tap sharing increases participation | +60% higher | Branch |
| Messaging apps share channel dominance | 45% of all referral shares | AppsFlyer |

---

## 2. Recommended Referral Program Design

### 2.1 Core Philosophy

MealSwipe has a unique structural advantage: **zero marginal cost per user**. Every other referral program in history has had to carefully balance reward value against cost. MealSwipe can give away its entire premium tier for free because hosting and infrastructure cost nothing at this scale.

This means:
1. **Be generous.** Over-reward rather than under-reward. The only "cost" is potential lost subscription revenue from users who would have paid, but pre-launch users are the least likely to convert to paid anyway -- they are early adopters who will drive word-of-mouth.
2. **Double-sided always.** Both referrer and referee get something. Dropbox proved this is non-negotiable.
3. **Reward what matters.** Following the Dropbox principle: the reward should make the product better, not be a random bonus. Unlocking Pro features = more swipes, more saved recipes, meal prep, grocery lists. This directly enhances the experience.

### 2.2 Program Name

**"Share the Swipe"**

Simple, on-brand, action-oriented. The swipe is MealSwipe's core interaction. Alternatives: "Swipe It Forward" (more altruistic feel), "The Kitchen Club" (community feel).

---

## 3. Pre-Launch Implementation (Waitlist Phase -- NOW)

### 3.1 Waitlist Referral Mechanics

**How it works:**
1. User visits mealswiped.com and enters their email
2. Confirmation page shows their waitlist position and a unique referral link
3. Each successful referral (verified email signup) moves them up in line
4. Milestone rewards unlock at specific referral counts
5. Weekly position update emails maintain engagement

**Waitlist position formula:**
- Base position = signup order (first in = position 1)
- Each referral moves referrer up 5 positions
- This creates a dynamic leaderboard where active referrers can leapfrog earlier signups

### 3.2 Pre-Launch Milestone Tiers

| Referrals | Reward | Psychology |
|---|---|---|
| **1** | Early access (first wave at launch) | Low friction entry. Gets people started. |
| **3** | MealSwipe Plus for 3 months at launch | Achievable for anyone with close friends/family. "Plus" removes swipe limits and save caps. |
| **5** | MealSwipe Pro for 6 months at launch | Requires effort but not heroic. Pro adds meal prep, smart grocery lists, pantry features. |
| **10** | MealSwipe Pro for 1 year + "Founding Chef" badge (permanent) | Status symbol. Badge visible on community profile forever. |
| **25** | Lifetime MealSwipe Pro + "Founding Chef" badge + name in app credits | The aspirational tier. Only the most passionate will reach this. Costs nothing to fulfill. |

**Why these thresholds:**
- Harry's data shows the first tier must be easy (they used 5; we use 1 because app signups have lower friction than razor purchases)
- The jump from 1 to 3 to 5 follows Harry's proven "not discouragingly difficult" progression
- 10 and 25 are stretch goals. Harry's saw 200+ people hit their 50-referral tier, so 25 is realistic for a percentage of engaged users
- No tier above 25. Harry's explicitly warned against setting aspirational tiers too high (they scrapped a 1,000-referral tier because it discouraged participation)

### 3.3 Pre-Launch Share Mechanism

**From confirmation page (immediately after signup):**
- Prominent referral link with one-tap copy button
- Pre-written share messages for:
  - **iMessage/SMS:** "I just signed up for MealSwipe -- it's like Uber Eats but for cooking at home. Swipe through recipes based on your mood. Join the waitlist: [link]"
  - **Email:** Subject: "This app is going to change how we cook" / Body: brief description + link
  - **Instagram/TikTok:** "Join the waitlist for MealSwipe [link] -- swipe-based recipe app launching soon"
  - **Copy link:** For pasting anywhere
- Visual sharing card (OG image) that previews well on iMessage, WhatsApp, social media
- Real-time referral counter showing "You've referred X friends. Y more for [next reward]."

**From confirmation email:**
- Referral link prominently placed below the "You're on the list!" message
- Visual progress bar showing current tier and next milestone
- Direct deep links to share via iMessage, email, Twitter/X

### 3.4 Pre-Launch Technical Implementation

**Unique referral codes:**
- Format: `mealswiped.com/join/XXXXXX` (6-character alphanumeric, case-insensitive)
- Generated at signup, stored in Supabase `waitlist` table
- Alternative: username-based codes if usernames are collected (`mealswiped.com/join/sarah`)

**Supabase schema additions:**
```sql
-- Waitlist table
CREATE TABLE waitlist (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  email TEXT UNIQUE NOT NULL,
  referral_code TEXT UNIQUE NOT NULL,
  referred_by UUID REFERENCES waitlist(id),
  referral_count INTEGER DEFAULT 0,
  position INTEGER NOT NULL,
  signup_at TIMESTAMPTZ DEFAULT now(),
  email_verified BOOLEAN DEFAULT false,
  ip_address INET,
  tier_reached TEXT DEFAULT 'none'
);

-- Index for referral lookups
CREATE INDEX idx_waitlist_referral_code ON waitlist(referral_code);
CREATE INDEX idx_waitlist_referred_by ON waitlist(referred_by);
```

**Vercel API routes (in web-deploy/api/):**
- `POST /api/waitlist/join` — email signup with optional referral code
- `GET /api/waitlist/status?code=XXXXXX` — returns position, referral count, current tier
- `GET /api/waitlist/leaderboard` — top 10 referrers (optional, for social proof)

---

## 4. Post-Launch Implementation (In-App)

### 4.1 In-App Referral Screen

**Location in app:**
- Primary: Dedicated "Share the Swipe" section in Settings (below account, above legal)
- Secondary: Floating prompt after moments of delight (completing a recipe, saving 10th recipe, first meal prep plan)
- Tertiary: Profile/account screen shows referral stats and badge

**Share the Swipe screen design:**
```
[Crown/Gift icon]
Share the Swipe

You've referred [X] friends
[===========-----] 3 more to unlock Pro!

[Your referral link]
mealswiped.com/join/sarah
[Copy] [Share]

--- Milestones ---
[check] 1 friend  -> 1 month Plus (unlocked!)
[check] 3 friends -> 3 months Pro (unlocked!)
[ ] 5 friends     -> 6 months Pro
[ ] 10 friends    -> 1 year Pro + Chef badge
[ ] 25 friends    -> Lifetime Pro + Credits

--- Your Referral Activity ---
Sarah M. joined 2 days ago
Alex T. joined 1 week ago
```

### 4.2 Post-Launch Milestone Tiers

| Referrals | Referrer Gets | Referee Gets |
|---|---|---|
| **1** | 1 month MealSwipe Plus | 1 month MealSwipe Plus |
| **3** | 3 months MealSwipe Pro | 1 month Plus (same for each) |
| **5** | 6 months MealSwipe Pro | 1 month Plus |
| **10** | 1 year MealSwipe Pro + "Chef Ambassador" badge | 1 month Plus |
| **25** | Lifetime MealSwipe Pro + "Chef Ambassador" badge + app credits | 1 month Plus |

**Double-sided reward:** Every referee always gets 1 month of Plus. This is critical -- Dropbox's research showed that double-sided rewards dramatically increase conversion because the referrer doesn't feel like they're "selling" to their friend. They're genuinely giving them something.

**Why Plus for referee (not Pro):** The referee gets a taste of premium (unlimited swipes, unlimited saves) but not the full Pro experience. This creates a natural upgrade funnel: they try Plus, see the Pro features they cannot access, and either refer their own friends or subscribe.

### 4.3 Share Sheet Integration

Use iOS native `UIActivityViewController` / SwiftUI `ShareLink` with:
- Pre-populated message: "I've been cooking with MealSwipe and it's amazing. Get a free month of Plus when you join: [link]"
- Custom share image: recipe card screenshot or branded share card
- Support for: iMessage, WhatsApp, Telegram, Instagram DM, Email, Copy Link, AirDrop
- Deep link format: `mealswipe://referral/XXXXXX` with Universal Links fallback to App Store

### 4.4 Referral Trigger Points (When to Ask)

Based on Superhuman's playbook (referral prompts during moments of high engagement):

| Moment | Prompt |
|---|---|
| After completing first recipe in cooking mode | "Nice cooking! Know someone who'd love this? Share MealSwipe and you both get Plus free." |
| After saving 10th recipe | "Your cookbook is growing! Share with a friend?" (subtle, dismissible) |
| After creating first meal prep plan | "Meal prep is better with friends. Share the Swipe?" |
| Weekly digest email | Include referral link + progress bar |
| Settings screen | Persistent "Share the Swipe" section |
| After 7 consecutive days of use | "You're on a streak! Share the love?" |

**Do NOT prompt:**
- During onboarding (too early, no value demonstrated yet)
- During active cooking mode (disruptive)
- More than once per session (referral fatigue)
- If user has dismissed 3 times in a row (respect the no)

---

## 5. Email Sequence Integration

### 5.1 Pre-Launch Email Sequence

**Email 1: Welcome / Waitlist Confirmation (immediate)**
```
Subject: You're on the list! Position #[X]

Hey [name],

Welcome to the MealSwipe waitlist! You're #[position] in line.

Want to move up? Share your personal link and unlock rewards:

[REFERRAL LINK - big button]

1 friend = Early access (first wave)
3 friends = 3 months of MealSwipe Plus free
5 friends = 6 months of MealSwipe Pro free

[Share via iMessage] [Share via Email] [Copy Link]

Happy cooking (soon),
The MealSwipe Team
```

**Email 2: Position Update (weekly, every Tuesday)**
```
Subject: You moved up! Now #[X] on the waitlist

Your referral count: [X] friends joined
Next milestone: [Y] more friends to unlock [reward]

[Progress bar visual]

[REFERRAL LINK]
```

**Email 3: Milestone Celebration (triggered)**
```
Subject: You did it! [Reward] unlocked

[name], you referred [X] friends and just unlocked [reward]!

This will activate the moment MealSwipe launches. You'll get
[specific reward description].

But why stop here? [Y] more referrals and you'll unlock [next tier].

[REFERRAL LINK]
```

**Email 4: Nudge / Reminder (7 days after signup if 0 referrals)**
```
Subject: Your friends are signing up without you

[X] people joined the MealSwipe waitlist this week.
You're still at position #[Y].

Share your link to move up and unlock early access:

[REFERRAL LINK]
```

**Email 5: Pre-Launch Countdown (1 week before launch)**
```
Subject: MealSwipe launches in 7 days. Lock in your rewards.

Final chance to refer friends and unlock rewards before launch.
Your current status: [X] referrals, [tier] unlocked.

[REFERRAL LINK]
```

### 5.2 Post-Launch Email Sequence

**Email 1: Welcome + Referral Introduction (after account creation)**
```
Subject: Welcome to MealSwipe! Here's a gift for your friends.

You're in! Start swiping recipes now.

Share MealSwipe with a friend and you both get 1 month of
MealSwipe Plus (unlimited swipes + saves) free.

Your personal link: [LINK]
```

**Email 2: First Milestone Achieved (triggered)**
```
Subject: You referred your first friend! Plus activated.

[name] just joined MealSwipe through your link.
You've both been upgraded to MealSwipe Plus for 1 month!

Refer 2 more friends to unlock 3 months of Pro.

[REFERRAL LINK]
```

**Email 3: Tier Upgrade (triggered at each milestone)**
```
Subject: [X] friends and counting! [Reward] is yours.

Your MealSwipe Pro has been extended to [duration].

You're [Y] referrals away from [next milestone].
[Progress bar]

[REFERRAL LINK]
```

**Email 4: Expiration Reminder (7 days before gifted Pro/Plus expires)**
```
Subject: Your MealSwipe [tier] expires in 7 days

Your referral reward ([tier] access) expires on [date].

Want to keep it going? Refer [X] more friends to extend
your [tier] access, or subscribe to keep all your features.

[REFERRAL LINK]  |  [SUBSCRIBE]
```

This last email is the monetization bridge: users who experienced Pro through referrals and don't want to lose access are the highest-converting subscription prospects.

---

## 6. Anti-Gaming Measures

### 6.1 Why It Still Matters (Even With Zero Cost)

Even though giving away Pro costs nothing, fake signups pollute your data. Bad data means:
- Inflated waitlist numbers that mislead launch planning
- Vanity metrics that don't reflect real demand
- Email deliverability issues (fake emails bounce, hurting sender reputation)
- Skewed analytics for investor conversations

### 6.2 Recommended Measures (Lightest Touch)

**Tier 1: Automatic (no friction to real users)**
- **Email verification required.** Referral only counts after the referee clicks a confirmation link. This alone eliminates 80%+ of gaming. Fake email addresses never confirm.
- **Block email aliases.** Reject `+` aliases (john+1@gmail.com) and common disposable email domains (mailinator, guerrillamail, tempmail, etc.). Use a maintained blocklist.
- **Rate limiting.** Max 5 referral signups from the same IP address within 24 hours.
- **Normalize emails.** Treat `john@gmail.com` and `JOHN@gmail.com` and `j.o.h.n@gmail.com` as the same address (Gmail ignores dots).

**Tier 2: Heuristic (flag for review, don't block)**
- Flag accounts where 3+ referrals come from the same IP address
- Flag referral chains that complete suspiciously fast (e.g., 10 referrals in under 1 hour)
- Flag referrals from emails with sequential patterns (john1@, john2@, john3@)

**Tier 3: Post-launch only**
- Require the referee to actually open the app and complete onboarding (not just install) before the referral counts. This is the strongest anti-gaming measure and also ensures referral quality.
- For the highest reward tiers (10+, 25+), require manual review or a brief delay before fulfillment.

### 6.3 What NOT to Do

- Don't add CAPTCHA to waitlist signup. It kills conversion rates.
- Don't require phone number verification pre-launch. Too much friction.
- Don't over-invest in anti-fraud at this stage. The cost of gaming is near-zero (no marginal cost per user). Spending engineering time on sophisticated fraud detection is not worth it pre-product-market-fit. Simple email verification + rate limiting handles 95% of cases.

---

## 7. Technical Implementation Notes

### 7.1 Referral Link Architecture

**Pre-launch (website):**
```
mealswiped.com/join/XXXXXX
```
- Resolves to the waitlist landing page with referral code pre-filled
- Stores referral attribution in Supabase on signup
- OG meta tags for rich previews when shared on social/messaging

**Post-launch (app):**
```
Universal Link: mealswiped.com/r/XXXXXX
App Scheme: mealswipe://referral/XXXXXX
```
- Universal Links open the app directly if installed
- Falls back to App Store page if not installed, with referral code preserved via deferred deep linking
- Use Apple's App Clips or SKStoreProductViewController for seamless install attribution

### 7.2 Supabase Schema (Post-Launch Addition)

```sql
-- Referrals table
CREATE TABLE referrals (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  referrer_id UUID REFERENCES auth.users(id) NOT NULL,
  referee_id UUID REFERENCES auth.users(id),
  referral_code TEXT NOT NULL,
  status TEXT DEFAULT 'pending', -- pending, verified, rewarded, flagged
  created_at TIMESTAMPTZ DEFAULT now(),
  verified_at TIMESTAMPTZ,
  ip_address INET
);

-- Referral rewards ledger
CREATE TABLE referral_rewards (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) NOT NULL,
  reward_type TEXT NOT NULL, -- 'plus_1mo', 'pro_3mo', 'pro_6mo', 'pro_1yr', 'pro_lifetime'
  granted_at TIMESTAMPTZ DEFAULT now(),
  expires_at TIMESTAMPTZ,
  source TEXT NOT NULL -- 'referral_milestone', 'referee_bonus'
);

-- User profile additions
ALTER TABLE profiles ADD COLUMN referral_code TEXT UNIQUE;
ALTER TABLE profiles ADD COLUMN referral_count INTEGER DEFAULT 0;
ALTER TABLE profiles ADD COLUMN referral_tier TEXT DEFAULT 'none';
ALTER TABLE profiles ADD COLUMN badges TEXT[] DEFAULT '{}';
```

### 7.3 SubscriptionManager Integration

The existing `SubscriptionManager` has tiers: `free`, `plus`, `pro`. Referral rewards should integrate as a parallel entitlement source:

```swift
// In SubscriptionManager, add referral-based entitlement check
var currentTier: SubscriptionTier {
    // StoreKit subscription takes priority
    if hasActiveStoreKitSubscription(.pro) { return .pro }
    if hasActiveStoreKitSubscription(.plus) { return .plus }
    // Then check referral rewards
    if hasActiveReferralReward(.pro) { return .pro }
    if hasActiveReferralReward(.plus) { return .plus }
    return .free
}
```

This means a user with a referral-granted Pro and no paid subscription sees full Pro. If their referral reward expires, they drop to free (creating the upgrade motivation from Email 5.2 #4 above).

### 7.4 Analytics Events to Track

| Event | Properties |
|---|---|
| `referral_link_copied` | source (settings, prompt, email) |
| `referral_link_shared` | channel (imessage, email, copy, other) |
| `referral_signup` | referrer_id, referee_id |
| `referral_verified` | referrer_id, referee_id |
| `referral_milestone_reached` | referrer_id, milestone (1, 3, 5, 10, 25) |
| `referral_reward_granted` | user_id, reward_type |
| `referral_reward_expired` | user_id, reward_type |
| `referral_to_paid_conversion` | user_id, previous_referral_tier |

The last event is the key business metric: how many users who got free Pro/Plus through referrals convert to paid when it expires.

---

## 8. Expected Impact (Realistic Projections)

### 8.1 Pre-Launch Waitlist Phase

**Conservative scenario (no viral moment):**
- Seed: 100 signups from personal network + social posts
- Average referrals per person: 1.5 (industry average for pre-launch waitlists)
- Referral conversion rate: 15% (within Branch's 12-20% range)
- After 4 weeks: ~400-600 waitlist signups
- Referral share: 60-70% of signups

**Moderate scenario (one viral social post or press mention):**
- Seed: 500 signups from a viral TikTok/tweet or small press hit
- Same referral mechanics
- After 4 weeks: 2,000-3,000 waitlist signups

**Optimistic scenario (Harry's-level execution):**
- Seed: 1,000+ from Product Hunt, Hacker News, or influencer mention
- Elevated referral rate due to momentum (2.5 referrals per person)
- After 4 weeks: 5,000-10,000 waitlist signups

### 8.2 Post-Launch

Based on industry benchmarks:
- 15-25% of users will visit the referral screen at least once
- 5-10% of users will share their referral link
- 12-20% of shared links will convert to installs (Branch data)
- Referred users will have 37% higher Day-30 retention (AppsFlyer)
- Food & Beverage top-quartile referral conversion: 9.1% (ReferralCandy)

**Key metric to target:** Viral coefficient K > 0.5. At K = 0.5, every 2 users bring in 1 more user organically. This is achievable for a well-designed program in the food category.

### 8.3 Monetization Bridge

The real business value of the referral program is not just user growth -- it is creating a pipeline of users who have experienced Pro features and will convert to paid when their referral reward expires.

Industry data suggests:
- Users who have experienced premium features convert to paid at 2-3x the rate of users who never tried them
- The "loss aversion" effect when Pro expires is a stronger motivator than any paywall prompt
- Expected conversion rate from referral-Pro to paid-Pro: 8-15% (based on freemium-to-paid benchmarks for food/wellness apps)

---

## 9. Implementation Priority / Roadmap

### Phase 1: Pre-Launch (Build NOW)

1. Add referral code generation to waitlist signup flow on mealswiped.com
2. Build the confirmation/referral page shown after signup
3. Set up Supabase waitlist table with referral tracking
4. Create 3 Vercel API routes (join, status, leaderboard)
5. Build email templates (welcome, weekly update, milestone, nudge)
6. Set up email sending (Resend, Loops, or Supabase Edge Functions + a provider)
7. Add OG meta tags for rich social sharing previews

**Estimated effort:** 2-3 focused sessions. Most is backend/API work.

### Phase 2: Launch Day

1. Send "You're in!" emails to waitlist in waves (position-based)
2. Activate in-app referral tracking
3. Grant pre-launch referral rewards to qualifying waitlist members

### Phase 3: Post-Launch (Week 1-4)

1. Build the "Share the Swipe" screen in-app
2. Integrate referral rewards with SubscriptionManager
3. Add contextual referral prompts at delight moments
4. Set up post-launch email sequences
5. Build analytics dashboard for referral metrics

### Phase 4: Optimization (Month 2+)

1. A/B test referral messaging and reward tiers
2. Add leaderboard (optional, based on community size)
3. Experiment with seasonal referral promotions
4. Track and optimize the referral-to-paid conversion funnel

---

## 10. Summary: The MealSwipe Advantage

Most companies agonize over referral program economics. Every free month of Dropbox storage cost them money. Every Uber ride credit was real expense. Every Harry's razor was inventory.

MealSwipe has none of these constraints. The "cost" of granting someone Pro access is literally zero. This means:

1. **Be the most generous referral program in the recipe app space.** No competitor offers lifetime premium for 25 referrals because it would cost them money. MealSwipe can.
2. **Always reward both sides.** No reason not to. Double-sided rewards increase conversion dramatically.
3. **Use referral-granted Pro as a conversion funnel.** The real monetization play is: user gets free Pro through referrals, falls in love with Pro features, Pro expires, user subscribes. This is the freemium playbook on steroids.
4. **Start pre-launch.** The waitlist + referral combination (Robinhood/Harry's model) is proven and MealSwipe is in the perfect position to execute it right now.

The recipe app category has no established referral playbook. MealSwipe can be the first to execute a Robinhood-style pre-launch waitlist with Harry's-style milestone tiers, backed by Dropbox-level generosity. Zero cost. Maximum growth.
