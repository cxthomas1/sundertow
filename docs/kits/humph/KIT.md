# HUMPH, "Wants His Deposit": paper kit (step 2)

**Status: ready for the grey fight.** Revised 26 December after the review of all three kits, for the space theme and the approved drawing `docs/concepts/v2/humph.png`. What the review asked and what was done: section 13. Shapes and colours: `LOOK.md`.

Rented a quiet rock in the light of the star for 900 years. The star is gone, he wants his deposit back. A shard of it feeds his tank. Hero, gadget, 14 u tall, weight 90, slow feet, superb in the air. Numbers are in `fighter.json` and `moves.json`; if this page and the files differ, the files win. Units u, frames at 60 per second, `f16` = first hit on frame 16.

## 1. Pitch
**Everything that burns star fuel throws him the other way.** Jetpack and ray blaster drink from one tank of 100, and all of it has two ends: the shot goes forward and he slides back, the jet burns whoever is behind him and he flies ahead, Backfire hits behind and pushes him on.
**What the player thinks:** where do I want to go, who stands on the other side of me, and is there fuel for it?

**The ten-second loop**
1. Spend 20 to 60 fuel to get in or to land a hit.
2. Send them away. No Visitors is free.
3. Choose: go after them with what is left, or **pump up to the red line** (standing still, loud, everyone knows).

**Three versions compared**
| Version | Thought every ten seconds | Verdict |
|---|---|---|
| A. One tank: fly or shoot, then refill | How much is left? | Clear, but the best plan is far away, shoot, pump, repeat |
| **B. Fuel one way, Humph the other** (picked) | Which way do I want to go, who is behind me? | Flight becomes an attack with a direction, shooting costs ground. Same tank, no extra rule |
| C. Heat: a gauge that rises with use, stronger when hot | Do I vent or push my luck? | Two states to read, and he wants to stay hot, so he never rests |

## 2. The tank (for code, UI, AI)
- 100 at the start and after a respawn. Warning Shot 12, Final Notice 30, Backfire 8, Downwash 8, Full Burn 8 + 1.6 per frame.
- On the ground, 30 frames after the last use or hit: 0.3 per frame, **only up to 40**. The rest has to be pumped.
- A hit that tumbles him leaks 15 (never below 20): a visible spray of mint from the gauge.
- **Afterburn.** When n_air, f_air or u_air really hits (not on a shield), up + special cuts straight into Full Burn. Once per airtime, normal price. This is what fuel buys: a third hit.
- Too little fuel picks the dry version of the move (`kit.air_dry`, `n_special_dry`, `u_special_dry`). It is never "nothing happens".

**The two main risks, and what stops them**
- *Runs away and shoots for ever.* A shot lives 20 frames and ends about 80 u ahead, half the floor. Each one slides him back 4 u: eight shots empty the tank and walk him 30 u towards his own edge. The refill at rest stops at 40, which is three shots. Pumping from 0 to 100 takes 76 frames, rooted, and can be heard.
- *Flies for ever.* A full tank burns 61 frames. Three starts per airtime. Above y 120 the jet does not lift. Dry means a helpless fall with 22 frames of landing lag. No armour, no invulnerability, and **no hit in front of him**, only the flame behind.
- *Measured:* a bot that only runs, shoots, sends away and pumps lost all 8 matches against today's High Five and Qualm at level 7 (12 cores taken, 23 lost). The longest of seven scripted flights stays up 196 frames; a random search on the first version, with the same jet and jumps, found 286.

## 3. Moves
Every wind-up has its own black shape. `dish` = he takes the listening dish off the jetpack and strikes with it (all three heavies, nothing else).

**Ground**
| Move | Job | Wind-up shape | Contact pose | Effect, sound |
|---|---|---|---|---|
| jab1 f3, jab2 f4 | quick answer up close | short, elbow high | two dry raps with the knuckles, as on a pane of glass | two small white ticks; tock, tock |
| jab3 f5 | ends the string | knee to the belt | flat push with the boot, both hands behind his back | copper-coloured toe cap flashes; thud |
| dash_attack f9 | catches a retreat | leans back, nozzles cough once | shoulder plate first, both boots slide | short mint puff behind; boots scrape |
| f_tilt f7 | keeps people out | blaster drawn back beside the head | swats with the barrel, arm long | chrome clonk, one hard line |
| u_tilt f6 | hits above and behind | deep bow, a table with a tank on it | the jetpack swings over his back like a hammer | chrome-white half arc; hollow bong |
| d_tilt f5 | shin poke | sits low, one leg pulled in | toe cap at the ankle, eyes elsewhere | tick, small dust wedge |
| f_heavy **"Now Hear This"** f16 | the KO on the ground | **C**: leans far back, dish held high behind him | long lunge, dish swept forward at arm's length | mint arc, pearl edge; low gong |
| u_heavy **"Heads Up"** f11 | anti-air | **ball**: crouched, dish pressed to the belly | on tiptoe, dish flat above the crests | mint half disc; bright gong |
| d_heavy **"After You"** f9, f18 | both sides on the floor | **T**: legs wide, dish out to the side | low sweep in front, then the same behind | two flat arcs; two gongs, second lower |

