-- Content Filter Server-Side Hashes
-- Stores SHA-256 hashes of offensive terms so the app can hot-update
-- its blocklist without an app release. Actual words never stored.
--
-- To add a term: echo -n "normalizedword" | shasum -a 256 | cut -d' ' -f1
-- Then insert the hash + category.

create table if not exists public.content_filter_hashes (
    hash        text primary key,
    category    text not null check (category in ('profanity', 'slur', 'hate_speech', 'sexual', 'threat')),
    added_at    timestamptz not null default now(),
    notes       text  -- admin notes, never sent to client
);

-- RLS: anyone can read (app needs to fetch the list), only service role can write
alter table public.content_filter_hashes enable row level security;

drop policy if exists "filter_hashes_select" on public.content_filter_hashes;
create policy "filter_hashes_select" on public.content_filter_hashes
    for select using (true);

-- Index for fast category queries
create index if not exists idx_filter_category on public.content_filter_hashes (category);
