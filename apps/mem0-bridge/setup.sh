#!/bin/bash
# mem0 Semantic Memory Bridge — Setup Script
# Installs dependencies and creates required directories.

set -e

echo "=== mem0 Bridge Setup ==="

# Install mem0ai
echo "Installing mem0ai..."
pip3 install mem0ai --quiet

# Create data directory for local vector store
mkdir -p ~/.openclaw/mem0/data

# Create scripts directory for shell wrappers
mkdir -p ~/.openclaw/scripts

# Create config directory
mkdir -p ~/PandyClaw/data/config

# Copy shell wrappers
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cp "$SCRIPT_DIR/mem0-search.sh" ~/.openclaw/scripts/mem0-search.sh
cp "$SCRIPT_DIR/mem0-index.sh" ~/.openclaw/scripts/mem0-index.sh
chmod +x ~/.openclaw/scripts/mem0-search.sh
chmod +x ~/.openclaw/scripts/mem0-index.sh

# Create default config if it doesn't exist
CONFIG_FILE=~/PandyClaw/data/config/mem0-config.json
if [ ! -f "$CONFIG_FILE" ]; then
    echo "Creating default config at $CONFIG_FILE..."
    cat > "$CONFIG_FILE" << 'EOF'
{
  "schema": "mem0-config-v1",
  "enabled": true,
  "pilot_agent": "markets",
  "llm": {
    "provider": "anthropic",
    "model": "claude-sonnet-4-6"
  },
  "vector_store": {
    "provider": "qdrant",
    "config": {
      "collection_name": "pandyclaw_memory",
      "path": "~/.openclaw/mem0/data"
    }
  },
  "agents": {
    "markets": {
      "enabled": true,
      "index_files": [
        "~/.openclaw/workspace-markets/memory/KNOWLEDGE.md",
        "~/.openclaw/workspace-markets/memory/lessons-learned.md",
        "~/.openclaw/workspace-markets/memory/session-flow-framework.md"
      ]
    }
  },
  "index_interval_minutes": 30
}
EOF
fi

echo ""
echo "Setup complete!"
echo "  Vector store: ~/.openclaw/mem0/data/"
echo "  Config: ~/PandyClaw/data/config/mem0-config.json"
echo "  Scripts: ~/.openclaw/scripts/mem0-{search,index}.sh"
