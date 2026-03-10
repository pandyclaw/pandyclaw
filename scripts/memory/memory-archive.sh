#!/bin/bash
# memory-archive.sh — Archive old daily files, completed projects, rotate logs
# Schedule: Friday 04:00 PT (openclaw cron)
# Does ONE thing: moves old content to archive locations

LOG="$HOME/.openclaw/logs/memory-archive.log"
mkdir -p "$(dirname "$LOG")"

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Starting memory archive" >> "$LOG"

WORKSPACE_BASE="$HOME/.openclaw"
PROJECT_BASE="$HOME/PandyClaw/data/projects"
ERRORS=0

# --- Move daily files older than 7 days to workspace archive ---
DAILY_MOVED=0
for ws in "$WORKSPACE_BASE"/workspace-*/; do
    agent=$(basename "$ws" | sed 's/workspace-//')
    archive_dir="$ws/memory/archive/daily"
    mkdir -p "$archive_dir"
    find "$ws/memory" -maxdepth 1 -name "202[0-9]-[0-9][0-9]-[0-9][0-9]*.md" -mtime +7 2>/dev/null | while read f; do
        mv "$f" "$archive_dir/"
        echo "  DAILY ARCHIVED: $agent/$(basename "$f")" >> "$LOG"
        DAILY_MOVED=$((DAILY_MOVED + 1))
    done
done

# --- Delete archived daily files older than 90 days ---
DAILY_DELETED=0
for ws in "$WORKSPACE_BASE"/workspace-*/; do
    agent=$(basename "$ws" | sed 's/workspace-//')
    find "$ws/memory/archive/daily" -name "*.md" -mtime +90 2>/dev/null | while read f; do
        rm "$f"
        echo "  DAILY DELETED: $agent/$(basename "$f") (>90 days)" >> "$LOG"
        DAILY_DELETED=$((DAILY_DELETED + 1))
    done
done

# --- Archive completed projects (status=completed, >7 days old) ---
if [ -d "$PROJECT_BASE" ]; then
    for pdir in "$PROJECT_BASE"/*/; do
        [ -d "$pdir" ] || continue
        readme="$pdir/README.md"
        state="$pdir/state.json"
        if [ -f "$state" ]; then
            status=$(python3 -c "import json; print(json.load(open('$state')).get('status',''))" 2>/dev/null)
            if [ "$status" = "completed" ]; then
                mod_days=$(( ($(date +%s) - $(stat -f %m "$state")) / 86400 ))
                if [ "$mod_days" -gt 7 ]; then
                    archive_dest="$PROJECT_BASE/../archive/projects/$(basename "$pdir")"
                    mkdir -p "$(dirname "$archive_dest")"
                    mv "$pdir" "$archive_dest"
                    echo "  PROJECT ARCHIVED: $(basename "$pdir") (completed $mod_days days ago)" >> "$LOG"
                fi
            fi
        fi
    done
fi

# --- Rotate operator-interactions.jsonl (>500 entries) ---
INTERACTIONS="$WORKSPACE_BASE/memory/operator-interactions.jsonl"
if [ -f "$INTERACTIONS" ]; then
    entry_count=$(wc -l < "$INTERACTIONS")
    if [ "$entry_count" -gt 500 ]; then
        archive_file="$WORKSPACE_BASE/memory/archive/interactions-$(date +%Y-%m).jsonl"
        # Keep last 200 entries, archive the rest
        keep=200
        archive_count=$((entry_count - keep))
        head -n "$archive_count" "$INTERACTIONS" >> "$archive_file"
        tail -n "$keep" "$INTERACTIONS" > "$INTERACTIONS.tmp"
        mv "$INTERACTIONS.tmp" "$INTERACTIONS"
        echo "  INTERACTIONS ROTATED: archived $archive_count entries, kept $keep" >> "$LOG"
    fi
fi

echo "[$(date '+%Y-%m-%d %H:%M:%S')] Memory archive complete (errors: $ERRORS)" >> "$LOG"
exit $ERRORS
