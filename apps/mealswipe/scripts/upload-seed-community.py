#!/usr/bin/env python3
"""
Upload seed community posts to Supabase so they appear as real posts.
Creates fake profiles and posts with varied timestamps spanning 3 months.
"""

import json
import os
import sys
import uuid
import time
from datetime import datetime, timedelta
from supabase import create_client

with open(os.path.expanduser("~/.openclaw/secrets.json")) as f:
    secrets = json.load(f)

SUPABASE_URL = secrets["Supabase_MealSwipe_URL"]
SUPABASE_KEY = secrets.get("Supabase_MealSwipe_Secret", secrets["Supabase_MealSwipe_Publishable"])
SEED_PATH = "/Users/pandy/PandyClaw/apps/mealswipe/MealSwipe/MealSwipe/Resources/seed-community.json"

client = create_client(SUPABASE_URL, SUPABASE_KEY)


def main():
    with open(SEED_PATH) as f:
        seed = json.load(f)

    profiles = seed["profiles"]
    posts = seed["posts"]

    print(f"Uploading {len(profiles)} seed profiles and {len(posts)} seed posts...")

    # 1. Create profiles with rank titles
    now = datetime.utcnow()
    rank_titles = ["Home Cook", "Line Cook", "Sous Chef", "Head Chef", "Executive Chef", "Master Chef"]

    profile_rows = []
    for p in profiles:
        # Generate a real UUID for each seed profile
        uid = str(uuid.uuid5(uuid.NAMESPACE_DNS, f"seed_{p['id']}"))
        # Assign varied ranks to make the feed look organic
        post_count = int(p.get("id", "0").replace("seed_profile_", "")) * 3
        rank_idx = min(post_count // 10, len(rank_titles) - 1)

        profile_rows.append({
            "id": uid,
            "username": p["username"],
            "post_count": post_count,
            "total_reactions_received": post_count * 8,
            "rank_title": rank_titles[rank_idx],
        })

    # Upsert profiles
    try:
        client.table("profiles").upsert(profile_rows, on_conflict="id").execute()
        print(f"  Uploaded {len(profile_rows)} profiles")
    except Exception as e:
        print(f"  Profile upload error: {e}")

    # 2. Create community posts with varied timestamps
    post_rows = []
    for post in posts:
        profile_id_str = post["profileID"]
        uid = str(uuid.uuid5(uuid.NAMESPACE_DNS, f"seed_{profile_id_str}"))
        post_id = str(uuid.uuid5(uuid.NAMESPACE_DNS, f"seed_{post['id']}"))

        # Convert relativeMinutesAgo to real timestamp
        minutes_ago = post.get("relativeMinutesAgo", 60)
        created_at = (now - timedelta(minutes=minutes_ago)).isoformat()

        post_rows.append({
            "id": post_id,
            "user_id": uid,
            "recipe_id": post.get("recipeID", ""),
            "recipe_name": post.get("recipeName", "Unknown"),
            "caption": post.get("caption", ""),
            "photo_url": post.get("photoURL"),
            "fire_count": post.get("fireCount", 0),
            "heart_count": post.get("heartCount", 0),
            "chef_count": post.get("chefCount", 0),
            "created_at": created_at,
        })

    try:
        client.table("community_posts").upsert(post_rows, on_conflict="id").execute()
        print(f"  Uploaded {len(post_rows)} posts")
    except Exception as e:
        print(f"  Post upload error: {e}")

    print("Done! Seed community is now in Supabase.")


if __name__ == "__main__":
    main()
