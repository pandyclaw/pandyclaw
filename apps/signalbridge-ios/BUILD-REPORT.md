# SignalBridge iOS — Build Report

**Date**: 2026-03-25
**Status**: BUILD SUCCEEDED
**Platform**: iOS 17+ (SwiftUI)
**Swift**: 5.9 | **Xcode**: 16.0+
**Bundle ID**: com.pandyclaw.SignalBridge

---

## Overview

SignalBridge is a SwiftUI iOS app that bridges prediction market odds with stock technical analysis signals. When prediction markets and technical indicators agree on direction, the app surfaces **convergence alerts** — the core differentiator.

## Architecture

- **Pattern**: `@Observable` state management (iOS 17+), environment-injected stores
- **Navigation**: `TabView` → `NavigationStack` with value-based `navigationDestination`
- **Charts**: Swift Charts with dual-axis odds/price overlay, area gradients
- **Theme**: Zinc/emerald dark palette matching PandyClaw design system
- **Persistence**: `UserDefaults` for watchlist and alert configs

## File Structure

```
signalbridge-ios/
├── project.yml                           # xcodegen spec
├── SignalBridge.xcodeproj/               # Generated
├── BUILD-REPORT.md
└── SignalBridge/
    ├── SignalBridgeApp.swift              # @main entry
    ├── ContentView.swift                 # TabView (3 tabs)
    ├── Assets.xcassets/                  # AccentColor (emerald), AppIcon
    ├── Models/
    │   ├── Signal.swift                  # Core types (8 enums, 7 structs)
    │   ├── MockData.swift                # 10 signals ported from web app
    │   └── WatchlistStore.swift          # @Observable, persisted watchlist + alerts
    ├── Theme/
    │   └── Theme.swift                   # Zinc palette, direction/action/impact colors
    ├── Services/
    │   ├── SignalStore.swift             # @Observable, filtering, sorting
    │   └── ConvergenceEngine.swift       # Detects prediction+technical agreement
    └── Views/
        ├── Components/
        │   ├── DirectionBadge.swift      # Bullish/Bearish/Neutral capsule
        │   ├── SignalTypeBadge.swift      # Prediction/Technical/Convergence pill
        │   ├── StrengthGauge.swift       # Circular gauge (0-100)
        │   ├── ConfidenceBar.swift       # Gradient progress bar
        │   └── TrendIndicator.swift      # Up/down/flat arrow
        ├── Dashboard/
        │   ├── DashboardView.swift       # Main screen: filters + markets + signals
        │   ├── ConvergenceAlertBanner.swift  # Pulsing emerald alert banners
        │   ├── PredictionMarketRow.swift  # Horizontal card: question, YES/NO, volume
        │   └── StockSignalRow.swift      # Row: ticker, price, action, strength gauge
        ├── Detail/
        │   ├── SignalDetailView.swift    # Full signal page with all sections
        │   ├── OddsChartView.swift       # Dual-axis Swift Charts (odds + price)
        │   ├── ConfidenceBreakdownView.swift  # Stacked bar: PM vs Technical split
        │   └── CatalystTimelineView.swift # Vertical timeline with impact dots
        ├── Watchlist/
        │   ├── WatchlistView.swift       # Saved signals list with swipe actions
        │   └── AlertConfigSheet.swift    # Configure convergence/price/odds alerts
        └── Settings/
            └── SettingsView.swift        # Data sources, notifications, about
```

## Stats

| Metric | Value |
|--------|-------|
| Swift files | 24 |
| Lines of code | ~1,846 |
| Mock signals | 10 |
| Views | 16 |
| Models/Services | 8 |

## Mock Signals (10)

| ID | Title | Sector | Type | Direction | Strength |
|----|-------|--------|------|-----------|----------|
| sig-001 | Fed Rate Cut → Tech Rally | Technology | Convergence | Bullish | 87 |
| sig-002 | Election Odds → Defense | Defense | Prediction | Bullish | 74 |
| sig-003 | NVDA Earnings Beat | Technology | Convergence | Bullish | 91 |
| sig-004 | Gold Mean Reversion | Commodities | Technical | Bearish | 69 |
| sig-005 | Energy → Utilities Rotation | Energy | Prediction | Bearish | 62 |
| sig-006 | AI Chip Ban Dropping → Semis | Technology | Convergence | Bullish | 79 |
| sig-007 | Healthcare Bill → Pharma | Healthcare | Prediction | Bullish | 66 |
| sig-008 | Inflation Fading → Bonds | Fixed Income | Convergence | Bullish | 72 |
| sig-009 | China Stimulus → EM | Emerging Markets | Prediction | Bullish | 58 |
| sig-010 | Bitcoin ETF → Crypto | Crypto | Technical | Bullish | 83 |

## Key Features

1. **Convergence Alerts**: Pulsing emerald banners when prediction market odds and technical indicators agree on direction with strength > 65
2. **Dual-Axis Charts**: Swift Charts overlaying odds % (left axis, emerald area) with price (right axis, blue dashed line)
3. **Catalyst Timeline**: Vertical timeline with impact-coded dots (high=red, medium=yellow, low=blue)
4. **Watchlist**: Persisted via UserDefaults, swipe-to-remove, per-signal alert configuration
5. **Filter System**: Type filter chips (All/Convergence/Prediction/Technical) on dashboard
6. **Confidence Breakdown**: Stacked bar showing prediction market vs technical weight

## Build Command

```bash
cd /Users/pandy/PandyClaw/apps/signalbridge-ios
xcodegen generate
xcodebuild -project SignalBridge.xcodeproj -scheme SignalBridge \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' build
```

## Dependencies

- None (pure SwiftUI + Swift Charts, no SPM packages)
- xcodegen for project generation (`brew install xcodegen`)
