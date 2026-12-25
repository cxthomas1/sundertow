# 02. Sakurai on presentation: animation, effects, graphics, UI, audio, camera

Research notes for building. Date: 2026-12-25.

## 0. How to read this file

**What I could and could not check.** I did not watch the videos. YouTube, SmashWiki, Famitsu, Source Gaming, NintendoWire and TheTVDB pages could not be opened from this session; only GitHub pages and search excerpts could. So almost every claim about a video comes from a third-party summary, mainly an AI-made summary of the captions of 257 episodes. That project has an open list of its own errors [G-ERR], and I applied the corrections that matter here.

**[CORRECTED] Fact-check pass, 2026-12-25.** The official English subtitles of all 261 episodes (captured by OCR) are readable at https://github.com/flossbud/sakurai-game-design . Mark **[SUB nnn]** = checked there. Episode numbers in this file above 119 were 1 to 2 too low, because the caption summary counts differently. They now follow the 261-episode index, the same as file 07. Files on the G-pages still use the old numbers.

**Marks**
- `[SOURCED: key]` = the named page says this. For videos it is a summary, not Sakurai's own words.
- `[KNOWLEDGE]` = my background knowledge, not checked.
- `[INFERENCE]` = my own design conclusion. Every tuning number for *our* game is one of these until playtested.

**Source keys**

| Key | Page |
|---|---|
| G-SPEC | https://github.com/kociden/sakurai-skill/blob/main/skills/sakurai/references/specs.md |
| G-MOT | https://github.com/kociden/sakurai-skill/blob/main/skills/sakurai/references/motion.md |
| G-FX | https://github.com/kociden/sakurai-skill/blob/main/skills/sakurai/references/effects.md |
| G-GFX | https://github.com/kociden/sakurai-skill/blob/main/skills/sakurai/references/graphics.md |
| G-UI | https://github.com/kociden/sakurai-skill/blob/main/skills/sakurai/references/ui.md |
| G-SND | https://github.com/kociden/sakurai-skill/blob/main/skills/sakurai/references/sound.md |
| G-PLAN | https://github.com/kociden/sakurai-skill/blob/main/skills/sakurai/references/planning.md |
| G-PR | https://github.com/Sairnaq/sakurai-skill/blob/main/skills/sakurai/references/pr.md |
| G-ERR | https://github.com/kociden/sakurai-skill/issues/2 (known errors in those summaries) |
| NW | https://nintendowire.com/news/2022/12/12/this-week-in-sakurai-12-5-12-11-fine-tuning-hit-stop-and-cheating-the-system/ (search excerpt) |
| SENKO | https://senkohome.com/sakurai-game-dev-specification/ (search excerpt) |
| SENKO-FX | https://senkohome.com/sakurai-game-dev-effect/ (search excerpt) |
| SG490 | https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/ (fan translation of his 2015 Famitsu column, search excerpt) |
| FAM19 | https://www.famitsu.com/news/201904/22174831.html (his own article on animation, 2019, search excerpt) |
| DENFA | https://news.denfaminicogamer.jp/projectbook/181221 (interview, search excerpt) |
| WIKI-HL | https://www.ssbwiki.com/Hitlag (search excerpt) |
| ATWIKI | https://w.atwiki.jp/smashsp_kensyou/pages/88.html (search excerpt) |
| WIKI-SZ | https://www.ssbwiki.com/Special_Zoom (search excerpt) |
| NE18 | https://nintendoeverything.com/sakurai-on-smash-bros-ultimate-tempo-items-changes-and-additions-choosing-taunts-much-more/ (search excerpt) |

---

## 1. The rules to build by, in priority order

1. **The contact pose is the picture people remember.** Draw it first, hold it in hit stop, build the rest of the move around it.
2. **Freeze both fighters on contact, but shake mostly the victim.** Move only the drawing, never the hitbox or hurtbox.
3. **The first frame after a button press is already a big pose change.** No easing into the wind-up.
4. **Wind-up long, swing one frame, follow-through longest.** Cut in-betweens on the swing.
5. **Contact lands 1/4 to 1/3 into the animation** (about 1/5 for very fast moves). Normal attacks total under 1 second.
6. **Effects are solid shapes first, glow second.** Every effect contains a dark part.
7. **Hit marks spawn at the overlap of hitbox and hurtbox, keep moving during the freeze, and never cover the fighter.**
8. **Screen shake changes pattern with size**, not only amplitude. Starts at maximum, then decays. Scales with camera distance.
9. **Sound loudness follows importance, not flashiness.** KO is loudest, walking is quietest.
10. **Hit sounds peak at the very start and have little reverb.** The main body ends inside the hit stop.
11. **The KO is a celebration of the attacker**, silly-big rather than painful, then straight back to play.
12. **A fighter must read as a solid black shape** from the gameplay camera, and no two may look alike.
13. **Far background: low contrast. Near and playable: stronger contrast.** Collidable surfaces stand out, everything else steps back.
14. **UI: one main colour per mode, important things bigger, fighter art as the label, mashing confirm gets you into a match.**

---

## 2. Hit stop

