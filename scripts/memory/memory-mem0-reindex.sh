#!/bin/bash
# memory-mem0-reindex.sh — Reindex all agents into mem0 vector store
# Schedule: every 60 minutes (launchd)
# Does ONE thing: runs mem0-index.sh --all to reindex all agent memory files

LOG="$HOME/.openclaw/logs/memory-mem0-reindex.log"
mkdir -p "$(dirname "$LOG")"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Starting mem0 reindex (all agents)" >> "$LOG"

# Auto-resolve gateway token if not in environment
if [ -z "$OPENCLAW_GATEWAY_TOKEN" ]; then
    OPENCLAW_GATEWAY_TOKEN=$(python3 -c "import json; print(json.load(open('$HOME/.openclaw/secrets.json'))['gateway']['token'])" 2>/dev/null)
    export OPENCLAW_GATEWAY_TOKEN
fi

"$HOME/.openclaw/scripts/mem0-index.sh" --all >> "$LOG" 2>&1
STATUS=$?

if [ $STATUS -eq 0 ]; then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] mem0 reindex complete (exit 0)" >> "$LOG"
else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] mem0 reindex FAILED (exit $STATUS)" >> "$LOG"
fi

exit $STATUS
