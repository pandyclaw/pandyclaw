# PandyClaw Claude Code Setup

## Available MCP Tools

### Research & Web
- **tavily**: AI-optimized web search — use for research, news, facts
- **firecrawl**: Web scraping — use for full page content extraction
- **puppeteer**: Browser automation + screenshots of any public URL
- **github**: GitHub search, PRs, issues, code search

### Browser (OpenClaw Chrome Profiles)
- **openclaw-browser**: Control 4 dedicated Chrome profiles
  - `personal` — Gmail, Drive, Calendar (port 18801)
  - `research` — Google, Reddit, X, HN (port 18802)
  - `ai-research` — ArXiv, HuggingFace, Scholar (port 18804)
  - `markets` — TradingView, Yahoo Finance (port 18803)
  - Tools: `browser_screenshot`, `browser_snapshot`, `browser_navigate`, `browser_tabs`

### Memory
- **pandyclaw-memory**: Read/write OpenClaw workspace memory
  - `memory_read(file)` — read any workspace file
  - `memory_write(file, content)` — write + auto-commit
  - `memory_search(query)` — search across memory files
  - `memory_list()` — list all memory files

### Communication
- **pandyclaw-discord**: Send Discord messages
  - Channels: daily-intel, pandy-center, operations

### Market Data
- **market-data**: Real-time quotes, history, options, movers via Schwab
  - `market_quote(symbols)` — e.g. "SPY AAPL NVDA"
  - `market_history(symbol, period, freq)`
  - `market_options(symbol, option_type, strikes)`
  - `market_movers(index, direction)`

## Agent Roles (When to Use What)

**Research task**: tavily → firecrawl for full content → browser_snapshot for live data
**Market research**: market_quote + market_history → firecrawl for news → memory_write results
**Code task**: built-in file/bash tools (no MCP needed for local files)
**Screenshots**: puppeteer for public URLs, openclaw-browser for authenticated sessions
**Remember findings**: memory_write to ~/workspace/memory/ → auto-commits to git
**Send updates**: pandyclaw-discord to #daily-intel or #pandy-center

## Key Paths
- Workspace: ~/.openclaw/workspace-cleo/
- Memory: ~/.openclaw/workspace-cleo/memory/
- Scripts: ~/.openclaw/scripts/
- PandyClaw data: ~/PandyClaw/data/
