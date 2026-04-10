-- MealSwipe Referral System
-- Run in Supabase SQL Editor

-- Step 1: Waitlist table with referral tracking
CREATE TABLE IF NOT EXISTS waitlist (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email TEXT UNIQUE NOT NULL,
    referral_code TEXT UNIQUE NOT NULL,
    referred_by TEXT,  -- referral_code of the person who referred them
    referral_count INTEGER NOT NULL DEFAULT 0,
    position INTEGER,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    ip_address TEXT
);

-- Step 2: Index for fast referral code lookups
CREATE INDEX IF NOT EXISTS idx_waitlist_referral_code ON waitlist(referral_code);
CREATE INDEX IF NOT EXISTS idx_waitlist_referred_by ON waitlist(referred_by);
CREATE INDEX IF NOT EXISTS idx_waitlist_email ON waitlist(email);

-- Step 3: Function to generate short referral codes
CREATE OR REPLACE FUNCTION generate_referral_code()
RETURNS TEXT AS $$
DECLARE
    chars TEXT := 'abcdefghjkmnpqrstuvwxyz23456789';
    code TEXT := '';
    i INTEGER;
BEGIN
    FOR i IN 1..8 LOOP
        code := code || substr(chars, floor(random() * length(chars) + 1)::int, 1);
    END LOOP;
    RETURN code;
END;
$$ LANGUAGE plpgsql;

-- Step 4: Function to handle new waitlist signup with referral
CREATE OR REPLACE FUNCTION waitlist_signup(
    signup_email TEXT,
    referrer_code TEXT DEFAULT NULL,
    signup_ip TEXT DEFAULT NULL
)
RETURNS JSON AS $$
DECLARE
    new_code TEXT;
    new_id UUID;
    new_position INTEGER;
    referrer_id UUID;
    referrer_count INTEGER;
