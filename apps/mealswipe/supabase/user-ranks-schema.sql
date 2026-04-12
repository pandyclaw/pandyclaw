-- User Ranking System (v2 — with reaction + delete triggers)
-- Tracks post count and total reactions received per user.

-- Add rank columns to profiles table
alter table public.profiles add column if not exists post_count int not null default 0;
alter table public.profiles add column if not exists total_reactions_received int not null default 0;
alter table public.profiles add column if not exists rank_title text not null default 'Home Cook';

-- Function to recompute a user's rank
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

-- Trigger: recompute on post insert
create or replace function public.trg_recompute_rank_on_post()
returns trigger language plpgsql as $$
begin
    perform public.recompute_user_rank(NEW.user_id);
    return NEW;
end;
$$;

drop trigger if exists recompute_rank_after_post on public.community_posts;
create trigger recompute_rank_after_post
    after insert on public.community_posts
    for each row execute function public.trg_recompute_rank_on_post();

-- Trigger: recompute on post delete (so post_count doesn't stay inflated)
create or replace function public.trg_recompute_rank_on_post_delete()
returns trigger language plpgsql as $$
begin
    perform public.recompute_user_rank(OLD.user_id);
    return OLD;
end;
$$;

drop trigger if exists recompute_rank_after_post_delete on public.community_posts;
create trigger recompute_rank_after_post_delete
    after delete on public.community_posts
    for each row execute function public.trg_recompute_rank_on_post_delete();

-- Trigger: recompute when reaction counts change on a post
-- (fires when fire_count, heart_count, or chef_count are updated)
create or replace function public.trg_recompute_rank_on_reaction_change()
returns trigger language plpgsql as $$
begin
    if OLD.fire_count != NEW.fire_count
       or OLD.heart_count != NEW.heart_count
       or OLD.chef_count != NEW.chef_count then
        perform public.recompute_user_rank(NEW.user_id);
    end if;
    return NEW;
end;
$$;

drop trigger if exists recompute_rank_after_reaction on public.community_posts;
create trigger recompute_rank_after_reaction
    after update on public.community_posts
    for each row execute function public.trg_recompute_rank_on_reaction_change();
