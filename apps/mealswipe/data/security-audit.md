# MealSwipe Security Audit

**Date**: 2026-04-08
**Scope**: iOS app (SwiftUI) + marketing website (Vercel)
**Auditor**: Claude (automated)

---

## 1. CRITICAL ISSUES (Must fix before App Store)

### C-1. Hardcoded API Keys in Config.swift (API key exposure)
- **File**: `MealSwipe/ViewModels/Config.swift`, lines 4-5
- **Severity**: CRITICAL
- **Description**: Pexels and Unsplash API keys are hardcoded as plaintext string literals. These keys are compiled into the app binary and trivially extractable by running `strings` on the IPA. Anyone who extracts them can make requests against your API quota, exhaust your rate limits, or abuse the services under your account identity.
- **Impact**: Key theft, quota exhaustion, potential billing impact (Unsplash has usage-based pricing on some tiers), account suspension.
- **Recommended fix**: Move keys to `Secrets.swift` (already gitignored) alongside the Supabase credentials, or use Xcode build configuration / `.xcconfig` files with a gitignored secrets file:
  ```swift
  // Config.swift -- safe version
  enum Config {
      static let pexelsAPIKey = Secrets.pexelsAPIKey
      static let unsplashAccessKey = Secrets.unsplashAccessKey
  }
  ```
  Also consider routing image lookups through a Supabase Edge Function that holds the keys server-side, so keys never ship in the binary at all.

### C-2. No Debounce/Lock on "Share with Community" Post Button (duplicate post creation)
- **File**: `MealSwipe/Views/PostCookView.swift`, lines 192-210
- **Severity**: CRITICAL
- **Description**: The "Share with Community" button is disabled while `isSubmitting` is true, which is good. However, the `postIt()` function (line 331) performs a content filter check and optional photo validation before setting `isSubmitting = true` (lines 379, 446). During this gap -- especially during the async `FoodPhotoValidator.validate(data)` call on line 349 -- the button remains enabled and tappable. A rapid double-tap will fire `postIt()` twice, and both calls can reach `postCatalog()` / `postCustom()` before either sets `isSubmitting = true`.
- **Impact**: Duplicate community posts created in Supabase. Users could spam the feed.
- **Recommended fix**: Set `isSubmitting = true` at the very top of `postIt()`, before any validation:
  ```swift
  private func postIt() {
      guard !isSubmitting else { return }
      isSubmitting = true
      // ... then do content filter check, photo validation, etc.
      // On validation failure, set isSubmitting = false
  }
  ```

### C-3. No Caption Length Limit (unbounded text to Supabase)
- **File**: `MealSwipe/Views/PostCookView.swift`, line 159 (caption TextField)
- **File**: `MealSwipe/Views/SeedPostDetailSheet.swift`, line 392 (reply TextField)
- **File**: `MealSwipe/Views/ReportPostSheet.swift`, line 193 (details TextEditor)
- **Severity**: CRITICAL
- **Description**: None of the text input fields enforce a maximum character count. A user can paste an arbitrarily long string (megabytes of text) into the caption, reply, or report details field. This is sent directly to Supabase -- if the database column has no CHECK constraint, it will store the entire payload. Even if the column has a constraint, the oversized request still hits the network.
- **Impact**: Database bloat, potential Supabase row size limit errors, poor UX (no feedback before hitting submit), possible OOM on other clients loading the oversized text in the feed.
- **Recommended fix**: Add `.onChange` or custom binding limiters to cap input:
  ```swift
  // Caption: 500 characters max
  TextField("How did it turn out?", text: $caption, axis: .vertical)
      .lineLimit(3...6)
      .onChange(of: caption) { _, new in
          if new.count > 500 { caption = String(new.prefix(500)) }
      }
  
  // Reply: 300 characters max
  // Report details: 1000 characters max
  ```
  Also add a character counter UI element so users see how much space remains. Enforce the same limits server-side via Supabase column CHECK constraints.

---

## 2. HIGH PRIORITY (Should fix soon)

