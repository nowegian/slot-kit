-- Handy queries for the shared jackpots (Supabase > SQL Editor). Change 'mygame' to the game's JACKPOT_ID.

-- See every game's meters
select * from public.game_jackpots order by game;

-- See one game's meters as dollar amounts (add each jackpot's starting amount to its growth)
select game,
       1000  + maxi_acc  as maxi_now,
       6000  + major_acc as major_now,
       12000 + grand_acc as grand_now,
       maxi_round, major_round, grand_round, updated_at
from public.game_jackpots where game = 'mygame';

-- Add a new game
insert into public.game_jackpots (game) values ('mygame') on conflict (game) do nothing;

-- Reset one game's meters to their starting amounts (for example after testing)
update public.game_jackpots set maxi_acc = 0, major_acc = 0, grand_acc = 0, updated_at = now() where game = 'mygame';

-- Remove a game
delete from public.game_jackpots where game = 'mygame';
