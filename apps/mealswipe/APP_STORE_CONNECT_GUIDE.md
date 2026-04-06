# MealSwipe — App Store Connect Setup Guide

## Step 1: Create App in App Store Connect

1. Go to https://appstoreconnect.apple.com
2. Click **+** → **New App**
3. Fill in:
   - **Platform:** iOS
   - **Name:** MealSwipe - Recipe Discovery
   - **Primary Language:** English (US)
   - **Bundle ID:** com.pandyclaw.MealSwipe
   - **SKU:** mealswipe-001

---

## Step 2: App Information

**App Name:** MealSwipe - Recipe Discovery
**Subtitle:** Swipe. Cook. Eat Well.
**Category:** Food & Drink
**Secondary Category:** Lifestyle

**Keywords (100 chars):**
```
recipe,meal,cooking,food,swipe,cuisine,discover,chef,healthy,quick,dinner,lunch
```

**App Store Description:**
```
Discover your next favorite meal, one swipe at a time.

MealSwipe is the Uber Eats of home cooking — browse beautiful recipe cards by mood, cuisine, and dietary preference. When something catches your eye, tap in for full ingredients, step-by-step instructions, and a guided cooking mode.

BROWSE BY MOOD
• Healthy — light, nutritious, fresh
• Quick — under 30 minutes
• Comforting — cozy, hearty, nostalgic
• Adventurous — global, bold, exciting

DISCOVER 700+ RECIPES
• 18 world cuisines: Italian, Japanese, Mexican, Korean, Thai, Indian, French, Vietnamese, Peruvian, and more
• Dietary filters: Gluten-Free, Vegan, Vegetarian, Dairy-Free
• Trending this week and new arrivals

MEAL PREP MADE EASY
• Plan your full week: Breakfast, Lunch, and Dinner
• Smart grocery list with ingredients organized by category
• One-tap export to share your shopping list

COOK WITH CONFIDENCE
• Step-by-step guided cooking mode
• Hands-free, large text, built-in timers
• Save favorites to your personal cookbook

Your next great meal is one swipe away. Download MealSwipe and start cooking.
```

**Promotional Text (170 chars):**
```
700+ recipes from 18 cuisines. Browse by mood, filter by diet, plan your week. The Uber Eats experience — for your own kitchen.
```

**What's New (v1.0):**
```
Welcome to MealSwipe! 

• Browse 700+ recipes from 18 world cuisines
• Swipe-to-discover cards with real food photography
• Filter by mood (Healthy, Quick, Comforting, Adventurous)
• Dietary filters: Gluten-Free, Vegan, Vegetarian, Dairy-Free
• Weekly meal planner with smart grocery lists
• Guided step-by-step cooking mode
• Save favorites to your personal cookbook
```

---

## Step 3: Create Subscription Products

Go to **Features** → **In-App Purchases** → **+** for each:

### Product 1: MealSwipe Plus Monthly
- **Reference Name:** MealSwipe Plus Monthly
- **Product ID:** com.pandyclaw.MealSwipe.plus.monthly
- **Type:** Auto-Renewable Subscription
- **Subscription Group:** MealSwipe Premium
- **Duration:** 1 Month
- **Price:** $4.99
- **Free Trial:** 7 Days
- **Display Name:** MealSwipe Plus
- **Description:** Unlimited swipes, meal planner, and grocery lists

### Product 2: MealSwipe Plus Yearly
- **Reference Name:** MealSwipe Plus Yearly
- **Product ID:** com.pandyclaw.MealSwipe.plus.yearly
- **Type:** Auto-Renewable Subscription
- **Subscription Group:** MealSwipe Premium
- **Duration:** 1 Year
- **Price:** $34.99
- **Free Trial:** 7 Days
- **Display Name:** MealSwipe Plus (Annual)
- **Description:** Best value — save 42% vs monthly

