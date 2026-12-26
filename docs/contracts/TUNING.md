# Our numbers and why

Owner: gameplay. The numbers live in `game/data/rules.json` (whole match), `game/data/fighters/<id>/moves.json` (moves) and `game/data/cpu_levels.json` (CPU). This page gives the reason for each. Whoever changes one, changes it here and in `tests/t_math.gd`.

**What they have to do.** Floor 160 u wide, zones 240 u to the sides, 200 up, 140 down. A core lasts 60 to 80 s between two level 5 CPUs. Nobody is out from 0%. No move makes more than about a quarter of the KOs, 15 to 25% of them happen away from the stage. It has to work with thumbs on glass: late directions, few exact frames.

## Launch
| Value | Ours | Why |
|---|---|---|
| Power | `base + growth/100 * (20 + percent * (0.24 + 0.07 * damage) * weight factor)` | One line that can be worked out by hand. Strong hits grow faster with the percent than weak ones, so light hits stay starters |
| Weight factor | 1 at weight 100, 0.5% per point (80 = 1.10) | Skip at 80 flies 10% further. Weight is felt, it does not decide |
| Speed, decay | 0.033 u per frame and point, 0.062 less per frame | A KO hit crosses half the floor in the first ten frames and then hangs: easy to follow on a small screen |
| Fast part | from 32 frames of launch, up to 5 at once, slows in the last quarter | Long launches do not keep anybody out of the game for seconds |
| Hitstun | 0.43 frames a point | Long enough for one true follow-up after a starter, too short for loops |
| Tumble | from 76 | Where a launch leaves the floor for good |
| `"auto"` angle | flat up to power 52, 36 degrees from 92 | Weak hits stay on the floor and lead on, strong ones lift. 36 sends to the side, where our floor is short |
| Straight up | 65 to 115 degrees: own gravity `0.045 + 0.0003 * weight`, fall 1.7 | The top is 200 u away. Without it only heavies could end it upwards |
| Stick against a launch | 12 degrees | Worth learning, still possible with a thumb |
| Repeats | the last six moves that hit: 12, 10, 8, 6, 4, 3% less, half of it in power | Somebody with one button gets weaker quickly and is back to full after six other hits. No bonus for fresh moves: what the move list says is what happens |
| Freeze | 5 + 0.7 per damage, at most 28; electric x1.4 | Heavies feel heavy, jabs do not stop the match |
| Crouching | 0.8 of the power, 0.75 of the freeze | A small answer to weak pokes |

## Controls
| Value | Ours | Why |
|---|---|---|
| Buffer | 10 frames | A thumb is less exact than a stick |
| Direction after the button | 2 frames | Attack first and direction a moment later is still the tilt, the heavy or the air attack that was meant. A jab that has hit stays a jab |
| Tech | 12 frames, 34 frames closed after a wrong press | Can be learnt by eye, not by mashing |
| Jump | 60% of the height in 5 frames | Leaves the floor at once, then floats enough to aim |

## Defence
| Value | Ours | Why |
|---|---|---|
| Shield | 60; 0.2 a frame while held, 0.1 back; 1.4 per damage | Five seconds alone, or about three heavies. More shield, but it wears faster |
| Shield stun | 0.7 per damage + 3; heavies 0.75, air 0.4, shots 0.35 | Every heavy can be punished on a shield, a spaced air attack is about even |
| Letting go | 9 frames, held at least 4 | A shield is a decision, not a flicker |
| Broken | 300 frames at 0%, never under 120, 30 back | One free heavy, not a lost core |
| Parry | first 5 frames, 30 frames until the next; attacker stands 16 more, defender 5 | One frame easier for phones, no use as a habit |
| Dodge in the air | 45 frames, landing 9; with a direction 62, landing 16 | An escape with a price |
| Grab | holds 75 frames + 1.3 per percent, mashing takes 7 off, 72 frames until the next | Always time for one throw, no second grab at once |

## Edge and return
| Value | Ours | Why |
|---|---|---|
| Catching the ledge | open for 3 frames, then 36 + air time + a little less with percent, 16 to 70 | There is a moment to hit, the CPU uses it |
| Next catches | 60%, 25%, nothing; at most 4 without landing | Hanging is a pause, not a home |
| Hanging | 240 frames at most | Nobody can sit out a match there |
| Platform after a lost core | 240 frames, protection 100, at least 48 left after stepping off | Back in the fight quickly |
| Tie | sudden death at 200% | One good hit, but not every jab |

## Bodies
| Value | Ours | Why |
|---|---|---|
| Legs | capsule of radius 1.8 along the leg to the shin, from the first active frame until the leg is back | Kicks reach far, so they can be hit back. Only the shoe is free |
| Head | the head circle follows the lean of each move | What is drawn is what is hit |

