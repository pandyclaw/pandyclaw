# Mission Control V1 — Implementation Prompt

You are building Mission Control V1: the primary local-first control plane for an AI operating system called OpenClaw, running on a dedicated Mac mini. This is not a generic SaaS dashboard. This is an operator-grade command center for a structured multi-agent AI organization.

---

## STEP 0: INSPECT THE LOCAL ENVIRONMENT FIRST

Before writing any code, you MUST read and understand the real system. Do not assume anything. Read these files and directories:

```
~/.openclaw/openclaw.json                         — agent registry, model config, gateway config
~/.openclaw/workspace/IDENTITY.md                  — Cleo's role, architecture, model policy
~/.openclaw/workspace/COMPLIANCE.md                — violation types, enforcement levels
~/.openclaw/workspace/SCHEDULING.md                — daily schedule, quiet hours, jitter, pacing
~/.openclaw/workspace/REPORTING.md                 — return chain, report formats, Discord output policy, high-signal feed
~/.openclaw/workspace/MEMORY.md                    — long-term memory
~/.openclaw/workspace/MEMORY_RULES.md              — knowledge layer ownership, index rules, archive
~/.openclaw/workspace/QUEUE_RULES.md               — task queue structure
~/.openclaw/workspace/PROJECT_RULES.md             — project scaffolding, current_state.json, file maintenance
~/.openclaw/workspace/EVENT_LOG_RULES.md           — event log format
~/.openclaw/workspace/HEARTBEAT.md                 — heartbeat decision flow
~/.openclaw/workspace/queue/tasks.md               — global task queue
~/.openclaw/workspace/projects/PIPELINE.md         — mission pipeline
~/.openclaw/workspace/runtime/violation-state.json — compliance counters
~/.openclaw/workspace/runtime/compliance.log       — compliance log
~/.openclaw/workspace/briefings/high_signal.md     — high-signal feed
~/.openclaw/workspace/memory/system/events.log     — system event log
~/.openclaw/workspace/departments/*.md             — all 5 department definitions
~/.openclaw/workspace/memory/*/index.md            — all memory domain indexes

~/mission-control/state.json                       — current system state
~/mission-control/agents/*.json                    — agent definitions (old V0 format)
~/mission-control/missions/                        — missions by status folder
~/mission-control/briefings/daily/                 — daily briefing JSON files
~/mission-control/pipeline/opportunities.json      — opportunity pipeline
~/mission-control/ui/                              — existing V0 Express + vanilla HTML UI
~/mission-control/STRUCTURE.md                     — V0 filesystem structure
```

After reading, confirm what you found. Your implementation must be grounded in the real data model, real agent hierarchy, real file formats, and real operational rules — not assumptions.

---

## SYSTEM ARCHITECTURE CONTEXT

### Hierarchy

```
Operator (Anthony)
  |
  Cleo (CEO / Chief of Staff) — Sonnet 4.6, persistent, router only
  |
  +-- Build Manager     — Opus 4.6 (default), persistent, workspace-build
  +-- Research Manager   — Sonnet 4.6, persistent, workspace-research
  +-- Operations Manager — Sonnet 4.6, persistent, workspace-operations
  +-- Strategy Manager   — Sonnet 4.6, persistent, workspace-strategy
  +-- Markets Manager    — Sonnet 4.6, persistent, workspace-markets
```

- Cleo is a ROUTER and ORCHESTRATOR. She does not do production work. She delegates to managers.
- Managers are persistent agents with their own workspaces under `~/.openclaw/workspace-{name}/`
- Workers are ephemeral subagents spawned by managers. They do the actual work and terminate.
- Build Manager is the ONLY default Opus manager. All others run Sonnet.
- Workers always inherit Sonnet.

### Key Operational Rules

- Default state is IDLE. The system only works during scheduled windows or on operator command.
- Quiet hours: 23:00-05:45 PT (exception: 02:00-02:30 pre-market brief)
- All scheduled scans have jitter (+/-15-20 min)
- Opus is gated: only for operator-requested missions via Build Manager, never for background/scheduled work
- Secrets are never exposed to agents — only capability booleans
- Reporting chain: Worker -> Manager -> Cleo -> Mission Control files -> optionally Discord
- Mission completion requires integrity checks (see REPORTING.md)