**Air**
| Move | Job | Wind-up shape | Contact pose | Effect, sound |
|---|---|---|---|---|
| n_air f5, long | safe landing; the late hit pops them up | arms crossed, knees in | upright spin, boots and elbows out | two curved lines; short whoosh |
| f_air f9 | wall of the barrel | blaster over the head, both hands | chops down in front, body in one line with it | chrome clonk, one hard fan (no cost) |
| b_air **"Backfire"** f10, 8 fuel | the KO in the air, moves him forward | curls up, pack to the target, one eye over the shoulder | back arched, two flames straight behind, boots together | two hard mint wedges with white diamonds; bang |
| b_air_dry f9 | what is left when dry | same start, no glow in the nozzles | elbow and tank | one grey puff; "pfft" |
| u_air f6 | juggle | blaster spun once in the hand | arm straight up, barrel sweeps front to back | thin half arc; ratchet |
| d_air **"Downwash"** f14, 8 fuel | meteor, lifts him | knees to the chest, nozzles down | stands on a column of flame, arms folded | mint column, white core; deep whoomp |
| d_air_dry f14 | stomp when dry | same start | both boots down | thud |

**Grabs.** Grab f7: the two jaws of the muzzle clamp them by the collar. Dash grab f10: slides in with it. Pummel: taps the forehead with the pump grip, looks past them.
- f_throw: turns them round and shows them out. b_throw: swings them behind and gives them the whole jetpack (KO at the edge from 148%). u_throw: pack under them, one short burst. d_throw: presses them flat with the pack, they bounce up. **Starts combos.**
- Getup: unfolds, both boots out. Ledge: vaults over, swats with the barrel.

**Specials**
| Move | What it does | Wind-up, contact, effect, sound |
|---|---|---|
| N **Warning Shot**, tap, f11, 12 fuel | Ray shot, 4.5 damage. Stick up on frames 6 to 10: 38° up. Stick down in the air: 42° down, and it lifts him. Three per airtime | Thumb flips the cherry lever, blaster at the hip. Arm, barrel and eye in one line. Short hard mint dart with a white tip, pointed star at the muzzle. Click, dry crack |
| N held 24 frames or more, 30 fuel, **Final Notice** | Slow flare, 13 damage, speed 1.25, life 80. One at a time. He can hold it 30 frames longer, no longer | The jaws of the muzzle open, light gathers between them. He is thrown on his heels. **Shape: a tumbling star of hard light with four uneven points.** Not a ball, not a ring. Rising hum, then a deep thump |
| N dry | One spark falls out. He looks at it | 25 frames. "Tick" |
| Side **No Visitors** f15, free | A hatch plate unfolds from the jetpack over his shoulder and slams down in front of him: flat and far, 8.5 damage. Frames 6 to 20 send shots back at x1.2. Once per airtime | Pearl plate of three panels, shown at 35° or more, never edge-on. It is a solid plate, **not a shield of energy**. Dust from the lower edge, one thin mint line at the rim. Three clicks, slam |
| Up **Full Burn**, jet from f4 | Steer in every direction. Attack, jump or shield cuts the jet and keeps the speed. Let go: he falls normally. Dry: helpless | Shoulders up, nozzles glow for 3 frames. Body leans into the flight, legs trail, hands free for the blaster. Flame opposite to the flight. Ignition crack, roar whose pitch follows the tank |
| Up dry, **Flame-out** | A cough and a small hop, then helpless | Slaps the tank. Two grey puffs |
| Down **Red Line** | Hand pump: 1.5 per frame on the ground, 0.6 while falling (once per airtime). Red line at 80. Stop at 100: neat finish. **Six frames too many: Blowout**, 8 damage to himself, 62 frames helpless, tank 50 | Pulls the pump grip out of the side of the tank and works it, one knee up. Fuel climbs in the glass. Tone rises from 80. Blowout: mint flash out of every seam, he stands there singed and says nothing |

