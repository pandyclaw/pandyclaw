#!/usr/bin/env python3
"""Market Data MCP Server — wraps schwab-data.py and other market tools"""

import asyncio, json, sys, subprocess
from pathlib import Path

SCHWAB_SCRIPT = Path.home() / ".openclaw/scripts/schwab-data.py"

def run_schwab(args: list) -> str:
    try:
        r = subprocess.run(
            ["python3", str(SCHWAB_SCRIPT)] + args,
            capture_output=True, text=True, timeout=15
        )
        return r.stdout or r.stderr or "No output"
    except Exception as e:
        return f"Error: {e}"

tools = [
    {
        "name": "market_quote",
        "description": "Get real-time stock quote(s). E.g. SPY AAPL NVDA",
        "inputSchema": {
            "type": "object",
            "properties": {
                "symbols": {"type": "string", "description": "Space-separated ticker symbols"}
            },
            "required": ["symbols"]
        }
    },
    {
        "name": "market_history",
        "description": "Get price history (candles) for a symbol",
        "inputSchema": {
            "type": "object",
            "properties": {
                "symbol": {"type": "string"},
                "period": {"type": "integer", "default": 1},
                "freq": {"type": "string", "enum": ["minute", "daily"], "default": "daily"}
            },
            "required": ["symbol"]
        }
    },
    {
        "name": "market_options",
        "description": "Get options chain for a symbol",
        "inputSchema": {
            "type": "object",
            "properties": {
                "symbol": {"type": "string"},
                "option_type": {"type": "string", "enum": ["CALL", "PUT", "ALL"], "default": "ALL"},
                "strikes": {"type": "integer", "default": 5}
            },
            "required": ["symbol"]
        }
    },
    {
        "name": "market_movers",
        "description": "Get top market movers",
        "inputSchema": {
            "type": "object",
            "properties": {
                "index": {"type": "string", "default": "$SPX"},
                "direction": {"type": "string", "enum": ["up", "down"], "default": "up"}
            }
        }
    }
]

async def handle(line: str) -> dict:
    req = json.loads(line)
    method = req.get("method")
    req_id = req.get("id")

    if method == "initialize":
        return {"jsonrpc":"2.0","id":req_id,"result":{"protocolVersion":"2024-11-05","capabilities":{"tools":{}},"serverInfo":{"name":"market-data","version":"1.0"}}}
    elif method == "tools/list":
        return {"jsonrpc":"2.0","id":req_id,"result":{"tools":tools}}
    elif method == "tools/call":
        name = req["params"]["name"]
        args = req["params"].get("arguments", {})
        try:
            if name == "market_quote":
                result = run_schwab(["quote"] + args["symbols"].split())
            elif name == "market_history":
                result = run_schwab(["history", args["symbol"], "--period", str(args.get("period",1)), "--freq", args.get("freq","daily")])
            elif name == "market_options":
                result = run_schwab(["options", args["symbol"], "--type", args.get("option_type","ALL"), "--strikes", str(args.get("strikes",5))])
            elif name == "market_movers":
                result = run_schwab(["movers", args.get("index","$SPX"), "--direction", args.get("direction","up")])
            else:
                result = f"Unknown tool: {name}"
            return {"jsonrpc":"2.0","id":req_id,"result":{"content":[{"type":"text","text":result}]}}
        except Exception as e:
            return {"jsonrpc":"2.0","id":req_id,"result":{"content":[{"type":"text","text":f"Error: {e}"}],"isError":True}}
    else:
        return {"jsonrpc":"2.0","id":req_id,"result":{}}

async def main():
    for line in sys.stdin:
        line = line.strip()
        if not line: continue
        resp = await handle(line)
        print(json.dumps(resp), flush=True)

if __name__ == "__main__":
    asyncio.run(main())
