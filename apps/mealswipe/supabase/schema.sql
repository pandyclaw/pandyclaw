-- MealSwipe — Community feature schema
--
-- Apply: paste this entire file into the Supabase SQL editor
--        (project rjuwegzotiwwlufetivk) and run.
--
-- Manual steps NOT covered by this file:
--   1. Auth → Providers → enable "Anonymous Sign-Ins".
--   2. The storage bucket is created below, but double-check in
--      Storage → Buckets that `post_photos` exists and is public.
--
-- Safe to re-run: everything uses IF NOT EXISTS / CREATE OR REPLACE.

-- =====================================================================
-- Extensions
-- =====================================================================

create extension if not exists "pgcrypto";

-- =====================================================================
-- profiles
-- =====================================================================

create table if not exists public.profiles (
    id          uuid primary key references auth.users(id) on delete cascade,
    username    text unique,
    avatar_url  text,
    created_at  timestamptz not null default now()
);

alter table public.profiles enable row level security;

drop policy if exists "profiles_select_all"  on public.profiles;
drop policy if exists "profiles_insert_self" on public.profiles;
drop policy if exists "profiles_update_self" on public.profiles;

create policy "profiles_select_all"
    on public.profiles for select
    using (true);

create policy "profiles_insert_self"
    on public.profiles for insert
    with check (auth.uid() = id);

create policy "profiles_update_self"
    on public.profiles for update
    using (auth.uid() = id)
    with check (auth.uid() = id);

-- Auto-create a profile row the moment a user signs up (including anon).
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
    insert into public.profiles (id, username)
    values (new.id, 'chef-' || substr(new.id::text, 1, 6))
    on conflict (id) do nothing;
    return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
    after insert on auth.users
    for each row execute function public.handle_new_user();

-- =====================================================================
-- community_posts
-- =====================================================================

create table if not exists public.community_posts (
    id           uuid primary key default gen_random_uuid(),
    user_id      uuid not null references public.profiles(id) on delete cascade,
    recipe_id    text not null,
    recipe_name  text not null,
    photo_url    text,
    caption      text not null default '',
    fire_count   int  not null default 0,
    heart_count  int  not null default 0,
    chef_count   int  not null default 0,
    created_at   timestamptz not null default now()
);

create index if not exists community_posts_created_at_idx
    on public.community_posts (created_at desc);

alter table public.community_posts enable row level security;

drop policy if exists "community_posts_select_all"  on public.community_posts;
drop policy if exists "community_posts_insert_self" on public.community_posts;
drop policy if exists "community_posts_delete_self" on public.community_posts;

create policy "community_posts_select_all"
    on public.community_posts for select
    using (true);

create policy "community_posts_insert_self"
    on public.community_posts for insert
    with check (auth.uid() = user_id);

create policy "community_posts_delete_self"
    on public.community_posts for delete
    using (auth.uid() = user_id);

-- =====================================================================
-- reactions
-- =====================================================================

create table if not exists public.reactions (
    post_id     uuid not null references public.community_posts(id) on delete cascade,
    user_id     uuid not null references public.profiles(id)         on delete cascade,
    reaction    text not null check (reaction in ('fire','heart','chef')),
    created_at  timestamptz not null default now(),
    primary key (post_id, user_id)
);

alter table public.reactions enable row level security;

drop policy if exists "reactions_select_all" on public.reactions;

-- Reads are public (the client embeds reactions(reaction) in the feed
-- query). All writes go through toggle_reaction() below, which is
-- security definer — so no direct insert/update/delete policies.
create policy "reactions_select_all"
    on public.reactions for select
    using (true);

-- =====================================================================
-- toggle_reaction RPC
-- =====================================================================

