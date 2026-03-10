# Gateway Restart Protocol

_Last updated: 2026-03-09_

## Architecture Summary

| Component | Runtime | Survives Gateway Restart? | Data Persistence |
|-----------|---------|--------------------------|------------------|
| Gateway | Node process (PID via `openclaw gateway`) | N/A (this IS the restart) | Sessions in sessions.json |
| QMD | CLI binary (`/opt/homebrew/bin/qmd`) — no daemon | YES (not a process) | SQLite at `~/.cache/qmd/index.sqlite` |
| Qdrant | Embedded in mem0 (no separate process) | YES (no process to die) | On-disk at `~/.openclaw/mem0/data/` |
| mem0 | Library loaded on-demand by scripts | YES (no daemon) | Qdrant files on disk |
| HuggingFace embeddings | Loaded in-process by mem0 | YES (no daemon) | Model cached at `~/.cache/huggingface/` |
| OpenClaw.app (Electron) | Separate process (PID 14407) | YES (independent of gateway node process) |
| Chrome profiles | Separate processes (3 profiles) | YES (independent) |
| LaunchD services | 13 plists, all independent | YES (launchd manages them) |
| Apps (3000/3001) | LaunchD-managed Node processes | YES (independent) |

**Key insight:** The memory system has NO daemons. QMD is a CLI tool, Qdrant is embedded in mem0 as a library (on-disk mode), and HuggingFace embeddings are loaded in-process. Nothing dies when the gateway restarts.

## What the Gateway Controls

The gateway (node process on port 18789) provides:
- Agent session management (spawn, routing, context)
- Cron job scheduling and execution
- Discord WebSocket connection
- Heartbeat monitoring
- `openclaw agent` / `openclaw cron` commands

**Memory search does NOT need the gateway.** Both `openclaw memory search` (QMD) and `mem0-search.sh` run locally. Memory works during gateway downtime.

## What Survives Gateway Restart (no action needed)

- QMD index and search (standalone binary)
- mem0 vector store and search (on-disk, no daemon)
- LaunchD services (auto-commit, QMD reindex, mem0 reindex, apps, Chrome)
- Ports 3000/3001 (LaunchD-managed)
- Chrome browser profiles (LaunchD-managed)
- All data files on disk

## What Dies With Gateway

- Discord WebSocket connection (reconnects automatically via KeepAlive)
- Active agent sessions (interrupted, can resume)
- Running cron jobs (will re-schedule on next tick)
- `openclaw` CLI commands that route through gateway

---

## Pre-Restart Checklist

```
[ ] No cron jobs currently executing
    Check: openclaw cron list (look for "running" status)
[ ] No active agent sessions doing critical work
    Check: openclaw health
[ ] Commit any pending workspace changes
    The auto-commit plist handles this, but verify:
    for ws in ~/.openclaw/workspace-*/; do (cd "$ws" && git status -s); done
```

## Restart Command

```bash
openclaw gateway --force
```

The `--force` flag kills the existing gateway process before starting a new one.

**Estimated downtime:** 3-5 seconds (process kill + restart + Discord reconnect)

## Post-Restart Verification

Run these checks in order:

```bash
# 1. Gateway responding
openclaw health
# Expected: shows Discord status, agent list, heartbeat interval

# 2. QMD search works (no gateway dependency)
openclaw memory search --query "test"
# Expected: returns results (may be low relevance for "test")

# 3. mem0 search works (no gateway dependency)
~/.openclaw/scripts/mem0-search.sh "test" --agent markets
# Expected: returns results with scores

# 4. Agent spawn works (requires gateway)
openclaw agent --agent build --message "respond with OK" --timeout 30
# Expected: agent responds

# 5. Discord connected
openclaw health | grep Discord
# Expected: "Discord: ok (@PandyClaw)"

# 6. Ports responding
lsof -i :3000 -sTCP:LISTEN && echo "3000 OK" || echo "3000 DOWN"
lsof -i :3001 -sTCP:LISTEN && echo "3001 OK" || echo "3001 DOWN"

# 7. Chrome profiles
openclaw browser profiles
# Expected: lists 3-4 profiles with status

# 8. Cron jobs scheduled
openclaw cron list | head -5
# Expected: jobs listed with "Next" times
```

## Quick One-Liner Verification

```bash
openclaw health && openclaw memory search --query "test" >/dev/null 2>&1 && echo "Memory: OK" && ~/.openclaw/scripts/mem0-search.sh "test" --agent markets >/dev/null 2>&1 && echo "mem0: OK" && echo "ALL SYSTEMS GO"
```

## Troubleshooting

### Gateway won't start
```bash
# Check if old process is stuck
lsof -i :18789
# Kill manually if needed
kill $(lsof -ti :18789)
# Retry
openclaw gateway --force
```

### Discord won't reconnect
- Gateway auto-reconnects via KeepAlive in launchd plist
- If stuck: `openclaw gateway --force` again
- Check token: gateway reads from `~/.openclaw/secrets.json`

### QMD search returns no results after restart
- QMD is stateless CLI — restart doesn't affect it
- If truly broken: `qmd status` to check index health
- Rebuild: `qmd update` (takes ~10s for all 10 collections)

### mem0 search fails after restart
- mem0 has no daemon — restart doesn't affect it
- Most likely cause: missing `OPENCLAW_GATEWAY_TOKEN` (but mem0-search.sh auto-resolves from secrets.json)
- Check: `~/.openclaw/scripts/mem0-search.sh "test" --agent markets`
- If Qdrant data corrupted: `~/.openclaw/scripts/memory-mem0-reindex.sh` (reindexes all agents)

### Agent can't search memory in session
- `openclaw memory search` runs locally (calls QMD directly) — works without gateway
- `mem0-search.sh` runs locally (embedded Qdrant) — works without gateway
- Both memory tools work during gateway downtime
- If agent reports "no tool": check TOOLS.md was updated in that workspace

### Cron jobs missed during restart
- Jobs scheduled during the 3-5s downtime will fire on next tick
- Check: `openclaw cron list` — verify "Next" column shows future times
- Manual trigger: `openclaw cron run <job-id>`
