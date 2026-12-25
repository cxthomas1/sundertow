# Gameplay programmer

## Done
- `game/src/sim/` complete for one fighter: input, movement, moves, Go Big, hits, grabs, ledge, shield, match rules, Skip's kit. Page: `game/src/sim/README.md`.
- `game/tests/`: 76 tests, about 9 s, exit code 1 on any failure or script error.
- `game/src/tools/hitbox_sheet.gd`. Skip's hitboxes and hurtboxes fitted to the poses of 25 December, three rounds.
- Ultimate follows the animator's clock: impact on 150, total 168.
- Ran 2400 ticks of a CPU match through `FighterView`, `CameraRig` and the boot view: no errors, no missing animation.

## Next
- Rerun `soak.cpu_matches` when the AI file compiles, then tune KO percents from those matches.
- `MatchScene` as a whole when `FxLayer` exists.

## Known problems
- 1 test is red: `soak.cpu_matches`, because `src/ai/cpu_player.gd` does not compile (see REQUESTS.md).
- CPU against CPU (patched copy): one on one matches mostly run into the 150 s limit, one hit in about 3 s, KOs at 103 to 172%. Not clear yet whether the numbers or the passive CPU are the reason.
- `d_smash` back kick at Go Big size does not fit its pose well.
- Real-time feel is not judged here, nobody has played it.
