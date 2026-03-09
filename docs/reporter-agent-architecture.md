# Reporter Agent — Architecture & Implementation Report

**Date:** 2026-03-07
**Author:** Claude (Operator session)
**Status:** Implemented

---

## 1. What I Verified in the Current System

**Agent registry:** 8 agents registered in `~/.openclaw/openclaw.json` — Cleo, Build, Research, Operations, Strategy, Markets, Reporter, and Pandy (default/main). Each has isolated workspace, model assignment, and identity.

**Reporting chain:** Currently `Worker -> Manager -> Cleo -> Mission Control files -> optionally Discord`. Defined in `REPORTING.md`. Cleo is the sole processor of all manager briefs, executive summaries, high-signal feed updates, daily briefs, and Discord publications.

**Manager brief format:** Standardized in REPORTING.md with mandatory fields (Mission, Manager, Completed Tasks, Active Tasks, Blockers, Files Updated, Knowledge Saved, Decision Needed, Next Actions). All five managers use this format.

**Briefings filesystem:** Exists at `~/.openclaw/workspace-cleo/briefings/` with `missions/`, `daily/`, and `high_signal.md`. The `alerts/` directory did not exist (now created).

**Discord integration:** Single bot token in openclaw.json. 14 channels configured in `discord-channels.json` with routing rules per manager. Cleo controls all publishing decisions. COMMS_PROTOCOL.md defines post templates per role.

**Mission integrity check:** 11-item checklist in REPORTING.md. Cleo must verify all items before marking a mission complete. This creates a serial bottleneck — Cleo cannot delegate missions while processing reports.

**Current state:** 0 active missions, 15+ completed/archived, 3 needing review. System is stable but Cleo's reporting load will grow as mission volume increases.

---

## 2. Why Cleo Should Not Handle All Reporting

Cleo currently performs two distinct functions:

**Function A — Command authority:** Mission delegation, escalation decisions, priority classification, operator communication on critical matters.

**Function B — Communications desk:** Reading manager briefs, writing summaries, formatting Discord messages, updating briefing files, maintaining the high-signal feed.

These are fundamentally different workloads:

- **Function A requires judgment.** Cleo needs to decide what missions to run, how to handle blockers, and when to escalate. This is CEO-level work.
- **Function B is procedural.** Parsing a structured brief, classifying it, formatting a summary, and writing it to a file is deterministic. It does not require Cleo's Opus-tier reasoning.

When Cleo handles both, she becomes a bottleneck:
- Managers block waiting for Cleo to read their briefs
- Cleo's context fills with formatting work instead of strategic decisions
- Daily briefs and Discord updates get delayed by mission routing work
- Every heartbeat cycle must balance delegation against reporting

Separating Function B into a dedicated Reporter agent means:
- Managers report asynchronously without waiting for Cleo
- Cleo's context stays focused on delegation and escalation
- Reporting happens in parallel with mission routing
- The system can scale to more managers without overloading Cleo

---

## 3. Reporter Agent Architecture

### Identity

| Field | Value |
|-------|-------|
| Agent ID | `reporter` |
| Name | Reporter |
| Model | `anthropic/claude-sonnet-4-6` |
| Workspace | `~/.openclaw/workspace-reporter` |
| Agent Dir | `~/.openclaw/agents/reporter/agent` |
| Role | Executive Communications & Intelligence Desk |
| Workers | None (single service agent) |

### Position in Hierarchy

```
Operator (Anthony)
  |
  v
Cleo (CEO) ---> Reporter (service agent)
  |                 ^
  v                 |
Managers --------+  (manager briefs flow here)
  |
  v
Workers
```

Reporter sits adjacent to the managers, not above them. It receives their output but has no authority over their work. It serves Cleo by handling communications, but never replaces her decision-making role.

### What Reporter Is

- A formatting and publishing service
- A brief classifier
- A briefings filesystem maintainer
- A Discord message generator

### What Reporter Is NOT

- Not a decision-maker
- Not a mission assigner
- Not a second Cleo
- Not a manager supervisor

---

## 4. Reporting Pipeline Design

### Flow

```
Manager completes work
  |
  v
Manager produces structured MANAGER BRIEF
  |
  v
Reporter receives brief
  |
  v
Reporter parses fields (mission, manager, tasks, blockers, etc.)
  |
  v
Reporter classifies (1-4)
  |
  +--> 1. Internal Only: update project files, no Discord
  |
  +--> 2. Cleo Summary Only: write to briefings/, update high_signal, notify Cleo
  |
  +--> 3. Discord Worthy: write to briefings/, update high_signal, publish to Discord
  |
  +--> 4. Attention Required: write to briefings/, notify Cleo, Cleo approves, then Discord
```