### 2.1 Episodes
- **003 "Stop for Big Moments!" [Design Specifics].** Freeze briefly when an attack lands. Also freeze with a flash on boss defeats, and on the player's own death so they can see what killed them. [SOURCED: G-SPEC]
- **047 "Eight Hit Stop Techniques" [Design Specifics].** About Smash Ultimate's special hit stop rules. Published 9 December 2022, about 5 min 32 s. [SOURCED: SENKO, NW]

### 2.2 The eight techniques

Two independent summaries (NW and SENKO) give the same eight. G-SPEC groups them into six bullets with the same content.

| # | Technique | Detail | Status |
|---|---|---|---|
| 1 | Shake the victim more | Victim shakes strongly, attacker shakes little | [SOURCED: NW, SENKO, G-SPEC] |
| 2 | Do not move the hitbox | Only the visual is offset, otherwise attacks that should connect can miss | [SOURCED: NW, SENKO, G-SPEC] |
| 3 | Shake direction by state | Ground: horizontal only, because vertical shake sinks the feet into the floor. Air: all directions | [SUB 047, 01:33] [CORRECTED] |
| 4 | Shake decays | Large at first, small at the end | [SOURCED: NW, SENKO, G-SPEC] |
| 5 | Control the amount | Attack power x a per-move coefficient. Marth's tip feels strong, the base of the blade weak | [SOURCED: SENKO, G-SPEC] |
| 6 | Blend into the damage pose | About 4 frames, so it is neither a dead freeze nor an instant swap | [SOURCED: SENKO, G-SPEC] |
| 7 | Keep the attacker moving a tiny bit | For example the tip of the sword keeps creeping, so you feel the cut. Per move | [SOURCED: NW, SENKO, G-SPEC] |
| 8 | Scale shake by camera distance | Camera farther away = larger shake, so hits still read in wide shots | [SOURCED: NW, SENKO, G-SPEC] |

**#3 settled. [CORRECTED]** The subtitles say to "shake in all directions in the air" and that airborne fighters "shake up and down as well". Our rule: airborne shake uses both axes, vertical a little stronger. [SUB 047 for both axes; the weighting is INFERENCE]

### 2.3 Differences by element and attack type
- Electric attacks automatically get more hit stop. Projectiles get comparatively less than other attacks. [SOURCED: SG490]
- Ryu's hit stop in Smash was raised a lot to recreate his original feel, and is still less than in Street Fighter II. [SOURCED: SG490]
- He would like more hit stop in Smash but holds back because of free-for-alls. [SOURCED: SG490] Probably because the other players are still moving. [INFERENCE]
- I found no source for special fire, ice or darkness values in the videos. Any such rule below is ours.

### 2.4 The community-measured formula (Ultimate)

`hitstop_frames = floor((damage * 0.65 + 6) * move_mult * electric_mult)`, capped at 30. Then player-count and crouch corrections. [SOURCED: WIKI-HL for the formula, ATWIKI for formula and cap] Electric multiplier = 1.5 for attacker and victim in every game after Melee. [SOURCED: WIKI-HL] [CORRECTED: was KNOWLEDGE]

- ATWIKI subtracts 1 frame at the end; WIKI-HL's version, as excerpted, does not show that. Treat as +/-1 frame. [SOURCED: ATWIKI]
- With more players, long hit stop is reduced: the correction only bites above 10 frames and is applied after the 30-frame cap. Full-strength factors: 3 players 0.925, 4 players 0.862, 8 players 0.75. Formula: `H * (1 - (H - 10) / 20 * (1 - factor))`. [SOURCED: WIKI-HL] [CORRECTED: values added]
- This is datamined by players, not stated by Sakurai.

Computed from the formula (no player-count correction):

| Damage | x1.0 | x0.7 | x1.3 | electric x1.5 |
|---|---|---|---|---|
| 3% | 7 | 5 | 10 | 11 |
| 5% | 9 | 6 | 12 | 13 |
| 8% | 11 | 7 | 14 | 16 |
| 12% | 13 | 9 | 17 | 20 |
| 15% | 15 | 11 | 20 | 23 |
| 20% | 19 | 13 | 24 | 28 |
| 25% | 22 | 15 | 28 | 30 |

### 2.5 Our spec [INFERENCE, starting values]

Put these in the move data files, not in code.

```
# [CORRECTED] one formula for the whole project, same as file 03 section 11.3. The old line here used +5 and a cap of 28.
hitstop            = clamp(floor((dmg * 0.65 + 6) * move.hitstop_mult * element.hitstop_mult), 3, 30)
players_in_match>2 : H * (1 - (H - 10) / 20 * (1 - factor)) for H > 10, factor 0.925 (3 players) or 0.862 (4)
projectile         : shooter gets 0, the projectile freezes with the victim. Default hitstop_mult 0.7 for projectiles
multi-hit (non-final hits): hitstop_mult 0.4-0.6 per hit; final hit 1.0 or more
```

Shake, per frame `i` of `n`:

```
decay       = 1 - i/n                       # start big, end near 0
victim_amp  = lerp(5, 22, dmg/25) px at 1080p and default zoom
attacker_amp= victim_amp * 0.15             # 0 for blades: use creep instead
zoom_comp   = default_zoom / current_zoom   # farther camera -> larger world-space shake, clamp 1.0-1.8
sign flips every frame (30 Hz back-and-forth reads as impact, random noise reads as jitter)
ground: offset = (amp, 0)      air: offset = (amp * 0.5, amp)
```

Per element:

| Element | hitstop_mult | Shake character | Look |
|---|---|---|---|
| Blunt / kinetic | 1.0 | Single axis, hard | Solid star-shape mark, dust |
| Blade | 0.9, tip up to 1.3 | Attacker shake 0, sword creeps 2-4 deg over the freeze | One thin slash line |
| Electric / ion | 1.5 | Highest frequency, two axes even on ground at 30% vertical, feet pinned | Alternating light and dark body flash |
| Plasma / fire | 1.0 | Slow, larger swing | Flame keeps licking during the freeze |
| Gravity / void | 1.2 | Pulls *toward* the attacker first, then releases | Dark core, light rim |
| Cryo | 1.3 | Almost no shake, tint and hold | Hard-edged shards |

Implementation notes for Godot 4 [INFERENCE]:
- Use a per-fighter `hitstop_left` counter in the 60 Hz fixed tick. Do **not** use `Engine.time_scale`: it would freeze effects, UI and any other players in the match.
- Shake moves only the drawn model. The simulated position, hitboxes and hurtboxes stay still. [CORRECTED: this line assumed a `CharacterBody2D`; file 06 section 6 decides against one]
- During the freeze: effects, camera, sound and background keep running. Animation of both fighters is paused except the 4-frame damage blend and attacker creep.
- Buffer all inputs during the freeze and read the DI direction on its last frame.

---

## 3. Animation

### 3.1 Episodes and what each teaches (all [SOURCED: G-MOT] unless noted)

| ID | Title | Teaches |
|---|---|---|
| 014 | Assigning Animations | Work from a list: duration, first active frame, loop or not. About 70-80 reference poses per character |
| 028 | Too Much is Just Right | Push past what feels right; small screens make motion look weaker. Energy beats correct anatomy. Overshoot, then settle back |
| 036 | Breaking Down Attack Animations | Four parts: idle, wind-up, attack, follow-through. Big wind-up pose on frame 1 |
| 049 | Making Lead-ins Instant and Impactful | Pose changes sharply on the press even if frames are skipped. Some moves need no wind-up; wind-up can also hide online delay and add weight |
| 062 | Attack Poses | The hit stop pose is the most memorable. Cross the body's centre line, avoid symmetry, twist the torso slightly, judge silhouette from the game camera |
| 077 | Follow-Throughs Make the Impact | Timing fractions below. Follow-through is on screen longest |
| 091 | Exaggerate to Make Up for Information Loss | Drawn and polygon characters carry less information than people, so act bigger. Small or far characters move bigger still |
| 106 | Posing Suggestions | Break symmetry, offset torso, hips and legs, slight C-curve stance |
| 121 | Squashing and Scaling | Combine scale with move and rotate. Keep the volume: squash one axis, stretch the other |
| 142 | Damage Animations | Frame 1 of damage is an extreme, clearly painful pose. 3 heights x 3 strengths = 9 reactions |
| 150 | The Perils of Interpolation | Automatic in-betweens make motion mushy even with correct key poses |
| 166 | Facial Animations | Expressions must read on tiny characters: push them, show whites of the eyes |
| 181 | Flipped Animation | Mirroring so both opponents show their faces; watch details that swap sides |
| 194 | Animation Blending | Blend briefly, after a cancel frame. Keep blends short in fast games |
| 210 | Portraying Fingers | A few fixed hand shapes are enough |
| 225 | Always Keep Attack Collision in Mind | Hitbox reaches a little beyond the visible fist or blade |
| 236 | The Limitations of Skeletons | Allow joints to bend past straight for exaggeration |
| 251 | Rotation on Two Axes | Turn heads on two axes; offset timing of linked parts |

### 3.2 Numbers

| Fact | Value | Source |
|---|---|---|
| Contact point in an attack animation | 1/4 to 1/3 of total; about 1/5 for very fast moves | G-MOT 077 |
| Total length, normal attack | under 60 f (1 s); big smashes rarely exceed 1 s | G-MOT 077 |
| Example: Street Fighter II crouching heavy punch | hit comes at about frame 8; follow-through is much longer than the time before the hit | FAM19 (search excerpt) |
| Typical smash attack start-up | about 15 f | G-PLAN 076, G-ERR |
| Street Fighter II **heavy** punch start-up | "a bit less than half that", so about 7 f. A standard Tekken kick is about 15 f | [SUB 076, 02:09] [CORRECTED: was "light punch"] |
| Damage pose blend | about 4 f | G-SPEC 047 |
| Animator brief | 4 items: idle pose, attack pose, first active frame, total frames until cancel | G-MOT 036 |

Warning: one summary file says 15 f is a *light* attack. That is a known error; the captions say smash attack [SOURCED: G-ERR].

He also writes that the return path must not retrace the swing, because playing the same frames backwards looks monotone. [SOURCED: FAM19, G-MOT 150]

### 3.3 Attack recipe for us [INFERENCE]