**Go Big.** Full charge on a heavy: the dish in his hand grows (`big.part` = `dish_h`), swings through and shrinks. A deep, listening hum while it is large. The dish is then also the target.

**Ultimate, PAID IN FULL.** The dish turns up and calls. Far above, a satellite he has paid for all these years answers. A thin ellipse of light on the floor shows where; the player steers it. Five narrow pillars of light come down one after the other (4 damage each). At frame 132 the place is fixed, at 156 the wide column: 20 damage, radius 22. He ticks something off. 40 damage if all of it lands, 29 to 38 on somebody who stands still. The ellipse is there from the first pillar on, so it can be walked out of. **Not:** falling rocks (they are Qualm's), a saucer, a ray that lifts people.

## 4. Articles
`shot` is the shared field in `sim_article.gd`: a free flying shot that other kits may turn back or hold.
| Kind | `shot` | Life, speed | What the opponent can do |
|---|---|---|---|
| `ray_shot` | yes | 20 frames, 3.3 per frame, r 2.7 | jump, shield, parry, turn back; it ends at the floor. Not worth a trade: 4.5 damage for 12 fuel and 4 u of ground |
| `flare` | yes, and `hurt` | 80 frames, 1.25 per frame, r 5.2 | **pop it with any hit of 4 damage or more**, shield it, walk past, or hit him: he is busy for 36 frames |
| `jet` (flame) | no | while the jet burns, 8.5 u behind him, r 3.8 | 2 damage and a push, again every 12 frames. Come from where he is heading |
| `hatch` | no | 36 frames, stands at his feet | picture only; the hit is his. Wait for frame 21, punish until 46 |
| `returned` | yes | 40 frames or more | the shot he sent back; keeps its old look (`vars.look`) with a mint edge |

## 5. For the code
**Hooks: today's `kit.gd`, articles and events, plus the one field `var shot := false` in `sim_article.gd`** that all kits share. `prototype/humph.gd` is the working draft; it runs with today's numbers against today's High Five and Qualm drafts.
- State in `vars`: `tank`, `red` (0, 1), `dish` ("pack", "hand"), `lane` (-1, 0, 1: how the shot is aimed), `aim` (x on the floor, only during the ultimate, like the others: the CPU player steers with it).
- `can_start` picks the dry versions. `move_start` handles one-time things (Blowout damage): a move begun inside `move_frame` never sees `move_frame(1)`.
- Warning Shot: on frames 6 to 10 swap `f.move` for the lane (all three have the same length). Hold at frame 8 with `f.move_frame -= 1`.
- Full Burn: own velocity in the kit, loop 4 to 15. A cut or a dry tank caps the upward speed at `carry_up`. Landing during it: 8 frames.
- Afterburn (`kit.afterburn`): remember in `on_hit` that this move hit, in `move_frame` look for a fresh special with the stick up, `use` it and start `u_special`. Reset the count on the ground, on the ledge and when hurt.
- Flame: set `a.hitlag = 0` in `article_hit`, or it stops in the air. Clear `a.hits` every `rehit` frames.
- **Hatch: turn back `a.shot and not a.hurt and a.owner != f.index`, and not the own team.** Remove the shot (`remove_article(a, "hatch")`) and spawn `returned`. Things with `hurt` (Skip's boot, a flare) are not turned back; the slam can hit them away.
- Whoever keeps a pointer to an article asks `a != null and a.alive` in `tick` before use. He keeps three: `jet`, `hatch`, `flare`.
- The last hit of the ultimate is called `stomp` because `_clean_move` knows that word. The five small ones are `mark`, not cleaned by the core, so every key is written out.
- `fuel`, `recoil`, `aim`, `hold`, `flight`, `pump`, `burst`, `hatch`, `mark` in `moves.json` are kit keys. JSON numbers are floats: frames through `int()`.
- `fx` cues: `humph_shot, humph_flare_ready, humph_flare, humph_pop, humph_return, humph_ignite, humph_cut, humph_dry, humph_leak, humph_burst, humph_afterburn`.
- `effect: "plasma"` is new. Until effects and sound know it, pictures fall back to `normal` and sounds to `blunt`; nothing breaks.
- View script `view/kits/humph.gd`: shows tag `dish_pack` or `dish_hand`, sets the fuel level in the glass from `vars.tank`, turns the blaster to the shot or, in flight, to the stick.
- `steps` in `fighter.json` is a placeholder until the walk and run exist.

## 6. HUD window (64 high)
The glass gauge from his back, drawn large: chrome caps, mint fuel with a flat top that tilts when he moves. Three notches, at 12 (shot), 30 (flare) and 80 (red line). Mint above 30, amber below, cherry and shaking under 14, when the jet no longer starts. From 80 while pumping, the top part glows red; at 100 it turns white for the six frames in which he has to stop. A leak throws a drop off the side. Readable without the number.

## 7. Look: what the rules need from the drawing
All shapes and colours are in `LOOK.md`. The kit needs:
1. **14 u to the tips of the crests.** The hurtbox head ends at 14.2 and sits over the face. Crest tips, jetpack and dish are never a hurtbox.
2. **Front and back look different at 64 px:** the flame and Backfire hit behind him. The tank must stand out from the back line in every pose.
3. **The gauge is on the camera side** and shows the real level.
4. **The dish can leave the pack** and be held in one hand: tags `dish_pack`, `dish_hand`, bone `dish_h` (hand_n, aim).
5. **Reach:** f_heavy has to touch x 15, b_air flame x -16, u_heavy y 20. The lunge brings it, not longer arms.
6. **Hatch:** three pearl panels that fold into the side of the pack. about 15 u high when open, as high as the hit. Tag `hatch`.

## 8. Personality
Takes himself completely seriously. Correct, scornful, never in a hurry on the ground. The joke is how calm he is, never that he fails.
- **Idle:** weight on one leg, blaster low in both hands, the flame at the nozzles breathes once per loop. Every fourth loop he turns the dish a little and listens. Below 20 fuel he taps the glass.
- **Walk, run:** upright, as if inspecting the place; the run is short fast steps, upper body quite still. **Jump:** the nozzles give one spark. **In the air** he is suddenly elegant: long lines, legs together.
- **Taunt:** holds up the key from his belt, looks at it, looks at you, puts it away. **Hurt:** both eyes wide for once. **KO:** holds on to the dish with both hands.
- **Victory:** adds one stripe to the nine on his sleeve and turns his back. **Defeat:** claps three times, slowly and fairly.
- **Voice:** no words, a hum with raised pitch at the end, "hm.", and a sigh for every core he takes.

## 9. CPU player
- Habits: likes f_tilt, n_air, d_throw, u_air; f_heavy only as a punish; Downwash rarely (weight 0.3); Backfire when the other one is behind him above 80%.
- Shot at 30 to 74 u, at most two in a row, never with his back to the edge nearer than 25 u. Flare at 45 u or more, then walks in behind it.
- Hatch against shots and as a finish near the edge, then pump.
- Afterburn after a hit in the air, below 75%, if the tank has 35 or more.
- **Pump** if the other one is out, falling far off, or more than 60 u away and the tank is under 60. Lets go at 95 to 100; low levels sometimes blow it.
- **Keeps 40 in the tank** when he leaves the stage. Aims the jet at 6 u inside the ledge and 8 u above, lets go when he is over the floor. In a helpless fall he still steers.
- **Needed from AI:** hold a special for n frames, steer during the jet and in `special_fall`, and a job `fill`. Today's CPU cannot do the three.

## 10. Three combos (prototype, dummy without steering unless noted)
| | Route | Works at | Damage | Fuel |
|---|---|---|---|---|
| 1. Down and up | d_throw, jump, u_air (or f_air from 20%) | 0 to 80%, up to 120% with exact timing | 14.7 (f_air 16.2 to 17.4) | 0 |
| 2. **Afterburn** | d_throw, jump, u_air, up + special for 5 to 11 frames, then u_air or f_air | 0 to 30% well, 45% very tight, not at 60% | 21 to 26 | 14 to 16, at 45% up to 30 |
| 3. Backing out | back turned: late n_air while falling, land, jump, **Backfire** | 60% and up, KO from about 90% | 18.5 to 19.9 | 8 |

Also: u_tilt, jump, u_air at 40 to 60% (16.3). No. 3 is a guess, not a certainty: holding away escaped every version tried. No. 1 is a route other fighters may share; his own ending is no. 2. **The reset:** No Visitors, then pump. Against somebody who runs straight back it gives about 30 fuel at 0%, and at 80% a full tank with him still 20 to 46 u away.

## 11. Counterplay
- **Be where he is going.** The flame is behind him, the front is open, and he has to cut the jet before he can dodge.
- **Count the fuel.** Glass on his back, glass in the HUD. Under 14 he has no jet, under 12 no shot, under 8 no Backfire. With an empty tank and no jump he only gets home from close by, about ledge height or above.
- **Rush the pump.** The first fuel comes on frame 10, and even one short stroke roots him for 30 frames. The tone says it from 80.
- **Pop the flare**, or stand close: under 20 u he has no time for it.
- **Tumble him.** Every tumble leaks 15, so the second hit off the stage is worth more than the first.
- **Wait out the hatch.** It turns shots back from 6 to 20 and is open to a punish until 46. It stops shots, not fighters: jump over it or grab him after it.
- **Weakness in one line:** slow feet, light body, and everything that makes him good runs out.

## 12. Look at first in the grey fight
1. Is steering fun (`speed`, `accel`, `kick`)? Nobody has felt it yet: this container cannot show real time.
2. Is pumping too safe after the hatch (`ground` 1.5, hatch `bkb` 78)?
3. Backfire KOs early at the edge **on purpose** (108% centre, 82% edge, the only number outside the usual range): it costs fuel and needs his back to them. If it is too much, lower `kbg`, not the push.
4. Is one Afterburn per airtime enough?
5. If he dies too often on the way home: first `leak` 15 down to 10, then jet `cost` 1.6 down to 1.45. If he never dies there: `leak` 20, then `cost` 1.8. One at a time.
6. Does the mint dart stand out in front of a bright sky?

## 13. Review, point by point
| Point | Done |
|---|---|
| Weakest of the four, stronger set proposed | Taken over (tilts, dash attack, air attacks, heavies faster and harder), then one more step: f_tilt 10 damage in 27 frames, dash attack 11, growth of the heavies 105, 109, 105 and of u_air 138. KO at weight 100, centre and edge: f_heavy 94 and 72%, u_heavy 94%, d_heavy 118 and 88%, u_air 132% |
| Stronger shot | Tried and **not** taken: 6 damage in 30 frames gave no clear gain in normal matches, but his run-and-shoot bot then dealt twice the damage it took. Stays at 4.5 in 33 |
| Hatch only turns back real shots | Done with the shared `shot` field, rule in section 5. Tested: own mirror's shot and the palm beam go back; boot, flare, jet flame and Qualm's comet do not; a shot of the own team is left alone |
| Flare and Qualm's lane | A flare that hangs in her lane cannot be popped, because things in hitlag cannot be hit. Accepted, it is over in a moment |
| Dead pointers | Done for `jet`, `hatch`, `flare` |
| `not_kicks` | Removed, it did nothing |
| Recovery, run speed | Not touched. Knobs in section 12 |
| Names decided once | Done, all in the new theme. This page is the list |
| CPU could not aim the ultimate | Found here: `vars.aim` was used twice. The shot lane is now `vars.lane` |
| d_throw, jump, u_air is a shared route | Kept as the easy one; Afterburn is his own ending |
| "Apricot skin without exception" | **Overruled by the client,** who approved the drawing with pistachio skin and a high skull. What keeps him apart now: two swept-back crests, slit amber eyes, plum suit with copper-coloured plates, tank and dish in the outline, visible mint fuel, flame instead of lightning, no lifting by thought, no saucer, no rings round the barrel. Compare with pictures before the sculpt |
| ROSTER card has the old rule | Not my file. The kit wins: 0.3 per frame up to 40, pump 1.5, flare, new ultimate |
| LOOK.md is out of date | Rewritten from the approved drawing |

**CPU against CPU, level 7, with small helpers, no tuned `ai.json`.** A direction, not a balance:
| Against (his final numbers, their files of today) | Wins | Cores taken : lost |
|---|---|---|
| High Five | 28 : 46 | 162 : 190 |
| Qualm | 43 : 27 | 177 : 161 |
| Skip | 12 : 28 | 84 : 108 |

The set of the review, with a slightly simpler bot and their older files, gave 14 : 26, 19 : 21 and 7 : 33. He is in the field now, not above it. Skip beats everybody and should come down; do not lift him to her. This bot pumps only when the other one is far away and steers the jet by a simple rule, so do not tune him by these numbers before `ai.json` knows section 9.
**Not tested:** feel and speed at real time, readability with four players, touch.
