# Architecture and contracts

One rule above all: **the simulation knows nothing about pictures or sound. The view reads the simulation and never writes to it.**

```
input (players, CPU) -> InputFrame -> MatchSim.tick() -> state + events -> view, effects, audio, HUD
```

## Units and axes
- Sim: units `u`, x right, y up, floats. Fighter `pos` = the point between the feet on the ground line. Frames are ints, 60 per second.
- View: 1 u = 0.1 Godot units. World point = `Vector3(x*0.1, y*0.1, z)`. The fight happens at z = 0. The camera looks along -z.
- Pose space: vectors are `[forward, up, near]`. See `docs/contracts/ANIMATION.md`.

## Folders and owners
| Path | Owner | Contents |
|---|---|---|
| `game/src/sim/` | Gameplay programmer | rules, no Node types, no rendering, no `Input` |
| `game/src/sim/kits/<id>.gd` | Fighter designer | what is special about one fighter |
| `game/src/ai/` | AI programmer | CPU players: state in, InputFrame out |
| `game/data/fighters/<id>/` | Fighter designer, animator | `fighter.json`, `moves.json`, `anim.json`, generated `model.*` |
| `game/data/stages/<id>.json` | Stage artist | collision and blast zones |
| `game/src/view/` | Lead | models, camera, match view |
| `game/src/view/stages/<id>.gd` | Stage artist | the picture of a stage |
| `game/src/view/fx/`, `game/shaders/fx/` | VFX artist | effects |
| `game/src/audio/`, `game/assets/audio/`, `art/audio/` | Audio | generators, files, player |
| `game/src/ui/`, `game/assets/fonts/`, `art/ui/` | UI artist | menus, HUD |
| `game/src/tools/`, `game/tests/` | everyone, own files only | sheets, tests |
| `art/fighters/<id>/model.js`, `art/props/<id>/model.js` | Character artist | sculpts |

Do not edit another owner's files. If a contract does not fit, write the need in `docs/contracts/REQUESTS.md` and continue with the smallest workaround.

## Sim classes
`InputFrame` (RefCounted): `stick: Vector2` (-1..1, y up), `cstick: Vector2`, held bools `attack, special, jump, shield, grab, taunt`. Held state only: the sim finds presses by comparing with the last frame. `copy()`.

`MatchSim` (RefCounted)
- `setup(cfg: Dictionary)`: `{seed:int, stage:String, stocks:int, time_sec:int (0 = none), launch_rate:float, items_off:true, fighters:[{id, palette, team, cpu_level (0 = person)}]}`.
- `tick(inputs: Array)`: one InputFrame per fighter. Clears then fills `events`.
- `frame:int`, `phase:String` = `"ready"` (inputs ignored, 150 f), `"fight"`, `"over"` (90 f of slow follow-through), `"done"`. `winner:int` (-1 = none), `time_left:int` in frames.
- `fighters: Array[SimFighter]`, `articles: Array[SimArticle]`, `stage: SimStage`, `events: Array[Dictionary]`, `rng` (seeded, the only source of chance).
- `cinema`: `{}` or `{owner, name, frame, length}` while an ultimate has frozen the others.
- `practice`: `null`, or a `SimPractice` when the configuration has `practice` (training mode, see `game/src/sim/README.md`)
- `state_hash() -> int` for determinism tests.

`SimFighter`
- `index, id, data (FighterData), kit, team, palette`
- `pos, vel, kb_vel : Vector2`, `facing: int` (1 or -1), `grounded: bool`, `platform: int`
- `percent: float`, `stocks: int`, `meter: float` (0..100), `shield: float` (0..`rules.shield_max`, 60)
- `state: String`, `state_frame: int`, `move: Dictionary` or `{}`, `move_frame: int`
- `hitlag: int` (frames left; the fighter is frozen), `hitlag_total`, `hitlag_victim: bool`, `hitstun: int`, `invuln: int`, `tumble: bool`
- `jumps_left`, `ledge: int` (-1 none, 0 left, 1 right), `grab_target`, `grabbed_by` (-1 none)
- `launch_angle` in degrees and `launch_kb` of the last hit
- `big: float` (1 = normal, up to 2.5 during Go Big), `charge: float` (0..1 while a heavy is held)
- `anim: String`, `anim_frame: float`. **What to draw.** Move animations use the move's `anim` (default = its id) and `anim_frame` = `move_frame`, so key frames in `anim.json` line up with hitbox frames.
- `vars: Dictionary`: public kit values for HUD and view. Skip `{boot:true}`, Humph `{tank:0..100}`, High Five `{lamps:[5 bools], blade:0..1}`, Qualm see `docs/kits/qualm/KIT.md`
- `dead: bool`, `respawn: int`

