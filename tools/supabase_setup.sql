-- slot-kit: shared progressive jackpots for any number of games in ONE Supabase project.
-- Same design as Frostfang Hollow Link: MAXI, MAJOR and GRAND meters in dollars, shared by every player
-- of a game. MINI and MINOR are fixed credit prizes and need no database.
--
-- First time: paste this whole script into Supabase > SQL Editor > New query, then press Run.
-- Each new game: run just the last line again with that game's JACKPOT_ID from its theme.json.
-- Safe to run more than once (an older 2-meter setup is upgraded in place). It doesn't touch
-- Frostfang's original 'jackpots' table.

create table if not exists public.game_jackpots (
  game        text primary key check (game ~ '^[a-z0-9_-]{1,40}$'),  -- the JACKPOT_ID from theme.json
  grand_acc   numeric not null default 0,  -- dollars added to the GRAND above its starting amount
  major_acc   numeric not null default 0,  -- dollars added to the MAJOR above its starting amount
  grand_round int not null default 0,      -- goes up by 1 each time someone wins the GRAND
  major_round int not null default 0,      -- goes up by 1 each time someone wins the MAJOR
  updated_at  timestamptz not null default now()
);
alter table public.game_jackpots add column if not exists maxi_acc   numeric not null default 0;  -- dollars added to the MAXI
alter table public.game_jackpots add column if not exists maxi_round int     not null default 0;  -- goes up by 1 each MAXI win

-- Anyone can read the meters; nobody can edit the table directly
alter table public.game_jackpots enable row level security;
drop policy if exists "anyone can read game jackpots" on public.game_jackpots;
create policy "anyone can read game jackpots" on public.game_jackpots for select using (true);
grant select on public.game_jackpots to anon, authenticated;

-- Spins feed a game's three meters (dollars). Each call is capped at about 20 spins' worth at a $12.50 bet,
-- so nobody can pump a meter. Only games that already have a row can be fed, so players can't create games.
create or replace function public.gj_add3(game text, g numeric, j numeric, x numeric)
returns public.game_jackpots
language plpgsql security definer set search_path = public as $$
declare r public.game_jackpots;
begin
  update public.game_jackpots t set
    grand_acc  = t.grand_acc + least(greatest(coalesce(g, 0), 0), 1),
    major_acc  = t.major_acc + least(greatest(coalesce(j, 0), 0), 1),
    maxi_acc   = t.maxi_acc  + least(greatest(coalesce(x, 0), 0), 1.5),
    updated_at = now()
  where t.game = gj_add3.game
  returning * into r;
  return r;
end $$;

-- Older 2-meter games (slot-kit before the MAXI) keep working
create or replace function public.gj_add(game text, g numeric, m numeric)
returns public.game_jackpots
language plpgsql security definer set search_path = public as $$
declare r public.game_jackpots;
begin
  update public.game_jackpots t set
    grand_acc  = t.grand_acc + least(greatest(coalesce(g, 0), 0), 2),
    major_acc  = t.major_acc + least(greatest(coalesce(m, 0), 0), 0.12),
    updated_at = now()
  where t.game = gj_add.game
  returning * into r;
  return r;
end $$;

-- A win resets that meter for everyone playing that game. If two players win at the same
-- moment, only the first reset counts (the round number has to match).
create or replace function public.gj_win(game text, which text, round int)
returns boolean
language plpgsql security definer set search_path = public as $$
declare n int;
begin
  if which = 'GRAND' then
    update public.game_jackpots t set grand_acc = 0, grand_round = t.grand_round + 1, updated_at = now()
     where t.game = gj_win.game and t.grand_round = gj_win.round;
  elsif which = 'MAJOR' then
    update public.game_jackpots t set major_acc = 0, major_round = t.major_round + 1, updated_at = now()
     where t.game = gj_win.game and t.major_round = gj_win.round;
  elsif which = 'MAXI' then
    update public.game_jackpots t set maxi_acc = 0, maxi_round = t.maxi_round + 1, updated_at = now()
     where t.game = gj_win.game and t.maxi_round = gj_win.round;
  else
    return false;
  end if;
  get diagnostics n = row_count;
  return n = 1;
end $$;

revoke all on function public.gj_add3(text, numeric, numeric, numeric) from public;
revoke all on function public.gj_add(text, numeric, numeric) from public;
revoke all on function public.gj_win(text, text, int) from public;
grant execute on function public.gj_add3(text, numeric, numeric, numeric) to anon, authenticated;
grant execute on function public.gj_add(text, numeric, numeric) to anon, authenticated;
grant execute on function public.gj_win(text, text, int) to anon, authenticated;

-- Add a game (change the name to the game's JACKPOT_ID):
insert into public.game_jackpots (game) values ('mygame') on conflict (game) do nothing;
