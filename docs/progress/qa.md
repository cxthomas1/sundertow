# QA of the simulation

## Done
- Read all of `game/src/sim/`, reran the programmer's tests (75 of 76 pass, the red one is the AI file).
- 15 faults found and fixed so far, each with a test in `game/tests/t_regress.gd` that fails on the old simulation and passes now.
- `game/tests/brawler.gd` (test player that really fights), `game/tests/qa_soak.gd` (whole matches, checks every frame).

## Next
- Formula check against note 03, stage and speed limits, boot cases, balance numbers.

## Known problems
- `soak.cpu_matches` stays red until `src/ai/cpu_player.gd` compiles (AI department).
