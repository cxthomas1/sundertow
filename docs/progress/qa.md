# QA of the simulation

## Done
- 18 faults found and fixed in `game/src/sim`. Each has a test in `game/tests/t_regress.gd`: all 18 fail on the old simulation, all pass now.
- Full suite: 94 pass, 1 fails (`soak.cpu_matches`: `src/ai/cpu_player.gd` lines 120 and 151 do not compile, AI department).
- By hand: `qa_formulas` 6, `qa_stage` 7, `qa_boot` 8, `qa_input` 7, `qa_multi` 11, all pass. `qa_soak`: last three runs (24 matches, 211,000 ticks) without a broken rule.
- Tick with 4 fighters: average 0.15 ms on a quiet machine (0.19 ms on a busy one), 99% under 0.4 ms, worst 0.9 ms. Soaks running in parallel on the shared cores showed single ticks up to 5.6 ms, cause not looked into. A launch on the last stock takes up to 1.8 ms once, for the final-hit prediction.

## Numbers (weight 80, fresh move, no DI / best DI)
- f_heavy KO: 102 / 114% from the middle, 78 / 90% at 10 u from the ledge. Go Big: 66 / 75% and 48 / 57%.
- Recovery: launches at 20 to 140% that do not KO outright can be survived.
- No ground move is safe on shield (-10 or worse). Safest: n_air -3, b_air -4 (reach 17.6), f_air -6 (reach 16.8).

## Changes in tests that make them ask for less
- `t_soak.random_inputs` no longer asks for every move and event: that was luck. The list is in `t_brawl.matches`, without "clash" (tested in `t_fight` and `t_regress`) and with up to 3 unused moves instead of 2.
- `qa_soak`: the fixed hitstun limit of 90 was a guess. It is now the exact formula for each launch.

## Known problems, open
- Lace recovery is a rule change for the lead to confirm. Places (of 104) she gets home from without a jump: boot on 43, boot off 12 before, now 43 to 56. Boot off may now be the better recovery.
- "Spammable" is not answered. `qa_balance spam` uses a simple guard that never walks in, and its f_air and b_air attacker never lands a hit. In it, n_special gives 45 damage and takes 0: a person should try it.
- d_air on shield is not measured.
- Brawler matches of 2 often reach the 180 s limit. This may be the brawler, or KO power too low.
- Early KOs (under 45%) in brawler matches: the ones traced were poor recovery choices by the brawler, not a stuck state.
- `qa_balance` prints measurements: most of its "pass" lines check nothing.
- Requests to others: keyboard walk and lost gamepad taps (`device_input.gd`), running dust (`fx_actor.gd`), see `docs/contracts/REQUESTS.md`.
- Nothing here says how the game feels: no person has played it.
