#!/usr/bin/env python3
"""
Generate seed community data (profiles, posts, comments) for MealSwipe.

Output: apps/mealswipe/MealSwipe/MealSwipe/Resources/seed-community.json

The seed content is bundled with the app and rendered in the Community
feed to avoid the empty-state problem on fresh installs. Posts reference
real recipes from recipes.json by id + name so they can show the actual
recipe image when tapped.

Honest note: these profiles and discussions are fake. The profiles are
labeled "seed_*" internally and will eventually be replaced by real
community posts once the app has real users. See SeedCommunity.swift
for how the client merges them into the live feed.
"""
from __future__ import annotations
import json
import random
from pathlib import Path

ROOT = Path(__file__).parent.parent
RECIPES_JSON = ROOT / "MealSwipe" / "MealSwipe" / "Resources" / "recipes.json"
OUT = ROOT / "MealSwipe" / "MealSwipe" / "Resources" / "seed-community.json"

# Deterministic — always produce the same seed so the feed is stable.
random.seed(42)

# ---------------------------------------------------------------------
# 40 fake profiles
# ---------------------------------------------------------------------
# Usernames sound like real home cook handles. Avatar colors spread
# across a muted warm palette so the feed looks diverse.

PROFILE_USERNAMES = [
    "chef_anna", "ramen_mike", "pasta_dad", "spice_life", "sundaysauce",
    "taco_tuesday", "bakelab", "greengrace", "wokboy", "bistroserena",
    "curry_corner", "saltandpep", "flavor_fix", "maplesmith", "soupseason",
    "grillhacks", "ovenlove", "farmhouse_j", "homecook_lee", "brinedbird",
    "cheese_pls", "spoonful_zoe", "lunchbox_r", "pintrest_mom", "dinnerbell",
    "foodie.ben", "koreatown_k", "wildyeast", "smokeandash", "pantryraid",
    "rollingpin", "chopblock", "toastlover", "spicycook", "dailybake",
    "weekendchef", "plateup", "feedmelater", "brothbrothbroth", "leftoverleo",
]

PROFILE_COLORS = [
    "#FF6B35", "#FFB347", "#4CAF50", "#42A5F5", "#AB47BC",
    "#EF5350", "#FF7043", "#26A69A", "#66BB6A", "#7E57C2",
    "#5C6BC0", "#EC407A", "#8D6E63", "#78909C", "#FFA726",
    "#9CCC65", "#29B6F6", "#FFCA28", "#D4E157", "#BA68C8",
    "#F06292", "#4DB6AC", "#FFD54F", "#A1887F", "#90A4AE",
    "#7986CB", "#81C784", "#E57373", "#FFB74D", "#64B5F6",
    "#AED581", "#4FC3F7", "#FF8A65", "#DCE775", "#B0BEC5",
    "#9575CD", "#4DD0E1", "#FFF176", "#F48FB1", "#BCAAA4",
]

assert len(PROFILE_USERNAMES) == 40
assert len(PROFILE_COLORS) == 40

profiles = []
for i, (username, color) in enumerate(zip(PROFILE_USERNAMES, PROFILE_COLORS)):
    profiles.append({
        "id": f"seed_profile_{i:02d}",
        "username": username,
        "avatarColor": color,
    })

# ---------------------------------------------------------------------
# Pick real recipes from the catalog to attach posts to
# ---------------------------------------------------------------------

recipes = json.loads(RECIPES_JSON.read_text())
# Pick 25 recipes across cuisines for variety. Using fixed seed.
sample = random.sample(recipes, 25)

# ---------------------------------------------------------------------
# Post caption templates and comment pools
# ---------------------------------------------------------------------
# A tight set of realistic-sounding captions and comments.
# Variables {recipe} and {cuisine} get substituted per-post.

