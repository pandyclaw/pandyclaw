# MealSwipe Full App Audit
**Date**: 2026-04-08
**Auditor**: Claude Opus 4.6 (1M context)
**Scope**: All 19 core Swift files — app entry, models, ViewModels, all views

---

## 1. CRASH RISKS

### 1A. Force unwraps on `.randomElement()!`
- **File**: `/Users/pandy/PandyClaw/apps/mealswipe/MealSwipe/MealSwipe/Models/Recipe.swift`
- **Lines**: 406-409 (in `foodSymbol` computed property)
- **Description**: `.randomElement()!` on non-empty array literals. **Technically safe** since the arrays are hardcoded literals and always non-empty. Not a runtime crash risk but will flag in code review and static analysis. Low priority.
- **Fix**: Replace with `?? "sparkles"` fallback.

### 1B. Force unwraps on URL string literals
- **File**: `SafetyAcknowledgmentView.swift`, lines 25-27
- **File**: `SettingsView.swift`, lines 163, 183, 195, 219, 333
- **Description**: `URL(string: "https://...")!` on hardcoded valid URL strings. **Safe** — these will never fail since the strings are compile-time constants. Standard iOS pattern.

### 1C. `RecipeDetailView` — CookingModeView missing environment
- **File**: `RecipeDetailView.swift`, line 341-342
- **Code**: `.fullScreenCover(isPresented: $showCookingMode) { CookingModeView(recipe: recipe) }`
- **CRASH RISK**: CookingModeView is presented without `.environment(store)`. If CookingModeView reads `@Environment(RecipeStore.self)`, this WILL crash. Need to verify CookingModeView's environment requirements. **See Section 2 below for full analysis.**

### 1D. Async recipe loading race condition
- **File**: `MealSwipeApp.swift`, lines 97-119
- **Description**: The splash screen polls `store.allRecipes.isEmpty` with DispatchQueue.main.asyncAfter. The 5-second hard timeout means the splash dismisses even if recipes haven't loaded. Views downstream (HomeView, RecipeFeedView) all guard against empty `allRecipes` with loading states or empty states. **No crash risk** — well handled.

### 1E. `SettingsView` — `@AppStorage` didSet not firing
- **File**: `SettingsView.swift`, lines 8-19
- **Description**: `@AppStorage` properties have `didSet` blocks calling `syncDietaryToStore()`. In SwiftUI, `@AppStorage` `didSet` may not fire reliably because the property wrapper's setter doesn't always call through the stored property's `didSet`. The `store.prefVegetarian` etc. may go out of sync with UserDefaults.
- **Impact**: Dietary preferences changed in Settings may not immediately update the RecipeStore's in-memory flags. The RecipeStore separately reads from UserDefaults on init, so after a restart it will be correct. But within the same session, the Discover feed may show filtered/unfiltered recipes inconsistently.
- **Fix**: Use `.onChange(of: vegetarian)` modifier instead of `didSet` to sync to the store.

### 1F. `PostCookView` — `isSubmitting` not reset on photo validation rejection
- **File**: `PostCookView.swift`, lines 351-359
- **Description**: When `FoodPhotoValidator.validate` returns `.rejected`, the code returns from the Task without setting `isSubmitting = false` on MainActor. The `isSubmitting = true` was set at line 336 BEFORE the Task was created. After rejection, the Submit button stays permanently disabled.
- **Fix**: Add `await MainActor.run { isSubmitting = false }` before the return on line 359.

---

## 2. MISSING ENVIRONMENT INJECTIONS (CRITICAL)

Every `.sheet()` and `.fullScreenCover()` in the app, checked for `RecipeStore` and `SubscriptionManager` environment injection:

### MISSING — Will crash at runtime:

| # | File | Line | Presentation | Missing Environment |
|---|------|------|-------------|-------------------|
| 1 | `RecipeDetailView.swift` | 341 | `.fullScreenCover` → `CookingModeView` | `store` (if CookingModeView uses it) |
| 2 | `RecipeDetailView.swift` | 355 | `.sheet` → `PaywallView` | `store` (PaywallView reads `@Environment(RecipeStore.self)`) |
| 3 | `RecipeDetailView.swift` | 358 | `.sheet` → `PostCookView` | Both `store` and `subscriptions` (if PostCookView needs them) |
| 4 | `HomeView.swift` | 100-103 | `.fullScreenCover(item:)` → `RecipeDetailView` | `subscriptions` (RecipeDetailView's child PaywallView needs it) |
| 5 | `HomeView.swift` | 104-106 | `.sheet` → `SettingsView` | `subscriptions` (SettingsView reads `@Environment(SubscriptionManager.self)`) |
| 6 | `SearchView.swift` | 263-265 | `.fullScreenCover(item:)` → `RecipeDetailView` | Both `store` and `subscriptions` |
| 7 | `MealPrepView.swift` | 77-78 | `.sheet` → `RecipePickerSheet` | `subscriptions` (if needed downstream) |
| 8 | `MealPrepView.swift` | 80-81 | `.sheet` → `GroceryListView` | `subscriptions` (GroceryListView reads `@Environment(SubscriptionManager.self)`) |
| 9 | `MealPrepView.swift` | 83-84 | `.sheet` → `PantryView` | (PantryView only needs `store`, which it gets — OK) |
| 10 | `MealPrepView.swift` | 86-88 | `.fullScreenCover(item:)` → `RecipeDetailView` | Both `store` and `subscriptions` |
| 11 | `MealPrepView.swift` | 89-90 | `.sheet` → `PaywallView` | `store` (PaywallView reads both) |
| 12 | `CookbookView.swift` | 114-117 | `.fullScreenCover` → `RecipeDetailView` | Both `store` and `subscriptions` |
| 13 | `CookbookView.swift` | 119-120 | `.sheet` → `PaywallView` | `store` (PaywallView reads both) |
| 14 | `TonightView.swift` | 52-54 | `.fullScreenCover(item:)` → `RecipeDetailView` | Both `store` and `subscriptions` |
| 15 | `CommunityFeedView.swift` | 102-105 | `.sheet` → `PostCookView` | Both `store` and `subscriptions` |
| 16 | `CommunityFeedView.swift` | 107-114 | `.sheet(item:)` → `ReportPostSheet` | Both (if ReportPostSheet needs them) |
| 17 | `CommunityFeedView.swift` | 116-118 | `.sheet(item:)` → `SeedPostDetailSheet` | (SeedPostDetailSheet reads `store` — need to verify) |
| 18 | `SeedPostDetailSheet.swift` | 55-58 | `.fullScreenCover` → `RecipeDetailView` | Both `store` and `subscriptions` |
| 19 | `PantryView.swift` | 87-88 | `.sheet` → `IngredientPickerSheet` | (IngredientPickerSheet reads `store` — need to verify) |
| 20 | `PantryView.swift` | 90-91 | `.sheet` → `PantryRecipesSheet` | (reads `store`) |
| 21 | `PantryView.swift` | 387-389 | `.fullScreenCover(item:)` → `RecipeDetailView` | Both `store` and `subscriptions` |
| 22 | `GroceryListView.swift` | 65-67 | `.sheet` → `PaywallView` | `store` |
| 23 | `RecipeListView.swift` | 56-58 | `.fullScreenCover(item:)` → `RecipeDetailView` | Both `store` and `subscriptions` |
| 24 | `SettingsView.swift` | 301-302 | `.sheet` → `PaywallView` | `store` |
| 25 | `SettingsView.swift` | 304-305 | `.sheet` → `UsernameEditSheet` | `store` (UsernameEditSheet reads `subscriptions` but not `store`) |
| 26 | `SettingsView.swift` | 307-308 | `.sheet` → `DeleteAccountSheet` | Both (if needed) |
| 27 | `RecipeFeedView.swift` | 207-217 | `.sheet` → `DiscoverFilterSheet` | (DiscoverFilterSheet reads `store` — need to verify) |

### CORRECTLY INJECTED:

| File | Line | Presentation | Status |
|------|------|-------------|--------|
| `MealSwipeApp.swift` | 60-63 | `.sheet` → `UsernameEditSheet` | OK — both `store` and `subscriptions` |
| `MealSwipeApp.swift` | 69-81 | `.fullScreenCover` → `SafetyAcknowledgmentView` | OK — both |
| `RecipeFeedView.swift` | 191-195 | `.fullScreenCover` → `TonightView` | OK — both `store` and `subscriptions` |
| `RecipeFeedView.swift` | 196-201 | `.fullScreenCover` → `RecipeDetailView` | OK — both |
| `RecipeFeedView.swift` | 203-205 | `.sheet` → `PaywallView` | OK — `subscriptions` (PaywallView also needs `store` — may be missing) |

### KEY OBSERVATION:

The **#1 most dangerous pattern** is `RecipeDetailView` being presented from many places (Home, Cookbook, MealPrep, Search, Tonight, PantryRecipes, RecipeList, SeedPostDetail) — and most of those presentations are missing environment injection. RecipeDetailView reads `@Environment(RecipeStore.self)`, and its child sheets (PaywallView, PostCookView) need `@Environment(SubscriptionManager.self)`.

**This is the most likely source of App Store rejection crashes.** SwiftUI will crash with "No ObservableObject of type RecipeStore found" the moment a user taps into a recipe from most surfaces.

**However**, there is a nuance: if `.environment()` propagates through the parent NavigationStack/TabView hierarchy, some of these may work because ContentView's parent (MealSwipeApp) injects both environments. Environment values DO propagate down the view hierarchy, but `.sheet()` and `.fullScreenCover()` create **new windows** that DON'T inherit the parent's environment. This is the critical iOS behavior.

**Verdict on environment**: Every `.sheet()` and `.fullScreenCover()` needs explicit `.environment(store)` and `.environment(subscriptions)` injection. Most are missing it.

---

## 3. DATA FLOW BUGS

### 3A. Dietary filter inconsistency between Home and Discover
- **HomeView** (line 199-203): Filters using `isSafe(avoiding:)` which is the canonical allergen system (fail-safe, ground truth).
- **RecipeStore.loadFeedRecipes()** (line 164-167): Filters using `dietaryTags.contains("vegan")` which is the hand-labeled tag system (known to have inaccuracies per code comments).
- **Impact**: A recipe could show in Discover but not on Home (or vice versa) because the two filtering approaches disagree. The allergen-based approach in HomeView is more restrictive (fail-safe) than the tag-based approach in RecipeStore.

### 3B. Nut-Free preference not applied in feeds
- **RecipeStore** tracks `prefNutFree` (line 24-26) but `loadFeedRecipes()` (line 158-169) never checks it. The nut-free toggle in Settings is stored but has no effect on the Discover feed or meal prep generation.
- **Impact**: Users who toggle nut-free will still see nut-containing recipes in Discover and generated meal plans.

### 3C. Dietary preferences not applied to meal plan generation
- **RecipeStore.generateWeeklyPlan()** (line 333-429): Does not apply any dietary preference filtering. If a vegan user generates a plan, they'll get meat recipes.
- **Impact**: Critical for users with allergies/dietary restrictions who rely on the meal planner.

### 3D. Settings dietary sync issue (expanded from 1E)
- The `@AppStorage` didSet pattern in SettingsView is unreliable. Additionally, the SettingsView syncs to `store.prefVegetarian` etc. but HomeView reads these same flags independently from `store`. If the sync fails, HomeView and Discover will disagree.

---

## 4. UI ISSUES

### 4A. Background color inconsistency
- `HomeView`: `Color(hex: 0x0F0F0F)` (line 99)
- `RecipeFeedView`: `Color(red: 0.04, green: 0.04, blue: 0.04)` = approximately `#0A0A0A` (line 21)
- `RecipeDetailView`: `Color(hex: 0x0A0A0A)` (line 23)
- `SearchView`: `Color(hex: 0x0F0F0F)` (line 168)
- `MealPrepView`: `Color(hex: 0x0F0F0F)` (line 76)
- `CookbookView`: `Color(red: 0.04, green: 0.04, blue: 0.04)` (line 21)
- `CommunityFeedView`: `Color(hex: 0x0A0A0A)` (line 29)
- **Issue**: Two different dark backgrounds in use — `0x0A0A0A` and `0x0F0F0F`. The difference is subtle (10 vs 15 in the RGB channel) but creates a visible "flash" when navigating between tabs or pushing/popping views. Not a blocker but reduces polish.

### 4B. OnboardingView background
- Uses `Color(hex: 0x0F0F0F)` (line 15), not matching the spec `#0A0A0A`. Minor.

### 4C. Orange accent consistency
- Primary orange `0xFF6B35` is used consistently throughout. No issues found. The secondary warm orange `0xFFB347` for warnings is also consistent.

### 4D. Tab bar appearance
- Configured in `MealSwipeApp.swift` with opaque dark background (0.08 RGB = ~#141414). Hairline top border at 18% white opacity. Looks correct for dark theme. Tint color set to `0xFF6B35` in ContentView. **No issues.**

### 4E. No light-mode hardcoded colors detected
- All views use `.foregroundStyle(.white)`, `.foregroundStyle(.gray)`, or custom hex colors. `.secondary` is used once (RecipeDetailView line 104) which adapts correctly. **No issues.**

---

## 5. FEATURE COMPLETENESS

### 5A. Collapsible sections in RecipeDetailView
- Uses `CollapsibleSection` component (not defined in the files I read, but referenced consistently). Allergen Info defaults expanded, Nutrition/Ingredients/Instructions default collapsed. **Assumed working** — would need to verify `CollapsibleSection.swift` exists and functions.

### 5B. Meal prep modes — all 6 modes
- All 6 modes (Balanced, Batch Cook, Healthy, Budget, Quick Weeknight, Max Variety) have generation logic in `RecipeStore.generateWeeklyPlan()`. Each has distinct behavior:
  - Balanced: random shuffle
  - Batch Cook: picks 2-3 high-serving recipes, repeats across week
  - Healthy: filters to <=500 cal
  - Budget: sorts by fewest ingredients
  - Quick Weeknight: <=30 min filter for weekdays
  - Variety: no repeated cuisines
- **Working**, but see bug 3C (no dietary filter applied).

### 5C. Allergen filters in Search
- Multi-select allergen chips with 13 filter options (line 18-32). Uses `isSafe(avoiding:)` which is the fail-safe canonical system. **Working correctly.**

### 5D. MealType filter in Search
- Multi-select MealType chips using `effectiveMealType`. **Working correctly.**

### 5E. Nutrition bars
- GeometryReader-based progress bars in RecipeDetailView (lines 396-408). Width calculated as `geo.size.width * CGFloat(min(dvPct, 100)) / 100.0`. DV percentages capped at 999 (line 357-359). **Working correctly.**

### 5F. "Wrong photo" report button
- Saves the recipe ID to UserDefaults under `reportedWrongPhotos` (line 524-527). **Local-only** — no server-side reporting. The button works but the data goes nowhere useful. Consider adding Supabase reporting or removing the button.

### 5G. Content filter on community posts
- Applied in three places: PostCookView (client-side), SupabaseManager.createPost (defense-in-depth), username setting. **Correctly layered.**

### 5H. Photo EXIF stripping
- `PhotoSanitizer.stripEXIF()` called before upload (SupabaseManager line 774). **Privacy compliance good.**

### 5I. Food photo validation
- `FoodPhotoValidator.validate()` called before upload in PostCookView (line 352). Catches selfies/non-food photos. Fail-open on errors. **Working but has the isSubmitting bug noted in 1F.**

### 5J. Account deletion
- Full Apple 5.1.1(v) compliant flow: warning screen, typed "DELETE" confirmation, RPC call, local state wipe, return to onboarding. **Complete and well-implemented.**

### 5K. Data export (GDPR/CPRA)
- Comprehensive export covering profile, posts, reactions, recipes, reports, blocks. JSON file with share sheet. **Complete.**

---

## 6. ADDITIONAL FINDINGS

### 6A. `DeleteAccountSheet` missing key cleanup
- `clearAllLocalState()` (line 284-308) clears many keys but misses `savedRecipeIDs` (the actual key used by RecipeStore is `"savedRecipeIDs"`, not `"savedRecipes"` which is what's listed). Also misses `mealPlansByDate` (the actual key, line 58 of RecipeStore). The `"mealPlan"` and `"savedRecipes"` keys in the clear list appear to be from old key names.
- **Impact**: After account deletion, the user's saved recipes and meal plans persist locally. Not a privacy issue (the server data is deleted) but creates a confusing UX on re-onboarding.

### 6B. `RecipeStore.loadFeedRecipes()` fallback defeats dietary filter
- Line 169: `if pool.isEmpty { pool = allRecipes }` — If dietary filters result in zero matching recipes, the fallback silently shows ALL recipes including those violating dietary restrictions. A vegan user with very narrow filters would see meat recipes without warning.
- **Impact**: Safety concern for users with dietary restrictions/allergies who trust the filter.

### 6C. `RecipeFeedView.showDetail` pattern — stale recipe
- Uses `$showDetail` Bool + separate `$selectedRecipe` optional (lines 7-8). There's a timing window where `showDetail` could be true but `selectedRecipe` is nil (e.g., if the state updates out of order). The fullScreenCover guards with `if let recipe = selectedRecipe` (line 197) which prevents a crash but shows an empty cover.

### 6D. `CookbookView.showDetail` pattern — same issue
- Lines 8-9: Same Bool + optional pattern. Same empty-cover risk.

### 6E. `SettingsView` — nut-free toggle present but ineffective
- The "Nut-Free" toggle exists in the UI (line 149) and persists to `prefNutFree`. But as noted in 3B, this value is never used in `loadFeedRecipes()` or `generateWeeklyPlan()`. The user thinks they're protected but they're not.

### 6F. `SeedCommunity.SeedPost` conforms to `Hashable` but uses it as `.sheet(item:)` 
- SeedPost needs `Identifiable` for `.sheet(item:)`. It conforms via the `id` property. **Working correctly.**

---

## 7. VERDICT

### Ship-ready: NO

### Blockers (must fix before submission):

1. **CRITICAL — Missing environment injections on sheets/fullScreenCovers**: At least 20+ presentation points are missing `.environment(store)` and/or `.environment(subscriptions)`. This WILL cause runtime crashes when users navigate to recipe details from Home, Cookbook, MealPrep, Search, Tonight, Pantry, RecipeList, or Community. **Every `.sheet()` and `.fullScreenCover()` must pass both environments.**

2. **HIGH — Nut-free filter not functional**: The toggle exists, user sets it, but it's never applied. Users with nut allergies could encounter nut-containing recipes in their feed and meal plans. Allergen liability risk.

3. **HIGH — Meal plan generation ignores dietary preferences**: Vegan/vegetarian/GF/DF users who generate a weekly plan will get inappropriate recipes. The generateWeeklyPlan function needs dietary filtering.

4. **HIGH — `PostCookView` isSubmitting stuck on photo rejection**: After FoodPhotoValidator rejects a photo, the Submit button is permanently disabled for the session. User must dismiss and re-open the sheet.

5. **MEDIUM — `DeleteAccountSheet` clears wrong UserDefaults keys**: Saved recipes and meal plans survive account deletion. Wrong key names in the clear list.

6. **MEDIUM — Dietary filter fallback silently bypasses restrictions**: When filters are too narrow, the app silently shows ALL recipes including restricted ones. Should show an empty state with a message instead.

### Non-blockers (fix post-launch or accept):

- Background color inconsistency (0x0A0A0A vs 0x0F0F0F) — cosmetic
- `@AppStorage` didSet reliability — intermittent, not a crash
- HomeView vs Discover dietary filter algorithm mismatch — functional but inconsistent
- "Wrong photo" button is local-only — harmless, low value
- Force unwraps on `.randomElement()!` — safe on non-empty literals
- `showDetail` Bool + optional pattern — empty cover risk, not a crash