### Classification Rules

| Category | Trigger | Action |
|----------|---------|--------|
| 1 - Internal Only | Routine completion, minor finding, no blockers | Update project files |
| 2 - Cleo Summary Only | Notable finding, milestone, market signal | Write briefing + high_signal |
| 3 - Discord Worthy | Mission complete, build milestone, opportunity found | Briefing + Discord publish |
| 4 - Attention Required | Decision needed, system issue, urgent signal | Briefing + Cleo review + Discord |

**Default:** Internal Only. Reporter must actively promote upward.

### Async Processing

Managers do not wait for Reporter to finish. The brief is delivered (via inbox or direct handoff), and the manager returns to Cleo. Reporter processes independently.

---

## 5. Manager -> Reporter Interface

### Input Format (unchanged from existing MANAGER BRIEF)

```
MANAGER BRIEF
Mission: [mission ID and name]
Manager: [manager name]
Completed Tasks: [list with worker assignments]
Active Tasks: [in-progress work, if any]
Blockers: [what's stuck, or "none"]
Files Updated: [project files and knowledge files touched]
Knowledge Saved: [memory paths written]
Decision Needed: [anything requiring operator input, or "none"]
Next Actions: [recommended next steps]
```

### Delivery Mechanism

Managers send briefs to Reporter instead of Cleo. Two supported modes:

**Mode 1 — Direct handoff:** Cleo spawns Reporter after receiving a manager brief, passing the brief content. This is the simplest integration path and works today.

**Mode 2 — Inbox (future):** Managers write brief files to `~/.openclaw/workspace-reporter/inbox/[mission-id]-[manager].md`. Reporter monitors this directory and processes new files. This enables fully async operation without Cleo in the loop.

Current implementation supports Mode 1 with the inbox directory created for future Mode 2.

### Output Format

Reporter generates a structured summary per IDENTITY.md templates and writes to the briefings filesystem.

---

## 6. Briefings Filesystem Structure

```
~/.openclaw/workspace-cleo/briefings/
  |
  +-- high_signal.md          # Compressed operational timeline (all categories >= 2)
  |
  +-- missions/
  |     +-- [MISSION_ID]-summary.md    # Per-mission executive summary
  |
  +-- daily/
  |     +-- [date]-morning.md          # Morning brief
  |     +-- [date]-evening.md          # Evening wrap-up
  |
  +-- alerts/
        +-- [date]-alert.md            # Critical alerts (category 4)
```

### File Ownership

| File | Written By | Read By |
|------|-----------|---------|
| `missions/*-summary.md` | Reporter | Cleo, Operator (via UI) |
| `daily/*-brief.md` | Reporter | Cleo, Operator (via UI/Discord) |
| `alerts/*-alert.md` | Reporter | Cleo (review before publish) |
| `high_signal.md` | Reporter + Cleo | Operator, Cleo |

### API Integration

Both Next.js apps (port 3000, 3001) now serve alerts via `/api/briefings?type=alerts` in addition to existing daily, missions, and high-signal endpoints.

---

## 7. Discord Integration Design

### Architecture: Dual-Mode Support

The system is designed to support both single-bot and dual-bot Discord architectures without code changes.

#### Option A: Single Bot, Two Roles (Current)

```
Single Discord Bot (existing token)
  |
  +-- Cleo role (prefix: lightning bolt)
  |     +-- #cleo-direct: commands, operator conversations, escalations
  |     +-- #priority-queue: critical alerts (after Cleo review)
  |
  +-- Reporter role (prefix: clipboard)
        +-- #briefings: mission summaries
        +-- #daily-brief: daily briefs
        +-- #builds, #research, #markets, #strategy, #operations: department updates
```

Messages are differentiated by emoji prefix and format, not by sender identity.

#### Option B: Two Bots (Future)

```
Bot 1 — Cleo
  +-- Own bot token
  +-- #cleo-direct, #commands, #priority-queue

Bot 2 — Reporter
  +-- Own bot token
  +-- #briefings, #daily-brief, department channels
```

To switch: add a `reporter_token` field to `openclaw.json` under `channels.discord` and update Reporter's send command to use it.

#### Why Both Are Supported

