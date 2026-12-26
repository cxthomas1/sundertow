# What the simulation still lacks for Humph, High Five and Qualm

Owner: gameplay. Read from `docs/kits/*/KIT.md`, `fighter.json`, `moves.json` and the cross review of the three kits, 26 December. Nothing here is built yet.

**In one line:** all three can be built as kit scripts on the hooks of today. The core needs one new field and one comment. What is really missing is on the side of the CPU, the data of the moves and the view.

## 1. In the core
| Need | Who | Proposal |
|---|---|---|
| Which things can be turned back or held | Humph (door / hatch), Qualm (lane) | `sim_article.gd`: `var shot := false  ## a free flying shot: other kits may turn it back or hold it`. The kit sets it right after `sim.spawn_article(...)`. **true:** `steam_shot`, `big_drop`, `returned`, `palm_beam`, Skip's boot only while it flies (one line in `kits/skip.gd`). **false:** `jet`, door or hatch, `thought`, `press`, `great_blade`, `other_shoe`. It replaces the convention `vars.ult = true` |
| `modify_hit` may turn a hit round | Qualm (pull) | works today; comment in `kit.gd`: "may change damage, angle, bkb, kbg, big and dir" |

Looked at and not needed: a hook for hits on a shield, a hover state, a second hit inside the article class, a special timing for the launch of an ultimate. Each is one kit only and works with what is there (below).

## 2. How each wish is built
| Wish | Way | Watch out |
|---|---|---|
| **Hovering** (Qualm, 48 frames per airtime) | kit: `stat()` returns 0 for `gravity` and `fall` while `vars.hovering`, 0.6 for `air_speed`; count in `tick`, refill in `land` and on the ledge | use up the waiting jump press, or she jumps when she lands. Fast fall, being hurt and grabbed have to end it. The view needs a pose `hover` |
| **Fuel** (Humph's tank) | kit: `vars.tank`, price from the move key `water` in `can_start` (too little = the dry version) and `move_frame`; refill in `tick`; spill in `on_hurt` when it tumbles him | private number of the kit, no general "resource" in the core until a second fighter wants one. HUD and CPU read `vars.tank` |
| **Flight with steering** (Humph) | `move_frame` sets `f.vel`; landing during it through `land` | above y 120 no lift, three starts per airtime: both are kit keys in `moves.json` |
| **Delayed second hit** (Qualm's thought) | article with `hurt = true`; on the strike frame the kit gives it `hit`, `radius` and `hit_offset` from the move key `echo` | set radius and offset on that frame only, before it they are the body that can be broken. All echoes share the id `echo`, so they get weaker together |
| **Lamps** (High Five) | kit: `vars.lamps`, five booleans. `on_hit` lights by the kind of the move | `on_hit` does not come for hits on a shield: read `landed_hit` in `tick`, once per move (own flag, cleared in `move_start`). KOs: compare `f.stats.kos` and `f.stats.falls`, the events are gone by then |
| **Reflecting** (Humph) | `article_tick` of the hatch looks for things with `a.shot and not a.hurt and a.owner != f.index`, removes them and spawns `returned` with 1.2 of the damage | the owner of a shot may still point at it: see the rule below |
| **Holding shots** (Qualm's lane) | set `a.hitlag` of everything with `a.shot` | she holds them, she never turns them round |
| **Waiting on a frame** (all three) | `f.move_frame -= 1` in `move_frame` while the button is held | end it after a fixed number of frames, or a held button stops the match |
| **Delayed launch of an ultimate** (High Five) | right after `SimHits.strike`: `v.hitlag = boom - impact; v.hitlag_total = v.hitlag` | otherwise the longer freeze of a last hit moves the launch behind the blast |

**Rule for all kits:** whoever keeps a pointer to a thing asks `a != null and a.alive` in every `tick`. Things are removed by others: by a KO, by the hatch, by the training mode (`reset`).

## 3. Before the first balance test
| Need | Who does it | What |
|---|---|---|
| CPU holds a special for n frames | AI | Humph's Big Drop and crank, High Five's beam, Qualm's thought and press |
| CPU steers during a move and in `special_fall` | AI | done for `special_fall` (it steers to the ledge). During a move: open |
| CPU reads the move it will really get | AI | plan with the answer of `kit.can_start(...)`, not with the slot: dry versions, long blades. `can_start` must then change nothing, only answer |
| Jobs in `ai.json` | AI | `fill` (Humph), `pose` (High Five), `send`, `line`, `lane` (Qualm) |
| Tuned `ai.json` per fighter | AI, kit programmer | without it a new kit loses to Skip whatever its numbers are |

## 4. The paper numbers under the rules of today
The launch rules have changed (`TUNING.md`). The kits were worked out before that.
- **Angle:** 361 is read as `"auto"`. New data should say `"auto"`.
- **KO percents have to be looked at again.** `src/tools/ko_table.gd -- <id>` prints them. Paper files of 26 December, 00:20, against their own weight, middle / edge: Humph f_heavy 71 / 51 (full charge 43 / 27), u_heavy 73, b_air 81 / 58. High Five f_heavy, strong part, 86 / 61, u_heavy 88, b_air 110 / 82. Qualm f_heavy 69 / 49 (full charge 40 / 25), u_heavy 81. **Humph and Qualm finish too early**: our mark for a forward heavy is about 90 from the middle, and nothing under 40 at the edge. Skip for comparison: f_heavy 89 / 65 (full charge 61 / 43), u_heavy 85, b_air 93 / 69.
- **Charge:** ours is 48 frames, 1.35 of the damage. The kits still have 1.4.
- **Legs, arms, blades:** each move needs `limbs` and `head` once the animations exist (`limb_boxes.gd`, with `arms` for High Five and Humph). A blade is free like Skip's shoe, the arm up to the wrist is not. Until then the boxes in the kit files do.
- **Endings:** `total` may be longer than the clip, with `anim_end` = length of the clip.
- **No bonus for fresh moves** any more, six places in the row of repeats instead of nine.

## 5. View
Pose `hover` while `vars.hovering`; `returned` drawn with `vars.look`; `FighterModel.swell` has to push the hand to the end of the grown forearm (High Five); bars over his head for 40 frames after each change; thought and rings behind all fighters.

## 6. Order I would take
1. `shot` and the comment.
2. CPU: hold, steer, `can_start`. Everything after that is measured with it.
3. High Five (draft in `docs/kits/high_five/prototype/`), then Humph, then Qualm: from few things on the stage to many.
4. For each: soak test with every pairing, loop search (`t_loops.gd` with its moves), `ko_table`, then 20 CPU matches against each other fighter.
