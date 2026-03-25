# Pulse News iOS — Build Report

## Overview
Native iOS port of the Pulse News web app, built with SwiftUI targeting iOS 17+.

## Setup Instructions

### Open in Xcode
```bash
open PulseNews/PulseNews.xcodeproj
```

### Requirements
- **Xcode 15.0+** (for iOS 17 SDK + Swift Charts)
- **iOS 17.0+** deployment target
- **No external dependencies** — everything uses Apple frameworks

### First Run
1. Open the `.xcodeproj` in Xcode
2. Select a simulator (iPhone 15 Pro recommended) or your device
3. Set your development team in Signing & Capabilities (if running on device)
4. Build & Run (⌘R)

The app ships with 10 bundled sample cards — no backend needed.

## Architecture

### Project Structure
```
PulseNews/
├── PulseNewsApp.swift          — App entry, onboarding gate
├── ContentView.swift           — Tab navigation (Feed, Saved, Profile)
├── Models/
│   ├── NewsCard.swift          — Card model with Visual union type
│   ├── Topic.swift             — 8 topic categories with colors
│   └── UserPreferences.swift   — Preference struct
├── Views/
│   ├── Onboarding/
│   │   └── OnboardingView.swift    — Topic picker grid (2+ required)
│   ├── Feed/
│   │   ├── FeedView.swift          — Main view with topic filters
│   │   ├── CardView.swift          — Individual card rendering
│   │   └── SwipeCardStack.swift    — Tinder-style card stack + gestures
│   ├── Detail/
│   │   └── ArticleDetailView.swift — Full article with hero visual
│   ├── Saved/
│   │   └── SavedView.swift         — Saved articles list
│   ├── Profile/
│   │   └── ProfileView.swift       — Edit topics, TTS speed, stats
│   └── Components/
│       ├── AudioPlayerView.swift   — TTS player bar
│       ├── CategoryBadge.swift     — Colored topic badge
│       ├── ChartView.swift         — Bar, Area, Line, Donut (Swift Charts)
│       └── VisualContent.swift     — Visual type router + Map/Infographic
├── Services/
│   ├── FeedService.swift           — Protocol-based, bundled JSON impl
│   ├── TTSService.swift            — AVSpeechSynthesizer wrapper
│   └── PreferencesService.swift    — UserDefaults persistence
└── Resources/
    └── SampleCards.json            — 10 cards matching web app
```

### Frameworks Used
| Framework | Purpose |
|-----------|---------|
| SwiftUI | All UI |
| Charts | Bar, area, line, donut charts on cards |
| MapKit | Map visuals (EU AI Act story) |
| AVFoundation | Text-to-speech via AVSpeechSynthesizer |

### Key Design Decisions

**Swipe Cards** — `DragGesture` with rotation (±12°), spring animations, 80px threshold. Stack shows 3 cards with scale/offset depth effect. INTERESTED/SKIP overlays fade in proportionally to drag distance. Haptic feedback on swipe completion.

**Visual System** — Tagged union (`Visual` enum) with 4 types: stat, chart, infographic, map. Custom `Codable` implementation for JSON deserialization. Each type has a dedicated SwiftUI view.

**FeedService Protocol** — `BundledFeedService` loads from JSON bundle. Swap to `APIFeedService` later by conforming to `FeedServiceProtocol`.

**Persistence** — `PreferencesService` wraps UserDefaults with `@Published` properties. Keys match the web app (`pulse-onboarded`, `pulse-topics`, `pulse-saved`, `pulse-tts-speed`).

**TTS** — `AVSpeechSynthesizer` is completely free and built into iOS. Supports play/pause/stop and speed cycling (1x, 1.5x, 2x). Prefers enhanced voices when available.

## Design Tokens
| Token | Value |
|-------|-------|
| Background | `#0a0a0a` |
| Card surface | `#18181b` (zinc-900) |
| Text primary | white |
| Text secondary | `#a1a1aa` (zinc-400) |
| Text tertiary | `#71717a` (zinc-500) |
| Accent | `#34d399` (emerald-400) |
| Danger | `#ef4444` (red-500, PULSE brand) |

## Adding API Support Later
1. Create a new class conforming to `FeedServiceProtocol`
2. Implement `fetchCards()` and `fetchCard(id:)` with URLSession
3. Swap `BundledFeedService.shared` references to your new service
4. The JSON schema matches `SampleCards.json` — your API should return the same shape

## Sample Data
All 10 cards from the web app are included with full content:
1. S&P 500 rate cut rally (area chart)
2. Bitcoin ETF inflows (bar chart)
3. Claude 4.6 1M context (infographic comparison)
4. NVIDIA earnings (bar chart)
5. Ethereum restaking (donut chart)
6. Stripe AI billing (infographic features)
7. EU AI Act (map visual)
8. GitHub Copilot X (stat visual)
9. Ozempic Alzheimer's study (stat visual)
10. AI coloring books KDP (stat visual)