### H-1. No Rate Limiting on Post Creation (iOS client-side)
- **File**: `MealSwipe/ViewModels/SupabaseManager.swift`, lines 570-622
- **Severity**: HIGH
- **Description**: There is no client-side or documented server-side rate limiting on `createPost()` or `createUserRecipePost()`. A determined user (or automated script using the Supabase anon key + a captured JWT) could create hundreds of posts per minute.
- **Impact**: Feed flooding, storage exhaustion (photo uploads), moderation overload.
- **Recommended fix**: Add a Supabase RLS policy or database trigger that limits posts per user per time window (e.g., max 10 posts per hour). Client-side, add a simple timestamp check:
  ```swift
  private var lastPostTime: Date?
  private let postCooldown: TimeInterval = 30 // 30 seconds between posts
  
  func createPost(...) async -> CommunityPost? {
      if let last = lastPostTime, Date().timeIntervalSince(last) < postCooldown {
          return nil  // too soon
      }
      // ... existing logic ...
      lastPostTime = Date()
  }
  ```

### H-2. No Rate Limiting on Reactions (toggleReaction)
- **File**: `MealSwipe/ViewModels/SupabaseManager.swift`, lines 777-785
- **Severity**: HIGH
- **Description**: `toggleReaction()` calls an RPC with no throttle. Each call is a network round-trip and a database write. A user could rapidly tap reaction buttons (or a script could call the RPC directly) hundreds of times per second.
- **Impact**: Database load, potential Supabase billing impact (row-level operations), unrealistic reaction counts if the toggle logic has any race condition.
- **Recommended fix**: Add a per-post debounce (e.g., 500ms) before sending the RPC call. The UI can update optimistically immediately but only send one RPC per debounce window. Also add a Supabase rate-limit policy on the `toggle_reaction` RPC.

### H-3. Report Submit Button Has No Double-Tap Protection
- **File**: `MealSwipe/Views/ReportPostSheet.swift`, lines 226-244
- **Severity**: HIGH
- **Description**: The "Submit report" button is disabled only by `isSubmitting`. However, `submit()` sets `isSubmitting = true` on line 294 -- but the button tap fires `Task { await submit(...) }` which means the button handler returns immediately and the button stays enabled until the next SwiftUI render cycle picks up the `isSubmitting` change. Two rapid taps can fire two `submit()` tasks.
- **Impact**: Duplicate report rows in Supabase (mitigated by upsert on `reporter_id, post_id` -- so actually this is less severe than it appears because the upsert deduplicates). However, the welcome email and the `LocalModeration.hidePost` call would execute twice.
- **Recommended fix**: Add an early guard at the top of `submit()`:
  ```swift
  private func submit(category: ReportCategory) async {
      guard !isSubmitting else { return }
      isSubmitting = true
      // ...
  }
  ```

### H-4. Seed Reply Has No Length Limit or Rate Limit
- **File**: `MealSwipe/Views/SeedPostDetailSheet.swift`, lines 423-437
- **File**: `MealSwipe/ViewModels/SeedCommunity.swift`, lines 210-216
- **Severity**: HIGH
- **Description**: `submitReply()` has no character length limit on the reply text, and there is no limit on how many replies a user can add to a single comment. Since replies are stored in UserDefaults as a JSON blob, a user could add thousands of replies and bloat UserDefaults until it degrades app performance (UserDefaults has a practical ~1MB limit on iOS before performance issues, ~4MB hard ceiling on some devices).
- **Impact**: App slowdown or data loss if UserDefaults exceeds its size budget. Also a poor UX if the reply list grows unbounded.
- **Recommended fix**: Limit reply text to 300 characters. Limit replies per comment to 5-10. Add a simple check:
  ```swift
  private func submitReply(for commentID: String) {
      let existing = interactionState.userReplies[commentID] ?? []
      guard existing.count < 10 else { return }
      // ...
  }
  ```

