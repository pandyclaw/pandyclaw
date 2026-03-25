# ReviewBot iOS — Build Report

## Overview
ReviewBot is a SwiftUI iOS app for AI-powered review response management. Business owners can view reviews across platforms, generate AI responses with configurable tone, and manage their review response workflow.

## Setup Instructions

### Requirements
- Xcode 16+
- iOS 17+ deployment target
- macOS Sequoia (or compatible)

### Open & Build
```bash
open /Users/pandy/PandyClaw/apps/reviewbot-ios/ReviewBot/ReviewBot.xcodeproj
```

1. Open the `.xcodeproj` in Xcode
2. Select an iOS Simulator (iPhone 15 Pro recommended)
3. Set your Development Team in Signing & Capabilities (or leave blank for simulator)
4. Build & Run (Cmd+R)

**Note:** The project uses a hand-crafted `.pbxproj`. If Xcode has issues recognizing it, create a new Xcode project named "ReviewBot" (SwiftUI, iOS 17+), delete the generated files, and drag in all `.swift` files from the `ReviewBot/` directory. Add `SampleReviews.json` to the target's Copy Bundle Resources.

### Alternative: Swift Package (if .xcodeproj has issues)
1. Create new Xcode project: File > New > Project > iOS > App
2. Name: `ReviewBot`, Interface: SwiftUI, Language: Swift
3. Delete generated ContentView.swift
4. Drag all folders (Models, Views, Services, Resources) into the project
5. Ensure `SampleReviews.json` is in Copy Bundle Resources
6. Build & Run

## Architecture

### Project Structure
```
ReviewBot/
├── ReviewBotApp.swift          — App entry point, dark theme
├── ContentView.swift           — TabView (Dashboard/Reviews/Demo/Settings)
├── Models/
│   ├── Review.swift            — Review model with platform, rating, status
│   ├── BusinessProfile.swift   — Business config, tone, auto-response rules
│   └── ResponseTemplate.swift  — Template model for response generation
├── Views/
│   ├── Dashboard/
│   │   └── DashboardView.swift — Stats cards, Swift Charts, platform breakdown
│   ├── Reviews/
│   │   ├── ReviewsListView.swift    — Filterable list with search + pull-to-refresh
│   │   ├── ReviewDetailView.swift   — Full review + response + action buttons
│   │   └── ResponseEditorView.swift — Edit AI response, tone selector, regenerate
│   ├── Demo/
│   │   └── DemoView.swift      — Try it: paste review, pick tone, see AI response
│   ├── Settings/
│   │   ├── SettingsView.swift  — Business profile, auto-response, notifications
│   │   └── ToneConfigView.swift — Tone picker with live preview
│   └── Components/
│       ├── StarRating.swift     — Static + interactive star rating
│       ├── ReviewCard.swift     — Review preview card with status badge
│       ├── PlatformBadge.swift  — Google/Yelp/TripAdvisor badge
│       └── ResponsePreview.swift — AI response with typing animation
├── Services/
│   ├── ReviewService.swift      — Data store, stats, CRUD operations
│   ├── ResponseGenerator.swift  — Template-based response gen (4 tones × 5 ratings)
│   └── NotificationService.swift — Local push notification scheduling
├── Resources/
│   └── SampleReviews.json       — 16 mock reviews across 3 platforms
└── Assets.xcassets/
    ├── Emerald.colorset         — Brand emerald green (#34D77A)
    └── AccentColor.colorset     — Same emerald for system accent
```

### Features Implemented
1. **Dashboard** — 4 stat cards (total, avg rating, response rate, pending), Swift Charts bar chart for rating distribution, platform breakdown bars, recent reviews
2. **Reviews List** — Filter chips (platform, rating, status), search bar, pull-to-refresh, navigation to detail
3. **Review Detail** — Full review display, AI response generation, approve/publish workflow
4. **Response Editor** — Tone selector (Professional/Friendly/Casual/Empathetic), text editor, regenerate, character count
5. **Demo Mode** — Paste any review, pick stars + tone, generate response with typing animation, copy to clipboard
6. **Settings** — Business name/category, preferred tone config, auto-response toggles per rating tier, notification permissions, test notification
7. **Tone Config** — Visual tone picker with descriptions and live preview
8. **Haptics** — UINotificationFeedbackGenerator on generate, approve, publish; UIImpactFeedbackGenerator on tone/star selection
9. **Typing Animation** — Character-by-character response reveal in ResponsePreview
10. **Dark Theme** — zinc/emerald aesthetic throughout, forced dark mode

### Sample Data
16 reviews across Google (6), Yelp (5), TripAdvisor (5) with ratings 1-5 and mixed statuses (Pending, Drafted, Approved, Published).

### Tech
- SwiftUI with iOS 17+ features
- Swift Charts for dashboard visualization
- UserNotifications for local push
- No external dependencies
- MVVM-ish with `@EnvironmentObject` for shared state

## Status
Scaffolded and ready for Xcode build. All Swift source files are complete.
