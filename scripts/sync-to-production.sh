#!/bin/bash
# sync-to-production.sh — Safe sync from mission-control (staging) to PandyClaw (production)
# Diffs before overwriting. Flags conflicts. Never silently drops changes.

set -uo pipefail

SRC="/Users/pandy/mission-control/app/src"
DST="/Users/pandy/PandyClaw/app/src"
EXCLUDE="--exclude=.next --exclude=node_modules --exclude=.env.local"

echo "🔄 Syncing staging → production"
echo "   From: $SRC"
echo "   To:   $DST"
echo ""

# Step 1: Check for files that exist in production but NOT in staging (production-only changes)
PROD_ONLY=$(diff -rq "$SRC" "$DST" $EXCLUDE 2>/dev/null | grep "Only in $DST" || true)
if [ -n "$PROD_ONLY" ]; then
    echo "⚠️  FILES ONLY IN PRODUCTION (would be deleted by sync):"
    echo "$PROD_ONLY"
    echo ""
    read -p "Delete these production-only files? [y/N] " -n 1 -r
    echo ""
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "❌ Aborted. Fix production-only files first."
        exit 1
    fi
fi

# Step 2: Check for files that differ — show what will change
DIFFS=$(diff -rq "$SRC" "$DST" $EXCLUDE 2>/dev/null | grep "^Files" || true)
if [ -z "$DIFFS" ] && [ -z "$PROD_ONLY" ]; then
    echo "✅ Already in sync. Nothing to do."
    exit 0
fi

if [ -n "$DIFFS" ]; then
    echo "📝 FILES THAT WILL BE UPDATED:"
    echo "$DIFFS" | sed 's|Files ||;s| and | → |;s| differ||'
    echo ""

    # Check for production-only changes (files modified in prod but not staging)
    echo "🔍 Checking for production-only modifications..."
    CONFLICTS=0
    while IFS= read -r line; do
        FILE=$(echo "$line" | sed "s|Files $SRC/||;s| and.*||")
        SRC_FILE="$SRC/$FILE"
        DST_FILE="$DST/$FILE"

        # Check if production has changes not in staging (git diff in production)
        if cd "$DST/.." && git diff --quiet -- "src/$FILE" 2>/dev/null; then
            : # No uncommitted changes in production, safe to overwrite
        else
            # Check if the files are actually different in meaningful ways
            DIFF_LINES=$(diff "$SRC_FILE" "$DST_FILE" 2>/dev/null | head -20)
            if [ -n "$DIFF_LINES" ]; then
                echo "   ⚠️  CONFLICT: $FILE (has uncommitted production changes)"
                echo "$DIFF_LINES" | head -5 | sed 's/^/      /'
                CONFLICTS=$((CONFLICTS + 1))
            fi
        fi
    done <<< "$DIFFS"

    if [ $CONFLICTS -gt 0 ]; then
        echo ""
        echo "⚠️  $CONFLICTS file(s) have production-only changes that will be overwritten."
        read -p "Continue anyway? [y/N] " -n 1 -r
        echo ""
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            echo "❌ Aborted. Merge conflicts manually first."
            exit 1
        fi
    fi
fi

# Step 3: Sync
echo ""
echo "🚀 Syncing..."
rsync -av --delete \
    --exclude='.next' \
    --exclude='node_modules' \
    --exclude='.env.local' \
    "$SRC/" "$DST/" 2>&1 | grep -v '/$' | tail -20

echo ""
echo "✅ Sync complete. Restart production with:"
echo "   lsof -ti :3000 | xargs kill; cd /Users/pandy/PandyClaw/app && npm run dev"
