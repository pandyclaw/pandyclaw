-- MealSwipe Recipes Schema
-- Run this in Supabase SQL Editor to create the recipes infrastructure.

-- 1. Recipes table
create table if not exists public.recipes (
    id                      text primary key,
    name                    text not null,
    cuisine                 text not null,
    mood_category           text not null,
    meal_type               text,
    prep_time               int not null default 0,
    cook_time               int not null default 0,
    difficulty              int not null default 2 check (difficulty between 1 and 3),
    calories                int not null default 0,
    servings                int not null default 2,
    description             text not null default '',
    rating                  double precision not null default 0,
    rating_count            int not null default 0,
    image_url               text,
    tags                    text[] not null default '{}',
    dietary_tags            text[] not null default '{}',
    computed_allergens      text[] not null default '{}',
    computed_canonical_ids  text[] not null default '{}',
    allergen_coverage       jsonb,
    -- Detail fields (fetched on demand when user taps a recipe)
    ingredients             jsonb not null default '[]'::jsonb,
    steps                   jsonb not null default '[]'::jsonb,
    nutrition               jsonb not null default '{}'::jsonb,
    -- Metadata
    is_active               boolean not null default true,
    created_at              timestamptz not null default now(),
    updated_at              timestamptz not null default now()
);

-- 2. Indexes for efficient filtering
create index if not exists idx_recipes_cuisine on public.recipes (cuisine);
create index if not exists idx_recipes_mood on public.recipes (mood_category);
create index if not exists idx_recipes_meal_type on public.recipes (meal_type);
create index if not exists idx_recipes_rating on public.recipes (rating desc);
create index if not exists idx_recipes_active on public.recipes (is_active) where is_active = true;
create index if not exists idx_recipes_total_time on public.recipes ((prep_time + cook_time));
-- GIN indexes for array-contains queries on dietary/allergen tags
create index if not exists idx_recipes_dietary_gin on public.recipes using gin (dietary_tags);
create index if not exists idx_recipes_allergens_gin on public.recipes using gin (computed_allergens);

-- 3. Full-text search
alter table public.recipes add column if not exists fts tsvector
    generated always as (
        to_tsvector('english', coalesce(name, '') || ' ' || coalesce(cuisine, '') || ' ' || coalesce(description, ''))
    ) stored;
create index if not exists idx_recipes_fts on public.recipes using gin (fts);

-- 4. Catalog version singleton — clients check this to know if they need to re-sync
create table if not exists public.recipe_catalog_version (
    id          int primary key default 1 check (id = 1),
    version     int not null default 1,
    updated_at  timestamptz not null default now()
);
insert into public.recipe_catalog_version (id, version)
values (1, 1)
on conflict do nothing;

-- 5. RLS — recipes are read-only for all users
alter table public.recipes enable row level security;
drop policy if exists "recipes_select_all" on public.recipes;
create policy "recipes_select_all" on public.recipes
    for select using (is_active = true);

alter table public.recipe_catalog_version enable row level security;
drop policy if exists "catalog_version_select" on public.recipe_catalog_version;
create policy "catalog_version_select" on public.recipe_catalog_version
    for select using (true);

-- 6. Search RPC
create or replace function public.search_recipes(
    query text,
    p_limit int default 50,
    p_offset int default 0
)
returns setof public.recipes
language sql stable
as $$
    select * from public.recipes
    where is_active = true
      and fts @@ plainto_tsquery('english', query)
    order by ts_rank(fts, plainto_tsquery('english', query)) desc
    limit p_limit offset p_offset;
$$;
grant execute on function public.search_recipes(text, int, int) to anon, authenticated;

-- 7. Helper: bump catalog version (call after bulk inserts/updates)
create or replace function public.bump_catalog_version()
returns void
language sql
as $$
    update public.recipe_catalog_version
    set version = version + 1, updated_at = now()
    where id = 1;
$$;
grant execute on function public.bump_catalog_version() to service_role;
