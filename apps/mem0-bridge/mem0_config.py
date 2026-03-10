"""
mem0 Bridge — Configuration loader.

Reads config from ~/PandyClaw/data/config/mem0-config.json and returns
a mem0-compatible config dict. Falls back to sensible defaults.
"""

import json
import os
from pathlib import Path
from typing import List, Optional


DEFAULT_CONFIG_PATH = Path.home() / "PandyClaw" / "data" / "config" / "mem0-config.json"
DEFAULT_VECTOR_STORE_PATH = Path.home() / ".openclaw" / "mem0" / "data"


def _expand(p: str) -> str:
    """Expand ~ in paths."""
    return str(Path(p).expanduser())


def load_config(config_path: Optional[str] = None) -> dict:
    """Load mem0-config.json and return raw config dict."""
    path = Path(config_path) if config_path else DEFAULT_CONFIG_PATH
    if path.exists():
        with open(path) as f:
            return json.load(f)
    return {}


def get_mem0_config(config_path: Optional[str] = None) -> dict:
    """Build a mem0-compatible config dict from our config file.

    Priority for LLM:
      1. ANTHROPIC_API_KEY → Anthropic Claude
      2. OPENAI_API_KEY → OpenAI (fallback)
      3. Raise RuntimeError
    """
    raw = load_config(config_path)

    # Resolve vector store path
    vs_cfg = raw.get("vector_store", {}).get("config", {})
    vs_path = _expand(vs_cfg.get("path", str(DEFAULT_VECTOR_STORE_PATH)))
    collection = vs_cfg.get("collection_name", "pandyclaw_memory")

    # Ensure vector store dir exists
    Path(vs_path).mkdir(parents=True, exist_ok=True)

    # Determine LLM provider
    # Priority: ANTHROPIC_API_KEY > OPENAI_API_KEY > OpenClaw gateway proxy
    anthropic_key = os.environ.get("ANTHROPIC_API_KEY")
    openai_key = os.environ.get("OPENAI_API_KEY")
    gateway_token = os.environ.get("OPENCLAW_GATEWAY_TOKEN")

    if anthropic_key:
        llm_model = raw.get("llm", {}).get("model", "claude-sonnet-4-6")
        llm_config = {
            "provider": "anthropic",
            "config": {
                "model": llm_model,
                "api_key": anthropic_key,
            },
        }
    elif openai_key:
        llm_config = {
            "provider": "openai",
            "config": {
                "model": "gpt-4o-mini",
                "api_key": openai_key,
            },
        }
    elif gateway_token:
        # Use OpenClaw gateway's OpenAI-compatible chat completions endpoint
        gateway_port = os.environ.get("OPENCLAW_GATEWAY_PORT", "18789")
        llm_model = raw.get("llm", {}).get("model", "claude-sonnet-4-6")
        llm_config = {
            "provider": "openai",
            "config": {
                "model": llm_model,
                "api_key": gateway_token,
                "openai_base_url": f"http://127.0.0.1:{gateway_port}/v1",
            },
        }
    else:
        raise RuntimeError(
            "No API key found. Set ANTHROPIC_API_KEY, OPENAI_API_KEY, "
            "or OPENCLAW_GATEWAY_TOKEN."
        )

    # Determine embedder — use OpenAI if key available, else huggingface default
    if openai_key:
        embedder_config = {
            "provider": "openai",
            "config": {
                "model": "text-embedding-3-small",
                "api_key": openai_key,
            },
        }
    else:
        embedder_config = {
            "provider": "huggingface",
            "config": {
                "model": "sentence-transformers/all-MiniLM-L6-v2",
            },
        }

    # Determine embedding dimension based on provider
    if embedder_config["provider"] == "huggingface":
        embedding_model_dims = 384  # all-MiniLM-L6-v2
    else:
        embedding_model_dims = 1536  # text-embedding-3-small

    config = {
        "llm": llm_config,
        "embedder": embedder_config,
        "vector_store": {
            "provider": "qdrant",
            "config": {
                "collection_name": collection,
                "path": vs_path,
                "embedding_model_dims": embedding_model_dims,
                "on_disk": True,
            },
        },
        "version": "v1.1",
    }

    return config


def get_agent_files(agent_id: str, config_path: Optional[str] = None) -> List[str]:
    """Get the list of index files for a given agent."""
    raw = load_config(config_path)
    agents = raw.get("agents", {})
    agent_cfg = agents.get(agent_id, {})
    return [_expand(f) for f in agent_cfg.get("index_files", [])]


def get_all_agents(config_path: Optional[str] = None) -> List[str]:
    """Return list of all configured agent IDs."""
    raw = load_config(config_path)
    return list(raw.get("agents", {}).keys())