### H-5. Username Change Has No Rate Limit
- **File**: `MealSwipe/ViewModels/SupabaseManager.swift`, lines 85-124
- **Severity**: HIGH
- **Description**: `setUsername()` can be called repeatedly without any cooldown. A user could change their username hundreds of times. Each call is a Supabase upsert. There is no server-side check for how recently the username was changed.
- **Impact**: Database churn, potential abuse vector (post under username A, change to username B to evade reports, change back to A).
- **Recommended fix**: Add a cooldown (e.g., one username change per 24 hours). Store `lastUsernameChangeDate` in the profiles table and check it server-side:
  ```sql
  -- In the profiles RLS or a trigger:
  CHECK (updated_at < now() - interval '24 hours' OR username IS NULL)
  ```

### H-6. Share Count Increment Is Unbounded and Non-Idempotent
- **File**: `MealSwipe/ViewModels/SeedCommunity.swift`, lines 204-206
- **File**: `MealSwipe/Views/SeedPostDetailSheet.swift`, lines 60-63
- **Severity**: HIGH
- **Description**: `SeedInteractions.incrementShare()` adds +1 every time the share sheet is presented, even if the user cancels without actually sharing. The `onDismiss` callback fires on any dismissal, not just successful shares. Additionally, each presentation increments without limit.
- **Impact**: Inflated share counts. Minor cosmetic issue for seed posts (local only), but indicates a pattern that would be problematic if applied to real Supabase posts.
- **Recommended fix**: Use the `UIActivityViewController` completion handler to only increment on successful share. Cap share count increments per session.

---

## 3. MEDIUM PRIORITY (Nice to have)

### M-1. Custom Pantry Item Has No Input Sanitization
- **File**: `MealSwipe/Views/IngredientPickerSheet.swift`, lines 273-279
- **File**: `MealSwipe/ViewModels/RecipeStore.swift`, lines 523-534
- **Severity**: MEDIUM
- **Description**: The "Add custom" escape hatch in the ingredient picker accepts any text and stores it lowercased in UserDefaults. There is no length limit, no character restriction, and no content filter applied. While this data is only local and only used for substring matching, excessively long strings could degrade performance.
- **Impact**: Local storage bloat, poor search performance if someone pastes a very long string.
- **Recommended fix**: Limit custom ingredient names to 50 characters. Optionally strip non-alphanumeric characters (except spaces and hyphens):
  ```swift
  let trimmed = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
  guard !trimmed.isEmpty, trimmed.count <= 50 else { return }
  ```

### M-2. Waitlist Email Validation Is Minimal
- **File**: `web-deploy/api/waitlist.js`, lines 31-33
- **Severity**: MEDIUM
- **Description**: Email validation only checks for `@` and `.` characters. This passes clearly invalid emails like `@.`, `a@b.`, `.@.`, etc. While Resend will likely reject truly malformed addresses, the contact still gets created in the audience first.
- **Impact**: Junk contacts in the Resend audience, slightly inflated waitlist numbers.
- **Recommended fix**: Use a proper email regex:
  ```javascript
  const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/;
  if (!emailRegex.test(rawEmail)) {
    return res.status(400).json({ error: 'Valid email required' });
  }
  ```

### M-3. CSP Allows 'unsafe-inline' and 'unsafe-eval' for Scripts
- **File**: `web-deploy/vercel.json`, line 13
- **Severity**: MEDIUM
- **Description**: The Content-Security-Policy includes `'unsafe-inline' 'unsafe-eval'` in the `script-src` directive. This significantly weakens XSS protection because any injected inline script would be allowed to execute.
- **Impact**: If an XSS vector is found elsewhere (e.g., reflected query params, DOM manipulation), the CSP will not block exploitation.
- **Recommended fix**: Remove `'unsafe-eval'` (MapLibre GL may need a CSP nonce or hash instead). For `'unsafe-inline'`, use nonces or hashes for the two inline script blocks in index.html. At minimum, remove `'unsafe-eval'` which is rarely needed:
  ```json
  "script-src 'self' 'unsafe-inline' https://esm.sh https://cdn.jsdelivr.net https://unpkg.com"
  ```

