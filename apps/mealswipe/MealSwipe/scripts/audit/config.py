"""Paths and constants for the audit system."""
from pathlib import Path

ROOT = Path(__file__).parent.parent.parent / "MealSwipe"
RECIPES_PATH = ROOT / "Resources" / "recipes.json"
CANONICAL_PATH = ROOT / "Resources" / "canonical-ingredients.json"
