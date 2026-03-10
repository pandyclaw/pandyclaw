#!/bin/bash
# mem0 Bridge — Search wrapper for OpenClaw agents
# Usage: mem0-search.sh "query" [--agent markets] [--limit 5] [--all-agents]

BRIDGE_DIR="$(dirname "$(readlink -f "$0" 2>/dev/null || echo "$0")")"
# Resolve to the actual bridge directory if called from ~/.openclaw/scripts/
if [ ! -f "$BRIDGE_DIR/search.py" ]; then
    BRIDGE_DIR="$HOME/PandyClaw/apps/mem0-bridge"
fi

if [ -z "$1" ]; then
    echo "Usage: mem0-search.sh \"query\" [--agent NAME] [--limit N] [--all-agents]"
    exit 1
fi

exec python3 "$BRIDGE_DIR/search.py" "$@"