`SimArticle` (projectiles, the boot, the hatch, a comet): `id:int, kind:String, owner:int, pos, vel, angle, facing, age:int, hitlag:int, vars:Dictionary, alive`.

`SimStage` (from `data/stages/<id>.json`): `ground` = polygon-free solids `[{x0,x1,y,y_bottom}]`, `platforms` `[{x0,x1,y,move?}]`, `ledges`, `blast {l,r,t,b}`, `camera {l,r,t,b}`, `spawns`. Kits may change `ledge_offset = [left, right]` (Morsel's bites).

## Events (one Dictionary each, in `sim.events`, cleared every tick)
`type` plus fields. `at` is a Vector2 in u.
| type | fields |
|---|---|
| `hit` | attacker, victim, at, angle (deg), kb, damage, hitlag, effect (`normal, slash, steam, beam, electric, bite, blunt`), sfx, level (0 light, 1 medium, 2 heavy, 3 KO power), article (id or -1), big |
| `block`, `parry` | attacker, victim, at, damage, id (move) |
| `advantage` | attacker, victim, id, on (`hit, block, parry`), frames: who is free first after an exchange, plus = the attacker. Training only |
| `clash` | a, b, at |
| `launch` | victim, angle, kb: the first frame after hitlag of a tumble hit |
| `final_hit` | attacker, victim, at: this launch will end the match |
| `ko` | victim, attacker, at, side (`left, right, top, bottom`) |
| `respawn`, `match_start`, `match_end` | fighter / - / winner |
| `jump`, `double_jump`, `land`, `dash`, `skid`, `turn`, `fast_fall`, `footstep`, `tech`, `knockdown`, `dodge`, `ledge_grab`, `shield_on`, `shield_off`, `shield_break`, `grab`, `throw`, `whiff` | fighter, at, plus `heavy:bool` on land |
| `move` | fighter, id: a move starts. `swing` | fighter, id, at: the first active frame |
| `charge` | fighter, amount. `big` | fighter: the part swells |
| `ult_start`, `ult_hit`, `ult_end`, `meter_full` | fighter |
| `spawn`, `despawn` | article, kind, at, reason |
| `fx` | fighter, name, at, any data: kit-made cue for view and audio |

## Kits
`game/src/sim/kits/<id>.gd extends Kit`. The core calls hooks; every hook has an empty default:
`setup(f)`, `reset(f)` on respawn, `tick(sim, f)`, `can_start(sim, f, slot) -> String` (return another move id to swap, `""` to refuse), `move_start(sim, f)`, `move_frame(sim, f)`, `move_end(sim, f)`, `modify_hit(sim, f, hit, victim) -> void` (change the hit before it lands), `on_hit(sim, f, hit, victim)`, `on_hurt(sim, f, hit, attacker)`, `stat(f, name, value) -> float` (change a base stat), `article_tick(sim, a)`, `article_hit(sim, a, victim)`, `land(sim, f)`, `ultimate_frame(sim, f)`.

## Move data
`moves.json`: `{ "<id>": {...} }`, schema in `docs/research/03-mechanics.md` 11.12 plus: `anim` (default id), `cancel_frame` (first frame another action may start; default `total`), `anim_end` (length of the clip when `total` is longer: the part after the last hit is stretched), `limbs [{frames, a, b, r}]` and `head [{frames, at}]` (what can be hit on a stretched leg or in a lean, see `game/src/sim/README.md`), `air: bool`, `big: {"part": "...", "reach": 1.6}` on heavies, `landing: "<id>"`.
Hitboxes: `offset` is in u from the fighter's `pos`, x = forward. An optional `offset2` makes a capsule. Sweeps between frames are done by the core. No bone lookup: the simulation has no skeleton. The animator matches the contact pose to the box, and `src/tools/hitbox_sheet.gd` draws both together.
Slots: `jab1 jab2 jab3 dash_attack f_tilt u_tilt d_tilt f_heavy u_heavy d_heavy n_air f_air b_air u_air d_air grab dash_grab pummel f_throw b_throw u_throw d_throw getup_attack ledge_attack n_special s_special u_special d_special ultimate`.

## Speed rules
Whole frame under 8 ms on a mid-range laptop. No allocation storms in `tick`. No shader compile during a match: warm everything on the loading screen. Renderer is `gl_compatibility`: shader colour is written straight to the screen, so custom spatial shaders end with `enc()` (linear to sRGB). In viewports the projection is drawn upside down: multiply clip-space y offsets by `sign(PROJECTION_MATRIX[1][1])`.