CAPTION_TEMPLATES = [
    "Made {recipe} for the first time tonight. Took me way longer than I expected but WORTH IT.",
    "Second attempt at {recipe} and I'm finally happy with it. The trick was lower heat and more patience.",
    "My partner said this was the best thing I've ever cooked. Going into the regular rotation immediately.",
    "Rainy Tuesday, needed comfort. {recipe} delivered.",
    "Kids actually ate their vegetables for once. Recipe: {recipe}.",
    "First {cuisine} recipe I've ever tried. Don't think it'll be my last.",
    "{recipe} for Sunday dinner. House smells incredible.",
    "This is my grandmother's {recipe} recipe but I cheated and used the catalog version. Still good but hers was better.",
    "Meal prepped {recipe} for the week. Lunches are SORTED.",
    "Tried {recipe} with a few substitutions and it still came out amazing.",
    "Proof I can make {cuisine} food without burning the kitchen down. {recipe}.",
    "{recipe} — turned out great, would make again. Only change: double the garlic.",
    "My {cuisine} obsession continues. Last night: {recipe}.",
    "New favorite unlocked: {recipe}. Simple, cheap, satisfying.",
    "Made {recipe} for a dinner party and got three recipe requests. Sending them here.",
    "First recipe I've ever cooked without constantly checking the instructions. Progress!",
    "{recipe} for lunch. Leftovers are tonight's dinner. Zero complaints.",
    "Bit ambitious for a Tuesday but {recipe} happened.",
    "This is the version of {recipe} I've been chasing. Everything finally clicked.",
    "Kids are picky. This passed. Adding {recipe} to the keeper list.",
    "Friday night {cuisine} night. {recipe}. Glass of wine. Perfect.",
    "Meal plan said {recipe}. Meal plan was right.",
    "Tried the {cuisine} cuisine filter and {recipe} jumped out. So glad I made it.",
    "{recipe} in under an hour. Weekday win.",
    "Best thing I've made all month: {recipe}.",
]

COMMENT_POOL = [
    "This looks incredible. Adding to my save list right now.",
    "Okay now I'm hungry. Thanks.",
    "Made this last week too — did you use fresh or dried herbs?",
    "The color on this is perfect. How long did it take you?",
    "Tried this recipe with boneless thighs instead and it worked great.",
    "Can confirm, this recipe is a banger.",
    "Did you follow the recipe exactly or change anything?",
    "My kids would devour this. Going on the list.",
    "That plating is chef-level honestly.",
    "How did you get the sauce that thick? Mine came out runny.",
    "Saving this for Sunday.",
    "I've been wanting to try this cuisine. Is it beginner-friendly?",
    "Unreal. What cookware did you use?",
    "Did this take much prep time?",
    "Looks like it belongs in a restaurant. Well done.",
    "Trying this tonight — wish me luck 🙏",
    "Mouth is watering. Seriously.",
    "Love seeing real home cooks post their wins. Keep it up.",
    "This is making me regret what I'm eating right now.",
    "Can you recommend a substitute for the main protein? Trying to do vegetarian.",
    "I made this once and burnt it. You clearly didn't. Props.",
    "Beautiful. What side did you serve it with?",
    "Okay okay I'm making this tomorrow.",
    "The crust on that looks SO good.",
    "Instantly regretting my takeout decision tonight.",
    "Had this at a restaurant once and never knew you could make it at home. Game changer.",
    "My grandma used to make something like this. Thanks for the nostalgia.",
    "Do you prep the ingredients the night before or same day?",
    "This looks restaurant quality. Not kidding.",
    "Following for more posts like this.",
    "Can I use canned instead of fresh? Pressed for time this week.",
    "Heart eyes emoji on the plating.",
    "I never comment on these but I had to — this looks amazing.",
    "What temperature did you cook it at?",
    "Added to my cookbook. Making this weekend.",
    "The kind of dinner that makes the whole week feel better.",
    "Tried this last month — so underrated of a recipe.",
    "Any tips for a first-timer? Looks intimidating but I want to try.",
    "This is my new goal. Mine never looks this good.",
    "Weeknight or weekend cook? Trying to figure out when to plan it.",
]

# Short reply templates — sound like casual back-and-forth
REPLY_POOL = [
    "Yes exactly this!",
    "Agreed, the recipe is forgiving like that.",
    "Same! I was surprised how fast it came together.",
    "Oh interesting, I didn't try that.",
    "Totally — that was my experience too.",
    "Good question, I'd love to know.",
    "Reporting back — made it tonight, great tip.",
    "Haha same, the first time I burnt mine 😅",
    "Fresh basil at the end is the move.",
    "Thanks! Took me a few tries to get there.",
    "You'll love it. Low effort big reward.",
    "Use whatever you have — it's flexible.",
    "Lower heat is the key for sure.",
    "I add chili flakes, game changer.",
    "Double the sauce, trust me.",
]

# ---------------------------------------------------------------------
# Build posts
# ---------------------------------------------------------------------