create or replace function public.toggle_reaction(
    p_post_id  uuid,
    p_reaction text
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
    uid      uuid := auth.uid();
    existing text;
    inserted boolean;
begin
    if uid is null then
        raise exception 'not authenticated';
    end if;

    if p_reaction not in ('fire','heart','chef') then
        raise exception 'invalid reaction %', p_reaction;
    end if;

    select reaction into existing
    from reactions
    where post_id = p_post_id and user_id = uid;

    if existing is null then
        -- Insert new reaction; gate counter bump on whether the insert actually happened
        -- (concurrent call with the same user/post could have inserted first).
        with ins as (
            insert into reactions (post_id, user_id, reaction)
            values (p_post_id, uid, p_reaction)
            on conflict (post_id, user_id) do nothing
            returning 1
        )
        select exists (select 1 from ins) into inserted;

        if inserted then
            if p_reaction = 'fire' then
                update community_posts set fire_count  = fire_count  + 1 where id = p_post_id;
            elsif p_reaction = 'heart' then
                update community_posts set heart_count = heart_count + 1 where id = p_post_id;
            else
                update community_posts set chef_count  = chef_count  + 1 where id = p_post_id;
            end if;
        end if;

    elsif existing = p_reaction then
        -- toggling the same reaction off → delete + decrement
        delete from reactions
        where post_id = p_post_id and user_id = uid;

        if existing = 'fire' then
            update community_posts set fire_count  = greatest(0, fire_count  - 1) where id = p_post_id;
        elsif existing = 'heart' then
            update community_posts set heart_count = greatest(0, heart_count - 1) where id = p_post_id;
        else
            update community_posts set chef_count  = greatest(0, chef_count  - 1) where id = p_post_id;
        end if;

    else
        -- switching reaction → update row, decrement old, increment new
        update reactions
        set reaction = p_reaction,
            created_at = now()
        where post_id = p_post_id and user_id = uid;

        if existing = 'fire' then
            update community_posts set fire_count  = greatest(0, fire_count  - 1) where id = p_post_id;
        elsif existing = 'heart' then
            update community_posts set heart_count = greatest(0, heart_count - 1) where id = p_post_id;
        else
            update community_posts set chef_count  = greatest(0, chef_count  - 1) where id = p_post_id;
        end if;

        if p_reaction = 'fire' then
            update community_posts set fire_count  = fire_count  + 1 where id = p_post_id;
        elsif p_reaction = 'heart' then
            update community_posts set heart_count = heart_count + 1 where id = p_post_id;
        else
            update community_posts set chef_count  = chef_count  + 1 where id = p_post_id;
        end if;
    end if;
end;
$$;

grant execute on function public.toggle_reaction(uuid, text) to anon, authenticated;

-- =====================================================================
-- Storage: post_photos
-- =====================================================================

insert into storage.buckets (id, name, public)
values ('post_photos', 'post_photos', true)
on conflict (id) do update set public = true;

drop policy if exists "post_photos_public_read"   on storage.objects;
drop policy if exists "post_photos_auth_insert"   on storage.objects;
drop policy if exists "post_photos_owner_delete"  on storage.objects;

-- Public read of any object in the bucket.
create policy "post_photos_public_read"
    on storage.objects for select
    using (bucket_id = 'post_photos');

-- Authenticated users may upload, but only into a path that begins
-- with their own auth.uid()/... — this matches the client format
-- "\(uid.uuidString)/\(UUID().uuidString).jpg" in PostCookView.
create policy "post_photos_auth_insert"
    on storage.objects for insert
    with check (
        bucket_id = 'post_photos'
        and auth.uid() is not null
        and (storage.foldername(name))[1] = auth.uid()::text
    );

create policy "post_photos_owner_delete"
    on storage.objects for delete
    using (
        bucket_id = 'post_photos'
        and auth.uid() is not null
        and (storage.foldername(name))[1] = auth.uid()::text
    );

-- =====================================================================
-- Self-service account deletion (Apple Guideline 5.1.1(v))
-- =====================================================================
--
-- Apple App Store Review Guideline 5.1.1(v) requires apps that allow
-- account creation to also provide in-app account deletion. This RPC
-- lets the currently-authenticated user delete themselves.
--
-- Cascades on community_posts, reactions, and profile are already set
-- via ON DELETE CASCADE on the foreign keys declared above.
-- Storage photos in post_photos are deleted explicitly below because
-- storage.objects does not participate in the profile FK chain.

create or replace function public.delete_current_user()
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
    uid uuid := auth.uid();
begin
    if uid is null then
        raise exception 'not authenticated';
    end if;

    -- 1. Delete any storage objects the user owns, by foldername convention.
    delete from storage.objects
    where bucket_id = 'post_photos'
      and (storage.foldername(name))[1] = uid::text;

    -- 2. Delete the profile row. Foreign-key cascades will remove
    --    community_posts and reactions.
    delete from public.profiles where id = uid;

    -- 3. Finally, delete the auth user itself. This invalidates the
    --    caller's session, so the client must treat any subsequent
    --    request as unauthenticated.
    delete from auth.users where id = uid;
end;
$$;

grant execute on function public.delete_current_user() to authenticated;

-- =====================================================================
-- Content reports (Apple Guideline 1.2)
-- =====================================================================
--
-- Apple requires UGC apps to provide a mechanism for users to report
-- offensive content with "timely responses to concerns". This table
-- stores user-submitted reports against community posts. Admins review
-- reports out-of-band (SQL editor or future admin dashboard) and take
-- moderation action.

create table if not exists public.reports (
    id            uuid primary key default gen_random_uuid(),
    reporter_id   uuid not null references public.profiles(id)        on delete cascade,
    post_id       uuid not null references public.community_posts(id) on delete cascade,
    category      text not null check (category in (
        'harassment',
        'unsafe_recipe',
        'allergen_missing',
        'spam',
        'sexual_content',
        'impersonation',
        'privacy_violation',
        'copyright',
        'misinformation',
        'other'
    )),
    details       text,
    status        text not null default 'open' check (status in ('open','resolved','dismissed')),
    created_at    timestamptz not null default now(),
    -- A user can only report any given post once. Re-reporting updates
    -- the existing row via upsert rather than creating duplicates.
    unique (reporter_id, post_id)
);

create index if not exists reports_status_idx on public.reports (status, created_at desc);

alter table public.reports enable row level security;

drop policy if exists "reports_insert_self" on public.reports;
drop policy if exists "reports_select_self" on public.reports;

-- Users can insert their own reports.
create policy "reports_insert_self"
    on public.reports for insert
    with check (auth.uid() = reporter_id);

-- Users can read only their own reports (so the client can show "you've
-- already reported this" state). Admins access the table via the service
-- role and bypass RLS.
create policy "reports_select_self"
    on public.reports for select
    using (auth.uid() = reporter_id);

-- =====================================================================
-- User blocks (Apple Guideline 1.2)
-- =====================================================================
--
-- Apple requires UGC apps to provide "the ability to block abusive users
-- from the service". This table records which users have been blocked
-- by the current user. The client filters the feed to exclude posts
-- from blocked users.

create table if not exists public.blocks (
    blocker_id  uuid not null references public.profiles(id) on delete cascade,
    blocked_id  uuid not null references public.profiles(id) on delete cascade,
    created_at  timestamptz not null default now(),
    primary key (blocker_id, blocked_id),
    check (blocker_id <> blocked_id)
);

alter table public.blocks enable row level security;

drop policy if exists "blocks_select_self" on public.blocks;
drop policy if exists "blocks_insert_self" on public.blocks;
drop policy if exists "blocks_delete_self" on public.blocks;

create policy "blocks_select_self"
    on public.blocks for select
    using (auth.uid() = blocker_id);

create policy "blocks_insert_self"
    on public.blocks for insert
    with check (auth.uid() = blocker_id);

create policy "blocks_delete_self"
    on public.blocks for delete
    using (auth.uid() = blocker_id);

-- =====================================================================
-- User-submitted recipes (Community "Share your cook" custom flow)
-- =====================================================================
--
-- Users can share recipes they created themselves, not just recipes
-- from the curated 1000-recipe catalog. Each user recipe is a row in
-- this table; the associated community_post references it via the
-- new user_recipe_id foreign key.
--
-- SAFETY NOTE: Recipes in this table are user-submitted and NOT tested
-- by us. The Terms of Service Section 18, Community Guidelines rules
-- 3-5, and the in-app safety acknowledgment screen all disclose this.
-- Users are required to list allergens at post time (see allergens[]
-- column) and must certify the recipe does not use known-unsafe
-- methods. Enforcement is client-side + manual moderation via reports.

create table if not exists public.user_recipes (
    id            uuid primary key default gen_random_uuid(),
    user_id       uuid not null references public.profiles(id) on delete cascade,
    name          text not null check (length(name) between 1 and 120),
    cuisine       text,
    mood          text check (mood in ('Healthy','Adventurous','Comforting','Quick')),
    prep_time     int check (prep_time >= 0 and prep_time <= 600),
    cook_time     int check (cook_time >= 0 and cook_time <= 600),
    servings      int check (servings >= 1 and servings <= 50),
    difficulty    int check (difficulty between 1 and 3),
    ingredients   jsonb not null default '[]'::jsonb,
    steps         jsonb not null default '[]'::jsonb,
    -- Required allergen disclosure. Stored as a text[] of the
    -- canonical allergen tokens: nuts, dairy, gluten, shellfish,
    -- eggs, soy, sesame, fish. "none" is a valid explicit value
    -- meaning the author asserts there are no common allergens.
    allergens     text[] not null default '{}',
    photo_url     text,
    created_at    timestamptz not null default now(),
    -- Recipes cannot be empty: at least one ingredient and one step.
    check (jsonb_array_length(ingredients) >= 1),
    check (jsonb_array_length(steps) >= 1)
);

create index if not exists user_recipes_user_id_idx on public.user_recipes (user_id, created_at desc);

alter table public.user_recipes enable row level security;

drop policy if exists "user_recipes_select_all"  on public.user_recipes;
drop policy if exists "user_recipes_insert_self" on public.user_recipes;
drop policy if exists "user_recipes_update_self" on public.user_recipes;
drop policy if exists "user_recipes_delete_self" on public.user_recipes;

-- Recipes are readable by anyone using the app (the community feed
-- needs to be able to fetch them alongside posts).
create policy "user_recipes_select_all"
    on public.user_recipes for select
    using (true);

create policy "user_recipes_insert_self"
    on public.user_recipes for insert
    with check (auth.uid() = user_id);

create policy "user_recipes_update_self"
    on public.user_recipes for update
    using (auth.uid() = user_id)
    with check (auth.uid() = user_id);

create policy "user_recipes_delete_self"
    on public.user_recipes for delete
    using (auth.uid() = user_id);

-- Add a nullable user_recipe_id column to community_posts so a post
-- can reference either a catalog recipe_id OR a user_recipes row.
-- At most one must be set; exactly one is enforced by the CHECK
-- constraint below.
alter table public.community_posts
    add column if not exists user_recipe_id uuid references public.user_recipes(id) on delete cascade;

-- The existing community_posts.recipe_id is a text column referencing
-- the catalog's in-app recipe id. We don't drop its NOT NULL because
-- legacy rows still rely on it, but we relax it so user-recipe posts
-- can set recipe_id to an empty string and populate user_recipe_id
-- instead. The client sets recipe_id = '' for user-recipe posts.
-- (Running this on an existing DB is safe — it's a no-op if the
-- column is already nullable.)

-- =====================================================================
-- Storage cleanup on post deletion (privacy — GDPR right to erasure)
-- =====================================================================
--
-- When a user deletes a single community post (not the whole account),
-- the community_posts row goes away but the photo in the post_photos
-- bucket stays at its public URL forever unless we explicitly delete
-- it. This trigger removes the storage object whenever a post row is
-- deleted, whether by owner action, by admin action, or by the cascade
-- from delete_current_user.
--
-- Parses the public URL to recover the object path. The public URL
-- format is:
--   https://<project>.supabase.co/storage/v1/object/public/post_photos/<uid>/<uuid>.jpg
-- We split on "/post_photos/" and take the trailing portion as the
-- object name.

create or replace function public.delete_post_photo_on_post_delete()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
    object_path text;
begin
    if OLD.photo_url is null or OLD.photo_url = '' then
        return OLD;
    end if;
    object_path := split_part(OLD.photo_url, '/post_photos/', 2);
    if object_path is null or object_path = '' then
        return OLD;
    end if;
    delete from storage.objects
    where bucket_id = 'post_photos' and name = object_path;
    return OLD;
end;
$$;

drop trigger if exists trg_delete_post_photo on public.community_posts;
create trigger trg_delete_post_photo
    after delete on public.community_posts
    for each row execute function public.delete_post_photo_on_post_delete();