New fighters get both from their animation: `godot --headless --path game -s res://src/tools/limb_boxes.gd -- <id> all write` (add `arms` for a fighter who strikes with arm or blade). Moves in which the body spins are written by hand (Skip's n_air).

## Skip
About 10% less damage than before and 2 to 4 frames longer endings on every normal move (`anim_end` = length of the clip, the rest is stretched over the longer ending). Percent at which it puts out Skip herself from the middle and from the edge, victim does nothing (`src/tools/ko_table.gd`):

| Move | Damage | Frames | Middle | Edge | Job |
|---|---|---|---|---|---|
| jab1 | 2.2 | first hit 3, total 18 | no | no | fastest answer, leads into jab2 and jab3 |
| f_tilt | 8 | first hit 6, total 27 | 98 | 71 | keeps people out |
| u_tilt | 6 | first hit 5, total 27 | 222 | 222 | starts strings upwards |
| d_tilt | 5.5 | first hit 5, total 23 | no | no | starts strings, low |
| dash_attack | 8.5 | first hit 7, total 37 | 106 | 81 | catches somebody who backs off |
| f_heavy | 14.5 | first hit 14, total 50 | 89 | 65 | the KO to the side, slow to end |
| u_heavy | 12 | first hit 10, total 43 | 85 | 85 | the KO upwards, answer from the shield |
| d_heavy | 9.5 | first hit 7, total 43 | 90 | 65 | both sides |
| n_air | 7.5 | first hit 4, total 40 | 228 | 176 | safe landing |
| f_air | 10 | first hit 8, total 37 | 92 | 68 | wall in front, KO at the edge |
| b_air | 12 | first hit 7, total 34 | 93 | 69 | the KO in the air |
| u_air | 8 | first hit 5, total 31 | 101 | 101 | juggles, KO at the top |
| d_air | 11.5 | first hit 12, total 47 | no | no | off stage a finish from about 60%, on stage a bounce |
| b_throw | 9.5 | first hit 15, total 34 | 111 | 76 | the KO throw, late |
| n_special | 9.5 | first hit 12, total 43 | 157 | 117 | the shoe |
| s_special | 8.5 | first hit 9, total 64 | 155 | 113 | crosses the floor |
| f_heavy, full charge | 19.6 | | 61 | 43 | Go Big |
A full charge gives 1.35 of the damage (48 frames, can be held 30 more).

## CPU
One column per level in `cpu_levels.json`. Levels 1 to 3 let a beginner breathe after a hit (`mercy`), almost never follow up and do not guard the edge. From level 5 it blocks and punishes, plans a second hit before its first move ends and goes out after somebody who comes back. It sees the picture late (22 frames at level 5, 13 at level 9) and never reads the buttons.

## Measured
CPU matches with three cores, seeds 90 and 130 (`tests/qa_cpu.gd -- 5,5 24 90`). Before = the state of 25 December, same measuring script.

| | Level 5 before | Level 5 now | Level 8 before | Level 8 now | Level 3 before | Level 3 now |
|---|---|---|---|---|---|---|
| Matches / KOs | 24 / 90 | 48 / 173 | 20 / 75 | 48 / 181 | 12 / 46 | 16 / 62 |
| Seconds a core lasts | 82 | 77 (81 and 74) | 73 | 73 | 102 | 105 |
| KO percent, middle half | 82 to 150 | about 86 to 123 | 87 to 150 | about 89 to 126 | 85 to 149 | 87 to 121 |
| KOs away from the stage | 6% | 20% | 3% | 17% | 2% | 10% |
| Most KOs by one move | f_heavy 40% | f_air 18% | f_heavy 32% | u_air 19% | f_heavy 52% | f_heavy 23% |
| Share of f_heavy | 40% | 7% | 32% | 4% | 52% | 23% |
| Swings on the stage that hit | 41% | 47% | 48% | 51% | 40% | 40% |
| Misses punished within 30 frames | 19% | 20% | 22% | 21% | 11% | 13% |
| Strings of more than one hit | 18% | 21% | 18% | 21% | 24% | 19% |

Search for loops (`t_loops.gd`): the same move hits at most twice in a row without a way out, longest string 4 hits, most damage about 30%. Earliest KO at the very edge: 42%, by a full charge. A script that only swings the forward heavy loses to level 3 (KOs 1 : 3 in the test `t_cpu`, 5 : 12 in four matches one tuning step earlier). A beginner script wins 8 of 8 against level 1 and 3 of 8 against level 3.
CPU against CPU, Skip against Skip. How it feels in real time, with real people and on a phone nobody has checked yet.
