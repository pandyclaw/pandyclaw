# Browser Profiles — OpenClaw

## Overview

OpenClaw manages 4 dedicated Chrome browser profiles, each running as an isolated Chrome instance with its own CDP port. All profiles are signed into `pandyclaw16@gmail.com` (Google services). Some sites use Anthony's main email for paid subscriptions (TradingView, WSJ) — those sessions are isolated to the Markets profile only.

## Profiles

### Personal (Blue `#4285F4`) — Port 18801
| Tab | URL | Auth |
|-----|-----|------|
| Gmail | mail.google.com | pandyclaw16 |
| Google Drive | drive.google.com | pandyclaw16 |
| YouTube | youtube.com | pandyclaw16 |
| Google Calendar | calendar.google.com | pandyclaw16 |
| Google Keep | keep.google.com | pandyclaw16 |

### Research (Green `#34A853`) — Port 18802
| Tab | URL | Auth |
|-----|-----|------|
| Google Search | google.com | — |
| Reddit | reddit.com | pandyclaw16 |
| X (Twitter) | x.com | pandyclaw16 |
| Hacker News | news.ycombinator.com | — |
| GitHub | github.com | pandyclaw16 |
| ChatGPT | chatgpt.com | pandyclaw16 |

### AI Research (Purple `#9B59B6`) — Port 18804
| Tab | URL | Auth |
|-----|-----|------|
| Claude.ai | claude.ai | pandyclaw16 |
| ArXiv | arxiv.org | — |
| Hugging Face | huggingface.co | pandyclaw16 |
| Google Scholar | scholar.google.com | — |
| Papers With Code | paperswithcode.com | — |

### Markets (Yellow `#FBBC05`) — Port 18803
| Tab | URL | Auth |
|-----|-----|------|
| TradingView (x2) | tradingview.com/chart | main email (paid) |
| Futubull | futunn.com | pandyclaw16 |
| Yahoo Finance | finance.yahoo.com | — |
| WSJ | wsj.com | main email (paid) |
| Google Finance | google.com/finance | — |
| Fear & Greed Index | alternative.me/crypto/fear-and-greed-index | — |
| Finviz | finviz.com/map.ashx | — |
| Bloomberg | bloomberg.com | — |

## Commands

### Start / Stop
```bash
# Start a profile
openclaw browser start --browser-profile <name>

# Stop a profile
openclaw browser stop --browser-profile <name>

# Start all
for p in personal research ai-research markets; do
  openclaw browser start --browser-profile $p
done

# Stop all
for p in personal research ai-research markets; do
  openclaw browser stop --browser-profile $p
done
```

### View Status
```bash
openclaw browser profiles          # List all profiles + status
openclaw browser tabs --browser-profile <name>  # List open tabs
```

### Navigation & Tabs
```bash
openclaw browser open <url> --browser-profile <name>       # New tab
openclaw browser navigate <url> --browser-profile <name>   # Current tab
openclaw browser focus <tab-id> --browser-profile <name>   # Switch tab
openclaw browser close <tab-id> --browser-profile <name>   # Close tab
```

### Reading Page Data
```bash
openclaw browser snapshot --browser-profile <name>         # AI-readable page content
openclaw browser screenshot --browser-profile <name>       # Visual screenshot
openclaw browser snapshot --format aria --browser-profile <name>  # Accessibility tree
```

### Interaction
```bash
openclaw browser click <ref> --browser-profile <name>
openclaw browser type <ref> "text" --browser-profile <name>
openclaw browser fill --fields '[{"ref":"1","value":"query"}]' --browser-profile <name>
openclaw browser press Enter --browser-profile <name>
```

## Security Notes

- **Main email isolation:** TradingView and WSJ in the Markets profile use Anthony's main email (paid subs). No Google account session for the main email exists in any profile — only `pandyclaw16@gmail.com` Google sessions.
- **No password storage:** Claude.ai and ChatGPT are signed in but passwords are not saved in the browser.
- **Cookie clearing:** `openclaw browser cookies --browser-profile <name> --clear` wipes all sessions for a profile.
- **Agents should NEVER** navigate to account settings, password pages, or attempt to sign into new services using stored Google sessions.
- **NEVER click external links** on Reddit, X, or Hacker News — phishing/malware risk. Read content on-platform only.
- **Domain allowlist enforced** — agents can only navigate to pre-approved domains. See `~/.openclaw/workspace-cleo/BROWSER_OPS.md` for the full allowlist.
- **Full security & research protocol:** `~/.openclaw/workspace-cleo/BROWSER_OPS.md`

## Maintenance

### Chrome Flag Patch
The following deprecated Chrome flags were removed from OpenClaw's dist files to suppress the "unsupported command-line flag" banner:
- `--disable-blink-features=AutomationControlled`
- `--disable-session-crashed-bubble`
- `--hide-crash-restore-bubble`

**Files patched:**
- `/opt/homebrew/lib/node_modules/openclaw/dist/chrome-*.js`
- `/opt/homebrew/lib/node_modules/openclaw/dist/plugin-sdk/chrome-*.js`

These patches revert on OpenClaw update. Re-apply by removing those lines.

## Agent Usage

Agents should use browser profiles matching their role:
- **Research Manager** → `research` profile
- **AI Research Manager** → `ai-research` profile
- **Markets Manager** → `markets` profile
- **Cleo** → can access any profile for coordination
- **Reporter** → `research` + `markets` for data gathering