### Data Sources (Canonical)

The single source of truth for each domain:

| Domain | Canonical Source |
|--------|-----------------|
| Agent registry | `~/.openclaw/openclaw.json` (agents.list) |
| Agent roles/departments | `~/.openclaw/workspace/departments/*.md` |
| Mission queue | `~/.openclaw/workspace/queue/tasks.md` |
| Project state | `~/.openclaw/workspace/projects/M00X-slug/current_state.json` |
| Project pipeline | `~/.openclaw/workspace/projects/PIPELINE.md` |
| Memory/knowledge | `~/.openclaw/workspace/memory/{domain}/index.md` + files |
| Events | `~/.openclaw/workspace/memory/system/events.log` |
| Compliance | `~/.openclaw/workspace/runtime/compliance.log` + `violation-state.json` |
| Briefings | `~/.openclaw/workspace/briefings/` |
| High-signal feed | `~/.openclaw/workspace/briefings/high_signal.md` |
| Schedule | `~/.openclaw/workspace/SCHEDULING.md` (static definition) |
| System state | `~/mission-control/state.json` (V0, to be extended) |
| Missions (V0) | `~/mission-control/missions/{status}/*.json` |

Mission Control reads from BOTH `~/.openclaw/workspace/` (the real agent workspace) AND `~/mission-control/` (the MC data layer). The API layer must unify these.

---

## WHAT TO BUILD

### Stack

- **Next.js 14+** with App Router
- **TypeScript**
- **Tailwind CSS**
- **Local filesystem-backed API routes** (no database)
- **Modular component architecture** — one component per panel/section
- Build inside `~/mission-control/app/` (git repo already initialized there)
- Port: **7700** (same as V0, replace it)
- The existing V0 Express server at `~/mission-control/ui/` should be left in place but NOT used — Mission Control V1 replaces it

### Design Language

Dark, premium, operator-grade. Not a generic SaaS dashboard.

```
Colors:
  --bg:       #08090d
  --surface:  #0f1117
  --surface2: #161820
  --border:   #1c1e2a
  --accent:   #7c3aed  (purple — primary actions, Cleo)
  --accent2:  #06b6d4  (cyan — active states, data)
  --text:     #dde1f0
  --muted:    #525870
  --success:  #22c55e
  --warn:     #f59e0b
  --danger:   #ef4444

Font: system monospace stack ('SF Mono', 'Fira Code', ui-monospace, monospace)
Border radius: 6-8px for panels, 4px for badges/buttons
```

This should feel like a military/space operations control room — not Notion, not Linear, not a startup template.

---

## LEFT NAVIGATION (PERSISTENT SIDEBAR)

Fixed left sidebar, always visible. 220-240px wide.

### Top section: System pulse
- Active missions count (cyan)
- Pending missions count (purple)
- Blocked count (red, only show if >0)
- System status indicator (green dot + "Online" or red + "Issue")

### Navigation items (in order):
1. **Dashboard** — executive overview (default view)
2. **Missions** — mission lifecycle management
3. **Tasks** — queue/tasks.md visualization
4. **Projects** — project cards with current_state.json
5. **Agents** — Cleo + 5 managers + recent worker activity
6. **Markets** — investing/markets intelligence dashboard
7. **Memory** — knowledge browser across all domains
8. **Briefings** — daily briefs, mission briefs, high-signal feed
9. **Calendar** — schedule visualization, quiet hours, routines
10. **Activity** — events.log viewer (filtered, not raw spam)
11. **Queue** — queue/tasks.md board view
12. **Integrations** — secrets management + capability status
13. **Compliance** — violations, enforcement, system health
14. **Settings** — system config (read-only for now)

### Bottom section:
- "+ New Mission" button (primary action)
- Cleo status indicator

Each nav item should have a minimal icon (use unicode symbols or a tiny icon set — do NOT add a heavy icon library).

---

## PAGES AND DASHBOARDS

### 1. Executive Dashboard (`/`)

The default landing page. Dense, information-rich, no wasted space.

**Layout — 4 sections stacked:**

**Row 1: Stat cards (4-column grid)**
- Active Missions (from queue/tasks.md Active section count + missions/active/ count)
- Pending (queue Queued section + missions/pending/)
- Blocked (queue Blocked section)
- Agents Online (count from openclaw.json agents.list)

