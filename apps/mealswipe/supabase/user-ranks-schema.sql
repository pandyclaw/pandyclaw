-- User Ranking System
-- Tracks post count and total reactions received per user.
-- Rank is computed client-side from these counters.

-- Add rank columns to profiles table
alter table public.profiles add column if not exists post_count int not null default 0;
alter table public.profiles add column if not exists total_reactions_received int not null default 0;
alter table public.profiles add column if not exists rank_title text not null default 'Home Cook';

-- Function to recompute a user's rank after posting or receiving reactions
create or replace function public.recompute_user_rank(p_user_id uuid)
returns void
language plpgsql
as $$
declare
    v_posts int;
    v_reactions int;
    v_title text;
begin
    select count(*) into v_posts
    from public.community_posts
    where user_id = p_user_id;

    select coalesce(sum(fire_count + heart_count + chef_count), 0) into v_reactions
    from public.community_posts
    where user_id = p_user_id;

    v_title := case
        when v_posts >= 100 and v_reactions >= 1000 then 'Master Chef'
        when v_posts >= 50 and v_reactions >= 500 then 'Executive Chef'
        when v_posts >= 25 and v_reactions >= 100 then 'Head Chef'
        when v_posts >= 10 or v_reactions >= 50 then 'Sous Chef'
        when v_posts >= 3 then 'Line Cook'
        else 'Home Cook'
    end;

    update public.profiles
    set post_count = v_posts,
        total_reactions_received = v_reactions,
        rank_title = v_title
    where id = p_user_id;
end;
$$;
grant execute on function public.recompute_user_rank(uuid) to authenticated;

-- Trigger: recompute rank after a new post
create or replace function public.trg_recompute_rank_on_post()
returns trigger
language plpgsql
as $$
begin
    perform public.recompute_user_rank(NEW.user_id);
    return NEW;
end;
$$;

drop trigger if exists recompute_rank_after_post on public.community_posts;
create trigger recompute_rank_after_post
    after insert on public.community_posts
    for each row execute function public.trg_recompute_rank_on_post();

-- Trigger: recompute rank after reaction counts change
create or replace function public.trg_recompute_rank_on_reaction()
returns trigger
language plpgsql
as $$
declare
    v_post_owner uuid;
begin
    select user_id into v_post_owner
    from public.community_posts
    where id = NEW.p_post_id;

    if v_post_owner is not null then
        perform public.recompute_user_rank(v_post_owner);
    end if;
    return NEW;
end;
$$;

-- Seed community posts into Supabase (run after schema)
-- These will be inserted via the upload script, not this SQL.