posts = []
for i, recipe in enumerate(sample):
    profile_idx = random.randrange(len(profiles))
    author = profiles[profile_idx]

    caption = random.choice(CAPTION_TEMPLATES).format(
        recipe=recipe["name"],
        cuisine=recipe["cuisine"],
    )

    # Plausible engagement numbers skewed to smaller counts so nothing
    # looks fake-viral. Log-ish distribution.
    fire_count = random.choice([2, 4, 5, 7, 8, 10, 12, 15, 18, 22, 28, 35, 42, 55, 68])
    heart_count = random.randint(1, max(3, fire_count // 2))
    chef_count = random.randint(0, max(2, fire_count // 4))
    share_count = random.randint(0, max(1, fire_count // 6))
    repost_count = random.randint(0, max(1, fire_count // 10))

    # Pick a post age from a weighted distribution spanning minutes to
    # months. A real community feed mixes posts from every timescale,
    # so we bucket them: minutes / hours today / days this week /
    # weeks / months ago. Percentages sum to 100.
    bucket = random.choices(
        population=["minutes", "hours", "days", "weeks", "months"],
        weights=[15, 25, 30, 20, 10],
        k=1,
    )[0]
    if bucket == "minutes":
        post_minutes = random.randint(2, 55)
    elif bucket == "hours":
        post_minutes = random.randint(60, 1320)            # 1h–22h
    elif bucket == "days":
        post_minutes = random.randint(1440, 10080)         # 1d–7d
    elif bucket == "weeks":
        post_minutes = random.randint(10080, 60480)        # 1w–6w
    else:  # months
        post_minutes = random.randint(60480, 262080)       # 6w–6mo

    # Generate 2-6 top-level comments from random other profiles.
    # Comments are posted between 1 minute and min(post_minutes-1, ~3 days)
    # after the post itself so they always look like they happened after.
    num_comments = random.randint(2, 6)
    commenters = random.sample(
        [p for p in profiles if p["id"] != author["id"]],
        k=num_comments,
    )
    comments = []
    for j, commenter in enumerate(commenters):
        # How long after the post was this comment posted? Clamp so we
        # don't end up with a negative "minutes ago".
        max_delay = max(1, min(post_minutes - 1, 4320))     # up to ~3 days
        comment_delay = random.randint(1, max_delay)
        comment_minutes = post_minutes - comment_delay
        comment_like_count = random.randint(0, 12)

        # 45% chance of having 1-3 replies. Replies can land anywhere
        # from 1 minute up to 5 days after the parent comment (clamped
        # so we don't pass "now").
        replies = []
        if random.random() < 0.45:
            num_replies = random.randint(1, 3)
            reply_pool = [p for p in profiles if p["id"] != commenter["id"]]
            repliers = random.sample(reply_pool, k=min(num_replies, len(reply_pool)))
            for k, replier in enumerate(repliers):
                reply_delay_max = max(1, min(comment_minutes - 1, 7200))  # up to 5 days
                reply_delay = random.randint(1, reply_delay_max)
                replies.append({
                    "id": f"seed_reply_{i:02d}_{j:02d}_{k:02d}",
                    "profileID": replier["id"],
                    "text": random.choice(REPLY_POOL),
                    "relativeMinutesAgo": max(1, comment_minutes - reply_delay),
                    "likeCount": random.randint(0, 5),
                })
            # Sort replies oldest-first
            replies.sort(key=lambda r: -r["relativeMinutesAgo"])

        comments.append({
            "id": f"seed_comment_{i:02d}_{j:02d}",
            "profileID": commenter["id"],
            "text": random.choice(COMMENT_POOL),
            "relativeMinutesAgo": comment_minutes,
            "likeCount": comment_like_count,
            "replies": replies,
        })
    # Sort comments oldest-first so newer replies stack at the bottom
    comments.sort(key=lambda c: -c["relativeMinutesAgo"])

    posts.append({
        "id": f"seed_post_{i:02d}",
        "profileID": author["id"],
        "recipeID": recipe["id"],
        "recipeName": recipe["name"],
        "cuisine": recipe["cuisine"],
        "caption": caption,
        "fireCount": fire_count,
        "heartCount": heart_count,
        "chefCount": chef_count,
        "shareCount": share_count,
        "repostCount": repost_count,
        "relativeMinutesAgo": post_minutes,
        "comments": comments,
    })

# Sort posts newest-first (smallest relativeMinutesAgo at top)
posts.sort(key=lambda p: p["relativeMinutesAgo"])

# ---------------------------------------------------------------------
# Write
# ---------------------------------------------------------------------

output = {
    "version": 1,
    "profiles": profiles,
    "posts": posts,
}

OUT.parent.mkdir(parents=True, exist_ok=True)
OUT.write_text(json.dumps(output, indent=2, ensure_ascii=False))

print(f"Wrote {OUT}")
print(f"  {len(profiles)} profiles")
print(f"  {len(posts)} posts")
print(f"  {sum(len(p['comments']) for p in posts)} comments")