**Row 2: Two-column layout**
- Left: **Priority Queue** — top 5 items from queue/tasks.md, color-coded by priority
- Right: **High-Signal Feed** — latest entries from briefings/high_signal.md

**Row 3: Two-column layout**
- Left: **Active Missions** — table with ID, name, manager, status, last update
- Right: **Agent Status** — compact cards for Cleo + 5 managers showing name, emoji, model tier, department, status

**Row 4: Full-width**
- **Recent Activity** — last 10 entries from events.log, formatted cleanly

**Quick actions (top-right or floating):**
- New Mission
- View Briefing
- System Health Check (link to Compliance page)

### 2. Missions (`/missions`)

Mission lifecycle management.

**Tab bar:** All | Active | Pending | Blocked | Needs Review | Complete | Archived

**Table columns:**
- ID (e.g., M001)
- Name
- Priority (star visualization, 1-5)
- Status (color badge)
- Manager (assigned)
- Created
- Last Updated
- Actions (Activate / Complete / Archive buttons based on status)

**Mission detail panel** (click to expand or slide-out):
- Full mission data from the JSON file
- Linked project (if exists in workspace/projects/)
- current_state.json summary if available
- Mission close integrity status (from REPORTING.md checks)

**Create Mission modal:**
- Name, Objective, Priority, Assigned Manager (dropdown from agent list), Tags
- On create: write to missions/pending/ AND update queue/tasks.md Queued section AND log to events.log

### 3. Tasks (`/tasks`)

Visualization of `~/.openclaw/workspace/queue/tasks.md`.

**Board view with columns:**
- Queued
- Active
- Blocked
- Needs Review
- Completed

Each card shows: `[MISSION_ID] description | manager | priority`

Parse the markdown file format: `[MISSION_ID] short description | manager | priority`

Also read project-level tasks.md files from `workspace/projects/M00X-slug/tasks.md` for deeper task detail.

### 4. Projects (`/projects`)

**Card grid or list view.**

Source: scan `~/.openclaw/workspace/projects/` for directories matching `M00X-*` pattern.

Each card shows:
- Project name (from README.md or current_state.json)
- Mission ID
- Manager
- Status (from current_state.json)
- Priority
- Blockers (from current_state.json)
- Next actions (from current_state.json)
- Category

Click to expand: show full current_state.json contents, links to supporting files (mission.md, tasks.md, results.md, decisions.md, backlog.md).

### 5. Agents (`/agents`)

**Two sections:**

**Section 1: Persistent Agents**

Cards for each agent from `~/.openclaw/openclaw.json` agents.list:

| Field | Source |
|-------|--------|
| Name | identity.name |
| Emoji | identity.emoji |
| ID | id |
| Model | model field (show "Opus 4.6" or "Sonnet 4.6") |
| Role | From departments/{id}.md |
| Workspace | workspace path |
| Skills | From departments/{id}.md |
| Workers | Worker types listed in departments/{id}.md |
| Status | "Persistent" badge |

Cleo gets a special prominent card at top — she's the CEO/router.

Model tier must be visually distinct:
- Opus: gold/amber accent border or badge
- Sonnet: default border

**Section 2: Worker Types**

