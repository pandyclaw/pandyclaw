-- MealSwipe Spam Detection System
-- Run this in Supabase SQL Editor (Dashboard → SQL Editor → New query)
--
-- Creates:
-- 1. post_status column on community_posts (published/flagged/hidden)
-- 2. user_post_counts view for monitoring
-- 3. auto_flag_spam() trigger function
-- 4. RLS policy updates to hide flagged posts from other users

-- Step 1: Add post status column
ALTER TABLE community_posts
ADD COLUMN IF NOT EXISTS status TEXT NOT NULL DEFAULT 'published'
CHECK (status IN ('published', 'flagged', 'hidden'));

-- Step 2: Add spam score tracking to profiles
ALTER TABLE profiles
ADD COLUMN IF NOT EXISTS spam_score INTEGER NOT NULL DEFAULT 0,
ADD COLUMN IF NOT EXISTS is_restricted BOOLEAN NOT NULL DEFAULT FALSE;

-- Step 3: Function to count recent posts and auto-flag
CREATE OR REPLACE FUNCTION auto_flag_spam()
RETURNS TRIGGER AS $$
DECLARE
    recent_count INTEGER;
    hourly_limit INTEGER := 10;  -- max 10 posts per hour
    daily_limit INTEGER := 30;   -- max 30 posts per day
BEGIN
    -- Count posts by this user in the last hour
    SELECT COUNT(*) INTO recent_count
    FROM community_posts
    WHERE user_id = NEW.user_id
      AND created_at > NOW() - INTERVAL '1 hour';

    -- If over hourly limit, flag this post + restrict user
    IF recent_count > hourly_limit THEN
        -- Flag this post
        NEW.status := 'flagged';

        -- Increment spam score and restrict user
        UPDATE profiles
        SET spam_score = spam_score + 1,
            is_restricted = TRUE
        WHERE id = NEW.user_id;

        -- Flag ALL recent posts from this user for review
        UPDATE community_posts
        SET status = 'flagged'
        WHERE user_id = NEW.user_id
          AND created_at > NOW() - INTERVAL '1 hour'
          AND status = 'published';
    END IF;

    -- Also check daily limit
    SELECT COUNT(*) INTO recent_count
    FROM community_posts
    WHERE user_id = NEW.user_id
      AND created_at > NOW() - INTERVAL '24 hours';

    IF recent_count > daily_limit THEN
        NEW.status := 'flagged';

        UPDATE profiles
        SET spam_score = spam_score + 2,
            is_restricted = TRUE
        WHERE id = NEW.user_id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Step 4: Attach trigger to community_posts inserts
DROP TRIGGER IF EXISTS spam_check_trigger ON community_posts;
CREATE TRIGGER spam_check_trigger
    BEFORE INSERT ON community_posts
    FOR EACH ROW
    EXECUTE FUNCTION auto_flag_spam();

-- Step 5: RLS policy — hide flagged/hidden posts from non-authors
-- First drop existing select policy if it exists
DROP POLICY IF EXISTS "Users can view published posts" ON community_posts;

CREATE POLICY "Users can view published posts"
ON community_posts FOR SELECT
USING (
    status = 'published'
    OR user_id = auth.uid()  -- authors can always see their own posts
);

-- Step 6: Prevent restricted users from posting
CREATE OR REPLACE FUNCTION check_user_restricted()
RETURNS TRIGGER AS $$
DECLARE
    user_restricted BOOLEAN;
BEGIN
    SELECT is_restricted INTO user_restricted
    FROM profiles
    WHERE id = NEW.user_id;

    IF user_restricted = TRUE THEN
        RAISE EXCEPTION 'Your account is temporarily restricted. Contact support.';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS restrict_check_trigger ON community_posts;
CREATE TRIGGER restrict_check_trigger
    BEFORE INSERT ON community_posts
    FOR EACH ROW
    EXECUTE FUNCTION check_user_restricted();

-- Step 7: Admin view — see all flagged posts for review
CREATE OR REPLACE VIEW flagged_posts_review AS
SELECT
    cp.id,
    cp.user_id,
    p.username,
    cp.caption,
    cp.photo_url,
    cp.created_at,
    cp.status,
    p.spam_score,
    p.is_restricted,
    (SELECT COUNT(*) FROM community_posts WHERE user_id = cp.user_id AND created_at > NOW() - INTERVAL '24 hours') as posts_24h
FROM community_posts cp
JOIN profiles p ON p.id = cp.user_id
WHERE cp.status = 'flagged'
ORDER BY cp.created_at DESC;

-- Step 8: Function to unrestrict a user (run manually after review)
CREATE OR REPLACE FUNCTION unrestrict_user(target_user_id UUID)
RETURNS VOID AS $$
BEGIN
    UPDATE profiles
    SET is_restricted = FALSE, spam_score = 0
    WHERE id = target_user_id;

    -- Publish their flagged posts (or delete them)
    UPDATE community_posts
    SET status = 'published'
    WHERE user_id = target_user_id AND status = 'flagged';
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Step 9: Function to ban a user and delete all their posts
CREATE OR REPLACE FUNCTION ban_user(target_user_id UUID)
RETURNS VOID AS $$
BEGIN
    UPDATE profiles
    SET is_restricted = TRUE, spam_score = 999
    WHERE id = target_user_id;

    UPDATE community_posts
    SET status = 'hidden'
    WHERE user_id = target_user_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Step 10: Auto-unrestrict after time period
