# mem0 Semantic Memory Bridge — Build Instructions

## What to Build

A lightweight bridge that:
1. Indexes markdown memory files into mem0's vector store
2. Provides a CLI search tool for agents to query memories semantically
3. Runs as simple scripts (no long-running service required)

## Tech Decisions

- **Use Python** (mem0ai pip package is more mature than npm, better local vector store support)
- **Vector store:** Use mem0's built-in default (Qdrant in-memory or local FAISS) — NO external services
- **LLM for extraction:** Use Anthropic Claude (we already have the API key) via env var ANTHROPIC_API_KEY
- **Embedding model:** Use OpenAI embeddings if available, otherwise mem0 default

## Files to Create

### 1. `setup.sh` — One-time setup
```bash
#!/bin/bash
pip3 install mem0ai --break-system-packages
# Create data directory
mkdir -p ~/.openclaw/mem0/data
```

### 2. `mem0_config.py` — Configuration
- Read config from ~/PandyClaw/data/config/mem0-config.json
- Default to Markets Manager pilot configuration
- Support Anthropic Claude as LLM backend

### 3. `index.py` — Indexer script
**Usage:** `python3 index.py [--agent markets] [--file path/to/KNOWLEDGE.md] [--all]`

Logic:
- Read markdown file(s)
- Split into entries by `## ` headers (each section = one memory entry)
- For each entry, extract metadata:
  - source_file, agent_id, section_header, lifecycle_status (parse [ACTIVE], [CONFIRMED] etc.)
  - created date (parse from lifecycle header if present)
- Check if entry already indexed (hash comparison to avoid duplicates)
- Add new/changed entries to mem0 via `memory.add()`
- Use agent_id as mem0's `user_id` for scoping

### 4. `search.py` — Search script
**Usage:** `python3 search.py "query" [--agent markets] [--limit 5] [--all-agents]`

Output format (agent-friendly):
```
=== Search Results for "NVDA earnings" ===

1. [Score: 0.89] (markets/KNOWLEDGE.md)
   NVDA tends to sell off 5-8% within 2 weeks of WSB peak bullishness.
   [CONFIRMED | 3 observations | 2026-03-08]

2. [Score: 0.82] (markets/lessons-learned.md)  
   PREVENTION RULE: Always check IV percentile before earnings plays.
   [2026-03-05]

3. [Score: 0.71] (research/KNOWLEDGE.md)
   NVDA AI datacenter revenue growing 200%+ YoY. Key catalyst for sector.
   [PROVISIONAL | 2026-03-07]
```

### 5. Shell wrappers for agents
`~/.openclaw/scripts/mem0-search.sh` — wrapper that calls search.py
`~/.openclaw/scripts/mem0-index.sh` — wrapper that calls index.py

### 6. `test.py` — Basic test
- Index a sample markdown file
- Search for known content
- Verify results are relevant
- Print pass/fail

## Configuration File (~/PandyClaw/data/config/mem0-config.json)
```json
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
```

## Important Rules
- NEVER index secrets, credentials, or openclaw.json
- NEVER make mem0 a hard dependency — agents must work without it
- Keep the vector store LOCAL (no cloud services)
- Use Anthropic Claude for fact extraction (we have the API key via ANTHROPIC_API_KEY env var)
- If ANTHROPIC_API_KEY is not set, fall back to OpenAI if OPENAI_API_KEY is set, else fail gracefully
- Store vector data at ~/.openclaw/mem0/data/
- All scripts should be executable and have clear --help output

## After Building
- Run test.py to verify
- Index Markets Manager's files as proof of concept
- Show search results for a sample query
