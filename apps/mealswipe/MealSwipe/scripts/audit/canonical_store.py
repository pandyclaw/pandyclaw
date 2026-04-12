"""Load and expose the canonical ingredient dictionary."""
import json
from .config import CANONICAL_PATH


class CanonicalStore:
    def __init__(self):
        with open(CANONICAL_PATH) as f:
            data = json.load(f)
        self.canonicals: dict[str, dict] = {}
        self.by_id: dict[str, dict] = {}
        for c in data["canonicals"]:
            self.canonicals[c["id"]] = c
            self.by_id[c["id"]] = c

    def allergens_for(self, canonical_id: str) -> list[str]:
        c = self.canonicals.get(canonical_id)
        return c["allergens"] if c else []

    def all_items(self) -> list[dict]:
        return list(self.canonicals.values())