List all worker types defined across departments/*.md files. Show: worker name, parent manager, model (always Sonnet), purpose.

### 6. Markets / Investing (`/markets`)

Source: `~/.openclaw/workspace/memory/investing/index.md` and referenced files.

**Sections:**
- **Market Overview** — latest pre-market brief or portfolio review (from memory/investing/ dated files)
- **Active Theses** — from theses.md if it exists
- **Portfolio** — from portfolio-snapshot.md if it exists
- **Signals** — recent market signals from dated files
- **Watchlist** — extracted from thesis/portfolio files or a dedicated watchlist section

Read the investing index.md first to discover what files exist, then render what's available. Stub sections that have no data yet with "No data — awaiting Markets Manager output" placeholders.

This page should feel like a Bloomberg terminal lite — dense, data-forward, dark.

### 7. Memory / Docs (`/memory`)

**Knowledge browser across all 5 domains.**

Left column: domain list
- investing (Markets Manager)
- research (Research Manager)
- startups (Strategy Manager)
- automation (Build Manager)
- system (Operations Manager)

Right column: file list for selected domain, read from `memory/{domain}/index.md` to get the file listing.

Click a file: render the markdown content in a reader pane.

Include archive awareness: show an "Archived" section if `memory/archive/{domain}/` has files, but collapsed by default.

Search: text search across memory file contents if feasible (can be basic grep-style via API).

### 8. Briefings (`/briefings`)

**Three tabs:**

**Daily Briefs:**
- List from `~/.openclaw/workspace/briefings/daily/` (morning + evening briefs)
- Also check `~/mission-control/briefings/daily/` for V0 briefings
- Show date, type (morning/evening), preview

**Mission Briefs:**
- From `briefings/missions/` — executive summaries per mission
- Show mission ID, title, date, status

**High-Signal Feed:**
- Render `briefings/high_signal.md` as a live feed
- Format: date | category | summary | reference
- Color-code by category (opportunity=green, blocker=red, market-signal=cyan, system-issue=orange, milestone=purple, decision-needed=yellow)

### 9. Calendar / Routines (`/calendar`)

**Static schedule visualization** from SCHEDULING.md.

Render the daily schedule as a timeline:
```
02:00-02:30  Pre-Market Brief (Markets Manager) — quiet hours exception
05:45        Quiet hours end
07:30-08:15  Morning Brief (Cleo)
~09:30       Trend Scan #1 (Research Manager, +/-20min jitter)
~13:00       Opportunity Scan #1 (Research Manager)
~14:30       Trend Scan #2 (Research Manager)
~16:15       Portfolio Review (Markets Manager, +/-15min)
~17:30       Opportunity Scan #2 (Research Manager)
~19:00       Trend Scan #3 (Research Manager)
20:30-21:15  Evening Wrap-Up (Cleo)
23:00        Quiet hours begin
```

Show current time indicator. Highlight which window is currently active or next.

Show quiet hours as a shaded region.

Show jitter ranges as fuzzy/gradient regions around scheduled times.

### 10. Activity (`/activity`)

**Filtered event log viewer.**

Source: `~/.openclaw/workspace/memory/system/events.log`

Format per line: `YYYY-MM-DD HH:MM | actor | event | context`

**Filters:**
- By actor (Cleo, Build Manager, Research Manager, etc.)
- By event type (mission_created, worker_spawned, knowledge_saved, etc.)
- By date range

**Display:** reverse chronological, paginated or virtual-scrolled.

Do NOT show raw worker spam. Filter to meaningful operational events only.

Also integrate `~/mission-control/logs/activity.jsonl` (V0 format) as a secondary source.

### 11. Queue (`/queue`)

This is the board view of `~/.openclaw/workspace/queue/tasks.md`.

Same as the Tasks page but focused purely on the global coordination queue. If Tasks and Queue feel redundant, you may combine them into one page — but the queue/tasks.md file must be the primary data source.

### 12. Integrations / Secrets (`/integrations`)

**CRITICAL SECURITY PAGE.**

This page manages API keys and integration credentials.

**Architecture:**

1. Secrets are stored in `~/mission-control/.secrets` (or `~/mission-control/.env.local`) — a local file with `chmod 600`
2. The file format is standard `KEY=value` pairs
3. The UI allows:
   - Adding a new key (name + value input)
   - Viewing which keys are configured (name only, value NEVER displayed after save)
   - Showing a masked preview at most: `sk-...3f8a` (first 3 + last 4 chars)
   - Deleting a key
   - Testing connectivity where applicable (future)
4. After saving, the raw value is NEVER returned to the frontend — the API route writes directly to the secrets file and only returns success/failure
5. A companion file `~/mission-control/config/capabilities.json` stores boolean capability flags:
   ```json
   {
     "discord": true,
     "anthropic": true,
     "alpaca": false,
     "polygon": false,
     "github": false
   }
   ```
6. Agents only ever see capabilities.json — never the secrets file
7. The secrets file must NEVER be:
   - Read by any API route that returns content to the browser (except masked preview on the integrations page)
   - Written to any log file
   - Included in any agent workspace file
   - Rendered in full in any UI component

**UI Layout:**
- List of integrations with name, status (configured/not configured), masked key preview
- "Add Integration" form
- Capability status indicators for each service
- Security notice banner: "Secrets are stored locally and never exposed to agents"

**Known/expected integrations:**
- Anthropic API
- Discord Bot Token
- Alpaca (trading)
- Polygon.io (market data)
- GitHub
- Add an "Other / Custom" option

### 13. Compliance / System (`/compliance`)

**Three sections:**

**Violation Log:**
- Read `~/.openclaw/workspace/runtime/compliance.log`
- Format: `YYYY-MM-DD HH:MM | level | violation_code | agent | description`
- Color by level: L1=muted, L2=yellow, L3=red
- Filter by level, agent, violation type

**Violation State:**
- Read `~/.openclaw/workspace/runtime/violation-state.json`
- Show current counts per violation type
- Highlight any type approaching escalation threshold (3+ for L2->L3)

**System Health:**
- Gateway status (from openclaw.json — port, mode, bind)
- Agent count and model allocation
- Pacing status: current schedule window or "Idle"
- Quiet hours status: active/inactive
- Security posture: "All secrets isolated" / any warnings
- Disk usage for workspace directories (optional, nice-to-have)

### 14. Settings (`/settings`)

Read-only system configuration view for V1.

Show:
- Agent defaults from openclaw.json (model, concurrency limits, subagent config)
- Gateway config (port, mode, auth mode — NOT the actual token)
- Channel config (Discord enabled/disabled — NOT the token)
- Tool profile
- Schedule summary

Do NOT allow editing openclaw.json from the UI in V1. This is a visibility page only.

---

## API ROUTES

All API routes live in `app/api/` using Next.js Route Handlers.

### Core endpoints:

```
GET  /api/state                    — system state (unified from multiple sources)
GET  /api/agents                   — agent list from openclaw.json + departments
GET  /api/agents/[id]              — single agent detail
GET  /api/missions                 — all missions across status folders
GET  /api/missions/[status]        — missions filtered by status
POST /api/missions                 — create new mission
POST /api/missions/[id]/transition — change mission status (activate, complete, block, archive)
GET  /api/queue                    — parsed queue/tasks.md
GET  /api/projects                 — all projects from workspace/projects/
GET  /api/projects/[slug]          — single project with current_state.json
GET  /api/events                   — parsed events.log (paginated, filterable)
GET  /api/briefings/daily          — daily briefings list
GET  /api/briefings/missions       — mission briefings list
GET  /api/briefings/high-signal    — parsed high_signal.md
GET  /api/memory/domains           — list of memory domains with file counts
GET  /api/memory/[domain]          — index.md + file list for a domain
GET  /api/memory/[domain]/[file]   — render a specific memory file
GET  /api/compliance/log           — parsed compliance.log
GET  /api/compliance/state         — violation-state.json
GET  /api/schedule                 — parsed schedule (static from SCHEDULING.md or hardcoded)
GET  /api/integrations             — capability flags + masked key list (NEVER raw values)
POST /api/integrations             — save a new secret (write to .secrets file, update capabilities.json)
DELETE /api/integrations/[name]    — remove a secret
GET  /api/activity                 — combined activity from events.log + activity.jsonl
```

### File reading helpers:

Create a shared `lib/fs.ts` module with:
- `readJSON(path)` — safe JSON parse with fallback
- `readMarkdown(path)` — read markdown file
- `parseQueueTasks(content)` — parse queue/tasks.md format
- `parseEventsLog(content)` — parse events.log format
- `parseComplianceLog(content)` — parse compliance.log format
- `parseHighSignal(content)` — parse high_signal.md format
- `listDir(path)` — safe directory listing
- `OPENCLAW_ROOT` — `~/.openclaw`
- `WORKSPACE_ROOT` — `~/.openclaw/workspace`
- `MC_ROOT` — `~/mission-control`

All file reads must use absolute paths resolved from these roots. Never allow path traversal. Validate all path components.

---

## DISCORD ROLE UPDATE

Discord is no longer the primary interface. Mission Control is.

### What Discord becomes:
- **Command intake layer** — operator sends commands to Cleo via Discord
- **Alert channel** — Cleo pushes critical alerts to Discord
- **Executive summary delivery** — morning/evening briefs delivered to Discord
- **High-signal notifications** — important discoveries, blockers, milestones

### What stays in Mission Control only:
- Full mission lifecycle management
- Project details and current_state browsing
- Memory/knowledge browsing
- Compliance logs and violation state
- Queue management
- Agent details and worker history
- Market intelligence deep-dive
- Settings and integrations
- Activity log browsing

### Discord output policy (preserve from REPORTING.md):
- Morning brief (scheduled)
- Evening wrap-up (scheduled)
- Mission completion summaries (significant missions only)
- High-value opportunity discovery
- Key blockers needing operator attention
- Portfolio alerts or thesis-relevant market signals
- Major system warnings
- Build milestones

### Implementation:
- Create `~/mission-control/config/discord-policy.json`:
  ```json
  {
    "role": "intake-alerts-briefs",
    "publishes": [
      "morning_brief",
      "evening_wrapup",
      "mission_complete_significant",
      "high_value_opportunity",
      "critical_blocker",
      "market_signal_thesis_relevant",
      "system_warning_major",
      "build_milestone"
    ],
    "does_not_publish": [
      "worker_completions",
      "routine_file_updates",
      "low_value_scans",
      "internal_logs",
      "task_progress_increments",
      "memory_writes",
      "compliance_l1_violations"
    ],
    "tone": "concise_bullets_actionable"
  }
  ```
- Update `~/mission-control/STRUCTURE.md` to reflect Discord's new role
- The Mission Control UI should show a "Discord Policy" section in Settings that renders this config

---

## SECURITY REQUIREMENTS (NON-NEGOTIABLE)

1. **Secrets file** (`~/mission-control/.secrets`) must be `chmod 600` — created with restricted permissions
2. **No raw secret values** ever returned to the browser after initial save
3. **No secrets in logs** — API routes must never log secret values
4. **No secrets in agent workspace** — capabilities.json uses booleans only
5. **Path validation** — all file read/write API routes must validate paths are within allowed roots (`~/.openclaw/`, `~/mission-control/`). Reject any path with `..` traversal.
6. **No shell injection** — never pass user input to shell commands
7. **Gateway token** from openclaw.json must never be rendered in the UI
8. **Discord bot token** from openclaw.json must never be rendered in the UI
9. **Settings page** shows config structure but redacts all token/secret fields
10. **SECURITY.md and COMPLIANCE.md concepts preserved** — the UI reflects these rules, it does not weaken them

---

## MODEL TIER REQUIREMENTS

1. Display model tier on every agent card: "Opus 4.6" (gold badge) or "Sonnet 4.6" (default badge)
2. Build Manager's Opus status should be visually prominent — it's the exception, not the rule
3. Workers always show "Sonnet 4.6" — they inherit from defaults
4. The dashboard should NOT show a "model usage summary" that implies token counting — we don't have that data. Instead show "Model Allocation" — which agents use which tier
5. If a future model policy violation is logged in compliance.log, the Compliance page should surface it clearly

---

## IMPLEMENTATION APPROACH

1. **Scaffold the Next.js app** in `~/mission-control/app/`
2. **Build the layout shell first** — sidebar nav + header + main content area
3. **Build API routes** — start with `/api/state`, `/api/agents`, `/api/missions`, `/api/queue`
4. **Build pages incrementally** — Dashboard first, then Missions, Agents, Tasks, then the rest
5. **Use server components** where possible for initial data loading
6. **Use client components** for interactive elements (modals, filters, tabs)
7. **Create a shared component library** in `components/ui/` — Panel, Badge, StatCard, Table, NavItem, Modal
8. **Create shared data types** in `lib/types.ts`
9. **Create shared filesystem helpers** in `lib/fs.ts`

### Component structure:
```
app/
  layout.tsx              — root layout with sidebar
  page.tsx                — dashboard
  missions/page.tsx
  tasks/page.tsx
  projects/page.tsx
  agents/page.tsx
  markets/page.tsx
  memory/page.tsx
  briefings/page.tsx
  calendar/page.tsx
  activity/page.tsx
  queue/page.tsx
  integrations/page.tsx
  compliance/page.tsx
  settings/page.tsx
  api/
    state/route.ts
    agents/route.ts
    missions/route.ts
    queue/route.ts
    projects/route.ts
    events/route.ts
    briefings/route.ts
    memory/route.ts
    compliance/route.ts
    integrations/route.ts
    activity/route.ts
    schedule/route.ts
components/
  ui/
    Panel.tsx
    Badge.tsx
    StatCard.tsx
    DataTable.tsx
    NavItem.tsx
    Modal.tsx
    Timeline.tsx
    BoardColumn.tsx
    MarkdownRenderer.tsx
  layout/
    Sidebar.tsx
    Header.tsx
  dashboard/
    PriorityQueue.tsx
    HighSignalFeed.tsx
    AgentStatusGrid.tsx
    ActiveMissions.tsx
  agents/
    AgentCard.tsx
    WorkerList.tsx
  missions/
    MissionTable.tsx
    MissionDetail.tsx
    CreateMissionModal.tsx
  markets/
    MarketOverview.tsx
    ThesisTracker.tsx
    PortfolioView.tsx
  memory/
    DomainBrowser.tsx
    FileViewer.tsx
  integrations/
    SecretForm.tsx
    IntegrationCard.tsx
    CapabilityStatus.tsx
lib/
  fs.ts                   — filesystem helpers
  types.ts                — shared TypeScript types
  constants.ts            — paths, colors, config
  parsers.ts              — markdown/log file parsers
```

---

## WHAT TO STUB (acceptable for V1)

These features should have UI placeholders but don't need full implementation:

- **Search** across memory files — show search bar, stub with "Coming soon"
- **Task drag-and-drop** on the board — render the board, but edits can be manual
- **Real-time updates** — polling every 15-20 seconds is fine for V1 (already done in V0)
- **Integration connectivity testing** — show the button, stub the action
- **Calendar editing** — schedule is read-only from SCHEDULING.md
- **Notifications/toasts** — basic is fine, no need for a notification system
- **Portfolio real-time pricing** — show what's in the files, don't fetch live data
- **Worker activity history** — show worker types, but detailed history requires more event data

---

## WHAT NOT TO DO

- Do NOT use a database. All state is filesystem-backed.
- Do NOT install heavy UI libraries (Material UI, Chakra, Ant Design). Tailwind + custom components only.
- Do NOT install a heavy icon library. Use unicode symbols or inline SVGs.
- Do NOT add authentication/login. This is a local-only application on a private machine.
- Do NOT fetch external data (market prices, etc.). Only read local files.
- Do NOT modify any files in `~/.openclaw/workspace/` except through explicit API actions (like creating missions that update queue/tasks.md).
- Do NOT read or render `openclaw.json`'s auth tokens, Discord token, or gateway token in any API response.
- Do NOT over-engineer. Build what's specified. Skip abstractions that aren't needed yet.
- Do NOT add analytics, telemetry, or external service calls.
- Do NOT create a mobile-responsive layout. This is a desktop control plane.

---

## REQUIRED OUTPUT SECTIONS

After building, include these sections in your response:

### 1. What I Verified Locally
List every file you read from the local system and what you confirmed about the data model.

### 2. Product Architecture
Describe the architecture you implemented: stack, data flow, component hierarchy.

### 3. Left Navigation and Page Structure
List every nav item and its corresponding page with a one-line description.

### 4. Filesystem and Data Model
Map every data source to the files it reads from. Show the canonical source for each piece of data.

### 5. Discord Role Update
Describe what changed about Discord's role. List what files were created/updated to reflect this.

### 6. Secrets / Integrations Architecture
Describe the secrets storage mechanism, the capability flags system, and the security boundaries.

### 7. OpenClaw / Agent Integration Strategy
Describe how Mission Control reads from the OpenClaw workspace and how it avoids violating agent boundaries.

### 8. What I Built
List every page, API route, and component that was implemented.

### 9. What Is Still Stubbed
List features that have UI placeholders but no backend implementation.

### 10. Risks / Constraints
Identify any architectural risks, data format assumptions, or known limitations.

### 11. Recommended Next Build Step
What should be built next after V1 is running.

### Final Reflections

**Weakest Part of the Current System:**
Identify the single weakest architectural or operational element you observed.

**Fastest Path to a Real Mission Control V1:**
What is the minimum set of pages/features needed to make this usable as a daily driver?

**Most Important Security Decision in This Build:**
What security boundary matters most and why.

**Best Way to Keep Discord High-Signal Only:**
How to prevent Discord from becoming noisy as the system scales.

---

## START

Begin by reading the local files listed in Step 0. Confirm what you found. Then build.
