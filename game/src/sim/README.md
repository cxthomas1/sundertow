# Simulation

Rules only: no nodes, no pictures, no sound, no `Input`. `MatchSim.setup(cfg)`, then `tick([InputFrame, ...])` 60 times per second, then read `fighters`, `articles`, `events`, `cinema`. Shared numbers are in `data/rules.json`, a fighter's in `data/fighters/<id>/`. Contract: `docs/contracts/ARCHITECTURE.md`. Tests: `godot --headless --path game -s res://tests/run_tests.gd [-- part of a name]`.

## Order of one tick
1. `stage.tick`, controls into `f.inp` (presses, 9-frame buffer, flicks).
2. Each fighter: timers; frozen (`hitlag`) stops here, the last freeze frame reads DI and starts the launch; `SimStates.advance` (next frame, state over?) -> `SimActions.run` (what a press starts) -> `SimStates.drive` / `SimMoves.drive` (speed of this frame) -> `SimLedge` or `SimMotion` (move, collide, land, then gravity) -> `kit.tick` -> Go Big size.
3. Holds, pushing bodies apart, articles.
4. `SimHits.run`: boxes, clashes (even: both stop; else the stronger attack goes on and may hit), all hits found, all prepared (`attack_hit`: damage, charge, staling as they are before anybody is hurt), then all applied; of two launches in one frame the stronger counts. Then `SimGrab.run`. Then `SimAnim`, blast zones, end of the match.

Frame 1 of a move is the tick of the press. Total 25 = free on frame 26. During `cinema` only its owner is ticked. In phase `over` every second tick is empty (half speed); `match_end` comes at the start of it.

| File | Job |
|---|---|
| `match_sim` | phases, stocks, KO, respawn, time, sudden death, articles, `state_hash()` |
| `sim_fighter` | all state of one fighter |
| `sim_input`, `sim_actions` | presses, buffer, flicks (button up to 3 frames after a flick = heavy); which action a press starts |
| `sim_states`, `sim_moves` | states; moves, charge, Go Big, active boxes |
| `sim_motion`, `sim_ledge`, `sim_grab` | flight and collision; ledge; holds and throws |
| `sim_hits`, `sim_predict` | hits; launch prediction (final hit, KO percent) |
| `combat_math`, `sim_rules`, `fighter_data`, `sim_stage` | formulas; rules.json; cleaned move data; stage |
| `sim_anim` | `f.anim`, `f.anim_frame` |

## For the view, on top of the contract
- States: `idle walk dash run skid turn crouch jumpsquat jump double_jump fall special_fall land attack shield shield_stun shield_drop parry shield_break spot_dodge roll_f roll_b air_dodge hurt tumble tech tech_roll tech_wall down getup getup_roll clash grab_hold held thrown grab_release ledge_hang ledge_climb ledge_roll ledge_jump ledge_trump taunt entrance respawn dead`.
- `f.is_shielding()` and `f.shield_ball(sim.rules)` (x, y, radius). `f.rot`: body rotation of a thrown fighter, in degrees. `SimMoves.big_part(f, sim.rules)`: the swollen part as a target.
- Extra events: `jump_start`, `bounce` (off floor or wall, speed), `grab_break`, `sudden_death`. `hit` also has `id` (move) and `part` (true: the swollen part was hit).
- Skip: `vars.boot`, `vars.boot_wait` (frames until a lost boot returns), `vars.aim` (x of the giant shoe). Articles `boot` (`vars.resting`, `vars.returning`; `pos` = middle of the sole) and `other_shoe` (`pos` = its sole). `fx` names equal the sound names: `skip_boot_kick skip_boot_on skip_lace_yank skip_whistle skip_skim skip_rocket skip_heel_fall skip_heel_land skip_giant_stomp boot_bounce`.

## Add a fighter
1. `data/fighters/<id>/fighter.json` and `moves.json`: copy Skip's, one entry per slot. The core needs no list of fighters.
2. Moves need no code for: hitboxes (`group`: each group hits once), `motion` (`vx`, `vy`, `steer`), `charge`, `big` (`windup`, `radius` = the part before the swing), `invuln`, `armor {frames, kb}`, `hurtboxes [{frames, boxes}]`, `cancel`, `autocancel`, `landing_lag`, `special_fall`, `until_land` + `land_hit`, `air_uses`, `ledge_from`, `edge_slide`, `grab`, `throw`.
3. What is special goes in `kits/<id>.gd extends Kit` (hooks and comments in `kit.gd`). Private state = the kit's own variables, public values = `f.vars`. Things on the stage: `sim.spawn_article(...)`, moved in `article_tick`. Chance only from `sim.rng`.
4. Go Big makes a box reach 1.6 times as far. If the part grows sideways in that pose, give the hitbox `big {offset, offset2, radius}`.
5. `launch` in a hit is a list of launch changes; only the largest counts.
6. Look: `art/shot.sh res://src/tools/hitbox_sheet.gd -- <id> f_heavy,u_air out.png 6 300 [big,off,max=4]` (red hits, blue can be hit, yellow swollen part, green grab). Then run the tests, and add the fighter to the soak in `tests/t_soak.gd`.
7. `fighter.json` `steps {walk, run, run_off: {len, at}}`: length of the walk and run animation and the frames where a foot lands (near foot first). They send `footstep {fighter, at, foot, run}`. `kit.gait(f)` names the entry. Without `steps` the ones in `rules.json` count.
8. `fighter.json` `big_bones {bone: factor}`: how much more than `big` the part is DRAWN at Go Big (Skip's shoe 1.6: it is small now). Boxes do not read it: fit `big` in the hitboxes to the picture.
9. `ai.json` (optional) for the CPU player: `jumpy`, `grab`, `zone` (0 to 1), `weights {move: 1 = normal}`, `specials {move: {as, near, far, rate, ...}}`. Jobs: `shot`, `call`, `rush`, `rise`, `drop`, `fetch`, `zip`. Reach, speed and strength of every move are measured from `moves.json` (`src/ai/move_table.gd`), so a new fighter plays without the file.

## Rules added by QA (each has a test in `tests/t_regress.gd`)
- `SimLedge.arrive(f, landed := true)`: gives jumps back. Only a real landing (`landed`) resets the ledge count, a ledge jump does not.
- The hold clock and mashing run on during pummels. A new move (ultimate) lets go of a held victim (`SimGrab.let_go`).
- `SimInput.newest(buttons, but_a, but_b)`: the last two are presses to skip, for example a jump press with no jump left.
- An ultimate waits on its startup frame while another `cinema` runs.
- Skip: never two boots; the stage is solid for the boot; from below, the lace runs over the lip of the stage; when the boot is back in the air she may use the heel rocket again.
- `SimPredict.is_final` counts the push during the freeze and searches the corners of the blast zone.

Tests: `tests/run_tests.gd` (all, about 30 s, with a search for loops in `t_loops.gd`); CPU matches: `tests/qa_cpu.gd -- <levels a,b> <matches> [seed]`, level `b` = a beginner and, by hand, `tests/qa_formulas|stage|boot|input|multi|balance.gd [-- function part]`, `tests/qa_soak.gd -- <seed> <matches> <players> [stage]`.
