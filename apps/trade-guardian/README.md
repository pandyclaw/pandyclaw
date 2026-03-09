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
