# MealSwipe

**Uber Eats for Home Cooking** — Swipe through beautiful recipe cards, save your favorites, and cook step-by-step.

## Features

- **Mood Selection** — Pick your vibe: Healthy, Adventurous, Comforting, or Quick
- **Tinder-Style Swiping** — Swipe right to save, left to skip. Spring physics, rotation, peek stack
- **Recipe Details** — Full ingredient list with checkboxes, step-by-step instructions
- **My Cookbook** — All saved recipes organized by mood with filter chips
- **Cooking Mode** — Fullscreen step-by-step with built-in timer
- **44 Recipes** across 4 categories with realistic ingredients and instructions

## Setup

1. Open `MealSwipe/MealSwipe.xcodeproj` in Xcode 15+
2. Select an iPhone simulator (iOS 17+)
3. Build and run (Cmd+R)

No dependencies. No API keys. Everything is bundled.

## Tech

- SwiftUI + @Observable (iOS 17)
- Spring animations for card physics
- UserDefaults for persistence
- Bundled JSON recipe data
- SF Symbols for food imagery with gradient placeholders

## Bundle ID

`com.pandyclaw.MealSwipe`
