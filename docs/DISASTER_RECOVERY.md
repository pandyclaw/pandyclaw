# Disaster Recovery Runbook

**Last Updated:** 2026-03-07
**Owner:** Anthony (operator)

---

## Quick Reference

| Scenario | Estimated Recovery | Steps |
|----------|-------------------|-------|
| macOS reboot | 2-5 min (auto) | Section 1 |
| Gateway crash | 1 min (auto) | Section 2 |
| Next.js app crash | 1 min (auto) | Section 3 |
| Discord bot down | 5 min | Section 4 |
| SSD failure (total loss) | 2-4 hours | Section 5 |
| Compromised credential | 10-30 min | Section 6 |
| Bad self-improvement deploy | 5 min | Section 7 |
| Corrupt memory file | 5 min | Section 8 |

---

## 1. macOS Reboot Recovery

**Auto-recovering services (via launchd):**
- OpenClaw gateway (ai.openclaw.gateway)
- Discord keepalive (com.pandyclaw.discord-keepalive)
- Gateway watchdog (com.pandyclaw.gateway-watchdog)
- Next.js port 3000 (com.pandyclaw.app-3000)
- Next.js port 3001 (com.pandyclaw.app-3001)
- Nightly backup (com.pandyclaw.nightly-backup)
- Discord queue retry (com.pandyclaw.discord-queue-retry)
- Log rotation (com.pandyclaw.log-rotate)

**Manual steps after reboot:**
1. Verify services: `launchctl list | grep pandyclaw && launchctl list | grep openclaw`
2. Check ports: `lsof -i :3000 && lsof -i :3001 && lsof -i :18789`
3. Health check: `openclaw health`
4. Start Chrome profiles if needed: `openclaw browser status`

**If a launchd service didn't start:**
```bash
launchctl load ~/Library/LaunchAgents/com.pandyclaw.<service>.plist
# or
launchctl kickstart -k gui/$(id -u)/com.pandyclaw.<service>
```

---

## 2. Gateway Crash

The gateway auto-recovers via launchd (`KeepAlive: true`). The watchdog script detects failures and sends Discord alerts.

**If gateway won't restart:**
```bash
# Check what's blocking
lsof -i :18789
# Force restart
openclaw gateway --force
# Check logs
tail -50 ~/.openclaw/logs/gateway.err.log
```

---

## 3. Next.js App Crash

Both apps auto-recover via launchd. If they don't:

```bash
# Port 3000 (production)
lsof -ti :3000 | xargs kill 2>/dev/null
cd ~/PandyClaw/app && npm run dev &

# Port 3001 (staging)
lsof -ti :3001 | xargs kill 2>/dev/null
cd ~/mission-control/app && npm run dev -- -p 3001 &
```

---

## 4. Discord Bot Recovery

**Symptoms:** No messages appearing in Discord, keepalive fails.

```bash
# Check keepalive logs
cat ~/.openclaw/scripts/keepalive-stderr.log

# Test manually
openclaw message send --channel discord --target "channel:CHANNEL_ID" --message "test"

# If token expired, rotate it
bash ~/.openclaw/scripts/rotate-credentials.sh discord_bot_token
openclaw gateway --force
```

**Queued messages:** Check `~/PandyClaw/data/discord-queue/failed.jsonl` for messages that failed during the outage. They'll auto-retry every 15 minutes.

---

## 5. Total System Loss (SSD Failure)

**Prerequisites:**
- New Mac with macOS installed
- Access to iCloud Drive (backups at `~/Library/Mobile Documents/com~apple~CloudDocs/Backups/PandyClaw/`)
- All API credentials (see Credential Inventory below)

**Recovery Steps:**

### 5a. Install Dependencies
```bash
# Homebrew
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Node.js 22
brew install node@22

# OpenClaw
npm install -g openclaw

# Verify
openclaw --version
node --version
```

### 5b. Restore from Backup
```bash
# Find latest backup
ls ~/Library/Mobile\ Documents/com~apple~CloudDocs/Backups/PandyClaw/

# Restore OpenClaw config
LATEST=$(ls -1d ~/Library/Mobile\ Documents/com~apple~CloudDocs/Backups/PandyClaw/20* | tail -1)
mkdir -p ~/.openclaw
rsync -a "$LATEST/openclaw/" ~/.openclaw/
chmod 600 ~/.openclaw/secrets.json ~/.openclaw/exec-approvals.json

# Restore PandyClaw data
mkdir -p ~/PandyClaw/data
rsync -a "$LATEST/pandyclaw-data/" ~/PandyClaw/data/
```

