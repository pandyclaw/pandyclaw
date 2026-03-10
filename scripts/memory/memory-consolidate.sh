#!/bin/bash
# memory-consolidate.sh — Monthly deep review via Cleo
# Schedule: First Monday 06:00 PT (openclaw cron)
# Does ONE thing: spawns Cleo to run monthly memory consolidation

LOG="$HOME/.openclaw/logs/memory-consolidate.log"
mkdir -p "$(dirname "$LOG")"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Starting monthly memory consolidation" >> "$LOG"

/opt/homebrew/bin/openclaw agent --agent main --message "Run monthly memory consolidation per MEMORY_RULES.md. For each agent workspace: 1) Check KNOWLEDGE.md for 5+ duplicate entries — merge with occurrence count. 2) Archive PROVISIONAL entries >30 days without reinforcement. 3) Archive CONTRADICTED entries with supersession note. 4) Review market observations >90 days for continuing relevance. 5) Check cross-agent files for staleness. 6) Extract interaction patterns from operator-interactions.jsonl to OPERATOR.md. 7) Report summary of actions taken to #system-audit." --timeout 300 >> "$LOG" 2>&1
STATUS=$?

if [ $STATUS -eq 0 ]; then
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Monthly consolidation complete (exit 0)" >> "$LOG"
else
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Monthly consolidation FAILED (exit $STATUS)" >> "$LOG"
fi

exit $STATUS
