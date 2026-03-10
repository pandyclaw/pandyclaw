#!/bin/bash
# memory-qmd-reindex.sh — Reindex all QMD collections
# Schedule: every 30 minutes (launchd)
# Does ONE thing: runs qmd update to reindex workspace memory dirs

LOG="$HOME/.openclaw/logs/memory-qmd-reindex.log"
mkdir -p "$(dirname "$LOG")"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Starting QMD reindex" >> "$LOG"

/opt/homebrew/bin/qmd update >> "$LOG" 2>&1
STATUS=$?

if [ $STATUS -eq 0 ]; then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] QMD reindex complete (exit 0)" >> "$LOG"
else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] QMD reindex FAILED (exit $STATUS)" >> "$LOG"
fi

exit $STATUS