An attack is 4 drawn key poses plus 2 helper poses. Rig interpolation is **stepped** by default, and eased only where marked.

| Phase | Light (22 f) | Tilt (32 f) | Smash (52 f) | Interpolation |
|---|---|---|---|---|
| A. Wind-up pose | f1-3 | f1-7 | f1-13 (+ charge hold) | Snap in on f1, then drift 2-4 px deeper |
| B. Smear | f4 | f8 | f14 | 1 f only, stretched limb or arc shape |
| C. Contact pose, overshoot | f5-6 active | f9-11 active | f15-18 active | Snap. This is the hit stop pose |
| D. Settle | f7-9 | f12-15 | f19-24 | Ease back 10-15% from the overshoot |
| E. Follow-through hold | f10-16 | f16-25 | f25-42 | Nearly still. Hair, scarf, cables and thrusters keep moving 4-8 f late |
| F. Return | f17-22, cancel f17 | f26-32, cancel f26 | f43-52, cancel f43 | Ease, on a different path from the swing |

Contact at 23%, 28% and 29%: inside the sourced window.

Checks for every move:
- [ ] Fill the contact frame black. Can you name the move and the fighter?
- [ ] Is the hitting limb across the body's centre line and clear of the torso?
- [ ] Step frame 0 to frame 1. Is the change obvious at 25% size?
- [ ] Is the face visible facing left and facing right?
- [ ] Does the hitbox extend 5-10% beyond the drawing?
- [ ] Play at 60 fps at real gameplay zoom. Never approve in slow motion only.

---

## 4. Effects

### 4.1 Episodes (all [SOURCED: G-FX])

| ID | Title | Teaches |
|---|---|---|
| 016 | Make It "Pop" | Additive glow is easy but washes out the screen and only works in the dark. Clear shapes are the core, glow is the supplement. Pair opposites: curve with line, light with dark |
| 035 | Let Your Characters Shine | Effects must not bury the fighter. 2D: draw fighters above effects. Leave a hole in the middle of the effect. Outlines help |
| 056 | Flash, Blast, and Smoke | Explosion order: flash, fireball bursting from the centre, black smoke, dissipate, embers. Not too short or it feels weak |
| 079 | Visual Effects in Slow Motion | Study effects frame by frame; switch them off to feel what they add |
| 103 | Screen Shake | See 4.3 |
| 131 | Hit Marks | See 4.2 |
| 153 | Billboards | Flat camera-facing quads are cheap and suit smoke and fire |
| 179 | Blade Trails | Fan-shaped fading polygon, or one flat shape for one frame. Purely horizontal swings read badly. Style follows the weapon |
| 201 | Making Effects the Right Size | Grain must match world scale; a sword's fire must not look like a candle |
| 223 | Flashing Effects | Alternate light and dark, never plain white. Reduce when the camera is close. Each status has its own colour |
| 244 | The Limitations of Particle Effects | Short life, fewer, larger, better drawn. Kirby's defeat stars are hand-placed. Mix black and white dots to read on any background |

### 4.2 Hit marks: the seven conditions [SOURCED: G-FX 131]
1. Size and flash match the attack's strength.
2. Strong contrast; no faint, scattered colours.
3. Placed at the actual overlap of the boxes.
4. Several parts together: shockwave, spray, sparks.
5. Do not hide the fighter.
6. Right duration: short for rapid hits, cleared quickly.
7. Visible on bright **and** dark backgrounds: include dark colour or a black layer beneath.

Plus: they keep animating during hit stop. Bonus fact: Ultimate also draws the flight path during hit stop, which the hit player can bend with the stick. [SUB 131, 04:14] [CORRECTED: added] Worth copying: it teaches launch steering without a tutorial. [INFERENCE]

**Our build [INFERENCE].** Each hit mark is 4 layers, drawn in code:

| Layer | Shape | Life | Order |
|---|---|---|---|
| 1. Dark plate | Spiky ink shape, 115% of the core, deep navy not pure black | 3 f | Behind fighters |
| 2. Core | Hard-edged star in element colour, near-white centre with a hole or crescent facing the victim's face | 4-6 f | Behind fighters |
| 3. Directional streaks | 3-7 tapered wedges along the launch angle | 6-10 f | In front, only outside the body silhouette |
| 4. Afterglow | One soft additive disc, max 25% opacity | 8 f | Behind fighters |

Size by damage tier: weak (<6%) 0.6x fighter head, medium (6-12%) 1.2x, strong (13-19%) 2x, finisher (20%+) 3x plus a ring.

### 4.3 Screen shake [SOURCED: G-FX 103]
- Checked in the subtitles [SUB 103] [CORRECTED: detail added]: Smash uses large, medium, small **and extra-small** patterns, each its own pattern and not a scaled copy.
- Two methods: move the camera (far scenery barely moves), or shift the final image (UI shakes too, black edges can show).
- Different **pattern** for small, medium and large. Example: small is vertical only, medium adds horizontal. Ground tremors are mainly vertical.
- Adjust for camera distance. Start strong, settle gradually, add a little randomness.
- Overuse makes the game hard to read. None at all feels bland.

