# Trade Guardian — Safety Monitor

**Purpose:** Standalone dead man's switch that protects TopStep accounts from catastrophic loss. Runs independently of OpenClaw, agents, and Mission Control.

## Architecture

```
LaunchAgent: com.pandyclaw.trade-guardian
  └── trade-guardian (Node.js standalone process)
       ├── ProjectX WebSocket → real-time position/balance monitoring
       ├── Auto-flatten rules (MLL proximity, daily stop, market close)
       └── Pushover alerts → Anthony's phone

LaunchAgent: com.pandyclaw.trade-guardian-watchdog
  └── watchdog (lightweight heartbeat checker)
       ├── Checks trade-guardian heartbeat file every 30s
       └── Pushover alert if guardian is unresponsive
```

## Safety Rules (auto-flatten triggers)
1. Position open within 5 min of 3:10 PM CT → FLATTEN
2. Daily P&L hits 50% of MLL → FLATTEN
3. Balance within configurable buffer of MLL → FLATTEN
4. Guardian process dies → Pushover to phone (watchdog)

## Independence Guarantee
- NO dependency on OpenClaw gateway
- NO dependency on any agent
- NO dependency on Mission Control (ports 3000/3001)
- Runs as macOS LaunchAgent with KeepAlive=true
- Only dependencies: Node.js, ProjectX API, Pushover API

## Priority
- P1: Dead man's switch (auto-flatten)
- P2: Watchdog (monitors the monitor)
- P3: Pushover notifications

## Setup & Deployment

### 1. Add credentials
Edit ~/PandyClaw/data/config/trade-guardian-env.sh:
```sh
export PROJECTX_USERNAME="your@email.com"
export PROJECTX_API_KEY="your-api-key"
```

### 2. Configure accounts
Edit trade-guardian.config.json — set accountId once you know it from the API, or leave null to auto-detect by name.

### 3. Build
```sh
cd ~/PandyClaw/apps/trade-guardian
npm install && npm run build
```

### 4. Deploy LaunchAgent
```sh
cp com.pandyclaw.trade-guardian.plist ~/Library/LaunchAgents/
launchctl load ~/Library/LaunchAgents/com.pandyclaw.trade-guardian.plist
```

### 5. Check status
```sh
cat ~/PandyClaw/apps/trade-guardian/heartbeat.json
tail -f ~/PandyClaw/apps/trade-guardian/logs/guardian-YYYY-MM-DD.log
```

### 6. Test dry-run mode
Set "dryRun": true in trade-guardian.config.json — guardian will log flatten events but not send orders.

## Safety Triggers
| Trigger | Condition | Action |
|---------|-----------|--------|
| MARKET_CLOSE | Position open within 5min of 15:10 CT on weekday | Flatten all |
| DAILY_LOSS_STOP | Daily P&L <= 50% of MLL | Flatten all |
| MLL_PROXIMITY | Balance within 10% buffer of MLL floor | Flatten all |

## Flatten Failure Protocol
- Retry 3x with 2s delay
- If all retries fail: logs EMERGENCY — MANUAL CLOSE REQUIRED
- LaunchAgent KeepAlive=true restarts process on crash

## Files
- heartbeat.json — updated every 10s: {ts, status, connected, positions, accounts}
- logs/guardian-YYYY-MM-DD.log — daily rotating logs, 30-day retention
