# MealSwipe — "Uber Eats for Home Cooking"

Build a full iOS app in SwiftUI at ~/PandyClaw/apps/mealswipe/

## Concept
An app that feels like Uber Eats but for cooking at home. Users pick their mood, swipe through recipe cards, and get a personalized meal to cook. No ordering — just inspiration + instructions.

## Core User Flow
1. **Mood Selection Screen** — Daily tap-in. Large, beautiful mood cards:
   - 🥗 Healthy (light, nutritious, fresh)  
   - 🌍 Adventurous (global, exotic, bold flavors)
   - 🍜 Comforting (cozy, hearty, nostalgic)
   - ⚡ Quick (under 30 min, minimal ingredients)

2. **Recipe Feed** — Tinder/Uber Eats style swipe cards:
   - Full-bleed food photography (from Unsplash API or bundled images)
   - Card shows: recipe name, cuisine type, prep time, difficulty, rating
   - Swipe right = save/like, swipe left = skip
   - Tap card = full recipe detail

3. **Recipe Detail Screen** — Restaurant-menu style:
   - Hero image
   - Key stats: time, servings, difficulty, calories
   - Ingredients list (with checkboxes for shopping mode)
   - Step-by-step instructions
   - "Start Cooking" button that activates step-by-step mode

4. **Saved Recipes / My Cookbook** — All liked recipes organized by mood category

5. **Step-by-Step Cooking Mode** — Fullscreen, large text, hands-free friendly:
   - One step at a time
   - Timer integration where needed
   - "Done" button advances to next step

## Design Language
- Deep dark background (#0A0A0A or similar)
- Vibrant food photography as focal point
- Card-based UI with generous rounded corners (20pt+)
- Smooth swipe animations (spring physics)
- Color-coded mood categories:
  - Healthy: #4CAF50 (green)
  - Adventurous: #FF6B35 (orange)
  - Comforting: #8B4513 (warm brown)
  - Quick: #2196F3 (blue)
- Typography: SF Pro, large weights, high contrast

## Tech Stack
- SwiftUI only (no UIKit unless forced)
- No external dependencies (use built-in frameworks)
- Data: bundled JSON with 40+ recipes (create realistic fake data)
- Images: SF Symbols + gradient placeholders (no real API needed for MVP)
- Animations: SwiftUI spring animations for all card interactions
- Local persistence: @AppStorage or UserDefaults for saved recipes + today's mood

## Recipe Data Requirements
Include 40+ recipes across all 4 mood categories (10+ per category):

**Healthy examples:** Greek salmon bowl, Avocado toast with egg, Thai mango salad, Quinoa veggie stir-fry, Cucumber gazpacho

**Adventurous examples:** Korean bibimbap, Moroccan lamb tagine, Japanese ramen from scratch, Vietnamese banh mi, Ethiopian injera with lentils, Peruvian ceviche

**Comforting examples:** Creamy chicken carbonara, French onion soup, Mac and cheese, Beef bourguignon, Pot roast, Banana bread

**Quick examples:** Shakshuka, Quesadillas, BLT sandwich, Stir-fried rice, Omelette, Caprese salad

Each recipe needs:
- name, cuisine, moodCategory, prepTime (min), cookTime (min), difficulty (1-3), calories, servings
- ingredients: [{amount, unit, name}]
- steps: [string]
- tags: [string]
- imageName: String (use descriptive names, we'll add SF Symbol fallbacks)

## Key Animations to Implement
1. Card swipe: drag gesture with rotation + fade, spring snap-back if not committed
2. Mood selection: scale + color transition when tapped
3. Recipe card stack: peek 2-3 cards below top card
4. Screen transitions: matched geometry for card → detail

## Project Setup
- Bundle ID: com.pandyclaw.MealSwipe
- Target: iOS 17+, iPhone only
- App icon: fork + heart or similar (use asset catalog)
- Create Xcode project at ~/PandyClaw/apps/mealswipe/MealSwipe.xcodeproj

## Deliverables
1. Complete Xcode project that builds successfully
2. All 5 main screens implemented
3. 40+ recipe dataset
4. Core swipe animation working
5. Navigation between all screens
6. README.md with setup instructions

Build it. Make it feel premium. The swiping experience is the core — it needs to feel buttery smooth.