### 5c. Clone Application Repos
```bash
# Clone production app
cd ~/PandyClaw
git clone <REPO_URL> app
cd app && npm install

# Clone staging app
cd ~/mission-control
git clone <REPO_URL> app
cd app && npm install
```

### 5d. Restore Credentials
```bash
# Re-enter all credentials
bash ~/.openclaw/scripts/rotate-credentials.sh all
```

### 5e. Install LaunchD Services
```bash
# Copy plists from backup or recreate
cp $LATEST/openclaw/scripts/*.plist ~/Library/LaunchAgents/ 2>/dev/null

# Load all services
for plist in ~/Library/LaunchAgents/com.pandyclaw.*.plist ~/Library/LaunchAgents/ai.openclaw.*.plist; do
  launchctl load "$plist"
done
```

### 5f. Verify
```bash
openclaw health
curl -s http://127.0.0.1:3000 | head -5
curl -s http://127.0.0.1:3001 | head -5
openclaw browser status
```

---

## 6. Compromised Credential

**Immediate response (< 5 minutes):**
1. Identify which credential was compromised
2. Revoke the old credential at the provider's dashboard
3. Generate a new credential at the provider

**Rotate using the helper script:**
```bash
bash ~/.openclaw/scripts/rotate-credentials.sh <credential_name>
```

**Restart affected services:**
```bash
# If Anthropic API key
openclaw gateway --force

# If Discord bot token
openclaw gateway --force
launchctl kickstart -k gui/$(id -u)/com.pandyclaw.discord-keepalive

# If any financial API key
# No restart needed — agents read from secrets.json each session
```

---

## 7. Bad Self-Improvement Deploy

If a self-improvement change caused problems:

```bash
# Check what changed
cd ~/.openclaw/workspace-cleo
git log --oneline -10

# Revert the last change
git revert HEAD --no-edit

# Or revert to a specific good state
git log --oneline --all | head -20
git checkout <good-commit> -- HEARTBEAT.md TOOLS.md MEMORY_RULES.md
git commit -m "Revert bad self-improvement deploy"
```

**For other workspaces:**
```bash
cd ~/.openclaw/workspace-<agent>
git log --oneline -10
git revert HEAD --no-edit
```

---

## 8. Corrupt Memory File

**Symptoms:** Agent producing garbage output, referencing nonexistent data.

```bash
# Check file integrity
head -5 ~/.openclaw/workspace-<agent>/memory/<file>.md

# Restore from git
cd ~/.openclaw/workspace-<agent>
git log --oneline -- memory/<file>.md
git checkout HEAD~1 -- memory/<file>.md

# Or restore from backup
LATEST=$(ls -1d ~/Library/Mobile\ Documents/com~apple~CloudDocs/Backups/PandyClaw/20* | tail -1)
cp "$LATEST/openclaw/workspace-<agent>/memory/<file>.md" ~/.openclaw/workspace-<agent>/memory/
```

---

## Credential Inventory

| Credential | Provider | Location | Rotation Target |
|-----------|----------|----------|----------------|
| Anthropic API Key | console.anthropic.com | secrets.json | 90 days |
| Discord Bot Token | discord.com/developers | secrets.json | 90 days |
| OpenClaw Gateway Token | Generated locally | gateway plist | On compromise |
| Alpha Vantage API Key | alphavantage.co | secrets.json | 90 days |
| Finnhub API Key | finnhub.io | secrets.json | 90 days |
| FRED API Key | fred.stlouisfed.org | secrets.json | 90 days |
| Polygon API Key | polygon.io | secrets.json | 90 days |
| NewsAPI Key | newsapi.org | secrets.json | 90 days |
| Perigon API Key | goperigon.com | secrets.json | 90 days |
| Serper API Key | serper.dev | secrets.json | 90 days |
| MC API Key | Generated locally | .env.local | On compromise |

---

## Backup Verification

**Verify backups are running:**
```bash
# Check last backup
ls -lt ~/Library/Mobile\ Documents/com~apple~CloudDocs/Backups/PandyClaw/ | head -5

# Check backup logs
tail -20 ~/.openclaw/scripts/backup.log

# Manual backup
bash ~/.openclaw/scripts/nightly-backup.sh
```

**Backup contents should include:**
- `openclaw/config.yaml`
- `openclaw/secrets.json`
- `openclaw/cron/jobs.json`
- `openclaw/workspace-*/` (all workspaces with memory)
- `pandyclaw-data/` (missions, briefings, state)
