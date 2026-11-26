# slot-kit

A starter kit for original browser slot games. It's built from **Frostfang Hollow Link** and includes everything that game does:

- 5×3 reels with 243-ways line pays, in whole 10-credit steps
- four bonuses: free games where a collector symbol gathers orbs, a link/orb bonus, a travelling-grid diamond bonus, and a match-3 pick bonus
- MINI, MINOR, MAJOR and GRAND jackpots, with the MAJOR and GRAND shared between players
- desktop, phone portrait and phone landscape layouts
- sound effects, music and voice lines
- saved balances
- a payback simulator for tuning the maths

Frostfang ships as the example theme, so the kit builds and plays straight away.

## Build a game

```
./build.sh themes/frostfang
```

The game appears in `dist/frostfang/`. Open `index.html` through any web server (for example `python3 -m http.server`, then visit http://localhost:8000/dist/frostfang/). Phones are sent to `mobile.html` automatically.

## Start a new game

1. **Copy the example theme:** `cp -r themes/frostfang themes/<newgame>`
2. **Edit `themes/<newgame>/theme.json`:**
   - the game title
   - the mascot's name
   - the four bonus names, plus the Ice Crack surprise name
   - a new `SAVE_KEY`, so saved balances don't mix with other games
   - a new `JACKPOT_ID` (lowercase letters, numbers, `-` or `_`)
3. **Replace the art** in `themes/<newgame>/img/`. Keep the same file names; the table below shows what each one is.
4. **Replace the voice lines** in `themes/<newgame>/audio/voice/`. A line's file name is its text in lowercase, with every run of other characters turned into `_`. For example, "More free games!" becomes `more_free_games.mp3`. `audio/manifest.json` lists the files, and its `alias` section can point a line at a stand-in clip until the real one is recorded.
5. **Change the maths if you want:** pays, symbol weights, bonus odds, denominations and jackpot seeds all live in `src/engine.js`. Check the payback after any change:
   ```
   UNIT=0.02 tools/runmany5.sh 1500000 8 1
   ```
   Run it at a few bets (for example UNIT=0.01 with bet 0.25, and UNIT=0.05 with bet 5) and keep the total under your state's cap (Minnesota: 95%).
6. **Build:** `./build.sh themes/<newgame>`, then publish `dist/<newgame>/`.

## Art files (in each theme's img/)

| Files | What they are |
|---|---|
| `sym_A`, `sym_K`, `sym_Q`, `sym_J`, `sym_10`, `sym_bat`, `sym_candles`, `sym_pumpkin`, `sym_skull` | Pay symbols |
| `sym_wild` | Wild |
| `sym_moon` | Free-games trigger (one per reel, 3+ in a row from reel 1) |
| `sym_frostfang` | Mascot bonus symbol (reels 1, 3, 5) and free-games collector |
| `sym_orb`, `orb_mini`, `orb_minor`, `orb_major`, `orb_grand` | Cash orb and jackpot orbs |
| `sym_diamond`, `sym_diamond_plus`, `bonus_plus1` | Grid-bonus diamond, +1 SPIN diamond, +1 SPIN ice cube |
| `frostfang_idle`, `_throw`, `_cheer`, `_grab`, `_smash` | Mascot poses, all on one 560×620 canvas (`tools/prep_char.py`) |
| `peek_side`, `peek_top`, `peek_bottom` | Mascot peeking from behind the frame, cut flat at one edge (`tools/prep_peek.py`) |
| `title_free_games`, `title_diamond_hunt`, `title_frost_link`, `title_snowball_fight` | Bonus title art |
| `fx_snowball`, `snowball_pick`, `splat`, `ice_crack` | Effects and pick-bonus art |
| `frame_base` (1600×1000), `frame_bonus` (1600×1900) | Reel frames, with the reel window as a transparent opening |
| `bg_desktop`, `bg_mobile`, `logo`, `plaque_*`, `button_spin` | Background, logo, jackpot plaques, spin button |

All art should be PNG with a transparent background. Convert it to webp with the prep scripts, or with any tool that keeps transparency.

## Shared jackpots

- **Inside a Claude artifact:** the game uses Claude's own shared database automatically. Give players Contributor access so their spins feed the meters.
- **On a public website (for example GitHub Pages):**
  1. In your Supabase project, run `tools/supabase_setup.sql` once. One project serves every game.
  2. For each new game, run its last line again with that game's `JACKPOT_ID`.
  3. Put the project URL and **publishable** key in `theme.json`.
  4. Leave `SUPABASE_URL` empty and each player gets local jackpots instead.

## Layout

```
src/        engine.js (maths), ui.html (game page), make_mobile.py (phone layout), art.js, sound.js
themes/     one folder per game: theme.json, img/, audio/
tools/      build.py, sim5.js + runmany5.sh (payback), prep_char.py, prep_peek.py, supabase_setup.sql
dist/       build output (not committed)
```
