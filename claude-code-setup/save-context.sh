#!/bin/bash
# save-context.sh — run this (or tell Claude to run it) when approaching context limit
# Saves a handoff note and starts fresh session with that context pre-loaded

WORKSPACE="$HOME/.openclaw/workspace-cleo"
HANDOFF="$WORKSPACE/memory/session/session-handoff.md"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M')

echo "Saving context handoff..."

# Create handoff note from recent work
cat > /tmp/context_prompt.txt << EOF
You are resuming a Claude Code session. Read the following context and continue:

$(cat $HANDOFF 2>/dev/null || echo "No handoff note found")

Also read:
- memory/KNOWLEDGE.md for domain knowledge
- STATE.md for current system state

What were we working on and what should we do next?
EOF

# Start fresh session with handoff context
tmux new-window -t claude
tmux send-keys -t claude "cd ~/PandyClaw && claude --name fresh-$(date +%H%M)" Enter
sleep 2
tmux send-keys -t claude "$(cat /tmp/context_prompt.txt | head -20)" Enter

echo "Fresh session started with context handoff"
