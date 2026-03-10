#!/usr/bin/env python3
"""
mem0 Bridge — Integration Test

Creates a sample markdown file, indexes it, searches for known content,
and verifies the results are relevant.
"""

import os
import sys
import tempfile
from pathlib import Path

# Add bridge dir to path
sys.path.insert(0, str(Path(__file__).parent))

SAMPLE_MD = """\
# Test Knowledge Base

## NVDA Earnings Pattern
NVDA tends to sell off 5-8% within 2 weeks of WSB peak bullishness.
This pattern has been observed 3 times in 2025-2026.
[CONFIRMED | 3 observations | 2026-03-08]

## Risk Management Rule
PREVENTION RULE: Always check IV percentile before earnings plays.
High IV crush can wipe out directional gains even when right on direction.
[ACTIVE | 2026-03-05]

## Sector Rotation Signal
When XLF outperforms XLK for 3+ consecutive weeks, it often signals
a broader rotation from growth to value. Watch TLT correlation.
[PROVISIONAL | 1 observation | 2026-03-07]

## Portfolio Sizing
Never allocate more than 5% of portfolio to a single earnings play.
Scale in with 1/3 positions over 3 days for macro trades.
[CONFIRMED | 2026-02-20]
"""


def main():
    print("=== mem0 Bridge Integration Test ===\n")

    # Check API key
    if not (os.environ.get("ANTHROPIC_API_KEY") or os.environ.get("OPENAI_API_KEY")
            or os.environ.get("OPENCLAW_GATEWAY_TOKEN")):
        print("FAIL: No API key found. Set ANTHROPIC_API_KEY, OPENAI_API_KEY, or OPENCLAW_GATEWAY_TOKEN.")
        sys.exit(1)

    # Import after path setup
    from mem0 import Memory

    from mem0_config import get_mem0_config
    from index import content_hash, index_file, parse_lifecycle, split_markdown

    passed = 0
    failed = 0

    def check(name: str, condition: bool, detail: str = ""):
        nonlocal passed, failed
        if condition:
            print(f"  PASS: {name}")
            passed += 1
        else:
            print(f"  FAIL: {name} — {detail}")
            failed += 1

    # Test 1: parse_lifecycle
    print("Test 1: Lifecycle parsing")
    meta = parse_lifecycle("[CONFIRMED | 3 observations | 2026-03-08]")
    check("status", meta.get("lifecycle_status") == "CONFIRMED", f"got {meta.get('lifecycle_status')}")
    check("observations", meta.get("observations") == 3, f"got {meta.get('observations')}")
    check("date", meta.get("created_date") == "2026-03-08", f"got {meta.get('created_date')}")

    # Test 2: split_markdown
    print("\nTest 2: Markdown splitting")
    with tempfile.NamedTemporaryFile(mode="w", suffix=".md", delete=False) as f:
        f.write(SAMPLE_MD)
        tmp_path = f.name

    try:
        sections = split_markdown(tmp_path)
        check("section count", len(sections) == 4, f"got {len(sections)}")
        check("first header", sections[0]["header"] == "NVDA Earnings Pattern",
              f"got '{sections[0]['header']}'")
        check("metadata present", "source_file" in sections[0]["metadata"])

        # Test 3: content_hash dedup
        print("\nTest 3: Content hashing")
        h1 = content_hash("test content")
        h2 = content_hash("test content")
        h3 = content_hash("different content")
        check("same content same hash", h1 == h2)
        check("diff content diff hash", h1 != h3)

        # Test 4: Index and search
        print("\nTest 4: Index and search (this may take a moment...)")
        config = get_mem0_config()
        memory = Memory.from_config(config)
        hashes = {}

        count = index_file(memory, tmp_path, "test_agent", hashes)
        check("entries indexed", count > 0, f"indexed {count} entries")

        # Search for known content
        results = memory.search("NVDA earnings sell off", user_id="test_agent", limit=3)
        if isinstance(results, dict):
            results = results.get("results", [])
        check("search returns results", len(results) > 0, "no results returned")

        if results:
            top_result = results[0]
            top_text = top_result.get("memory", "").lower()
            check("top result relevant", "nvda" in top_text or "earnings" in top_text or "sell" in top_text,
                  f"got: {top_text[:100]}")

        # Test 5: Dedup — re-index should add 0
        print("\nTest 5: Dedup on re-index")
        count2 = index_file(memory, tmp_path, "test_agent", hashes)
        check("no duplicates on re-index", count2 == 0, f"added {count2} (expected 0)")

    finally:
        os.unlink(tmp_path)

    # Summary
    print(f"\n{'='*40}")
    print(f"Results: {passed} passed, {failed} failed")
    if failed:
        print("Some tests FAILED.")
        sys.exit(1)
    else:
        print("All tests PASSED!")
        sys.exit(0)


if __name__ == "__main__":
    main()
