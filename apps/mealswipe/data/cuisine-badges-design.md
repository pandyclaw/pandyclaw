# MealSwipe Cuisine Badges System

## Cuisine Tiers (per cuisine, 23 cuisines × 5 tiers = 115 badges)

| Meals Cooked | Title | Example |
|---|---|---|
| 5 | **Fan** | "Italian Fan 🇮🇹" |
| 15 | **Apprentice** | "Japanese Apprentice 🇯🇵" |
| 30 | **Chef** | "Thai Chef 🇹🇭" |
| 50 | **Connoisseur** | "Mexican Connoisseur 🇲🇽" |
| 100 | **Gourmet** | "Ethiopian Gourmet 🇪🇹" |

## Cross-Cuisine Tiers (total meals cooked, any cuisine)

| Total Meals | Title |
|---|---|
| 10 | Kitchen Rookie |
| 50 | Weeknight Warrior |
| 100 | Seasoned Cook |
| 250 | Kitchen Veteran |
| 500 | Culinary Master |
| 1,000 | Legend |

## Referral Tiers

| Verified Referrals | Title | Reward |
|---|---|---|
| 1 | Taste Tester | Early access |
| 3 | Home Cook | 2 weeks Plus |
| 5 | Sous Chef | 1 month Pro |
| 10 | Head Chef | 2 months Pro |
| 25 | Executive Chef | 6 months Pro |
| 50 | Certified Chef | 1 year Pro |
| 100 | Michelin Star | Lifetime Pro |

## Cuisine Flags

| Cuisine | Flag |
|---|---|
| Italian | 🇮🇹 |
| Mexican | 🇲🇽 |
| Thai | 🇹🇭 |
| Japanese | 🇯🇵 |
| Indian | 🇮🇳 |
| Korean | 🇰🇷 |
| French | 🇫🇷 |
| Chinese | 🇨🇳 |
| Ethiopian | 🇪🇹 |
| Peruvian | 🇵🇪 |
| Spanish | 🇪🇸 |
| Brazilian | 🇧🇷 |
| Greek | 🇬🇷 |
| Vietnamese | 🇻🇳 |
| German | 🇩🇪 |
| Caribbean | 🇯🇲 |
| American | 🇺🇸 |
| Mediterranean | 🌊 |
| British | 🇬🇧 |
| Middle Eastern | 🇱🇧 |
| Turkish | 🇹🇷 |
| Moroccan | 🇲🇦 |
| Indonesian | 🇮🇩 |

## Implementation Notes (post-launch)

- Track via `cook_history` in RecipeStore (already exists as UserDefaults)
- Show badges on community profile card
- Badge unlock notification with haptic + confetti animation
- "X more Italian dishes to become an Italian Chef" progress hint
- Badges visible on community posts ("cooked by a Japanese Gourmet 🇯🇵")

## Where referrals count

Referrals only credit the referrer when the referred user:
1. Downloads the app
2. Performs a qualifying action (saves a recipe, creates a meal plan, or posts)
iOS app calls `verify_referral(email)` after qualifying action.
