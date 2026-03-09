# PandyClaw / OpenClaw — Filesystem Structure

## Agent Workspaces: ~/.openclaw/

```
~/.openclaw/
├── openclaw.json                    # Master config (agents, gateway, Discord, auth)
├── config.yaml                      # Tool config
├── agents/                          # Per-agent session data
│   ├── cleo/
│   ├── main/                        # Default (Pandy)
│   ├── build/
│   ├── research/
│   ├── operations/
│   ├── strategy/
│   ├── markets/
│   └── reporter/
├── workspace-cleo/                  # Cleo's workspace (CEO)
│   ├── IDENTITY.md                  # Architecture, communication protocol
│   ├── AGENTS.md                    # Hierarchy, lifecycle, reporting chain
│   ├── SOUL.md                      # Personality and values
│   ├── USER.md                      # Operator profile
│   ├── HEARTBEAT.md                 # Scheduled windows and scan rules
│   ├── REPORTING.md                 # Report formats, integrity checks, Reporter pipeline
│   ├── COMMS_PROTOCOL.md            # Discord posting standards
│   ├── SECURITY.md                  # Path boundaries, exec safety (updated: scan permissions, browser isolation)
│   ├── COMPLIANCE.md                # Violation types, enforcement
│   ├── MEMORY_RULES.md              # Knowledge layer rules
│   ├── PROJECT_RULES.md             # Project scaffolding rules
│   ├── QUEUE_RULES.md               # Task queue format
│   ├── EVENT_LOG_RULES.md           # Event logging rules
│   ├── SCHEDULING.md                # Daily schedule, pacing
│   ├── MEMORY_ARCHITECTURE.md       # Memory system design and cross-department sharing
│   ├── SITE_PLAYBOOKS.md            # Per-site scan playbooks (ArXiv, HuggingFace, etc.)
│   ├── discord-channels.json        # Channel IDs and routing
│   ├── departments/                 # Manager + Reporter department files
│   │   ├── build.md
│   │   ├── research.md
│   │   ├── markets.md
│   │   ├── strategy.md
│   │   ├── operations.md
│   │   ├── reporter.md
│   │   └── trader.md
│   ├── briefings/                   # Reporter-managed output
│   │   ├── high_signal.md           # Compressed operational timeline
│   │   ├── missions/                # Per-mission executive summaries
│   │   ├── daily/                   # Morning/evening briefs
│   │   └── alerts/                  # Category 4 critical alerts
│   ├── memory/                      # Knowledge layer
│   │   ├── automation/              # Build Manager domain
│   │   │   └── lessons-learned.md   # Durable lessons from build tasks
│   │   ├── research/                # Research Manager domain
│   │   │   └── lessons-learned.md   # Durable lessons from research tasks
│   │   ├── investing/               # Markets Manager domain
│   │   │   └── lessons-learned.md   # Durable lessons from markets tasks
│   │   ├── startups/                # Strategy Manager domain
│   │   │   └── lessons-learned.md   # Durable lessons from strategy tasks
│   │   ├── system/                  # Operations Manager domain
│   │   │   └── lessons-learned.md   # Durable lessons from ops tasks
│   │   ├── cross-department/        # Cross-department shared knowledge
│   │   ├── system-audits/           # System audit outputs (AI Research Manager)
│   │   └── archive/                 # Archived knowledge
│   ├── projects/                    # Active mission tracking
│   ├── queue/                       # Task queue
│   │   └── tasks.md
│   └── runtime/                     # Runtime state
│       ├── compliance.log
│       └── violation-state.json
├── workspace-reporter/              # Reporter's workspace (service agent)
│   ├── IDENTITY.md                  # Role, classification rules, output templates
│   ├── PIPELINE.md                  # Processing pipeline rules
│   ├── discord-config.md            # Channel routing and dual-bot architecture
│   └── inbox/                       # Async manager brief delivery (future)
├── workspace-concierge/             # Pandy workspace (default agent)
├── workspace-build/                 # Build Manager workspace
├── workspace-research/              # Research Manager workspace
├── workspace-operations/            # Operations Manager workspace
├── workspace-strategy/              # Strategy Manager workspace
└── workspace-markets/               # Markets Manager workspace
```

## Mission Control Data: ~/PandyClaw/data/

```
~/PandyClaw/data/
├── state.json                       # System state snapshot
├── missions/                        # All missions (JSON files)
├── briefings/
│   ├── daily/                       # Daily JSON briefs
│   └── opportunity/                 # Opportunity reports
├── pipeline/
│   └── opportunities.json           # Ranked opportunity list
├── config/
│   ├── discord-channels.json        # Channel IDs + routing (MC copy)
│   ├── discord-policy.json          # Publishing policy + classification
│   ├── capabilities.json            # Agent capabilities
│   ├── key-registry.json            # AI-readable key manifest (names, descriptions, NO values)
│   ├── trading-rules.json           # Trade proposal rules and limits
│   ├── schwab-auth.json             # Schwab OAuth token state
│   ├── schwab-rate-budget.json      # Schwab API rate limit tracking
│   └── watchlists/                  # Watchlist data files
├── trades/
│   ├── proposals/                   # Trade proposals by asset class
│   │   ├── stocks/                  # Stock proposals (*.json)
│   │   ├── options/                 # Options proposals (*.json)
│   │   └── futures/                 # Futures proposals (*.json)
│   ├── journal.json                 # Closed trade history
│   └── portfolio.json               # Current positions + cash
├── market-data/
│   ├── latest-quotes.json           # Real-time quotes cache
│   ├── vwap-status.json             # VWAP analysis state
│   └── daily-movers.json            # Daily movers/losers
├── logs/
│   └── activity.jsonl               # Append-only event log
└── .secrets/                        # Legacy (migrated to ~/.openclaw/secrets.json)
```

## Agent Hierarchy

```
Operator (Anthony)
  |
  Cleo (Opus) — CEO / orchestrator
  |
  +-- Build Manager (Opus) — architecture + code
  +-- Research Manager (Sonnet) — intelligence + analysis
  +-- Operations Manager (Sonnet) — infrastructure + monitoring
  +-- Strategy Manager (Sonnet) — business + monetization
  +-- Markets Manager (Sonnet) — investing + portfolio
  +-- Trading Manager (Sonnet) — trade proposals + risk
  +-- AI Research Manager (Sonnet) — AI/ML research + self-improvement
  +-- Reporter (Sonnet) — service agent, reporting + publishing
```

## Reporting Pipeline

```
Worker -> Manager -> Reporter -> Cleo (optional review) -> Discord / Briefings
```

Reporter classifies outputs into 4 categories:
1. Internal Only — project files only
2. Cleo Summary Only — briefings/ + high_signal
3. Discord Worthy — briefings/ + Discord publish
4. Attention Required — Cleo reviews, then Discord

## Applications

```
~/PandyClaw/app/        — Mission Control Production (port 3000)
~/mission-control/app/  — Mission Control Staging (port 3001)
~/PandyClaw/apps/       — Future apps go here (port 3002+)
```

Both MC apps share identical source code. Changes are tested on 3001 before pushing to 3000.

### New App Convention
- New apps: `~/PandyClaw/apps/[app-name]/`
- Project tracking: `~/PandyClaw/data/projects/[app-name]/`
- Mission Control stays at `~/mission-control/` (legacy path, do not move)
- Build Manager owns all app creation and builds
- Add to backup script + STRUCTURE.md + launchd plist before going live
