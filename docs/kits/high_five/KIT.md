# HIGH FIVE, "Five Pilots, One Blade": paper kit (step 2)

**Status: ready for the grey fight.** Revised 25 December after the review of all three kits, for the space theme and the approved drawing `docs/concepts/v2/high_five.png`. What the review asked and what was done: section 13. Shapes and colours: `LOOK.md`.

A knightly hero machine, crewed by five pilots. A shard of the burst star sits in his right forearm and feeds his beam sword. Weight 110, 20 u tall with the crest, long reach, slow swings. Numbers are in `fighter.json` and `moves.json`; if this page and the files differ, the files win. Units u, frames at 60 per second, `f19` = first hit on frame 19.

## 1. Pitch
**Five pilots, five kinds of attack, one light for each.** Land a throw, a special, a heavy, an air attack and a quick attack, and the crest lights up lamp by lamp. When all five burn, the next swing is a blade twice as long.
**What the player thinks:** which light is still dark, and can I land that one now?

**The ten-second loop**
1. Two or three lamps come by themselves from normal fighting.
2. The fourth and fifth do not. Usually throw or special is missing, so go and get it. The opponent sees the same line and knows what is coming.
3. Five lit: one long blade, as a heavy or as the side special. Hit or miss, the line goes dark and the count starts again.

**Three versions compared**
| Version | Thought every ten seconds | Verdict |
|---|---|---|
| A. Every different move lights the next lamp (the first card) | What have I not used yet? | With 20 moves it fills by itself: nobody notices it, and it pays the winner most (paper model: x3.7 more blades at 60% of hits won than at 40%) |
| **B. Five stations** (picked): one lamp = one pilot = one kind of attack | Which one is dark? | Needs a decision, readable for both. Playing for it gives about 4 blades a match, ignoring it about 1; winner's bonus down to about x2 (paper model, not a play test) |
| C. Spend at any time, blade as long as the number of lamps | Now or later? | Five sword lengths nobody can learn to dodge |

## 2. The roll call (for code, UI, AI)
| Lamp, station | Colour | Kind | Moves |
|---|---|---|---|
| 0 Grapple | red #FF4A3D | **throw** | the four throws |
| 1 Signals | amber #FFBE2E | **special** | n, s, u and d_special |
| 2 Blade | green #3FD07A | **heavy** | f, u and d_heavy |
| 3 Flight | blue #37B4FF | **air** | all five air attacks |
| 4 Point | pink #FF86C8 | **quick** | jabs, tilts, dash attack, getup and ledge attack |