- Single bot is simpler operationally (one token, one Discord application)
- Two bots give clearer identity separation (users see who's speaking)
- The architecture does not hardcode either assumption
- Channel routing in `discord-channels.json` already maps Reporter to its channels

### Channel Routing (Updated)

Reporter now has routing access to: `briefings`, `daily-brief`, `builds`, `research`, `markets`, `strategy`, `operations`.

Cleo retains exclusive access to: `cleo-direct`, `commands`, `priority-queue`.

---

## 8. Cleo vs Reporter Responsibility Split

| Responsibility | Owner | Notes |
|---------------|-------|-------|
| Mission delegation | Cleo | Cleo decides what missions to run and who runs them |
| Escalation decisions | Cleo | Cleo decides what needs operator attention |
| Priority classification | Cleo | Cleo sets mission priorities |
| Final operator comms (critical) | Cleo | Category 4 alerts go through Cleo |
| Manager brief processing | Reporter | Reporter parses and classifies briefs |
| Executive summary writing | Reporter | Reporter generates first draft |
| Briefing file management | Reporter | Reporter writes to missions/, daily/, alerts/ |
| High-signal feed updates | Reporter + Cleo | Reporter for categories 2-3, Cleo for strategic entries |
| Discord message formatting | Reporter | Reporter formats all summaries |
| Discord publishing (routine) | Reporter | Categories 1-3 handled autonomously |
| Discord publishing (critical) | Cleo (via Reporter) | Category 4 requires Cleo approval |
| Daily brief generation | Reporter | Morning and evening briefs |
| Mission integrity check | Cleo (with Reporter) | Reporter handles file-write checks, Cleo verifies completeness |

### Decision Authority Boundary

**Reporter classifies. Cleo overrides.**

If Reporter classifies something as category 2 but Cleo determines it's category 4, Cleo's classification wins. Reporter never argues.

If Cleo is unavailable, Reporter defaults DOWN (lower category), never up. This ensures no false escalations.

---

## 9. What I Implemented

### Files Created

| File | Purpose |
|------|---------|
| `~/.openclaw/workspace-reporter/IDENTITY.md` | Reporter agent identity, rules, templates, classification logic |
| `~/.openclaw/workspace-reporter/PIPELINE.md` | Processing pipeline rules, batch handling, error recovery |
| `~/.openclaw/workspace-reporter/discord-config.md` | Discord channel routing and dual-bot architecture docs |
| `~/.openclaw/workspace-reporter/inbox/` | Directory for async manager brief delivery (Mode 2) |
| `~/.openclaw/workspace-cleo/departments/reporter.md` | Reporter department file (spawn config, skills, constraints) |
| `~/.openclaw/workspace-cleo/briefings/alerts/` | Alerts directory for category 4 outputs |
| `~/PandyClaw/docs/reporter-agent-architecture.md` | This document |

### Files Modified

| File | Changes |
|------|---------|
| `~/.openclaw/openclaw.json` | Added reporter agent to agents.list (Sonnet 4.6, workspace-reporter) |
| `~/.openclaw/workspace-cleo/discord-channels.json` | Added reporter routing to 7 channels |
| `~/.openclaw/workspace-cleo/IDENTITY.md` | Updated architecture diagram, core function (Reporter handoff), delegation rule |
| `~/.openclaw/workspace-cleo/AGENTS.md` | Updated hierarchy, model policy, mission lifecycle, reporting chain, department index, close review checklist |
| `~/.openclaw/workspace-cleo/HEARTBEAT.md` | Updated posting section to route through Reporter |
| `~/.openclaw/workspace-cleo/REPORTING.md` | Updated return chain, integrity checks, and Discord policy to reference Reporter |
| `~/.openclaw/workspace-cleo/COMMS_PROTOCOL.md` | Added Reporter post templates, Cleo vs Reporter channel split, clipboard emoji prefix |
| `~/PandyClaw/app/src/lib/constants.ts` | Added REPORTER_WORKSPACE, briefingsAlerts path, reporter emoji |
| `~/PandyClaw/app/src/lib/types.ts` | Added ReportClassification, ManagerBrief, ReporterOutput types |
| `~/PandyClaw/app/src/app/api/briefings/route.ts` | Added alerts endpoint |
| `~/mission-control/app/src/lib/constants.ts` | Same changes as production app |
| `~/mission-control/app/src/lib/types.ts` | Same changes as production app |
| `~/mission-control/app/src/app/api/briefings/route.ts` | Same changes as production app |

### Agent Registration

Reporter is now registered in openclaw.json as agent ID `reporter` with:
- Model: `anthropic/claude-sonnet-4-6` (sufficient for formatting/classification)
- Workspace: `~/.openclaw/workspace-reporter`
- Agent directory: `~/.openclaw/agents/reporter/agent`
- Identity: Reporter (clipboard emoji)

---

## 10. What Is Still Stubbed

| Item | Status | Notes |
|------|--------|-------|
| Inbox file watcher | Directory created, no watcher | Managers currently hand off via Cleo spawn (Mode 1). Mode 2 requires a file watcher or cron |
| Reporter heartbeat | Not configured | Reporter is event-driven (spawned when briefs arrive). A heartbeat could enable periodic inbox checks |
| Daily brief auto-generation | Template exists, no cron | Reporter's IDENTITY.md has the daily brief format. Needs scheduling integration (heartbeat or cron) |
| Reporter CLAUDE.md | Not created | If Reporter needs session-persistent instructions beyond IDENTITY.md |
| UI reporter status panel | Types added, no UI component | The agent shows in `/agents` via the registry, but no dedicated Reporter view |
| Dual-bot Discord setup | Architecture documented, single-bot active | Switching to two bots requires creating a second Discord application and adding reporter_token |
| Category 4 Cleo notification mechanism | Documented, not automated | Currently relies on Cleo reading Reporter's output. Could use an internal message queue |

---

## 11. Risks / Constraints

### Risk 1: Classification Drift
Reporter may misclassify briefs, either promoting noise to Discord or suppressing important signals. **Mitigation:** Default classification is "Internal Only" (lowest). Cleo retains override authority. High-signal feed provides audit trail.

### Risk 2: Reporter Becomes a Second Cleo
If Reporter starts making decisions about mission priority or delegation, it violates its service-agent contract. **Mitigation:** IDENTITY.md explicitly prohibits mission assignment, manager override, and strategic decisions. Department file reinforces constraints.

### Risk 3: Stale Inbox (Mode 2)
If inbox-based delivery is used and Reporter isn't spawned regularly, briefs accumulate unprocessed. **Mitigation:** Start with Mode 1 (Cleo spawns Reporter). Add heartbeat-based inbox checks only after proving the pattern.

### Risk 4: Discord Noise
Reporter publishing autonomously (category 3) could create Discord noise if classification is too generous. **Mitigation:** Classification defaults DOWN. Early operation should bias toward category 2 (Cleo summary) rather than category 3 (Discord). Tune after observing real output.

### Risk 5: Context Window Pressure
If Reporter processes many briefs in a single session, context fills with report content. **Mitigation:** Reporter uses Sonnet (fast, large context). Each brief is processed and written to disk independently. No need to hold all briefs in context simultaneously.

### Risk 6: Cleo Dependency for Category 4
If Cleo is offline when a category 4 alert arrives, it cannot be published until Cleo's next heartbeat. **Mitigation:** Acceptable tradeoff. Category 4 events are rare. The alert is written to `briefings/alerts/` immediately, so it persists even if Discord publication is delayed.

---

## Refine

### Weakest Part of the Current Reporting Architecture

The weakest part is the **handoff mechanism between managers and Reporter**.

Right now, the system relies on Cleo to spawn Reporter and pass the manager brief. This means Cleo is still in the critical path for reporting — she has to receive the brief, recognize it needs processing, and spawn Reporter. This is better than Cleo doing all the formatting herself, but it doesn't fully decouple reporting from mission routing.

The inbox-based approach (Mode 2) would fix this: managers write directly to Reporter's inbox, and Reporter processes independently via heartbeat. But that requires either a file watcher or a periodic heartbeat for Reporter, neither of which is configured yet. Until Mode 2 is active, Cleo still touches every brief, just for a shorter duration.

### Fastest Path to Integrating the Reporter Agent

1. **Immediate (works now):** Cleo spawns Reporter after receiving any manager brief. Cleo passes the brief content as the spawn task. Reporter processes, writes files, and publishes. This requires only a behavioral change in Cleo's workflow — she already knows how to spawn agents.

2. **Next step:** Add a Reporter heartbeat (e.g., every 30 minutes) that checks the inbox directory for unprocessed briefs. Managers begin writing briefs to `~/.openclaw/workspace-reporter/inbox/` instead of returning them to Cleo.

3. **Full async:** Remove Cleo from the reporting path entirely. Managers -> Reporter inbox -> Reporter processes on heartbeat -> Cleo only reviews category 4 alerts.

Step 1 is deployable today with no additional infrastructure.

### Whether One Discord Bot or Two Bots Is Better for This System

**Recommendation: Start with one bot, migrate to two when volume justifies it.**

**One bot is better right now because:**
- The system has low mission volume (0 active, ~15 historical)
- Managing two Discord applications doubles operational overhead
- Message differentiation via emoji prefix is sufficient at current scale
- The operator (Anthony) already knows Cleo's voice — adding a second bot identity adds cognitive load

**Two bots become better when:**
- Mission volume exceeds ~5 concurrent active missions (Reporter posts frequently)
- The operator wants to mute Reporter but keep Cleo notifications
- Department channels get noisy and need per-bot notification settings
- A second human joins the Discord and needs clear sender identity

The architecture supports both. The switch is a configuration change (add `reporter_token` to openclaw.json), not a code change. No need to decide now.
