#!/bin/bash
# web-claude.sh — access Claude Code from any browser on your network
# Opens a web terminal at http://YOUR_MAC_IP:7681
# No SSH client needed — works from iPhone, iPad, any browser

PORT=7681
PASS="${CLAUDE_WEB_PASS:-pandyclaw}"

echo "Starting web terminal..."
echo "Access from browser: http://$(ipconfig getifaddr en0):$PORT"
echo "Password: $PASS"
echo ""

# Start tmux session if not running
if ! tmux has-session -t claude 2>/dev/null; then
  tmux new-session -d -s claude -x 220 -y 50
  tmux send-keys -t claude "cd ~/PandyClaw && claude --continue --name main-work" Enter
fi

# Start web terminal pointing to tmux
ttyd --port $PORT --credential pandyclaw:$PASS \
     --writable \
     --title "PandyClaw Claude" \
     tmux attach -t claude
