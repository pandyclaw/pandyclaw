#!/bin/bash
# Auto-commit all dirty agent workspaces
# Runs periodically via launchd to ensure no work is lost

WORKSPACES=(cleo build research markets strategy operations reporter trader ai-research concierge quant)
COMMITTED=0

for ws in "${WORKSPACES[@]}"; do
  dir="$HOME/.openclaw/workspace-$ws"
  if [ -d "$dir/.git" ]; then
    dirty=$(cd "$dir" && git status --porcelain 2>/dev/null)
    if [ -n "$dirty" ]; then
      (cd "$dir" && git add -A && git commit -m "auto: workspace sync $(date +%H:%M)" && git push 2>/dev/null)
      COMMITTED=$((COMMITTED + 1))
    fi
  fi
done

if [ $COMMITTED -gt 0 ]; then
  echo "$(date): committed $COMMITTED workspace(s)"
fi