**Our build [INFERENCE].** Move the camera; the HUD sits on its own `CanvasLayer` and does not shake, except the damage number of the player who was hit.

| Tier | Trigger | Pattern | Peak at 1080p | Length |
|---|---|---|---|---|
| 0 | <8% | none | 0 | 0 |
| 1 | 8-14% | vertical | 6 px | 8 f |
| 2 | 15-21% or heavy landing | vertical + horizontal | 12 px | 14 f |
| 3 | 22%+, ultimate hit | along launch angle, then random | 20 px | 22 f |
| KO | ring-out | punch away from that edge, then decay | 28 px | 30 f |

Decay `(1 - t)^2`. Never add shakes together: the larger one wins. Options menu slider 0-100%. Keep 40 px of safe art outside the frame.

### 4.4 Explosion timeline for us [INFERENCE, built on 056]
f0-1 flash with a dark ring; f2-9 fireball in 3 flat tones, growing fast then slow; f10-26 dark smoke in 2 tones; f20-40 embers. Gameplay danger ends at f9, before the picture ends: the hit lasts shorter than the visible blast [SUB 056, 01:24]. [CORRECTED: the old source, "Odds and Ends of Supervising", says nothing about explosion hitboxes in its subtitles]

### 4.5 Colour rules [INFERENCE unless marked]
- White body flash = invincible; yellow = cannot be grabbed. [SOURCED: G-FX 223, G-ERR] Keep this meaning, but draw it as a rim, not a full fill.
- Reserve pure white for contact and invincibility only.
- Each fighter owns one effect hue. The element colour sits inside that fighter's effects as an accent. Then on a busy screen you know *whose* it is first, *what* it is second.
- Danger to you is warm-edged; harmless effects have no hard edge.
- Photosensitivity: limit full-screen or large light/dark alternation to 3 flashes per second [KNOWLEDGE: common accessibility guideline]. The fast alternation in 2.5 applies to the small fighter silhouette only, and a "reduce flashing" option turns it into a steady rim.

---

## 5. Graphics: making fighters pop from the background

### 5.1 Episodes that matter most ([SOURCED: G-GFX])

