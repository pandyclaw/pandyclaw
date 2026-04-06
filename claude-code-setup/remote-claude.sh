#!/bin/bash
# remote-claude.sh — persistent Claude Code via tmux
# SSH in from anywhere and: tmux attach -t claude

SESSION="claude"
if [ "$1" = "restart" ]; then
  tmux kill-session -t $SESSION 2>/dev/null
fi

if tmux has-session -t $SESSION 2>/dev/null; then
  echo "Attaching to existing session..."
  tmux attach -t $SESSION
  exit 0
fi

tmux new-session -d -s $SESSION -x 220 -y 50
tmux send-keys -t $SESSION "cd ~/PandyClaw && claude --continue --name main-work" Enter

echo "Claude session started. Attach: tmux attach -t claude"
