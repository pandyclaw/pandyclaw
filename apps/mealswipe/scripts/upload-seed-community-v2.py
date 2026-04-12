#!/usr/bin/env python3
"""
Upload seed community to Supabase with proper auth users.
Creates anonymous auth users via Admin API, then profiles + posts.
"""

import json
import os
import uuid
import time
from datetime import datetime, timedelta, timezone
from supabase import create_client
import urllib.request

with open(os.path.expanduser("~/.openclaw/secrets.json")) as f:
    secrets = json.load(f)

SUPABASE_URL = secrets["Supabase_MealSwipe_URL"]
SUPABASE_KEY = secrets.get("Supabase_MealSwipe_Secret", secrets["Supabase_MealSwipe_Publishable"])
SEED_PATH = "/Users/pandy/PandyClaw/apps/mealswipe/MealSwipe/MealSwipe/Resources/seed-community.json"

client = create_client(SUPABASE_URL, SUPABASE_KEY)


def create_auth_user(uid: str) -> bool:
    """Create an auth user via Supabase Admin API."""
    url = f"{SUPABASE_URL}/auth/v1/admin/users"
    data = json.dumps({
        "id": uid,
        "email": f"seed_{uid[:8]}@mealswipe.local",
        "email_confirm": True,
        "password": f"seed_pass_{uid[:12]}",
        "user_metadata": {"is_seed": True},
    }).encode()
    req = urllib.request.Request(url, data=data, method="POST")
    req.add_header("Authorization", f"Bearer {SUPABASE_KEY}")
    req.add_header("apikey", SUPABASE_KEY)
    req.add_header("Content-Type", "application/json")
    try:
        resp = urllib.request.urlopen(req, timeout=10)
        return resp.getcode() in (200, 201)
    except urllib.error.HTTPError as e:
        body = e.read().decode()
        if "already been registered" in body or "already exists" in body:
            return True  # already created
        print(f"  Auth user error: {e.code} {body[:100]}")
        return False
    except Exception as e:
        print(f"  Auth user error: {e}")
        return False


def main():
    with open(SEED_PATH) as f:
        seed = json.load(f)

    profiles = seed["profiles"]
    posts = seed["posts"]
    now = datetime.now(timezone.utc)

    # Assign varied ranks
    rank_progression = [
        "Home Cook", "Home Cook", "Line Cook", "Line Cook", "Line Cook",
        "Sous Chef", "Sous Chef", "Head Chef", "Head Chef", "Executive Chef",
    ]

    print(f"Creating {len(profiles)} seed auth users + profiles...")

    # Map seed profile IDs to real UUIDs
    id_map = {}
    for i, p in enumerate(profiles):
        uid = str(uuid.uuid5(uuid.NAMESPACE_DNS, f"mealswipe_seed_{p['id']}"))
        id_map[p["id"]] = uid

        # Create auth user
        if not create_auth_user(uid):
            print(f"  SKIP {p['username']} — auth user failed")
            continue

        # Create profile
        rank_idx = i % len(rank_progression)
        post_count = [0, 0, 3, 5, 4, 12, 15, 30, 28, 55][rank_idx]

        try:
            client.table("profiles").upsert({
                "id": uid,
                "username": p["username"],
                "post_count": post_count,
                "total_reactions_received": post_count * 7,
                "rank_title": rank_progression[rank_idx],
            }, on_conflict="id").execute()
            print(f"  ✓ {p['username']} ({rank_progression[rank_idx]})")
        except Exception as e:
            print(f"  Profile error for {p['username']}: {e}")

        time.sleep(0.3)

    print(f"\nCreating {len(posts)} seed posts...")

    for post in posts:
        profile_id = post["profileID"]
        uid = id_map.get(profile_id)
        if not uid:
            continue

        minutes_ago = post.get("relativeMinutesAgo", 60)
        created_at = (now - timedelta(minutes=minutes_ago)).isoformat()
        post_id = str(uuid.uuid5(uuid.NAMESPACE_DNS, f"mealswipe_seed_{post['id']}"))

        try:
            client.table("community_posts").upsert({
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
            }, on_conflict="id").execute()
            print(f"  ✓ {post.get('recipeName', '?')}")
        except Exception as e:
            print(f"  Post error: {e}")

        time.sleep(0.2)

    print("\nDone!")


if __name__ == "__main__":
    main()