### M-4. Waitlist Rate Limiter Resets on Serverless Cold Start
- **File**: `web-deploy/api/waitlist.js`, lines 4-16
- **Severity**: MEDIUM
- **Description**: The in-memory `ipMap` resets whenever the Vercel serverless function cold-starts (which can happen every few minutes under low traffic). An attacker could simply wait for a cold start, or send requests to different serverless instances, to bypass the 3-per-hour limit.
- **Impact**: Waitlist spam, email send abuse (each signup triggers a Resend API call).
- **Recommended fix**: Use Vercel KV (Redis) or Upstash Redis for persistent rate limiting:
  ```javascript
  // Using Vercel KV:
  import { kv } from '@vercel/kv';
  const key = `waitlist:${ip}`;
  const count = await kv.incr(key);
  if (count === 1) await kv.expire(key, 3600);
  if (count > 3) return res.status(429)...
  ```

### M-5. No CSRF Token on Waitlist Form
- **File**: `web-deploy/index.html`, line 497 (form) + `web-deploy/api/waitlist.js`
- **Severity**: MEDIUM
- **Description**: The waitlist form has no CSRF protection. An attacker could create a page that auto-submits the form to `/api/waitlist` with a victim's session, though since this is just a waitlist signup (not a state-changing authenticated action), the impact is limited.
- **Impact**: An attacker could force arbitrary email signups, triggering welcome emails to those addresses (potential for spam complaints against mealswiped.com's sending domain).
- **Recommended fix**: Add a simple honeypot field or a token. Since there is no session, a honeypot is the pragmatic choice:
  ```html
  <input type="text" name="website" style="display:none" tabindex="-1" autocomplete="off">
  ```
  Then in the API: `if (req.body.website) return res.status(400)...`

### M-6. ContentFilter Does Not Cover Ingredient Names in Custom Recipes
- **File**: `MealSwipe/ViewModels/SupabaseManager.swift`, lines 637-639
- **Severity**: MEDIUM
- **Description**: `createUserRecipePost()` runs ContentFilter on the caption, recipe name, and steps, but not on individual ingredient names. An attacker could embed offensive text in an ingredient name field (`amount: "1", unit: "cup", name: "offensive text here"`), which would then be visible when other users view the recipe.
- **Impact**: Offensive content visible in recipe ingredient lists, bypassing the content filter.
- **Recommended fix**: Add ingredient name filtering:
  ```swift
  if recipe.ingredients.contains(where: { ContentFilter.check($0.name) != nil }) {
      log.notice("createUserRecipePost blocked by ingredient content filter")
      return nil
  }
  ```

### M-7. Delete Account Does Not Clear `locallyHiddenPostIDs`
- **File**: `MealSwipe/Views/DeleteAccountSheet.swift`, lines 286-299
- **Severity**: MEDIUM
- **Description**: The `clearAllLocalState()` method lists specific UserDefaults keys to clear, but omits `locallyHiddenPostIDs` (defined in `ReportPostSheet.swift` line 331). After account deletion and re-creation, the new anonymous session would still have posts hidden from a previous identity.
- **Impact**: Stale hidden posts from a deleted account carry over to new sessions.
- **Recommended fix**: Add `"locallyHiddenPostIDs"` to the `keysToClear` array on line 298.

### M-8. Waitlist Button Not Re-Enabled on Network Error Path
- **File**: `web-deploy/index.html`, lines 572-598
- **Severity**: MEDIUM
- **Description**: On the success path, the submit button remains disabled (no re-enable). This is fine -- prevents re-submission. But if the fetch call throws (catch block, line 593), the button text is reset to "Join waitlist" and `btn.disabled = false` -- this is correct. However, on the success path where `data.success` is false AND `data.message` is falsy, it falls through to the catch. This is adequate but fragile. More concerning: if the user submits successfully, the button stays disabled forever with text "Joined!" -- but the email input is cleared, so a second person on the same device cannot sign up without refreshing.
- **Impact**: Minor UX issue on shared devices.
- **Recommended fix**: Re-enable the button after a 5-second timeout on the success path so another person can sign up.

---

## 4. LOW PRIORITY (Minor hardening)

### L-1. Supabase Anon Key Is a Publishable Key (Not a Secret)
- **File**: `MealSwipe/Secrets.swift`, lines 5-6
- **Severity**: LOW (informational)
- **Description**: The Supabase key is labeled `supabasePublishableKey` and uses the `sb_publishable_` prefix, confirming it is the public/anon key. This is the correct key to ship in a client app -- it is designed to be public. However, it is still listed in a gitignored `Secrets.swift` which adds friction for contributors. The real security boundary is RLS policies on the Supabase tables.
- **Impact**: None, if RLS is properly configured. If RLS has gaps, the anon key + anonymous auth could allow unauthorized data access.
- **Recommended fix**: Verify RLS policies cover every table: profiles, community_posts, reactions, reports, blocks, user_recipes. Ensure anonymous users cannot read other users' reports or blocks. Consider adding a brief RLS audit checklist.

### L-2. UserDefaults Stores Preferences in Plaintext
- **File**: `MealSwipe/ViewModels/RecipeStore.swift` (various lines), `SeedCommunity.swift`
- **Severity**: LOW
- **Description**: Dietary preferences, saved recipe IDs, meal plans, pantry inventory, and seed interaction state are all stored in UserDefaults as plaintext JSON. On a jailbroken device, these are trivially readable from the app sandbox.
- **Impact**: No sensitive PII is stored (no passwords, tokens, or personal health data). Dietary preferences could be considered mildly sensitive but the risk is negligible.
- **Recommended fix**: Acceptable for launch. If dietary preferences are later classified as health data under GDPR/HIPAA, migrate to Keychain or encrypted Core Data.

### L-3. Photo Data Loaded Into Memory Without Size Cap
- **File**: `MealSwipe/Views/PostCookView.swift`, lines 296-302
- **Severity**: LOW
- **Description**: When a user picks a photo from the library, the full-resolution data is loaded into memory via `loadTransferable(type: Data.self)`. Modern iPhone photos can be 20-30MB. This data is held in `@State` until upload.
- **Impact**: Memory pressure on older devices. Unlikely to crash but could cause jetsam termination on low-memory devices.
- **Recommended fix**: Resize/compress the image before storing in state. The `PhotoSanitizer.stripEXIF()` call happens during upload but the raw data sits in memory before that.

### L-4. ContentFilter Normalization Could Be More Aggressive
- **File**: `MealSwipe/ViewModels/ContentFilter.swift`, lines 121-137
- **Severity**: LOW
- **Description**: The normalization strips zero-width characters and collapses repeated chars, but does not handle common evasion techniques like leetspeak (e.g., "p0rn" bypasses `\bporn\b`), homoglyph substitution (Cyrillic "o" for Latin "o"), or separator insertion ("p.o.r.n").
- **Impact**: Motivated users can bypass the filter. The server-side report/review pipeline is the documented second layer of defense.
- **Recommended fix**: This is an intentional design tradeoff (documented in the source). For additional coverage, consider adding a stripped-punctuation pass and basic leetspeak normalization (0->o, 1->i, 3->e, etc.) without going overboard on false positives.

### L-5. Repost Toggle Has No Confirmation
- **File**: `MealSwipe/Views/SeedPostDetailSheet.swift`, lines 186-191
- **Severity**: LOW
- **Description**: Tapping the repost button immediately toggles the repost state with no confirmation dialog. This is consistent with most social apps but could lead to accidental reposts.
- **Impact**: Minimal -- user can un-repost by tapping again. Local-only for seed posts.
- **Recommended fix**: No action needed for seed posts. For real Supabase reposts, consider adding a confirmation sheet.

### L-6. `form-action 'self'` CSP Directive
- **File**: `web-deploy/vercel.json`, line 13
- **Severity**: LOW
- **Description**: The CSP includes `form-action 'self'` which prevents form submission to external origins. However, the waitlist form submits via `fetch()` (JavaScript), not a traditional form POST, so this directive has no practical effect on the waitlist form. It does provide defense-in-depth against hypothetical form injection attacks.
- **Impact**: None; this is correctly configured.
- **Recommended fix**: No change needed. Good defense-in-depth.

---

## 5. WHAT'S ALREADY GOOD

### Properly secured areas:

1. **EXIF stripping on photo upload** (`SupabaseManager.swift` line 761): `PhotoSanitizer.stripEXIF(data)` is called before every upload. This prevents GPS/location data leakage in public photo URLs. Good.

2. **Content filter defense-in-depth**: The filter runs both client-side in `PostCookView.postIt()` AND server-side in `SupabaseManager.createPost()`. Bypassing one layer (e.g., URL scheme invocation) still hits the other. Good pattern.

3. **Username validation is thorough** (`SupabaseManager.swift` lines 86-108): Length check (2-24), character whitelist (letters, digits, `.`, `_`), URL pattern check, and full ContentFilter pass. Prevents XSS-via-username since only safe characters are allowed.

4. **Delete account is properly implemented** (`DeleteAccountSheet.swift`): Multi-step confirmation with typed "DELETE" guard, server-side RPC that runs as SECURITY DEFINER (single transaction), local state clearing, and subscription disclaimer. Meets Apple 5.1.1(v).

5. **Report deduplication via upsert** (`SupabaseManager.swift` line 158): Using `onConflict: "reporter_id,post_id"` prevents duplicate report rows from rapid taps or retries. Good.

6. **Block deduplication via upsert** (`SupabaseManager.swift` line 179): Same pattern for blocks. Good.

7. **Anonymous auth with auto-refresh** (`SupabaseManager.swift` line 28): Using Supabase anonymous auth with `autoRefreshToken: true` and the new `emitLocalSessionAsInitialSession` flag. Correct configuration.

8. **Post creation button disabled while submitting** (`PostCookView.swift` line 210): The `.disabled(!canSubmit || isSubmitting)` modifier prevents most accidental double-taps. The timing gap (C-2 above) is the remaining issue.

9. **Delete account button disabled while deleting** (`DeleteAccountSheet.swift` line 230): `.disabled(!confirmationValid || isDeleting)` plus `interactiveDismissDisabled(isDeleting)` prevents dismissal during deletion. Good.

10. **Report flow hides post locally** (`ReportPostSheet.swift` line 313): `LocalModeration.hidePost(id:)` immediately removes the reported post from the user's feed without waiting for admin review. Good UX and safety pattern.

11. **Security headers on website** (`vercel.json`): X-Frame-Options DENY, X-Content-Type-Options nosniff, Referrer-Policy strict-origin-when-cross-origin, Permissions-Policy blocks camera/microphone/geolocation, frame-ancestors 'none'. Solid baseline.

12. **IP-based rate limiting on waitlist** (`waitlist.js`): 3 signups per hour per IP. Adequate for a pre-launch marketing page (with the cold-start caveat noted in M-4).

13. **Privacy-conscious logging** (`SupabaseManager.swift` line 11): Using `os.Logger` with `privacy: .private` annotations so error descriptions containing user IDs or post IDs are redacted in release sysdiagnose logs. Good practice.

14. **GDPR/CPRA data export** (`SupabaseManager.swift` lines 215-493): Full data portability export covering profile, posts, reactions, recipes, reports, and blocks. Meets Article 20 / CPRA 1798.130.

15. **Food photo validation** (`PostCookView.swift` lines 346-355): Vision-based validation catches selfies and non-food photos before upload, with fail-open on Vision errors. Prevents abuse without blocking legitimate uploads.

16. **Gitignored Secrets.swift**: The `Secrets.swift` file containing the Supabase URL and anon key is properly gitignored in `MealSwipe/.gitignore`. Keys will not be committed to the repository.

---

## Summary

| Severity | Count | Key Themes |
|----------|-------|------------|
| Critical | 3 | Hardcoded API keys, no debounce on post button, no text length limits |
| High | 6 | No rate limiting (posts, reactions, username), report double-tap, seed reply unbounded, share count inflation |
| Medium | 8 | Input sanitization, email validation, CSP weakening, CSRF, content filter gaps, missing cleanup key |
| Low | 6 | Informational items, minor hardening opportunities |

**Top 3 actions before App Store submission:**
1. Move Pexels/Unsplash keys out of `Config.swift` into `Secrets.swift` or server-side
2. Add `guard !isSubmitting` at the top of `postIt()` to prevent duplicate posts
3. Add character limits to all text input fields (caption 500, reply 300, report details 1000, custom ingredient 50)
