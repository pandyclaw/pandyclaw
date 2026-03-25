# MCPGuard — Full Product Build Report

**Date**: 2026-03-25
**Status**: Complete — build passes clean
**Port**: 3010

---

## Pages Built

### 1. Landing Page (`/`)
- Hero with radial gradient, version badge, dual CTA buttons
- Social proof bar (Anthropic, OpenAI, Vercel, Cloudflare, AWS)
- Stats section (12,400+ servers scanned, 38,000+ vulns found, 9,200+ fixes)
- 6-card feature grid: Auth Audit, TLS, Rate Limiting, Input Validation, Capabilities, Headers
- How It Works — 3-step flow (Enter URL → We Scan → Get Report)
- Pricing section: Free ($0), Pro ($19/mo), Team ($49/mo) with feature lists
- Footer with nav links

### 2. Scan Page (`/scan`)
- URL input with full validation (URL constructor + protocol check)
- 5-step animated scan progress: DNS Resolve → Port Check → Protocol Handshake → Auth Probe → Capability Audit
- SVG score circle with animated fill and letter grade
- Findings grouped by severity (Critical, High, Medium, Low, Info) — expandable with remediation
- Pass/Fail checklist: Authentication, TLS, Rate Limiting, Input Validation, Capability Restrictions
- Industry average comparison bars (your score vs. avg 54)
- Export JSON button (downloads structured report)
- Rescan button
- Pro upsell CTA

### 3. API Route (`/api/scan`)
- Rate limited: 3 scans/min per IP
- SSRF protection via ssrf-check.ts (blocks private IPs, internal ranges)
- Input sanitization (strips non-printable characters)
- URL format validation
- **Simulated scan engine** — deterministic hash-based findings generator:
  - TLS check (protocol + cert expiry)
  - Authentication check (~33% chance no auth)
  - Rate limiting detection
  - Input validation assessment
  - Capability restriction audit
  - Security headers analysis
  - Protocol version check
  - Error verbosity check
  - Hostname/port-specific findings
- Returns: `{ url, score, grade, findings[], checklist[], scannedAt }`

### 4. Dashboard (`/dashboard`)
- Quick stats cards: Total Scans, Avg Score, Critical Findings
- Recharts line chart showing score trend over time
- Recent scans table with URL, score, grade, date
- "Schedule Recurring Scan" CTA (mock — upgrade to Pro)

### 5. Learn Page (`/learn`)
- 8 common vulnerabilities with severity badges, descriptions, and fixes
- 4 best practice categories (Auth, Transport, Input/Output, Operations)
- 4 step-by-step setup guides (Authentication, TLS, Rate Limiting, Capabilities)
- CTA linking to scanner

## Security

- **HSTS**: `max-age=31536000; includeSubDomains`
- **CSP**: `default-src 'self'; script-src 'self' 'unsafe-inline' 'unsafe-eval'; ...`
- **X-Frame-Options**: DENY
- **X-Content-Type-Options**: nosniff
- **Referrer-Policy**: strict-origin-when-cross-origin
- **Permissions-Policy**: camera=(), microphone=(), geolocation=()
- **SSRF Protection**: Blocks private IPs (127.x, 10.x, 172.16-31.x, 192.168.x, 169.254.x, ::1, fc/fd, fe80)
- **Rate Limiting**: 3 req/min per IP (in-memory)
- **Input Sanitization**: Non-printable character stripping

## Tech Stack
- Next.js 16.2.1 + React 19 + TypeScript (strict)
- Tailwind CSS 4 (dark theme, emerald accent)
- Recharts (dashboard charts)

## Navigation
- Sticky nav bar on all pages: Home, Scan, Dashboard, Learn
- Consistent dark theme throughout

## Build Output
```
Route (app)
├ ○ /           (static)
├ ○ /dashboard  (static)
├ ○ /learn      (static)
├ ○ /scan       (static)
└ ƒ /api/scan   (dynamic)
```
