# Security Dispatch Results — 2026-04-21
Task: task-2026-04-20-SYS-001 | Assigned: Build Manager | Priority: P0

## Part 1: Next.js Upgrade

- **Previous version**: next@16.1.6, eslint-config-next@16.1.6
- **Upgraded to**: next@16.2.4, eslint-config-next@16.2.4
- **Build status**: PASS (66 static pages, all API routes compiled, TypeScript clean)
- **CVEs patched**: 3 (per advisory)
- **Note**: Disk was at 99% (119MB free). Cleared npm cache (3.9GB) to proceed. Post-install: 4.1GB free.
- **Remaining audit warnings**: 10 vulnerabilities (5 moderate, 5 high) from other deps — separate ticket needed.

## Part 2: Model String Audit (claude-*-20250514 → EOL June 15)

### Code files fixed (2):
| File | Old | New |
|------|-----|-----|
| `apps/content-studio/src/engines/script.ts:19` | `claude-sonnet-4-20250514` | `claude-sonnet-4-6` |
| `apps/reviewbot/app/lib/ai-response.ts:42` | `claude-sonnet-4-20250514` | `claude-sonnet-4-6` |

### Informational references (not changed — task descriptions, briefings):
- `data/tasks/task-2026-04-20-SYS-001.json` — task description mentioning audit
- `data/tasks/task-2026-04-15-SEC-001.json` — original security task
- `data/tasks/task-2026-04-15-DEV-001.json` — original dev task
- 12 files in `~/.openclaw/` (briefings, memory, STATE.md) — informational EOL references, not model configs

### OpenClaw config:
- No `20250514` model strings found in any `.json` config files under `~/.openclaw/`
- Model routing is handled by openclaw config (not hardcoded dates)

## Issues
- Disk space critical (99% before cache clear). Monitor ongoing.
- 10 npm audit vulnerabilities remain from other dependencies.

## Completed
- 2026-04-21 ~07:50 PT