-- Restriction duration scales with spam_score:
--   Score 1 (first offense): 24 hours
--   Score 2-3: 7 days
--   Score 4+: 30 days
--   Score 999 (manual ban): never auto-unrestricts

ALTER TABLE profiles
ADD COLUMN IF NOT EXISTS restricted_at TIMESTAMPTZ;

-- Update auto_flag_spam to set restricted_at
CREATE OR REPLACE FUNCTION auto_flag_spam()
RETURNS TRIGGER AS $$
DECLARE
    recent_count INTEGER;
    hourly_limit INTEGER := 10;
    daily_limit INTEGER := 30;
BEGIN
    SELECT COUNT(*) INTO recent_count
    FROM community_posts
    WHERE user_id = NEW.user_id
      AND created_at > NOW() - INTERVAL '1 hour';

    IF recent_count > hourly_limit THEN
        NEW.status := 'flagged';
        UPDATE profiles
        SET spam_score = spam_score + 1,
            is_restricted = TRUE,
            restricted_at = NOW()
        WHERE id = NEW.user_id;

        UPDATE community_posts
        SET status = 'flagged'
        WHERE user_id = NEW.user_id
          AND created_at > NOW() - INTERVAL '1 hour'
          AND status = 'published';
    END IF;

    SELECT COUNT(*) INTO recent_count
    FROM community_posts
    WHERE user_id = NEW.user_id
      AND created_at > NOW() - INTERVAL '24 hours';

    IF recent_count > daily_limit THEN
        NEW.status := 'flagged';
        UPDATE profiles
        SET spam_score = spam_score + 2,
            is_restricted = TRUE,
            restricted_at = NOW()
        WHERE id = NEW.user_id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Update check_user_restricted to auto-unrestrict based on time
CREATE OR REPLACE FUNCTION check_user_restricted()
RETURNS TRIGGER AS $$
DECLARE
    user_restricted BOOLEAN;
    user_spam_score INTEGER;
    user_restricted_at TIMESTAMPTZ;
    restriction_duration INTERVAL;
BEGIN
    SELECT is_restricted, spam_score, restricted_at
    INTO user_restricted, user_spam_score, user_restricted_at
    FROM profiles
    WHERE id = NEW.user_id;

    IF user_restricted = TRUE THEN
        -- Calculate restriction duration based on spam score
        IF user_spam_score >= 999 THEN
            -- Manual ban — never auto-unrestricts
            RAISE EXCEPTION 'Your account has been permanently restricted. Contact support.';
        ELSIF user_spam_score >= 4 THEN
            restriction_duration := INTERVAL '30 days';
        ELSIF user_spam_score >= 2 THEN
            restriction_duration := INTERVAL '7 days';
        ELSE
            restriction_duration := INTERVAL '24 hours';
        END IF;

        -- Check if restriction period has passed
        IF user_restricted_at IS NOT NULL AND NOW() > user_restricted_at + restriction_duration THEN
            -- Auto-unrestrict
            UPDATE profiles
            SET is_restricted = FALSE
            WHERE id = NEW.user_id;
            -- Allow the post through
            RETURN NEW;
        ELSE
            RAISE EXCEPTION 'Your account is temporarily restricted. Try again later.';
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Step 11: Cron-style cleanup — publish flagged posts from auto-unrestricted users
-- Run this periodically (e.g., daily via Supabase Edge Function or pg_cron)
CREATE OR REPLACE FUNCTION cleanup_expired_restrictions()
RETURNS VOID AS $$
BEGIN
    -- Find users whose restriction has expired
    UPDATE community_posts cp
    SET status = 'published'
    FROM profiles p
    WHERE cp.user_id = p.id
      AND cp.status = 'flagged'
      AND p.is_restricted = TRUE
      AND p.spam_score < 999
      AND p.restricted_at IS NOT NULL
      AND (
          (p.spam_score < 2 AND p.restricted_at + INTERVAL '24 hours' < NOW()) OR
          (p.spam_score >= 2 AND p.spam_score < 4 AND p.restricted_at + INTERVAL '7 days' < NOW()) OR
          (p.spam_score >= 4 AND p.spam_score < 999 AND p.restricted_at + INTERVAL '30 days' < NOW())
      );

    -- Unrestrict those users
    UPDATE profiles
    SET is_restricted = FALSE
    WHERE is_restricted = TRUE
      AND spam_score < 999
      AND restricted_at IS NOT NULL
      AND (
          (spam_score < 2 AND restricted_at + INTERVAL '24 hours' < NOW()) OR
          (spam_score >= 2 AND spam_score < 4 AND restricted_at + INTERVAL '7 days' < NOW()) OR
          (spam_score >= 4 AND spam_score < 999 AND restricted_at + INTERVAL '30 days' < NOW())
      );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
