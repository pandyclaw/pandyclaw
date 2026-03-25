# Pulse News — Security Audit Report

**Date:** 2026-03-25
**Auditor:** Build Agent (Claude Opus 4.6)
**Scope:** All API routes, data handling, security headers, rate limiting, client-side forms

---

## Summary

10 issues identified across Pulse News. All have been fixed. The app is now hardened for production on Vercel.

---

## Issues Found & Fixed

### CRITICAL

| # | Issue | File | Fix |
|---|-------|------|-----|
| 1 | **Missing HSTS header** — No Strict-Transport-Security, browsers could connect over HTTP | `next.config.ts` | Added `Strict-Transport-Security: max-age=63072000; includeSubDomains; preload` |
| 2 | **No email length limit** — Could store arbitrarily long strings to disk | `api/subscribe/route.ts` | Added 254-char limit (RFC 5321 max) + client-side `maxLength` |
| 3 | **Race condition on subscriber writes** — Concurrent POSTs could clobber `subscribers.json` | `api/subscribe/route.ts` | Added promise-based write mutex to serialize file access |

### HIGH

| # | Issue | File | Fix |
|---|-------|------|-----|
| 4 | **No request body size guard** — Subscribe endpoint accepted unlimited JSON payloads | `api/subscribe/route.ts` | Added 1KB `Content-Length` check before parsing |
| 5 | **Rate limiter memory unbounded** — Attacker could exhaust memory by spoofing thousands of IPs | `lib/rate-limit.ts` | Added 10,000-entry store cap with LRU eviction |
| 6 | **No topic allowlist validation** — Feed API accepted any string as topic, could be used for probing | `api/feed/route.ts` | Added `VALID_CATEGORIES` set, reject unknown topics |

### MEDIUM

| # | Issue | File | Fix |
|---|-------|------|-----|
| 7 | **CSP allowed unsafe-eval** — Unnecessary for production Next.js builds | `next.config.ts` | Removed `unsafe-eval` from `script-src` |
| 8 | **Missing CSP directives** — No `base-uri`, `form-action`, or `object-src` restrictions | `next.config.ts` | Added `base-uri 'self'; form-action 'self'; object-src 'none'` |
| 9 | **Missing X-DNS-Prefetch-Control** — Browser could leak hostnames via DNS prefetch | `next.config.ts` | Added `X-DNS-Prefetch-Control: off` |

### LOW

| # | Issue | File | Fix |
|---|-------|------|-----|
| 10 | **Honeypot field missing from client form** — Server checked for `website` field but client never sent it | `email-capture.tsx` | Added hidden honeypot input with `aria-hidden`, off-screen positioning |

---

## Code Changes

### New file: `app/lib/client-ip.ts`
- Shared `getClientIp()` utility extracted from duplicated code in both API routes
- Handles `x-forwarded-for` (first IP only) and `x-real-ip` headers

### Modified: `app/lib/rate-limit.ts`
- Added `MAX_STORE_SIZE = 10_000` constant
- When store is at capacity, evicts oldest entry before inserting new key
- Prevents memory exhaustion from IP-spoofing attacks

### Modified: `app/api/subscribe/route.ts`
- Imports shared `getClientIp` from `lib/client-ip`
- `MAX_EMAIL_LENGTH = 254` (RFC 5321)
- `MAX_BODY_SIZE = 1024` (1KB payload limit)
- `MAX_SUBSCRIBERS = 50_000` (file size safety cap)
- Write mutex prevents concurrent file corruption
- Subscriber count cap prevents unbounded disk growth

### Modified: `app/api/feed/route.ts`
- Imports shared `getClientIp` from `lib/client-ip`
- `VALID_CATEGORIES` allowlist for topic validation
- `MAX_TOPICS = 8` cap on topic parameter count
- Rejects unknown topics with specific error message

### Modified: `next.config.ts`
- Added HSTS (2-year max-age, includeSubDomains, preload)
- Added `X-DNS-Prefetch-Control: off`
- Removed `unsafe-eval` from CSP `script-src`
- Added `base-uri 'self'`, `form-action 'self'`, `object-src 'none'` to CSP

### Modified: `app/email-capture.tsx`
- Added hidden honeypot `<input name="website">` with `aria-hidden`, `tabIndex={-1}`, off-screen CSS
- Added `maxLength={254}` to email input
- Sends honeypot value in POST body when filled (bot detection)

---

## Security Posture: Final

| Category | Status |
|----------|--------|
| Input validation | All inputs validated, length-bounded, allowlisted |
| Rate limiting | Applied to all routes, store size capped |
| CORS | Default same-origin (Next.js) |
| XSS prevention | CSP blocks external scripts, no `unsafe-eval` |
| Clickjacking | X-Frame-Options: DENY + frame-ancestors: none |
| Transport security | HSTS with preload |
| Bot protection | Honeypot field on subscribe form |
| Data integrity | Write mutex on subscriber file |
| Error handling | All routes catch errors, return generic messages |
| PII handling | Only email stored, no IP logging to disk |

**Build status:** Passes clean (`next build` — 0 errors, 0 warnings)

---

## Other Apps: Backend Assessment

### MCPGuard (`apps/mcpguard`) — Port 3010
**Status:** Production-ready, solid security
- Has rate limiting (3 scans/hour), SSRF prevention, URL validation, input sanitization
- **Needs:** HSTS header missing from `next.config.ts`, rate limiter lacks store size cap (same issue as Pulse had), CSP has `unsafe-eval`
- **Backend work:** Scan API is complete. Could benefit from scan result caching and a `/api/health` endpoint.

### SignalBridge (`apps/signalbridge`) — Port 3011
**Status:** Landing page only, no backend
- Pure marketing page with "Coming Soon" badge
- **Needs:** Full backend — API routes for prediction signals, quant overlays, alert subscriptions. Will need auth, rate limiting, external data integration.

### ContextKit (`apps/contextkit`) — Port 3012
**Status:** Landing page only, no backend
- Marketing page for a Python CLI tool
- **Needs:** If this stays as a marketing page, just needs security headers. If it gets API features (token counting, context preview), will need rate limiting and input validation.
