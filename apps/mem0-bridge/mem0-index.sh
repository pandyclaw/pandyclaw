#!/bin/bash
# mem0 Bridge — Index wrapper for OpenClaw agents
# Usage: mem0-index.sh [--agent markets] [--file path] [--all]

BRIDGE_DIR="$(dirname "$(readlink -f "$0" 2>/dev/null || echo "$0")")"
# Resolve to the actual bridge directory if called from ~/.openclaw/scripts/
if [ ! -f "$BRIDGE_DIR/index.py" ]; then
    BRIDGE_DIR="$HOME/PandyClaw/apps/mem0-bridge"
fi

exec python3 "$BRIDGE_DIR/index.py" "$@"