BEGIN
    -- Check if email already exists
    IF EXISTS (SELECT 1 FROM waitlist WHERE email = lower(signup_email)) THEN
        RETURN json_build_object(
            'success', true,
            'existing', true,
            'message', 'You''re already on the list!'
        );
    END IF;

    -- Generate unique referral code
    LOOP
        new_code := generate_referral_code();
        EXIT WHEN NOT EXISTS (SELECT 1 FROM waitlist WHERE referral_code = new_code);
    END LOOP;

    -- Calculate position (end of list, but referrals move you up)
    SELECT COALESCE(MAX(position), 0) + 1 INTO new_position FROM waitlist;

    -- Insert new signup
    INSERT INTO waitlist (email, referral_code, referred_by, position, ip_address)
    VALUES (lower(signup_email), new_code, referrer_code, new_position, signup_ip)
    RETURNING id INTO new_id;

    -- If referred, increment referrer's count and move them up
    IF referrer_code IS NOT NULL AND EXISTS (SELECT 1 FROM waitlist WHERE referral_code = referrer_code) THEN
        UPDATE waitlist
        SET referral_count = referral_count + 1
        WHERE referral_code = referrer_code
        RETURNING referral_count INTO referrer_count;

        -- Move referrer up 5 positions per referral (min position 1)
        UPDATE waitlist
        SET position = GREATEST(1, position - 5)
        WHERE referral_code = referrer_code;
    END IF;

    RETURN json_build_object(
        'success', true,
        'existing', false,
        'referral_code', new_code,
        'position', new_position
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Step 5: Function to get referral stats for a user
CREATE OR REPLACE FUNCTION get_referral_stats(user_code TEXT)
RETURNS JSON AS $$
DECLARE
    result JSON;
BEGIN
    SELECT json_build_object(
        'email', w.email,
        'referral_code', w.referral_code,
        'referral_count', w.referral_count,
        'position', w.position,
        'total_waitlist', (SELECT COUNT(*) FROM waitlist),
        'tier', CASE
            WHEN w.referral_count >= 100 THEN 'michelin_star'
            WHEN w.referral_count >= 50 THEN 'certified_chef'
            WHEN w.referral_count >= 25 THEN 'executive_chef'
            WHEN w.referral_count >= 10 THEN 'head_chef'
            WHEN w.referral_count >= 5 THEN 'sous_chef'
            WHEN w.referral_count >= 3 THEN 'home_cook'
            WHEN w.referral_count >= 1 THEN 'taste_tester'
            ELSE 'none'
        END,
        'tier_name', CASE
            WHEN w.referral_count >= 100 THEN 'Michelin Star'
            WHEN w.referral_count >= 50 THEN 'Certified Chef'
            WHEN w.referral_count >= 25 THEN 'Executive Chef'
            WHEN w.referral_count >= 10 THEN 'Head Chef'
            WHEN w.referral_count >= 5 THEN 'Sous Chef'
            WHEN w.referral_count >= 3 THEN 'Home Cook'
            WHEN w.referral_count >= 1 THEN 'Taste Tester'
            ELSE 'Newcomer'
        END,
        'reward', CASE
            WHEN w.referral_count >= 100 THEN 'Lifetime Pro'  -- Michelin Star
            WHEN w.referral_count >= 50 THEN '1 year Pro'    -- Certified Chef
            WHEN w.referral_count >= 25 THEN '6 months Pro'
            WHEN w.referral_count >= 10 THEN '2 months Pro'
            WHEN w.referral_count >= 5 THEN '1 month Pro'
            WHEN w.referral_count >= 3 THEN '2 weeks Plus'
            WHEN w.referral_count >= 1 THEN 'Early access'
            ELSE 'None yet'
        END,
        'next_tier_at', CASE
            WHEN w.referral_count >= 100 THEN NULL
            WHEN w.referral_count >= 50 THEN 100
            WHEN w.referral_count >= 25 THEN 50
            WHEN w.referral_count >= 10 THEN 25
            WHEN w.referral_count >= 5 THEN 10
            WHEN w.referral_count >= 3 THEN 5
            WHEN w.referral_count >= 1 THEN 3
            ELSE 1
        END
    ) INTO result
    FROM waitlist w
    WHERE w.referral_code = user_code;

    RETURN result;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Step 6: RLS — waitlist is admin-only except through functions
ALTER TABLE waitlist ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Service role only" ON waitlist
    FOR ALL USING (false);

-- The SECURITY DEFINER functions bypass RLS

-- Step 7: Verified referrals — only count when referee actually uses the app
-- A referral is "verified" when the referred user:
--   1. Downloads the app (creates a profile via anon auth)
--   2. Performs a qualifying action (saves a recipe, creates a meal plan, or posts)
-- Call this from the iOS app after the qualifying action:

ALTER TABLE waitlist
ADD COLUMN IF NOT EXISTS verified BOOLEAN NOT NULL DEFAULT FALSE;

CREATE OR REPLACE FUNCTION verify_referral(referee_email TEXT)
RETURNS VOID AS $$
DECLARE
    ref_code TEXT;
BEGIN
    -- Mark this waitlist entry as verified
    UPDATE waitlist
    SET verified = TRUE
    WHERE email = lower(referee_email) AND verified = FALSE
    RETURNING referred_by INTO ref_code;

    -- If they were referred, NOW credit the referrer
    IF ref_code IS NOT NULL THEN
        UPDATE waitlist
        SET referral_count = referral_count + 1
        WHERE referral_code = ref_code;
    END IF;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Note: referral_count in waitlist_signup() should NOT increment immediately.
-- Instead, it only increments when verify_referral() is called.
-- Update waitlist_signup to remove the immediate increment:

CREATE OR REPLACE FUNCTION waitlist_signup(
    signup_email TEXT,
    referrer_code TEXT DEFAULT NULL,
    signup_ip TEXT DEFAULT NULL
)
RETURNS JSON AS $$
DECLARE
    new_code TEXT;
    new_id UUID;
    new_position INTEGER;
BEGIN
    IF EXISTS (SELECT 1 FROM waitlist WHERE email = lower(signup_email)) THEN
        RETURN json_build_object('success', true, 'existing', true,
            'message', 'You''re already on the list!');
    END IF;

    LOOP
        new_code := generate_referral_code();
        EXIT WHEN NOT EXISTS (SELECT 1 FROM waitlist WHERE referral_code = new_code);
    END LOOP;

    SELECT COALESCE(MAX(position), 0) + 1 INTO new_position FROM waitlist;

    INSERT INTO waitlist (email, referral_code, referred_by, position, ip_address)
    VALUES (lower(signup_email), new_code, referrer_code, new_position, signup_ip);

    -- Do NOT increment referrer count here. Wait for verify_referral()
    -- when the referee actually uses the app.

    RETURN json_build_object(
        'success', true,
        'existing', false,
        'referral_code', new_code,
        'position', new_position
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
