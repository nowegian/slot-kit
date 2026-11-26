# slot-kit

Starter kit for original browser slot games, built from Frostfang Hollow Link (repo nowegian/frostfanghollow). See README.md for the full layout and the new-game steps. If the slot-game-builder skill is available, follow it.

## How it fits together
- `src/engine.js` is pure maths (no DOM), shared by the game and the simulator. The tunable settings objects are exported: BASE_W, FREE_W, PAY, LINE, HOLD, MOON, FG, RANDOM, SNOWFIGHT, GRAND_K, GRAND_SEED, HOLD_SPIN_RATE. JP_BOOST (jackpot-orb frequency) is a constant inside engine.js.
- `src/ui.html` is the desktop page template. `src/make_mobile.py` derives the phone page from it, so edit ui.html first, then keep make_mobile.py's string replacements matching.
- Theme text is `{{KEY}}` placeholders filled from `themes/<name>/theme.json` by `tools/build.py`. The build fails if a key is missing.
- Build with `./build.sh themes/<name>`; the output goes to `dist/<name>/`, which is not committed.

## Rules
- Original art, names and wording only.
- Keep payback under the user's state cap (Minnesota 95%, aiming for about 93%). Re-run `tools/runmany5.sh` at three bets after any maths change. Re-measure link-bonus spins per base spin and update HOLD_SPIN_RATE when the link bonus changes.
- Every win amount must be a whole number of 10-credit steps.
- Test with Playwright (system Chrome at /usr/bin/google-chrome) on desktop 1300×900, phone 390×844 and landscape 844×390. Play each bonus to the end and check for page errors.
- Never add a `//` comment in the middle of an existing line of minified-style JS.
- Push to GitHub only when the user asks. Commit messages end with the session's attribution lines.
