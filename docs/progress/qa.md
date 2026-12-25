# QA of the simulation

## Done
- 18 faults found and fixed in `game/src/sim`. Each has a test in `game/tests/t_regress.gd`: all 18 fail on the old simulation, all pass now.
- Full suite: 99 pass. Same seed twice and a replay of the recorded inputs give the same match, with 2 and 4 players.
- By hand, again after the new damage numbers: `qa_formulas` 6, `qa_stage` 7, `qa_boot` 8, `qa_input` 7, `qa_multi` 11, all pass. Two checks in `qa_formulas` had fixed numbers and failed first; they read the move data now. `qa_soak`: last three runs (24 matches, 211,000 ticks) without a broken rule.
- Tick with 4 fighters: average 0.15 ms on a quiet machine (0.19 ms on a busy one), 99% under 0.4 ms, worst 0.9 ms. Soaks running in parallel on the shared cores showed single ticks up to 5.6 ms, cause not looked into. A launch on the last stock takes up to 1.8 ms once, for the final-hit prediction.

## Numbers (weight 80, fresh move, no DI / best DI)
- f_heavy KO: 78 / 90% from the middle, 60 / 69% at 10 u from the ledge. Go Big: 48 / 54% and 33 / 39%. u_heavy 81%, b_air 96 / 111%, u_air 111 / 114%.
- Recovery: launches at 20 to 140% that do not KO outright can be survived.
- No ground move is safe on shield (d_tilt -9, the rest -10 or worse). Safest: n_air -2, b_air -4 (reach 13.6), u_air and f_air -5.

## CPU matches (`qa_cpu.gd`, 3 bolts, open_palm)
| Levels | A bolt lasts | Match, middle one | KO, middle one | Hits a minute each |
|---|---|---|---|---|
| 5 : 5, 33 matches in 5 sets | 73, 76, 88, 79, 79 s | 128 to 159 s | 105 to 115% | 12.7 to 13.6 |
| 9 : 9, 13 matches | 72, 70 s | 116, 152 s | 113, 118% | 14 |
| before, old CPU | 149 s | 283 s | 125 to 130% | 9 |
- 9 beats 5 in 5 of 6, 5 beats 3 in 6 of 6. The beginner bot (`beginner.gd`) beats level 1 in 3 of 5, level 2 in 5 of 5 and level 3 in 2 of 5: few matches, much luck.
- Of the attacks on somebody free to act 14 to 16% land on a shield (17% in one set), 2 to 10% are parried, 4 to 9% dodged. The largest move is f_heavy with 11 to 22% of the damage.
- Loops: the same move by force at most 3 times (u_air), at most 4 hits in a string from 900 tries, at most 34% damage; in CPU matches at most 46% before the victim could act.

## Changes in tests that make them ask for less
- `t_soak.random_inputs` no longer asks for every move and event: that was luck. The list is in `t_brawl.matches`, without "clash" (tested in `t_fight` and `t_regress`) and with up to 3 unused moves instead of 2.
- `qa_soak`: the fixed hitstun limit of 90 was a guess. It is now the exact formula for each launch.

## Known problems, open
- Lace recovery is a rule change for the lead to confirm. Places (of 104) she gets home from without a jump: boot on 43, boot off 12 before, now 43 to 56. Boot off may now be the better recovery.
- "Spammable" is not answered. `qa_balance spam` uses a simple guard that never walks in, and its f_air and b_air attacker never lands a hit. In it, n_special gives 45 damage and takes 0: a person should try it.
- d_air on shield is not measured.
- Brawler matches of 2: middle one 163 s after the new damage numbers, longest of four 182 s (the limit is 180).
- Early KOs (under 45%) in brawler matches: the ones traced were poor recovery choices by the brawler, not a stuck state.
- Longest single tick 10.3 ms in one soak run beside another one on the shared cores (99% under 0.3 ms). Cause not looked into.
- `qa_balance` prints measurements: most of its "pass" lines check nothing.
- Nothing here says how the game feels: no person has played it.