### Product 3: MealSwipe Pro Monthly
- **Reference Name:** MealSwipe Pro Monthly
- **Product ID:** com.pandyclaw.MealSwipe.pro.monthly
- **Type:** Auto-Renewable Subscription
- **Subscription Group:** MealSwipe Premium
- **Duration:** 1 Month
- **Price:** $9.99
- **Free Trial:** 7 Days
- **Display Name:** MealSwipe Pro
- **Description:** Everything in Plus, plus nutrition tracking and family scaling

### Product 4: MealSwipe Pro Yearly
- **Reference Name:** MealSwipe Pro Yearly
- **Product ID:** com.pandyclaw.MealSwipe.pro.yearly
- **Type:** Auto-Renewable Subscription
- **Subscription Group:** MealSwipe Premium
- **Duration:** 1 Year
- **Price:** $69.99
- **Free Trial:** 7 Days
- **Display Name:** MealSwipe Pro (Annual)
- **Description:** Best value Pro plan — save 42%

---

## Step 4: Privacy Policy URL

Host the privacy policy at: **https://pandyclaw.github.io/mealswipe-privacy/**

To set this up:
1. Create GitHub repo: `pandyclaw/mealswipe-privacy` (public)
2. Upload `privacy-policy.html` (already written at ~/PandyClaw/apps/mealswipe/privacy-policy.html)
3. Go to repo Settings → Pages → Deploy from main branch
4. URL becomes: https://pandyclaw.github.io/mealswipe-privacy/

Or simpler: use https://app.termly.io (free privacy policy generator + hosting)

---

## Step 5: Support URL

Set support URL to: https://pandyclaw.github.io/mealswipe-privacy/support.html
(Or just use a mailto: link or your personal domain)

---

## Step 6: Screenshots (Required)

Take screenshots at iPhone 16 (6.1") — 1179×2556px

**Required 6 screenshots:**
1. Home feed — shows UberEats-style discovery with food photos
2. Discover tab — shows swipe card with recipe name and details
3. Recipe detail — shows ingredients and steps
4. Meal Prep — shows weekly planner
5. Grocery List — shows organized shopping list
6. Settings/Paywall — shows subscription options

To take them: In Xcode → Simulator → File → Save Screen (⌘S)

---

## Step 7: Age Rating

Complete the questionnaire — answer **No** to everything. Rating: **4+**

---

## Step 8: App Review Information

**Demo Account:** Not required (no sign-in needed)

**Review Notes:**
```
MealSwipe is a recipe discovery app that uses swipe-based navigation.

KEY FEATURES TO REVIEW:
1. Home tab — Uber Eats-style recipe feed with real Unsplash food photography
2. Discover tab — Tinder-style swipe cards for recipe discovery
3. Meal Prep tab — Weekly planner with grocery list generation  
4. Cookbook tab — Saved recipes

SUBSCRIPTION INFO:
- App uses StoreKit 2 for in-app subscriptions
- Free tier: 10 swipes/day, view all content
- Free 7-day trial on all plans
- No account creation required

NOTES:
- Requires internet for food photography (Unsplash API)  
- All recipe data is bundled (works offline for browsing)
- No user accounts, no personal data collected
```

---

## Step 9: Archive & Upload

In Xcode:
1. Set scheme to **Release** (Product → Scheme → Edit Scheme → Run → Build Configuration: Release)
2. Select **Any iOS Device (arm64)** as destination
3. Product → **Archive**
4. When archive opens → **Distribute App** → **App Store Connect** → **Upload**
5. Follow prompts (auto-sign or manual signing)

---

## Checklist Before Submit

- [ ] All 4 subscription products created in App Store Connect
- [ ] Privacy policy publicly accessible at a URL
- [ ] 6 screenshots at 1179×2556 uploaded
- [ ] App icon 1024×1024 in asset catalog
- [ ] Version 1.0, Build 1
- [ ] Age rating completed
- [ ] Support URL set
- [ ] Description and keywords filled in
- [ ] Submit for review
