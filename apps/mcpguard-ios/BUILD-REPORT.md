# MCPGuard iOS — Build Report

**Date:** 2026-03-25
**Status:** BUILD SUCCEEDED
**Target:** iOS 17+ (iPhone & iPad)
**Xcode:** 16.0+ / Swift 5
**Simulator:** iPhone 17 (iOS 26.4)

## Architecture

```
MCPGuard/
├── MCPGuard.xcodeproj/
│   └── project.pbxproj
└── MCPGuard/
    ├── MCPGuardApp.swift          # App entry point, dark mode forced
    ├── ContentView.swift          # TabView (Dashboard, Scanner, Learn, Settings)
    ├── Theme/
    │   └── Theme.swift            # Zinc/emerald color system
    ├── Models/
    │   ├── ScanResult.swift       # Finding, ChecklistItem, ScanResult, Severity
    │   └── MockData.swift         # 6 mock scans + trend data (matches web app)
    ├── Services/
    │   └── ScanEngine.swift       # Deterministic scan logic (port of route.ts)
    ├── Views/
    │   ├── Dashboard/
    │   │   └── DashboardView.swift    # Stats cards, Swift Charts trend, scan history
    │   ├── Scanner/
    │   │   ├── ScannerView.swift      # URL input, animated 5-step progress
    │   │   ├── ScoreCircleView.swift  # Animated score ring (0-100)
    │   │   └── ResultsDetailView.swift # Checklist, findings by severity, comparison bars
    │   ├── Learn/
    │   │   └── LearnView.swift        # 8 vulns, 4 best practices, 4 setup guides
    │   └── Settings/
    │       └── SettingsView.swift     # Scan prefs, notifications, about
    └── Assets.xcassets/
        ├── AppIcon.appiconset/
        └── AccentColor.colorset/      # Emerald (#10b981)
```

## Features

### Dashboard
- **3 stat cards:** Total Scans, Avg Score, Critical Findings count
- **Score trend chart:** Swift Charts `LineMark` + `AreaMark` with emerald gradient (7 data points, Mar 13–25)
- **Recent scans list:** 6 mock entries with URL, date, score/100, and letter grade (A–F) color-coded
- Tap any scan to navigate to full results detail

### Scanner
- URL text field with `https://` placeholder, keyboard type `.URL`
- **Animated 5-step progress:** DNS Resolve → Port Check → Protocol Handshake → Auth Probe → Capability Audit
- Each step shows checkmark (complete), spinner (active), or dimmed (pending)
- 3.5s simulated scan delay with 0.7s step transitions
- Results render inline after scan completes

### Results Detail
- **Score circle:** Animated `trim` ring with grade letter and score, color-coded (emerald/blue/yellow/orange/red)
- **Security checklist:** 5-item pass/fail grid (Auth, TLS, Rate Limiting, Input Validation, Capabilities)
- **Findings grouped by severity:** Critical → High → Medium → Low → Info
- Each finding is expandable with description + remediation in styled card
- **Severity badges:** Color-coded capsules (red/orange/yellow/blue/gray)
- **Industry comparison:** Animated bar chart (Your Score vs. Industry Average of 54)

### Learn
- **8 common vulnerabilities** with severity badges, descriptions, and fix instructions
- **4 best practice categories** in 2-column grid (Auth, Transport, I/O Safety, Ops)
- **4 step-by-step setup guides** with numbered steps

### Settings
- **Scan preferences:** Default HTTPS toggle, info findings toggle, scan depth picker (Quick/Standard/Deep)
- **Notifications:** Critical alerts, scan complete, weekly digest toggles
- **About:** Version, build, website link, privacy policy link
- **Data:** Clear scan history button
- All preferences persisted via `@AppStorage`

## Scan Engine Parity

The `ScanEngine.generateFindings(for:)` method is a direct Swift port of `route.ts`:

| Check                    | Logic                          | Penalty    |
|--------------------------|--------------------------------|------------|
| TLS encryption           | `scheme != "https"`            | -25 (crit) |
| Certificate expiry       | `hash % 7 == 0`               | -5 (med)   |
| Authentication           | `hash % 3 == 0` → no auth     | -30 (crit) |
| Basic Auth weakness      | `hash % 5 == 0`               | -3/-15     |
| Rate limiting            | `hash % 4 == 0` → none        | -12 (high) |
| Input validation         | `hash % 5 == 2` → insufficient| -12 (high) |
| Capability restrictions  | `hash % 6 == 0` → unrestricted| -20 (crit) |
| Broad resource scope     | `hash % 8 == 0`               | -7 (med)   |
| Security headers         | Multiple hash checks           | -3 each    |
| Protocol version         | `hash % 9 == 0`               | -5 (med)   |
| Verbose errors           | `hash % 11 == 0`              | -3 (low)   |
| Localhost binding        | hostname check                 | info       |
| Non-standard port        | port check                     | info       |

**Grade scale:** A (80+), B (60–79), C (40–59), D (20–39), F (0–19)
**Deterministic hash:** Same `hash * 31 + charCode` algorithm as web app — same URL produces same results.

## Mock Data (6 scans)

| URL                              | Score | Grade |
|----------------------------------|-------|-------|
| https://api.acme.io/mcp         | 82    | A     |
| https://mcp.internal.dev        | 54    | C     |
| https://tools.corp.net/v2       | 71    | B     |
| http://staging-mcp.local:8080   | 28    | D     |
| https://prod.mcp-server.com     | 91    | A     |
| https://beta.mcp-tools.io       | 63    | B     |

## Theme

- **Background:** Zinc 950 (`#0d0d12`)
- **Cards:** Zinc 900/50% opacity with zinc 800 border
- **Accent:** Emerald 500 (`#10b981`)
- **Dark mode only** — forced via `.preferredColorScheme(.dark)`
- Grade colors: A=emerald, B=blue, C=yellow, D=orange, F=red

## Dependencies

- **Zero external dependencies** — uses only SwiftUI, Swift Charts (built-in iOS 17+), and Foundation
- Bundle ID: `com.pandyclaw.mcpguard`
- Supports iPhone and iPad

## Build Verification

```
xcodebuild -project MCPGuard.xcodeproj -scheme MCPGuard \
  -destination 'platform=iOS Simulator,name=iPhone 17,OS=26.4' \
  -configuration Debug build

** BUILD SUCCEEDED **
```