| ID | Title | Teaches |
|---|---|---|
| 010 | Draw the Light, Not the Asset | Paint reflected, coloured light and hue shifts, not object colours. Finish assets inside the scene's lighting |
| 030 | Emphasize Objects with Collision | Floors and platforms stand out; decoration steps back |
| 044 | Distinguishing Between Major and Minor Elements | Spend effort where the camera looks: centre of screen, front of stage |
| 063 | Get the Sense of Scale Right | Scale comes from materials and texture cues |
| 130 | Unifying Visual Style | One reference board that everyone matches |
| 152 | Do Graphics Impact Fun? | If the store banner or thumbnail does not attract, nobody plays |
| 165 / 253 | Odds and Ends of Supervising (+ Sora Edition) | Review by painting over images. Effects need dark areas for bright stages (Sora's Blizzaga, [SUB 253, 03:25]). Background contrast lower far, stronger near ([SUB 253, 06:50]). [CORRECTED: both points are in the Sora Edition, not in 165] |
| 174 | Making Things Look Miniature | High saturation, top-down view and blur make things look tiny. For big things, do the opposite: haze, lower saturation, bluish tint |
| 184 | Dealing With Color Disparity | Check on cheap screens |
| 192 | Motion Blur | Useful in moderation; give players a slider |
| 215 | Final Output | Judge the finished frame after post-processing, not single assets |
| 232 | Manga-like Visuals | Break realism for expression |
| 243 | Establishing Characters Through Their Design | Recognisable as a solid black fill. Big heads, slim limbs with bold ends, distinctive hair, gloves, legs |

Also:
- 3DS Smash used thick outlines so fighters stand out from the background on a small screen; the Wii U version dropped them except for faint team outlines. [SOURCED: https://www.nintendo.destructoid.com/sakurai-focuses-3ds-outlines-todays-smash-bros-update/ and https://attackofthefanboy.com/news/super-smash-bros-wii-u-character-outlines-detailed/, search excerpts]
- Steve's blocks were adjusted to stand out on dark stages. [SOURCED: https://www.dexerto.com/smash/sakurai-reveals-how-smash-bros-dlc-fighters-visuals-were-overhauled-during-development-2388868/, search excerpt]
- 214 "A World with Less Color": check in greyscale and with a colour-blindness filter; add brightness difference or patterns. [SOURCED: G-PLAN]

### 5.2 Space-specific consequences [INFERENCE]
Space is dark. That is a trap in two ways: glow looks great in tests and then dies on a bright stage (016), and dark-suited villains vanish.

**[CORRECTED] File 05 section 4 replaces this table.** It narrows the background to L\* 25-42 or 70-92, because the 45-65 range here hides saturated red, cobalt and violet fighters.

Value plan (0 = black, 100 = white), kept for the reasoning only:

| Layer | Value range | Saturation | Contrast in the layer |
|---|---|---|---|
| Deep background (nebula, planet) | 25-55 | 25-45% | low, max 20 points |
| Mid background (station, fleet) | 20-50 | 20-35% | medium, max 30 |
| Playable platform | body 20-35, **top edge 80-95** | 30-50% | high at the walkable edge only |
| Fighters | light side 65-95, shadow 25-45 | 60-85% | highest on screen |
| Foreground dressing | 5-15 | 10% | nearly flat silhouette, only at the frame edges |

- Bright and heroic means coloured nebula and sunlit planets, not black starfields. Pure black is not used as a background.
- Every fighter gets an ink outline *plus* a thin light rim on the side facing **away** from the key light. [CORRECTED: was "facing the key light", 2-4 px. File 05 section 3.4 tested both: a rim on a lit white sleeve barely shows. Width there: 0.7% of fighter height] The ink separates on bright stages, the rim on dark ones.
- No small bright stars behind the play area: they look like hit sparks. Keep them in the top third, dim.
- Big planets need haze and lower saturation, or the stage will look like a toy (174).
- Test: greyscale screenshot at 320x180. All fighters must be found within one second.

---

## 6. KO staging

What sources say:
- KO is the loudest, top-priority sound in the game. [SOURCED: G-SND 032]
- 095 "Praise the Player!": ordinary results are not enough, exaggerate them to match the player's feeling. In Ultimate the KO blast is mixed with confetti, celebrating the one who scored it; the crowd cheers. [SOURCED: G-PLAN]
- He prefers a loser who blows up in a ridiculous, over-the-top way to one who collapses in pain. The result should turn positive: tension breaks, people laugh, and go straight on. [SOURCED: DENFA, search excerpt]
- Ultimate's team names were "Special zoom" (big special lands in 1-on-1, such as a Falcon Punch) and "Finish zoom". [SOURCED: NE18]
- Finish Zoom triggers when the game predicts that a hit will end the match: last stock, camera pushes to the impact, time slows, red background, its own sound. Special Zoom has a blue background. With three or more fighters on screen the slowdown and zoom are skipped. Some moves have a "no finish camera" flag. [SOURCED: WIKI-SZ and https://www.ssbwiki.com/Knockback, search excerpts]
- Launch speed in Ultimate was raised so the launched player regains control sooner: tempo, not raw speed. [SOURCED: NE18]

**Our KO chain [INFERENCE]**

| Beat | Time | What happens |
|---|---|---|
| 1. Contact | f0-24 | Full hit stop, contact pose, strong hit mark. Music ducks 6 dB |
| 2. Launch | until edge | Trail in the *attacker's* colour, thickness by speed. Whistle rising in pitch |
| 3. Edge blast | f0 | 2 f of silence, then the loudest sound in the game. Column of light from the screen edge pointing inward, KO shake |
| 4. Celebration | f4-50 | Attacker-colour burst with confetti shapes from that fighter's motif. Crowd or station-comms cheer |
| 5. HUD | f6 | Stock icon breaks, attacker's portrait reacts for 40 f |
| 6. Back to play | f60 | Nothing blocks control. The survivor was never frozen after beat 1 |

Final-stock hit, "decisive moment": only when 2 fighters remain, the victim is on the last stock, and the launch simulation *with best-case DI* still crosses the edge. World at 20% speed for 40 real frames, zoom 1.6x to the contact point, background replaced with a flat two-tone graphic. **Do not copy the red-with-black-lightning look**; ours needs its own image, such as the stars stretching into lines behind two ink silhouettes. [CORRECTED: this said the victim may still survive. With best-case DI in the test that cannot happen by stick input, only if something else hits them first.] For near misses, where the hit kills without DI but not with it, play no zoom and a crowd gasp instead.

---

## 7. Camera

- 061 "Don't Anchor Your Center Point": do not lock the camera to the character; follow vertical movement weakly or height becomes unreadable. Show more of the direction of travel. Offsetting adds expression. [SOURCED: G-SPEC]
- 042: a monitor covers only about 30 degrees of vision, so use the limited area fully; Kid Icarus enemies were made several times the player's size so they read. [SOURCED: G-PLAN]
- 044/062: judge everything from the actual gameplay camera. [SOURCED: G-GFX, G-MOT]
- Motion sickness: offer shake reduction. [SOURCED: https://github.com/Sairnaq/sakurai-skill/blob/main/skills/sakurai/references/planning.md, episode 129] The summary's "fixed object in the centre" advice is disputed by its own error list, so ignore it. [SOURCED: G-ERR]

I found no video that explains the Smash multi-fighter camera itself.

**Our camera [INFERENCE]**
- Target = bounding box of all living fighters + 1.2 fighter heights of padding + 0.25 s of velocity look-ahead.
- Smoothing: zoom out fast (0.12 s), zoom in slowly (0.6 s). Position 0.15 s horizontal, 0.30 s vertical, with a vertical dead zone of 0.5 fighter height, so jumps read as height.
- Fighter height on screen: never under 9% of the frame, target 16-20% in 1v1. [CORRECTED: one shared scale is now fixed in file 03 section 11.1: a standard fighter is 18 u = 180 px = 17% at default zoom] Beyond the limit use an off-screen marker showing the fighter's face.
- During hit stop: ease in 2-4% on tier 2+, release on launch.
- Never cut during live play. Cuts only for ultimates and the results screen.

---

## 8. UI, menus, title, character select

### 8.1 Episodes ([SOURCED: G-UI])

| ID | Title | Teaches |
|---|---|---|
| 018 | Clarity vs. Style | They conflict. Choose the balance per game. Tools: eye guidance, size, grouping, contrast, font |
| 033 | Text Size | Test on the real device; leave room for translation |
| 055 | Modern Quality of Life Features | Colour-vision settings, contrast, HUD size, motion reduction |
| 078 | Loading Screens | Fit the world, or use a plain honest label. Never tie loading time to an animation's length |
| 093 | Emphasizing Text | Size, colour, motion and shake carry emotion |
| 111 | Menus Define Your World | Same game, different font and UI = different audience |
| 133 | Color-Coding Your Game | One colour per mode (Ultimate: Brawl/Smash red, Spirits green). Do not mix colours on one screen; too many looks childish. Large character art is recognised faster than text |
| 147 | Make Important Elements Bigger | Size by importance and frequency, like the big A button on the GameCube pad |
| 169 | I Want to Choose Fast! | Selection must be quick with a satisfying click; analog-stick menus feel poor |
| 180 | Let Them Skip, Let Them Pause | Logos, openings, cutscenes |
| 197 | Button Settings | Remap, several buttons per action, saved named profiles |
| 229 | Adding Help Text to Menus | One plain sentence that adds information rather than repeating the label |
| 240 | Making Things Clear, Even Without Words | Pictures as icons. Mashing confirm from the top menu gets you into a match |
| 254 | HUDs | Show only what helps. Face in a small window, overlapping parts go semi-transparent, meters change look with state |

Also:
- 104 "Don't Be Unresponsive": no dead buttons. [SOURCED: G-PLAN]
- 246 "Speedy Screen Transitions": as short as possible, but zero transition is disorienting. Simple fade by default; use a meaningful wipe when it is fast. [SOURCED: G-SPEC]
- He sees no value for the player in an unskippable title screen. [SOURCED: https://www.neogaf.com/threads/masahiro-sakurai-emphasizes-%E2%80%9Cnot-wasting-a-second-of-the-player%E2%80%99s-time%E2%80%9D-in-games.1670741/, search excerpt of a forum repost]
- He praised Persona 5's menus, including 3D models that move and turn into 2D illustrations. [SOURCED: https://www.dualshockers.com/masahiro-sakurai-super-smash-bros-ultimate-persona-5-atlus-interview/, search excerpt]

**No episode is about title screens, character select or thumbnails.** What follows is our design, built from the rules above.

### 8.2 Our UI spec [INFERENCE]

*Premium, not mobile:* no rounded candy buttons, no gradients with gloss, no bouncing icons, no currency-style badges, no drop shadows on text. Use large flat shapes, hard diagonal cuts, one accent colour, big type, lots of empty space and full-height fighter art.

- **Motion:** cursor move 4 f, panel in 8-10 f with 5% overshoot, out in 5 f. Input accepted from frame 1 of every transition. Screen changes: 12 f wipe out + 12 f in.
- **Title screen:** logo hit in the first 60 f, live scene behind it (fighters mid-action, slow drift), any button skips at once. First power-on to a controllable match by mashing one button: under 20 s, max 5 presses.
- **Main menu:** "Fight" takes about 50% of the area. Three other items share the rest. One colour per mode.
- **Character select:** 8 large portraits, no page scrolling. Each tile crops to face plus signature shape, on that fighter's hue. Hover: full-body art slides in 6 f plus a one-line trait ("Hits once. Once is enough."). Confirm: pose snap, 4 f freeze, fighter's sound logo, announcer calls the name.
- **Versus splash:** max 90 f, skippable, covers loading but never waits on the animation.
- **HUD:** bottom row, one block per player: face, damage number, stock icons, ultimate meter. Damage number is the largest text on screen, shifts white, yellow, orange, red, deep crimson, and shakes when hit for as long as the hit stop. Fades to 35% when a fighter is behind it. Portrait reacts: hurt, KO grin, ultimate ready.
- **Text:** minimum 28 px at 1080p.

### 8.3 Thumbnail and first impression
- Title, key art and screenshots must match the real game, and a short memorable abbreviation of the title helps. [SOURCED: G-PR 101]
- Trailers open with gameplay; logos and lore stay brief. [SOURCED: G-PR 186]
- Show the appeal within 3 minutes. [SOURCED: G-PLAN 017]
- Our test [INFERENCE]: any random gameplay screenshot at 320x180 must show who is fighting, who is winning the exchange, and which direction the hit goes. If the logo cannot be read at 120 px wide, redraw it.

---

## 9. Audio and sound staging

### 9.1 Episodes ([SOURCED: G-SND])

| ID | Title | Teaches |
|---|---|---|
| 025 | Make the Tempo Match the Game | Smash battle music is mostly 130-170 BPM; about 200 is rare |
| 032 | Strike a Balance with Sound Effects | Loudness by importance, order below |
| 054 | Listen in Various Environments | Headphones, PC speakers, cheap TV. Small speakers lose the bass |
| 069 | Game Music and Ambient Sounds | One memorable main theme, reused in arrangements |
| 089 | Audio as Fiction and Non-Fiction | Realistic punches sound weak in a fighting game; exaggerate |
| 107 | Voice Recording | Short, infrequent battle lines, no overlap, distinct voices |
| 127 / 146 | Arranging Music / The Original Piece is Always Right | Keep the melody recognisable |
| 167 | Strong Attack, Light Reverb | Peak at the very start; tail must not bury the next hit. Main part ends within hit stop |
| 185 | Giving Feedback for Sound Effects | Concrete words and comparisons |
| 204 | Balancing Ambient Sounds | Lowest priority, but never fully silent |
| 257 | No Masterpiece Has Bad Audio | Sound is remembered first |

**Loudness order in Smash, loudest first** [SOURCED: G-SND 032, consistent with the correction in G-ERR]:
KO > hits and perfect shield > explosions > specials and voices > dodge and similar > whiffs > jump and landing > walking. (Ambience is below all of these [SOURCED: G-SND 204].)

### 9.2 Our mix targets [INFERENCE]

**[CORRECTED] File 07 sections 9 to 11 replace the levels and the three-layer recipe below.** Those were rendered and measured. Keep only the voice limits ("max simultaneous") from this table.

| Bus | Relative level | Max simultaneous |
|---|---|---|
| KO | 0 dB, ducks all others by 6-9 dB for 0.5 s | 1 |
| Hit strong / perfect shield | -3 dB | 3 |
| Hit light | -7 dB | 4 |
| Explosion | -8 dB | 2 |
| Special, voice | -10 dB | 3 |
| Dodge | -13 dB | 2 |
| Whiff | -16 dB | 4 |
| Jump, land | -19 dB | 4 |
| Footsteps | -24 dB | 4 |
| Ambience | -28 dB | 1 bed per stage |
| Music | -12 dB, dip of 3-4 dB around 2-4 kHz during strong hits | 1 |

- Every hit = 3 layers: click (peak within 2 ms, 2-5 kHz, survives small speakers), body (120-250 Hz, 80-150 ms), element tail (under 250 ms). 
- Body length should be no longer than the hit stop: 12 f = 200 ms.
- 4 variations per hit, pitch +/-4%. Consecutive combo hits rise 1 semitone, max +4.
- Battle music: 140-165 BPM. At 150 BPM one beat is 24 f; nice for menu and versus timings.
- Space ambience: station hum, comms chatter, crowd over radio. No real vacuum silence except the 2 f before a KO.

---

## 10. What this means for the pitch (name, world, 8 fighters) [INFERENCE]

1. **Every fighter: one line, one silhouette, one hue.** Pitch them as black silhouettes first. If two of the 8 can be confused at 64 px, redesign.
2. **Give every fighter a "lag part"** (cape, cable, hair, exhaust, tail, antenna, orbiting drone) so follow-through is built into the design and rigs cheaply.
3. **Big hands, big feet, big weapon heads, thin joints.** Contact poses live at the ends of limbs. Faces must be readable: no fully closed helmets without a visor that can show expression.
4. **Avoid left-right gear that breaks when mirrored**, or decide that the mirror is fine.
5. **Hit stop is a character trait.** Suggested move multipliers: bruisers 1.2-1.4, acrobats 0.7-0.85 with a heavy finisher, power users by element, gadget fighters 0.7 on projectiles and 1.3 at a sweet spot.
6. **Villains must not be "the dark ones".** On space stages that hides them. Make them villainous by shape (sharp, asymmetric, top-heavy) and acid or royal colours, with a light rim.
7. **Stage 1 should be bright**: sunlit side of a planet or a festival station, to prove effects survive a light background. Stage 2 may be dark.
8. **A world with an audience.** A broadcast or tournament setting gives a natural reason for crowd cheers, confetti KOs, an announcer and replay-style zooms. This supports the bright, heroic tone and Sakurai's "KO as celebration" better than a grim war.
9. **The name needs a short nickname** of 2-3 syllables that can be shouted, and a logo readable at 120 px. Whoever pitches must check for existing games; I did not.
10. **Budget attention.** Best return: contact poses, hit stop, hit marks, KO, sound. Least: background detail away from the centre.

---

## 11. Gaps

- The videos themselves were not watched. Exact wording, the real shake amplitudes and any on-screen numbers need the originals: 047, 062, 077, 103, 131, 032, 167.
- Settled [CORRECTED]: airborne shake direction (section 2.2), player-count and crouch corrections (section 2.4; crouch is x0.67 for both fighters).
- Special and Finish Zoom durations in frames: SmashWiki Special Zoom page or frame-stepped footage.
- KO blast timing, camera limits and shake sizes in Smash: none found; needs frame-stepped footage.
- No episode found on title screens, character select or thumbnails.
- [CORRECTED] All English titles in this file match the 261-episode index, https://github.com/flossbud/sakurai-game-design/blob/main/episodes/index.csv . The older note, for history: English titles come from the fork of the caption summary. Those I could match elsewhere: 010, 025, 044, 090 (episode lists), 016, 035, 056, 079, 103, 131, 179 (compilation index, YouTube), 036, 047, 077, 133. The others are probably official but unconfirmed.
