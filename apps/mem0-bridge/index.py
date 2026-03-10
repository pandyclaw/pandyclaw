#!/usr/bin/env python3
"""
mem0 Bridge — Indexer

Reads markdown files and indexes them into mem0's vector store.
Each ## section becomes a separate memory entry with metadata.

Usage:
    python3 index.py --agent markets
    python3 index.py --file path/to/KNOWLEDGE.md --agent markets
    python3 index.py --all
"""

import argparse
import hashlib
import json
import re
import sys
from pathlib import Path

from mem0 import Memory

from mem0_config import get_agent_files, get_all_agents, get_mem0_config


HASH_STORE_PATH = Path.home() / ".openclaw" / "mem0" / "data" / "index_hashes.json"


def load_hashes() -> dict:
    """Load previously indexed content hashes."""
    if HASH_STORE_PATH.exists():
        with open(HASH_STORE_PATH) as f:
            return json.load(f)
    return {}


def save_hashes(hashes: dict):
    """Persist content hashes."""
    HASH_STORE_PATH.parent.mkdir(parents=True, exist_ok=True)
    with open(HASH_STORE_PATH, "w") as f:
        json.dump(hashes, f, indent=2)


def content_hash(text: str) -> str:
    """SHA-256 hash of content for dedup."""
    return hashlib.sha256(text.encode()).hexdigest()


def parse_lifecycle(text: str) -> dict:
    """Extract lifecycle metadata from section text.

    Looks for patterns like [ACTIVE], [CONFIRMED], [PROVISIONAL],
    and date patterns like 2026-03-08.
    """
    meta = {}

    # Lifecycle status
    status_match = re.search(r"\[(ACTIVE|CONFIRMED|PROVISIONAL|RETIRED|PENDING)\b", text)
    if status_match:
        meta["lifecycle_status"] = status_match.group(1)

    # Observation count
    obs_match = re.search(r"(\d+)\s+observations?", text)
    if obs_match:
        meta["observations"] = int(obs_match.group(1))

    # Date
    date_match = re.search(r"(\d{4}-\d{2}-\d{2})", text)
    if date_match:
        meta["created_date"] = date_match.group(1)

    return meta


def split_markdown(filepath: str) -> list:
    """Split a markdown file into sections by ## headers.

    Returns list of dicts with keys: header, content, metadata.
    """
    path = Path(filepath)
    if not path.exists():
        print(f"  Warning: File not found: {filepath}", file=sys.stderr)
        return []

    text = path.read_text(encoding="utf-8")
    sections = []

    # Split on ## headers (keep # top-level as context but don't index separately)
    parts = re.split(r"^(## .+)$", text, flags=re.MULTILINE)

    # parts alternates: [preamble, header1, body1, header2, body2, ...]
    i = 1  # Skip preamble
    while i < len(parts) - 1:
        header = parts[i].strip()
        body = parts[i + 1].strip()

        if body:  # Skip empty sections
            lifecycle = parse_lifecycle(body)
            sections.append({
                "header": header.lstrip("# ").strip(),
                "content": body,
                "metadata": {
                    "source_file": str(path),
                    "section_header": header.lstrip("# ").strip(),
                    **lifecycle,
                },
            })
        i += 2

    # If no ## headers found, index the whole file as one entry
    if not sections and text.strip():
        sections.append({
            "header": path.stem,
            "content": text.strip(),
            "metadata": {
                "source_file": str(path),
                "section_header": path.stem,
            },
        })

    return sections


def index_file(memory: Memory, filepath: str, agent_id: str, hashes: dict) -> int:
    """Index a single file. Returns count of new/updated entries."""
    sections = split_markdown(filepath)
    added = 0

    for section in sections:
        key = f"{filepath}::{section['header']}"
        h = content_hash(section["content"])

        if hashes.get(key) == h:
            continue  # Already indexed, no changes

        # Build the memory text with context
        memory_text = f"[{section['header']}]\n{section['content']}"

        try:
            memory.add(
                memory_text,
                user_id=agent_id,
                metadata=section["metadata"],
            )
            hashes[key] = h
            added += 1
        except Exception as e:
            print(f"  Error indexing '{section['header']}': {e}", file=sys.stderr)

    return added


def main():
    parser = argparse.ArgumentParser(
        description="Index markdown files into mem0 semantic memory"
    )
    parser.add_argument("--agent", default="markets", help="Agent ID (default: markets)")
    parser.add_argument("--file", help="Specific file to index")
    parser.add_argument("--all", action="store_true", help="Index all configured agents")
    args = parser.parse_args()

    config = get_mem0_config()
    memory = Memory.from_config(config)
    hashes = load_hashes()
    total_added = 0

    if args.all:
        agents = get_all_agents()
        for agent_id in agents:
            files = get_agent_files(agent_id)
            print(f"Indexing agent: {agent_id} ({len(files)} files)")
            for f in files:
                count = index_file(memory, f, agent_id, hashes)
                total_added += count
                if count:
                    print(f"  +{count} entries from {Path(f).name}")
    elif args.file:
        filepath = str(Path(args.file).expanduser().resolve())
        print(f"Indexing file: {filepath} (agent: {args.agent})")
        total_added = index_file(memory, filepath, args.agent, hashes)
    else:
        files = get_agent_files(args.agent)
        if not files:
            print(f"No files configured for agent '{args.agent}'.")
            print("Use --file to specify a file, or configure in mem0-config.json.")
            sys.exit(1)
        print(f"Indexing agent: {args.agent} ({len(files)} files)")
        for f in files:
            count = index_file(memory, f, args.agent, hashes)
            total_added += count
            if count:
                print(f"  +{count} entries from {Path(f).name}")

    # Flush qdrant storage to disk
    if hasattr(memory, "vector_store") and hasattr(memory.vector_store, "client"):
        memory.vector_store.client.close()

    save_hashes(hashes)
    print(f"\nDone. {total_added} new/updated entries indexed.")


if __name__ == "__main__":
    main()
