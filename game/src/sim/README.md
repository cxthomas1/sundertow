# Simulation

Rules only: no nodes, no pictures, no sound, no `Input`. `MatchSim.setup(cfg)`, then `tick([InputFrame, ...])` 60 times per second, then read `fighters`, `articles`, `events`, `cinema`. Shared numbers are in `data/rules.json` (the reason for each: `docs/contracts/TUNING.md`), a fighter's in `data/fighters/<id>/`. Contract: `docs/contracts/ARCHITECTURE.md`. Tests: `godot --headless --path game -s res://tests/run_tests.gd [-- part of a name]`.

## Order of one tick
1. `stage.tick`, controls into `f.inp` (presses, 10-frame buffer, flicks).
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
| `sim_practice` | training mode: dummies, damage that stays or comes back, frame data |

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

## What can be hit
`fighter.json` `hurtboxes`: two capsules for somebody who stands, the second is the head. A move changes them by data in `moves.json`, frames counted like everywhere:
- `limbs [{frames, a, b, r}]`: more capsules, for a stretched leg or arm (`r` left out = `rules.limb_radius`). From the first active frame until the limb is back, up to the shin or the wrist: shoe, fist and blade stay free.
- `head [{frames, at}]`: where the head circle is in a lean.
- `hurtboxes [{frames, boxes}]`: replaces all of them, for a crouch or a roll.

`godot --headless --path game -s res://src/tools/limb_boxes.gd -- <id> <moves or all> [arms] [write]` works out `limbs` and `head` from the animation. Run it again when an animation changes, then look at `hitbox_sheet.gd`. It says which moves spin: write those by hand. `anim_end` = length of the clip when `total` is longer: the part after the last hit is stretched.

## Direction after the button
A direction that comes up to `late_direction` (2) frames after attack turns the jab, or the neutral air attack, into the move that was meant, as long as nothing has been hit (`SimActions._late`).

Touch screen only (`InputFrame.finger`, 0 for everybody else): one finger on ATTACK does everything. The light attack starts at the touch. While the finger may still become a swipe (1), its last frame before the hit waits, `finger_wait` (6) frames at most. A swipe (2) or a long press (3) comes as a press of the heavy stick and puts the heavy in its place, up to frame `finger_turn` (18), as long as it has touched nobody (`SimActions._turn`). In the air a swipe is the air attack to its side and a long press means nothing.

## Training
On when the configuration has `practice` (`{}` is enough), then `sim.practice` is a `SimPractice`, otherwise `null`. `stocks: 0` = no end.
- Per fighter in `cfg.fighters[i]`: `dummy` = `stand`, `shield`, `jump`, `attack` or `""` (its controller plays), `percent`, `percent_mode` = `free` (adds up), `back` (returns 60 frames after it is free again), `held` (every hit is worked out at this value).
- While it runs: `set_dummy(i, kind)`, `set_percent(i, value, mode)`, `reset()`, `fill_meter = true`.
- `frame_data(i)`: `{id, frame, total, first_hit, last_hit, free, landing_lag, phase, damage, angle}` of the running move, `{}` without one. `SimPractice.move_data(move)` gives the same for a move list. `angle` -1 = `"auto"`.
- `last`: the last hit, block or parry `{attacker, victim, id, on, damage, kb, first_hit, total, hitstun, string, string_damage, advantage}`. `advantage` (frames by which the attacker is free first) comes when both are free, also as event `advantage {attacker, victim, id, on, frames}`.

## Rules added by QA (each has a test in `tests/t_regress.gd`)
- `SimLedge.arrive(f, landed := true)`: gives jumps back. Only a real landing (`landed`) resets the ledge count, a ledge jump does not.
- The hold clock and mashing run on during pummels. A new move (ultimate) lets go of a held victim (`SimGrab.let_go`).
- `SimInput.newest(buttons, but_a, but_b)`: the last two are presses to skip, for example a jump press with no jump left.
- An ultimate waits on its startup frame while another `cinema` runs.
- Skip: never two boots; the stage is solid for the boot; from below, the lace runs over the lip of the stage; when the boot is back in the air she may use the heel rocket again.
- `SimPredict.is_final` counts the push during the freeze and searches the corners of the blast zone.

Tests: `tests/run_tests.gd` (all, about 30 s, with a search for loops in `t_loops.gd`); CPU matches: `tests/qa_cpu.gd -- <levels a,b> <matches> [seed]`, level `b` = a beginner and, by hand, `tests/qa_formulas|stage|boot|input|multi|balance.gd [-- function part]`, `tests/qa_soak.gd -- <seed> <matches> <players> [stage]`.