- **On:** a hit of a kind lights its lamp. The same kind again does nothing. A hit on a shield counts too, **but the fifth lamp needs a clean hit.**
- **Only fighters count.** Hits on things (Skip's boot, Qualm's thought, Humph's big drop) light nothing.
- **Five lit:** f_heavy, u_heavy, d_heavy and s_special become their `_five` version. One chord, the wind-up stops for 6 frames while the blade grows. All lamps go dark on its first active frame. No charge and no Go Big on it.
- **Stand Tall** (down special), finished untouched on the ground, lights the easiest dark lamp (quick, air, heavy, special, throw), never the fifth.
- **Off:** a Go Big hit on him puts the whole line out. His own KO does too: the crew salutes and stands down. That is the brake for the leader. Nothing else costs a lamp.
- **After a lost core** he comes back with at least two lit (quick and air).
- **Readable without colour:** a dark lamp is a short slot, a lit lamp is a bar **three times as long**. The order never changes: throw at the brow, quick at the tip of the crest; throw on the left, quick on the right in the HUD. Never colour or brightness alone.

**The main risks, and what stops them**
- *Reach on top of heavy damage.* Inside arm's length (0 to 13 u) the sword moves do about three quarters of the damage; full damage is only at 14 to 27 u. The start-ups are slow (f_heavy f19, f_air f15) and all of them can be punished on a shield. Only the long blade has no weak zone.
- *Lamps win more for the winner.* His KO darkens the line, the lost core gives two back. In 48 CPU matches against Skip the full line came 21 times while behind, 17 times while ahead.
- *Nobody notices.* Six signals: crest, HUD line, the five bars drawn large above his head for 40 frames after each change (section 6), one note per station, a chord at five, and the shard in the forearm burning brighter while the line is full.

## 3. Moves
Every wind-up has its own black shape. **The sword is a real sword:** cobalt hilt, flat coral blade, slanted tip. One rule for everybody: **a lit blade in a move always cuts.**

| When | Hilt | Blade, share of 22 u |
|---|---|---|
| Standing, moving, shielding, hurt | in the right fist | 0.3 |
| `kit.sword_moves` | in the right fist | 0.5 |
| Long blade | in the right fist | 1.0 |
| Other moves (fists, legs, jets) | in the right fist | 0: the light folds into the guard |
| `kit.open_hand`: palm strikes, grabs, throws, the beam | gone: it breaks into flat light and returns the same way in 4 frames | 0 |

**Ground**
| Move | Job | Wind-up shape | Contact pose | Effect, sound |
|---|---|---|---|---|
| jab1 f4, jab2 f4 | quick answer up close | left fist at the chin; then right low at the hip | left straight, shoulder in; right hook, the guard leads | two white ticks; hard knock, lower knock |
| jab3 "Open Hand" f6 | ends the string | right hand behind the head, palm open | flat palm push to the chest, arm long | flat five-pointed flash; one clear clap |
| dash_attack "Shoulder Ram" f8 | catches a retreat | **wedge**: shoulder low, head behind it, mantle flat | shoulder rams, far arm trails | hard wedge of light; hull strike, thruster |
| f_tilt "Backhand Cut" f8 | keeps people out | arms crossed over the chest | backhand cut at belly height, body side-on | short coral arc; short cut |
| u_tilt "Salute" f7 | above and in front | **pillar**: heels together, guard before the visor | the hilt goes up and over the head, blade in | thin white curve; ring of steel |
| d_tilt "Low Sweep" f7 | shin poke, starts combos | crouch, one knee drawn to the chest | long leg, toe on the floor line | small flat line; scrape |
| f_heavy "First Light" f19 | the KO on the ground | **high guard**: blade straight up behind the head, weight on the back foot | deep lunge, back leg one long line, blade level | long coral wedge, dark core; chord, then a cut |
| u_heavy "Zenith" f12 | anti-air | **coil**: deep crouch, hilt at the opposite hip | on tiptoe, blade straight up | vertical arc; rising note |
| d_heavy "Full Orbit" f10, f16 | both sides on the floor | **oath**: feet together, both fists on the hilt before the chest, blade straight down | low split, cut in front, then turned behind | two flat arcs that close to an ellipse; two cuts, second lower |

**Air**
| Move | Job | Wind-up shape | Contact pose | Effect, sound |
|---|---|---|---|---|
| n_air "Five-Point Star" f6, long | safe landing | curls up, mantle round him | bursts into a star, arms and legs out | five short spikes; pulse |
| f_air "Falling Star" f15 | the wall in front | **bow**: body bent back, blade behind the back | body folds, blade from above to below the feet | big coral crescent; long rush, cut |
| b_air "Afterburner" f9 | KO in the air | curls forward, looks over his shoulder | back arched, mantle split, the back jets fire behind | two hard coral wedges; burner bark |
| u_air "Up High" f7 | juggle | right hand down at the hip | flat palm strike overhead | five-pointed flash above; clap, high |
| d_air "Down Low" f15 | meteor | one arm straight up, knees tucked | palm straight down, legs folded behind | five-pointed flash below; clap, deep |

**Grabs.** Grab f8: a long step, the open right hand takes hold at the chest plate or collar. Dash grab f11: the same at a run. Pummel: the grip closes, a pulse runs down the forearm.
- f_throw "Cast Off": lifts, draws back, throws with the whole arm. b_throw "Over the Shoulder": big arc backwards (KO late, at the edge). u_throw "Launch Window": one push from below, straight up. d_throw "Touchdown": pressed to the floor, they bounce away low and forwards. **He runs after them: dash attack or Backhand Cut.**
- Getup: sweeps a foot, then an arm. Ledge: one-hand vault, short cut from the crouch.

**Specials**
| Move | What it does | Wind-up, contact, effect, sound |
|---|---|---|
| N **Guiding Light** f15 (the palm beam) | A bar of light, 3 damage plus 1 for every lit lamp; hold up to 40 frames for 4 more, faster and thicker. Ends about 68 u ahead (held 78). Total 54: thrown away close up it is punished | Right arm out, left hand on the wrist, hilt gone. Five lines start at the **fingertips** and join: as many coloured ones as lamps lit, the others white. Never a round light in the palm. Notes of the lit stations, then a low hum |
| Side **Sword Hand** f18 | Dash of 30 u and a cut, 12 damage. Cuts early, from f10, if someone stands within a sword's length. Once per airtime | **Sprinter's start**, blade trailing flat behind. Contact like a fencer's lunge. Five thin colour lines behind him |
| Up **Lift Off** f9 | Flies in a straight line, steered up to 32° at take-off. Hits at the feet at the start, with the blade at the top. Then helpless | One knee and one fist on the floor, heels lit. In flight a straight body, sword arm up. Two short hard jets |
| Down **Stand Tall** f14 | Flat plates of five-colour light burst behind and above him, 9 damage. **The front is open.** The lamp comes at f44 | Wide stance, blade in, sword arm to the sky, mantle thrown open, held for 25 frames. The burst is hard-edged and takes the colour of the lamp he gets. One rising fifth |

**Long blade (`_five`).** Same animation and wind-up as the normal move, with the 6-frame stop. Real first hit: f_heavy f25, u_heavy f18, d_heavy f16, s_special f24 (from f16 when somebody is close). Reach against Skip: 36 u ahead, 32 u low on both sides, sword dash 70 u; upwards the blade ends at y 45. If he is hit before the swing, he keeps the full line. Blade in full coral with five thin coloured lines inside, tip still slanted.

**Go Big.** Full charge on a heavy: the shard flares and the **right forearm** grows in hard light, hand and sword with it, swings through and shrinks. During the 1 or 2 contact frames blade and forearm both hit, after that only the forearm can be struck.

**Ultimate, FIVE AS ONE.** He raises the sword, the blade grows to the height of the stage, he can still turn around (until f76). One cut on f90: reach 84 u ahead, nothing behind. Then he turns his back, lowers the hilt, and the blast comes 34 frames later. 36 damage. Still standing people see it coming: jump behind him.

## 4. Articles
| Kind | Life, speed | `shot` | What the opponent can do |
|---|---|---|---|
| `palm_beam` | 15 frames, 3.4 per frame (held 4.0), r 2.4 (held 3.8) | **true** | shield, jump, parry; Humph's hatch returns it, Qualm's lane holds it; small crouching fighters duck under the tapped one. One hit, then gone |
| `great_blade` | ultimate only | false | picture only; the hit belongs to the move |

## 5. For the code
**No new hook.** One new field in the core, decided in the review for all three kits: `var shot := false` in `sim_article.gd`. This kit sets `a.shot = true` right after spawning `palm_beam`. The whole kit runs that way in a throw-away prototype (same seed, same result; two to four players; no script errors, nobody stuck).
- Public `vars`: `lamps` [throw, special, heavy, air, quick] as booleans, `missing` (the dark lamp when four are lit, else -1), `blade` 0..1 (`blade_rest` 0.3, `blade_short` 0.5, `blade_full` 1; full length `blade_length` 22 u from the guard), `hilt` (false while the hand is open or holds somebody), `beam` 0..1 (hold of Guiding Light).
- `can_start`: five lit and slot in `kit.five_slots` gives `slot + "_five"`. `on_hit`: light the lamp from `kit.calls`.
- Shield hits: `on_hit` is not called for them. In `tick`, if `landed_hit` is set in the attack state, count the kind **once per move** (own flag, reset in `move_start`) and only below `easy_cap`. Without the flag a KO during the move lights the lamp again. The beam does it in `article_hit` when blocked. Hits on articles set neither, so they light nothing.
- KO and lost core: compare `f.stats.kos` and `f.stats.falls` in `tick` and `reset`; the KO events are already gone by then.
- Go Big on him: `on_hurt` with `hit.big` and `launch_pending`.
- `grow` and `hold`: stay on a frame with `f.move_frame -= 1`. `early`: jump to `first_hit - 1`. `aim`: read the stick on that frame only.
- Ultimate: `cut` is a complete hit with `hit.lag = boom - impact`. **Right after `SimHits.strike`: `v.hitlag = boom - impact; v.hitlag_total = v.hitlag`.** Otherwise the longer freeze of the final hit moves the launch 16 frames behind the blast. The core rule stays. Measured: launch on frame 122, blast on 123, the same on the first and the last core.
- Keep no pointer to an article without asking `a != null and a.alive` in `tick`.
- Keys of this kit: `lamps` in `vars`; `kinds`, `calls`, `five_slots`, `easy_cap`, `back_with`, `easy_first`, `blade_*`, `sword_moves`, `open_hand` in `fighter.json`; `grow`, `early`, `hold`, `per_lamp`, `aim`, `pose`, `cut` in `moves.json`. JSON numbers are floats: frames through `int()`.
- `fx` cues: `five_lamp_on` (lamp, count), `five_ready`, `five_lamps_out`, `five_stand_down`, `five_boom`. To add in the real kit: `five_grow`, `five_jet`, `five_burst` (lamp).
- View script `view/kits/high_five.gd`: length of the five bars from `lamps`, length of the blade bone from `blade`, tag `sword` on and off from `hilt`, colour lines of the beam.
- **For the view, Go Big:** `big.part` stays `hand_n` because the effects hang on it; `big_bones` names `farm_n`, `hand_n` and `blade`. Today `swell` scales each bone round its own joint and children do not move out with it. For an arm the hand has to be pushed to the end of the grown forearm, or it disappears inside.
- The leaning hurtboxes on the long moves follow the planned poses. The animator may move them.

## 6. HUD window (64 x 64) and the bars over his head
Five upright slots in one line, 8 px wide, 3 px apart, on dark glass. Dark lamp: 12 px. Lit lamp: 36 px in its colour, with a white core. Same order as on the crest.
- **At four** the outline of the missing bar blinks at full length (on 24, off 24), with the sign of its kind above it: open grip, star, thick wedge, arrow up, short dash.
- **At five** one thin coral line runs under all five bars, like a blade. When it is spent, the bars drop to 12 px in 4 frames.
- `state()`: the five lamps as bits, so the tile redraws only on a change.
- **Over his head:** after each change the same five bars, 1.6 u wide, 0.8 and 2.4 u long, for 40 frames at 4 u above the crest. The bars on the crest itself are about 5 px long at normal zoom and 2 px when dark: good close up, too small far away. So the HUD and these bars carry the count, the crest confirms it.

## 7. Palettes
Forearm pearl white, the five lamp colours and the graphite joints are the same in all four, so arm and line always read.

| Palette | Body | Trim | Mantle outside, inside | Blade and aura |
|---|---|---|---|---|
| Blue Hour | cobalt #2F55DE | pearl #F6F0E4 | #263A9E, coral #F7587F | coral #FF4F7B |
| Deep Field | teal #17575F | pale #DCE6EA | #0F3C43, amber #FFC21F | amber #FFC21F |
| Red Dwarf | rust #B84E2C | pale rose #F1DFD6 | #6E2A1C, cyan #25C7D9 | cyan #25C7D9 |
| Far Side | graphite #4A5578 | pearl #F2F0F6 | #2D3350, violet #7A3DF0 | violet #7A3DF0 |

Never red with gold, never white, red, blue and yellow as body colours.

## 8. Personality
Serious, proud, exact. Five people who agreed long ago what they stand for. He never clowns and is never the joke. A dry line now and then, only in the voices.
- **Idle:** upright, sword low and outwards, mantle moving slowly. Every fourth loop the visor light passes once from left to right and the five lamps answer in order.
- **Walk, run:** long, even steps; the run leans forward, sword behind, mantle flat. **Jump:** knees together, two short jets.
- **Taunt "Roll Call":** guard before the visor, the lit stations report one after the other. **Hurt:** the light behind the visor flares and slips. **KO:** the core goes out, the five lamps last; the beacon brings him back.
- **Victory:** plants the sword, the mantle settles, the line lights up from brow to tip. **Defeat:** one knee, both hands on the hilt; four lamps go out, the fifth stays.
- **Voice:** a bridge channel, five calm voices, each station is one note (throw lowest). Short reports: "Grapple. Set." At five a chord and "Five set." Never a transformation call, never a shouted move name. Dry lines at most: "Noted." "We counted that." The machine itself only hums.

## 9. CPU player
- **Plays for the dark lamp:** weight 1.7 for kinds that are dark, 0.8 for kinds that are lit; grab 0.6 while throw is dark, else 0.25.
- Stays at 16 to 26 u and cuts with the tip. f_air and the heavies only as an answer, not as an approach.
- Guiding Light at 30 to 60 u, held if the other one is over 50 u away. Sword Hand at 18 to 55 u.
- **Stand Tall** with fewer than four lit if the opponent is dead, off the stage or more than 70 u away. Low levels also do it at bad moments.
- **Five lit:** wait at 26 to 36 u and swing when they land or miss. High levels use the side version against people who run.
- Recovery: double jump first, Lift Off below the ledge and towards it, **steer in during the helpless fall**. Today's CPU does not steer there and dies at the bottom.
- **Needed from AI:** hold a special for n frames, steer in `special_fall`, read the move that `can_start` really gives (long blades), a job `pose`.

## 10. Three routes (simulation, exact timing, the victim presses nothing)
| | Route | Works on Skip | Works on himself | Damage | Lights |
|---|---|---|---|---|---|
| 1. **His own** | d_tilt, jump, u_air | 45 to 85%, KO at 100% | 65 to 100%, KO at 115% | 20 | quick and air |
| 2. Touchdown | d_throw, dash attack | 10 to 80% | 15 to 60% | 20 | throw and quick |
| 3. Star landing | n_air on the way down, f_tilt | 0 to 35% | 5 to 40% | 22 | air and quick; the landing has to be low |

- Touchdown against somebody who steers: at 10 to 20% it holds in all five directions, from 30 to 70% in three of five (Skip). f_tilt instead of the dash attack also works from 0%.
- d_throw, jump, u_air no longer connects at any percent. That route belongs to others.
- **The long blade is not a combo.** No throw or poke leads into it for certain. It has to be earned with a read, a landing or a missed attack.

## 11. Counterplay
- **Read the line.** At four lit you know the kind he needs. Throw missing: stay in the air or keep attacking. Special missing: expect the beam or the dash.
- **Get inside the sword.** Under 14 u it is a slower, weaker fist. Jabs and grabs are faster than all his cuts.
- **Shield and answer.** All swords leave him open. After Sword Hand there is time for a heavy.
- **Walk into the beam's end.** It stops about 68 u away and he stands still for 54 frames.
- **Interrupt Stand Tall** from the front. Just touching him is enough: no lamp.
- **At five, back off or go very close and shield.** The chord sounds, then there are at least 15 frames before the first cut. After one swing it is over.
- **Go Big** him: the only hit that puts the line out.
- **Edge:** Lift Off is a straight line, chosen once. Stand where it ends. From far to the side he has the weakest way home of the four (from x 210 only above y -8). Fair for his weight, so it stays.
- **Weakness in one line:** big, easy to hit, slow swings, and he shows you his plan on his crest.

## 12. Look at first in the grey fight
Everything here is CPU against CPU or a test bot, in the reviewer's test copy. It shows order and big gaps, not balance, and says nothing about feel.
1. **He still loses to Skip: 17 wins of 48 at level 7.** The lower head box did not change that measurably: 12 of 48 with the old box and the same seeds, and he was hit just as often (1782 against 1787 times, 1.56 hits taken per hit landed). Keep the box because it fits the drawing, but do not count on it. The review puts Skip's strength first: tune the CPU files of the new three, then bring Skip down. Do not raise his damage before that.
2. Against the others (12 matches each, the reviewer's revised numbers for them): 10:2 against Humph, 9:3 against Qualm. If Humph stays that low, look at both.
3. **Camping is gone.** A bot that only backs off, fires the beam and pokes: 3:21 against Humph, 1:23 against Qualm, 0:8 against Skip at level 7, 1:15 against Humph at level 9. If people still find it dull, `total` 58 is the next step (0:24 against Humph).
4. Does the full line come often enough? CPUs got 38 in 48 matches against Skip, 6 in 12 against Humph, 11 in 12 against Qualm. People are expected to get more (model only). If not, `back_with` goes to 3.
5. d_tilt then u_heavy knocks out Skip at 70% if she does not steer, and himself at 90% in 9 of 12 ways out. Accepted for now; d_tilt is fast, so watch it. First knob: `d_tilt.kbg`.
6. f_air is outside the usual range **on purpose** (long, strong, slow, unsafe). It is the one big air cut and has to feel like it. Everything else is inside.
7. Jab 1 to 3 and the grab reach 3 to 5 u past the drawn hand (the arm is 6.3 u from shoulder to fist). A step forwards and the palm flash may cover it. If it looks wrong, shorten the boxes, not the drawing.

## 13. Review, point by point
| Point | Done |
|---|---|
| The beam is a free camping weapon | Changed as tested: `life` 15, `damage` 3, `total` 54, +1 per lamp and +4 held stay. Run again, section 12.3 |
| Ultimate on the last life launches late | Fixed in the kit, section 5. Measured on first and last core |
| Count readable without colour; hilt question | Short slot and bar three times as long, fixed order, crest and HUD (sections 2, 6). Real hilt with its own rule and list (section 3) |
| Height and head box | 20 u with the crest. Head box 14.2 to 14.8, radius 3.0, the leaning boxes lowered with it. It covers the drawn helmet (15.2 to 17.6). No measurable help in CPU matches, section 12.1 |
| Ultimate knocks out early at the edge | `cut.bkb` 50. Measured: Skip 70% centre, 50% edge; himself 85 and 60% |
| Hits on things light no lamp | Written in sections 2 and 5, tested with Skip's boot |
| Weak recovery from far to the side | Kept as his weakness; steering in the fall is on the AI list |
| ROSTER card has the old rule | Not my file. The kit wins: each **kind** lights its lamp, only Go Big or his own KO darkens the line |
| Originality: visor, knight, beam sword, mantle is crowded ground | Bans and the two carriers of the outline (pearl forearm, one high crest with five bars) are in LOOK.md. Compare with pictures before the sculpt |
| d_throw, jump, u_air is shared by three fighters | Taken away from him: d_throw now 65°, `bkb` 68, `kbg` 33 and leads into a run. d_tilt into u_air is his own route |
| Special KO should be the better one in its moment | Unchanged: long f_heavy from 72% centre and 52% edge on Skip, normal one 80 and 59%. To be answered by people |
| `shot` field, pointer rule, no `vars.ult` | Used exactly as decided, sections 4 and 5 |
| LOOK.md is out of date | Rewritten from the approved drawing |

## Decisions of the lead, 26 December
- The five bars above his head for 40 frames after each change: yes, for the grey fight. Drop them again if the crest and the HUD are enough on a phone.
- `FighterModel.swell` must move the hand out with the grown forearm: request to the view, before his model goes in.
- Balance: first a tuned `ai.json` for all three, then Skip down, then his own damage.
- `prototype/high_five.gd` is the working draft for the kit programmer.
