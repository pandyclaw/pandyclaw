#!/bin/bash
# memory-prune.sh — Check memory files against caps, archive stale entries
# Schedule: Friday 03:30 PT (openclaw cron)
# Does ONE thing: enforces file size caps and archives stale content

LOG="$HOME/.openclaw/logs/memory-prune.log"
mkdir -p "$(dirname "$LOG")"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Starting memory prune" >> "$LOG"

WORKSPACE_BASE="$HOME/.openclaw"
ARCHIVE_BASE="$HOME/.openclaw/memory/archive"
mkdir -p "$ARCHIVE_BASE/knowledge-archive"
mkdir -p "$ARCHIVE_BASE/daily"

ERRORS=0

# --- Check KNOWLEDGE.md caps (300 lines per agent) ---
for ws in "$WORKSPACE_BASE"/workspace-*/; do
    agent=$(basename "$ws" | sed 's/workspace-//')
    kfile="$ws/memory/KNOWLEDGE.md"
    if [ -f "$kfile" ]; then
        lines=$(wc -l < "$kfile")
        if [ "$lines" -gt 300 ]; then
            echo "  OVER CAP: $agent KNOWLEDGE.md ($lines/300 lines)" >> "$LOG"
        fi
    fi
done

# --- Check OPERATOR.md cap (200 lines) ---
opfile="$WORKSPACE_BASE/OPERATOR.md"
if [ -f "$opfile" ]; then
    lines=$(wc -l < "$opfile")
    if [ "$lines" -gt 200 ]; then
        echo "  OVER CAP: OPERATOR.md ($lines/200 lines)" >> "$LOG"
    fi
fi

# --- Check STATE.md cap (50 lines) ---
statefile="$WORKSPACE_BASE/STATE.md"
if [ -f "$statefile" ]; then
    lines=$(wc -l < "$statefile")
    if [ "$lines" -gt 50 ]; then
        echo "  OVER CAP: STATE.md ($lines/50 lines)" >> "$LOG"
    fi
fi

# --- Check lessons-learned.md caps (100 lines per agent) ---
for ws in "$WORKSPACE_BASE"/workspace-*/; do
    agent=$(basename "$ws" | sed 's/workspace-//')
    llfile="$ws/memory/lessons-learned.md"
    if [ -f "$llfile" ]; then
        lines=$(wc -l < "$llfile")
        if [ "$lines" -gt 100 ]; then
            echo "  OVER CAP: $agent lessons-learned.md ($lines/100 lines)" >> "$LOG"
        fi
    fi
done

# --- Check cross-agent files cap (150 lines each) ---
for cafile in "$WORKSPACE_BASE"/workspace-cleo/memory/cross-agent/*.md; do
    if [ -f "$cafile" ]; then
        fname=$(basename "$cafile")
        lines=$(wc -l < "$cafile")
        if [ "$lines" -gt 150 ]; then
            echo "  OVER CAP: cross-agent/$fname ($lines/150 lines)" >> "$LOG"
        fi
    fi
done

# --- Archive stale daily files (>30 days by modification date) ---
STALE_COUNT=0
for ws in "$WORKSPACE_BASE"/workspace-*/; do
    agent=$(basename "$ws" | sed 's/workspace-//')
    agent_archive="$ws/memory/archive/daily"
    mkdir -p "$agent_archive"
    find "$ws/memory" -maxdepth 1 -name "202[0-9]-[0-9][0-9]-[0-9][0-9]*.md" -mtime +30 2>/dev/null | while read f; do
        mv "$f" "$agent_archive/"
        STALE_COUNT=$((STALE_COUNT + 1))
        echo "  ARCHIVED: $agent/$(basename "$f") (>30 days stale)" >> "$LOG"
    done
done

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Memory prune complete (errors: $ERRORS)" >> "$LOG"
exit $ERRORS
