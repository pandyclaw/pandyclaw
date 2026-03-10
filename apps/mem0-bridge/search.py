#!/usr/bin/env python3
"""
mem0 Bridge — Search

Queries mem0's vector store and returns agent-friendly results.

Usage:
    python3 search.py "NVDA earnings"
    python3 search.py "risk management" --agent markets --limit 5
    python3 search.py "sector rotation" --all-agents
"""

import argparse
import sys

from mem0 import Memory

from mem0_config import get_all_agents, get_mem0_config


def format_results(results: list[dict], query: str) -> str:
    """Format search results in agent-friendly output."""
    if not results:
        return f'=== No results for "{query}" ==='

    lines = [f'=== Search Results for "{query}" ===', ""]

    for i, result in enumerate(results, 1):
        memory_text = result.get("memory", "")
        metadata = result.get("metadata", {}) or {}
        score = result.get("score", 0)

        # Source file (shortened)
        source = metadata.get("source_file", "unknown")
        # Shorten home dir paths
        source = source.replace(str(__import__("pathlib").Path.home()), "~")
        # Try to extract agent/filename portion
        if "/memory/" in source:
            source = source.split("/memory/")[-1]
            agent_dir = source.split("/")[0] if "/" in source else ""
            if agent_dir:
                source = f"{agent_dir}/{source.split('/')[-1]}"

        # Lifecycle info
        lifecycle_parts = []
        if metadata.get("lifecycle_status"):
            lifecycle_parts.append(metadata["lifecycle_status"])
        if metadata.get("observations"):
            lifecycle_parts.append(f"{metadata['observations']} observations")
        if metadata.get("created_date"):
            lifecycle_parts.append(metadata["created_date"])
        lifecycle_str = f"   [{' | '.join(lifecycle_parts)}]" if lifecycle_parts else ""

        # Truncate long memories for display
        display_text = memory_text[:200].strip()
        if len(memory_text) > 200:
            display_text += "..."

        lines.append(f"{i}. [Score: {score:.2f}] ({source})")
        lines.append(f"   {display_text}")
        if lifecycle_str:
            lines.append(lifecycle_str)
        lines.append("")

    return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser(
        description="Search mem0 semantic memory"
    )
    parser.add_argument("query", help="Search query")
    parser.add_argument("--agent", default="markets", help="Agent ID to search (default: markets)")
    parser.add_argument("--limit", type=int, default=5, help="Max results (default: 5)")
    parser.add_argument("--all-agents", action="store_true", help="Search across all agents")
    parser.add_argument("--json", action="store_true", help="Output raw JSON")
    args = parser.parse_args()

    config = get_mem0_config()
    memory = Memory.from_config(config)

    all_results = []

    if args.all_agents:
        agents = get_all_agents()
        if not agents:
            agents = [args.agent]  # fallback
        for agent_id in agents:
            try:
                results = memory.search(args.query, user_id=agent_id, limit=args.limit)
                if isinstance(results, dict):
                    results = results.get("results", [])
                all_results.extend(results)
            except Exception as e:
                print(f"Warning: search failed for agent '{agent_id}': {e}", file=sys.stderr)
    else:
        try:
            results = memory.search(args.query, user_id=args.agent, limit=args.limit)
            if isinstance(results, dict):
                results = results.get("results", [])
            all_results = results
        except Exception as e:
            print(f"Error: search failed: {e}", file=sys.stderr)
            sys.exit(1)

    # Sort by score descending and limit
    all_results.sort(key=lambda r: r.get("score", 0), reverse=True)
    all_results = all_results[:args.limit]

    if args.json:
        import json
        print(json.dumps(all_results, indent=2, default=str))
    else:
        print(format_results(all_results, args.query))


if __name__ == "__main__":
    main()
