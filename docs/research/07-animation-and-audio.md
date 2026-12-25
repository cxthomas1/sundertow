# 07. Combat animation and audio: the two crafts that decide game feel

Companion to `02-sakurai-presentation.md`. File 03 section 11.3 owns the hit-stop formula, file 02 section 2.5 owns the shake spec. This file adds how to pose, rig and time the animation, and how to synthesise the sound. For sound levels and hit-sound recipes this file wins over 02 and 06. [CORRECTED: ownership stated, the numbers did not all agree]

## 0. How to read this file

| Mark | Meaning |
|---|---|
| [SOURCED: url] | I opened the page and read it |
| [SOURCED-X: url] | I only saw a search-engine excerpt or summary of the page, not the page itself. Good for facts, not for exact wording |
| [KNOWLEDGE] | From my own background knowledge, not checked |
| [INFERENCE] | My conclusion or a starting value for our game. Tune it |
| [TESTED] | I ran it in this environment and measured the result |

**Main source.** Almost every website was blocked for page reading here. GitHub was not. A public repo holds third-party study notes plus the official English subtitles (captured by OCR) of all 261 episodes of *Masahiro Sakurai on Creating Games*: https://github.com/flossbud/sakurai-game-design. Short form below: **[SAK nnn]** = `episodes/notes/nnn-*.md` in that repo, opened and read. I checked the key claims of 047, 077 and 167 against the transcripts too.

Cautions:
- They are paraphrases by a third party, not Nintendo text. The repo shows no open licence. It also contains a Claude Code plugin. I did not install it, and nothing from it should be copied into our repo.
- [CORRECTED] File 02 now uses the same episode numbers as this file.

---

## 1. The rules, most important first

1. **Frame 1 of every attack is already a big, different pose.** No blend from idle. [SAK 036, 049]
2. **The contact pose is the picture players remember,** because hit stop freezes it. Draw it first, exaggerate it, and put the first active frame on it. [SAK 062, 225]
3. **Contact at 1/4 to 1/3 of the total (1/5 for the fastest moves). Total normally under 60 frames.** [SAK 077, checked in transcript at 00:50 and 01:09]
4. **The recovery sells the power, not the strike.** Hold a clear follow-through that does not look like idle, and return on a different path from the swing. [SAK 077, 150]
5. **Default interpolation is off.** Poses snap. Ease only where chosen. [SAK 150] Guilty Gear Xrd does the same: every pose is a key frame, without interpolation. [SOURCED-X: https://game.watch.impress.co.jp/docs/news/20150307_691725.html] [CORRECTED: better source]
6. **Go one frame past the pose, then pull back.** [SAK 028]
7. **Never move one part alone, never rotate on one axis alone.** Shape, scale and drawing must change with the rotation, or it looks like a paper puppet. [SAK 251 for two axes; the rest INFERENCE]
8. **Keep the volume.** Squash one axis, widen the other. [SAK 121]
9. **Loudness follows importance to the player,** not physical size. KO first, walking last. [SAK 032]
10. **"Strong attack, light reverb."** Hit sounds reach full strength at once, tails are short, the main body ends inside the hit stop. [SAK 167, checked in transcript at 01:05, 01:23, 02:13, 02:35]
11. **If it only sounds good on big speakers, it is not finished.** Test on headphones, PC speakers and a cheap TV. [SAK 054]
12. **One theme, arranged many times,** at 130 to 170 BPM in battle. [SAK 025, 069]

---

# PART A. ANIMATION

## 2. Anatomy of an attack

### 2.1 What the teams say

| Team | Statement | Source |
|---|---|---|
| Smash | Four parts: standby, lead-in, attack, follow-through. An attack brief needs four values: standby pose, attack pose, first active frame, total frames until cancel | [SAK 036] |
| Smash (Brawl, GDC) | Same four states: standby, windup, attack, follow-through | [SOURCED-X: https://www.gamedeveloper.com/game-platforms/best-of-gdc-developing-i-super-smash-bros-brawl-i-] |
| Smash | Some moves have no lead-in at all (Zero Suit Samus's jab comes out 1 frame after input). Faster is not always better: wind-up gives impact | [SAK 049] |
| Smash | A kick converted from 2D felt slow at 8 frames. The release version is still 8 frames but feels snappier, and the lesson drawn is to reach key poses fast and spend little time between them. Ryu's uppercut holds the anticipation relatively long, then shows its three key poses for 1 frame each | [SAK 150] |
| Smash | First damage frame is an extreme pain pose, unlike idle. 3 heights x 3 strengths = 9 ground reactions, plus launch poses with a twisted body | [SAK 142] |
| Skullgirls (Cartwright) | A move = anticipation, smear, attack, return to idle. One frame of anticipation can be enough, or none if hair and cloth catch up afterwards. Hold the keys longer and the smears shorter instead of even holds. Leave **bigger** spacing around idle, do not ease into it. Do not be afraid to break limbs. A 21-frame fall lost six frames and gained snap | [SOURCED: https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/Mw0h9WmBlsw.txt] [CORRECTED: now read in full]. The older line "a frame of delay adds strength" is not in this talk. It comes from her slides, which cannot be opened here [SOURCED-X: https://media.gdcvault.com/gdcchina14/presentations/833784_MarielCartwright_PowerfulAndEffective_EN.pdf] |
| Skullgirls | One overshoot frame past the key, then a pull-back, gives power. It comes **before** the hit frame and can be merged with the smear. Meant for impacts, not for swings | [SOURCED: https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/Mw0h9WmBlsw.txt] |
| Skullgirls | About 1,300 (developer, 2011) to 1,439 (Guinness average) drawings per fighter | [SOURCED-X: https://www.guinnessworldrecords.com/world-records/105505-most-frames-of-animation-per-character-in-a-videogame] |
| Rivals 2 guide | Early start-up key that differs from idle. Hand-keyed active frames. **Two** keys in recovery, the second still clearly "unable to move", otherwise interpolation drifts to idle too early. Author at 60 fps | [SOURCED-X: https://rivals2.com/workshop/knowledge-base/character-creation/character-creation-styleguide/] |
| Rivals community guide | Hold the recovery pose as long as possible; its last frames must not look like idle | [SOURCED-X: https://www.rivalslib.com/workshop_guide/art/anticipation_action_recovery.html] |
| Rivals (Fornace) | Silhouette is the most important thing in fighting-game animation, and good silhouettes also make hit pauses work. Learned from James Goddard on Killer Instinct | [SOURCED-X: https://www.gamedeveloper.com/design/why-one-developer-says-fighting-game-devs-need-to-think-about-silhouettes] |
| Guilty Gear Xrd | Full smooth animation was tried and looked too 3D. No interpolation, every frame posed. About 500 bones per character on average [CORRECTED: confirmed, the speaker says it himself]. Heavy use of scale. Mesh deformed on every key to add imperfection. No physics simulation, because it did not look 2D. The camera stays smooth: stepped camera moves were tried and looked bad | [SOURCED: https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/yhGjCzxJV3E.txt] |
| Dead Cells (Vasseur) | Key frames first. Only when the move reads and is timed with as few frames as possible are in-betweens added next to the keys | [SOURCED-X, repost of his Game Developer article: https://www.jikguard.com/news/art-design-deep-dive-using-a-3d-pipeline-for-2d-animation-in-dead-cells] |
| Dead Cells (Bénard) | Feedback references are fighting games. A small hesitation, or an effect lasting about 0.2 s longer, makes a weapon feel heavier | [SOURCED-X: https://www.gamedeveloper.com/design/designing-each-of-the-50-weapons-in-i-dead-cells-i-to-feel-distinctive] |
| Cuphead | Animation at 24 drawings per second inside a 60 fps game | [SOURCED-X: https://gamedeveloper.com/design/the-unique-development-constraints-of-i-cuphead-i-s-painstakingly-hand-drawn-art] |
| Hollow Knight | I found **no** statement from Team Cherry about animation craft. Do not quote one | gap |

The common thread in most of these (Cuphead's full animation and Skullgirls' very high drawing count are the exceptions in quantity): few strong keys, very little between them inside an attack, and a readable recovery.

### 2.2 Pose counts and timing per weight class [INFERENCE, inside the sourced fractions]

File 02 section 3.3 gives the base recipe (light 22 f, tilt 32 f, smash 52 f). **[CORRECTED] The frame counts of real moves come from file 03 section 11.10** (jab 18, f-tilt 28, f-smash 48 for the all-rounder) and its scaling table. Use the table below for pose counts, fractions, overshoot and lag. Per class it changes like this:

| | Bruiser | All-round | Acrobat |
|---|---|---|---|
| Jab: start / active / total | 6 / 3 / 26 | 4 / 2 / 22 | 3 / 2 / 16 |
| Tilt: start / active / total | 11 / 3 / 38 | 8 / 3 / 32 | 6 / 3 / 26 |
| Smash: start / active / total | 20 / 4 / 60 | 15 / 4 / 52 | 11 / 3 / 42 |
| Contact as part of total (smash) | 33% | 29% | 26% |
| Key poses in the smash | 7: snap, sink, smear, contact, settle, hold, rise | 6 | 6: snap, smear, contact, rebound, hold pose, return |
| Wind-up | Snap, then sinks deeper for 6-10 f (weight gathers) | Snap, drift 2-4 px | Snap, no drift |
| Overshoot of body | 3-5% | 8% | 12-20% |
| Overshoot of weapon or fist | 15-25% | 12% | 10% |
| Settle | 8-12 f, one slow swing | 5-6 f | 2-4 f |
| Hips lead the hand by | 3 f | 2 f | 1 f |
| Drag parts lag by | 6-10 f | 4-6 f | 3-4 f |
| Return | Pushes itself up: one extra pose with a hand or the weapon on the ground | plain | A flourish: spin, hop, flick |

Weight is not slowness. It is **who moves first and who stops last**. Heavy: feet, hips, chest, arm, weapon; then the weapon pulls the body after it. Light: hand and foot arrive together, and only the cloth is late. [INFERENCE from drag and overlap principles]

### 2.3 Which frames get what interpolation [INFERENCE, supported by SAK 150, 194 and Xrd]

**[CORRECTED]** The fight uses the project's own pose files and evaluator, not AnimationPlayer (file 06 section 5). Read `INTERPOLATION_NEAREST` below as `"ease": "hold"` or `"snap"` in the pose file. AnimationPlayer stays for UI and cameras.

| Stretch | Method in Godot |
|---|---|
| idle to wind-up, wind-up to smear, smear to contact | `INTERPOLATION_NEAREST`, or `UPDATE_DISCRETE` for sprite and mesh swaps |
| Drift inside a hold | Linear, 2-4 px and 1-2 degrees in total. A fully frozen hold looks dead |
| Contact to settle | 2-4 explicit keys, not a curve |
| Return | One hand-made breakdown key off the straight path, then an ease |
| Cancel into another action | Blend of 2-3 f at most [SAK 194: quick and snappy] |
| Victim: impact to damage pose | Blend over about 4 f during hit stop [SAK 047, transcript 03:32] |
| Run, walk, idle | Smooth, but posed on twos: evaluate the rig every 2nd tick (30 Hz), move the body position at 60 Hz |

Rule for the whole game: **position, camera, hitboxes and effects run at 60 Hz. The drawn pose may hold for 2-3 frames.** That contrast is what looks hand-drawn. Holding the position too looks like lag.

Godot facts: interpolation types include NEAREST (0), LINEAR (1), CUBIC (2) and angle versions; update modes are CONTINUOUS, DISCRETE and CAPTURE. [SOURCED: https://raw.githubusercontent.com/godotengine/godot-docs/stable/classes/class_animation.rst] Set the animation `step` to 1/60, because the default is 1/30.

## 3. Key poses

### 3.1 Contact pose checklist [SAK 062, 106, 225 unless marked]
- [ ] Reads from the farthest camera distance, filled in flat black
- [ ] All four limbs visible in the silhouette
- [ ] Not symmetrical. Torso **twisted**, not only bent sideways
- [ ] The attack stays in the game plane and crosses the centre line, where the opponent stands
- [ ] For a blade: the hit starts when the blade has already swung out part of the way
- [ ] One line of action from the back foot to the fist, C or S shaped [KNOWLEDGE]
- [ ] Limb past straight, or up to 15% longer than the model sheet [SAK 236 for past straight; 15% INFERENCE]
- [ ] Head low and tilted, no right angles between head, neck and torso
- [ ] Face visible, both facing left and facing right [SAK 181]
- [ ] Looks warped when paused? Leave it if it reads in motion [SAK 028]
- [ ] Wind-up line of action is the **mirror** of the contact line of action, so the body reverses [KNOWLEDGE]

### 3.2 Idle
All states return to idle, and it carries most of the personality. [SOURCED-X: Rivals 2 style guide, link above] Finish ground and air idle first, then never change them. [SAK 036]

| | Bruiser | All-round | Acrobat |
|---|---|---|---|
| Loop | 96 f | 72 f | 48 f |
| Chest movement (part of body height) | 2.5%, slow rise and quick drop | 1.8% | 1.2%, plus a bounce on the toes |
| Overlap | hips 0, chest +6 f, shoulders +10 f, head +14 f, hands +18 f | +4 / +7 / +10 / +12 | +3 / +5 / +7 / +8 |
| Attitude | Weight on one leg, weapon rests on the floor or shoulder | Ready | Never both feet flat |

- One personality gesture after 6-8 s without input. It must cancel on frame 1.
- Blink every 3-5 s: 2 f closed. Eyes lead a head turn by 2 f, and the head then turns less. [SAK 251 for eyes; numbers INFERENCE]
- High damage (over 100%): the same idle with a second "tired" key set, slower and lower. [INFERENCE]

### 3.3 Landing, turning, starting, stopping [INFERENCE]

| Move | Frames | What must be there |
|---|---|---|
| Jump squat | 3 f (matches Ultimate's universal value [KNOWLEDGE]) | Full squash on frame 1, arms back |
| Take-off | 2 f stretch | Longest body shape of the jump, toes last |
| Apex | 4-6 f | Knees tucked, cloth floats up, face forward |
| Fall | hold | Limbs up and open, hair up |
| Soft landing | 3 f | Squash 0.86 high, 1.12 wide, feet planted at once, dust |
| Hard landing | 8-14 f | Squash 0.72, 1 f hold, slow push-up, hands or weapon touch the ground |
| Turn (standing) | 4 f | f1 head and eyes, f2 **front-facing torso drawing**, f3 hips and feet, f4 cloth arrives |
| Pivot from a run | 8 f | Slide pose leaning away from the motion, cloth overshoots forward, sparks or dust |
| Run stop | 6 f | Body stops, head and cloth continue |
| Ledge catch | 4 f | Arm stretch 1.15, body swings under with 1 overshoot |

A turn that only flips `scale.x` is the fastest way to look cheap. The front-facing drawing in the middle solves it.

## 4. Smears, squash and stretch

- A smear lasts **1 frame**, sometimes 2 for a very big weapon. It sits between wind-up and contact, never on the contact frame itself. [KNOWLEDGE, consistent with Cartwright's order]
- Four smear types to build [INFERENCE]: (1) stretched limb, a tapered bent shape 1.8-2.2x as long; (2) multiples, 2-3 copies of the fist at 100/60/30%; (3) arc shape, the weapon becomes a filled crescent in its lightest cel colour with an ink edge; (4) body smear for dashes, the whole figure stretched 1.4x along the motion.
- Draw smears with **ink and hard edges**, never with a motion blur filter. Blur looks like a mobile game effect and breaks the cel look.
- Weapon trails are separate from smears, and unique per weapon: strong edge on a tip sword, rough and wild on a heavy blade, no fade for a beam. For one-frame swings use a single flat image and let hit stop hold it. Punches and kicks get trails too. [SAK 179]

Limits [INFERENCE; the volume rule is SAK 121]:

| Case | Along the motion | Across |
|---|---|---|
| Rigid armour, weapon | 1.00, no squash | bend it instead, max 6 degrees |
| Torso, normal move | 0.90-1.12 | 1/sqrt(s) |
| Torso, smash, landing | 0.75-1.30 | 1/sqrt(s) |
| Limb on contact | up to 1.15 | 1/sqrt(s) |
| Limb on a smear frame | 1.8-2.2 | 1/s |
| Head | 0.94-1.08, and only as a drawing or mesh change | 1/s |
| Fist at contact, coming at the camera | 1.2-1.6 uniform. This is exaggeration, not squash [SAK 121 on Mario's fist] | same |

Width table: stretch 1.10 / 1.20 / 1.35 / 1.50 / 1.80 / 2.20 gives 0.95 / 0.91 / 0.86 / 0.82 / 0.75 / 0.67 with `1/sqrt(s)`, and 0.91 / 0.83 / 0.74 / 0.67 / 0.56 / 0.45 with `1/s`. Use `1/sqrt(s)` for round bodies, because they are 3D volumes, and `1/s` for flat shapes and smears. [TESTED arithmetic]

A squash that only flattens looks dull. The sides must **bulge** outward as a new shape. [SAK 121: Kirby's oval needed extra volume at the sides] So make "squashed" a mesh pose, not only `scale.y`.

## 5. Stop the paper-puppet look

Why cut-out rigs look cheap [INFERENCE, partly from the sources in 2.1 and Spine's tips]: parts only rotate; every part keeps its outline; joints are circles; everything moves on every frame at the same smooth speed; lighting never changes; hair is a stick.

What to build, in order of value for effort:

1. **Drawing swaps.** Per fighter: 6-8 head angles (3/4 front, profile, 3/4 back, up, down, front, pain, shout), 10-12 hands (relaxed, two fists, foreshortened fist, open palm front and side, point, grip x3, splayed), 4 torsos (3/4 front, profile twist, front, 3/4 back), 4 feet. Swap on the snap frames, where nobody can see the cut. File 02 says a few fixed hand shapes are enough. [SAK 210 agrees: several finger poses, swapped]
2. **Foreshortened parts.** A forearm and fist pointing at the camera is its own drawing, short and wide, with the fist 1.2-1.6x. Most contact poses need one.
3. **Mesh deformation with weights** for torso, thighs, upper arms, cloth. In Godot: `Polygon2D` + `Skeleton2D`, internal vertices added near the bend, weights painted, only the bones animated. [SOURCED: https://raw.githubusercontent.com/godotengine/godot-docs/stable/tutorials/animation/2d_skeletons.rst] Draw limbs **straight** in the rest pose, bend later. Prefer weights over per-vertex keys. Give outlines doubled vertices with equal weights so the line keeps its thickness. [SOURCED-X: http://en.esotericsoftware.com/spine-tips and http://en.esotericsoftware.com/spine-meshes]
4. **Corrective shapes at joints.** At more than 70 degrees of elbow or knee bend, blend in a pre-drawn bent shape that restores the volume.
5. **Redraw the ink line after deformation** at constant screen width (outline from the final silhouette), so scaling never makes thick and thin lines by accident. Planned thickness changes are fine: thicker under and behind, thinner towards the light.
6. **Shading follows the pose, not the texture.** The shadow shape must change when the torso twists: 2-3 shadow masks per torso and head drawing, or a normal map lit in the shader with a hard step.
7. **Depth order changes** between poses (far arm comes in front on a twist).
8. **Arcs.** Every hand, foot, weapon tip and head must travel on a curve. Debug tool: draw the last 12 positions of each tip as dots. An even spacing means it is wrong; dots should crowd at the wind-up and at the end, with one large gap at the strike.
9. **Two axes.** A head that only turns looks mechanical; add a dip or a tilt, offset by 1-2 f. The wrist takes the shoulder with it. [SAK 251]
10. **Grips are diagonal** across the fingers for anything swung with the forearm. A square grip looks like an action figure. [SAK 210]
11. **Break the rig.** Let bones translate and scale past the plan. [SOURCED-X: Spine tips; Cartwright; SAK 236]
12. **Mirroring.** Smash mirrors poses when a fighter faces the other way, so the face stays visible. It moves the weapon to the other hand and is hard for asymmetric sword fighters. [SAK 181] For us: mirroring is free in 2D. So design logos and gear that survive it, and put one-sided features only where a swap is harmless.

Vanillaware's 2D look (deformation plus frequent redraws) is often named as the goal, but I found only forum and reverse-engineering claims about how it is made. [SOURCED-X, weak: https://archive.vg-resource.com/post-677767.html]

### Budget per fighter [INFERENCE]
Smash uses 70 to 80 pages of posed reference images per average fighter. [SAK 014] For us: **about 110-130 hand-set key poses** (22 attacks x 4 keys, 9 damage + 6 launch and tumble, about 25 movement and defence poses). Plus about 26 swap drawings. Review the poses as one black-silhouette contact sheet before animating anything.

## 6. Secondary motion: hair, capes, tails, cables, thrusters

Conflict to know about: Xrd avoided simulation because it did not look 2D. So use both, by situation [INFERENCE]:

| Situation | Method |
|---|---|
| Attacks, damage, KO, victory | **Hand-set** drag poses on the key frames, spring influence 25% |
| Idle, walk, run, air, turn, land | Spring chain, influence 100%, output sampled every 2nd frame to match the body |
| Hit stop | Body frozen. Drag parts keep going at 25% speed for the attacker, 0% for the victim. This matches the attacker's slow creep [SAK 047] |

Spring per chain link, target = parent's world angle plus the rest offset, at fixed 60 Hz:

```
w = TAU * freq
vel += (w*w * (target - angle) - 2.0*zeta*w * vel) * dt     # velocity first (semi-implicit Euler)
angle += vel * dt                                           # stable up to about 19 Hz at 60 ticks
target for link n = angle of link n-1 as it was 1-2 frames ago   # gives the whip-like delay
wind term: target += -clamp(body_velocity.x * 0.0006, -0.9, 0.9)  # radians, tune
```

Measured response to a step [TESTED]:

| Part | freq Hz | zeta | Overshoot | Peak at | Settled (5%) |
|---|---|---|---|---|---|
| Antenna, thin wire | 4.5 | 0.18 | 57% | f6 | 32 f |
| Hair lock | 2.5 | 0.35 | 29% | f12 | 27 f |
| Coat tail, scarf | 2.2 | 0.45 | 18% | f14 | 21 f |
| Cape | 1.6 | 0.30 | 36% | f19 | 45 f |
| Heavy belly, shoulder mass | 3.5 | 0.40 | 23% | - | 17 f |
| Armour plate | 7 | 0.60 | 0% | - | 2 f |

Zero-G signature for our world: on stages or states with low gravity, change only `rest offset` (floating up) and halve `freq`. Same rig, clearly different feeling.

## 7. Damage, launch and victory

- Frame 1 of damage: extreme pain pose, held through the hit stop. The victim shakes more than the attacker. Only the picture shakes, never the hitbox. The shake starts large and dies out. On the ground side to side; in the air in all directions, up and down included. [SAK 047, 142; transcript 047 at 01:33] [CORRECTED: was "up and down" only]
- Launch: twisted body so arms and legs separate; tumble uses 8 drawings, not a rotating sprite, for strong launches. [first part SAK 142; second INFERENCE]
- Face on damage: push it past "finished". Whites visible above and below the iris; upper and lower teeth offset. [SAK 166]
- Check that the damage pose does not move the root backward, or multi-hits will miss. [SAK 142]

## 8. Review gates for every move
- [ ] Contact sheet: all key poses in black, at gameplay size (180 px tall at 1080p, and once at 64 px) [CORRECTED: was 110-140 px; one scale, file 03 section 11.1]
- [ ] First active frame at 20-35% of total; total 60 f or less
- [ ] Frame 0 and frame 1 are clearly different at 25% size
- [ ] The recovery hold cannot be mistaken for idle
- [ ] Wind-up of any two moves of one fighter differ by silhouette
- [ ] Tip-spacing plot shows one big gap, not even steps
- [ ] At least one drawing swap, one scale change and one depth change in each smash
- [ ] Played at 60 fps in the real camera. Slow motion only to find faults

---

# PART B. AUDIO

## 9. Priorities and mix

Order in Smash, loudest first [SAK 032]: KO; hits given and taken, and perfect shields; explosions; specials and voices; dodges, blocks, ledge grabs; whiffs and dashes; landings, then jumps; walking. Ambience lies under all of it, but never dead silence. [SAK 204]

Overwatch solved the same problem by giving every opponent an "importance" value that raises or lowers their sounds. [SOURCED-X: https://www.pcgamer.com/how-overwatch-uses-sound-to-pinpoint-threats-you-cant-see] For four players on one screen, a fixed priority table plus voice limits is enough. [INFERENCE]

### 9.1 Targets [INFERENCE unless marked]

| Item | Target |
|---|---|
| Official console guideline (Sony ASWG-R001) | -24 LUFS +/-2 home, -18 LUFS +/-2 portable, peak -1 dBTP [SOURCED-X: https://doc.flux.audio/mira/Metering_Loudness.html] |
| **Our whole match, integrated over 5 min** | **-18 LUFS +/-2**, true peak max **-1 dBTP** |
| Music files as rendered | -16 LUFS integrated, -1 dBTP. All tracks equal, so tracks can be swapped freely |
| Music bus in battle | -5 dB, so music sits at about -21 LUFS |
| KO | -8.5 LUFS max momentary |
| Finisher / smash / tilt / jab | -10 / -12 / -17 / -21 LUFS max momentary (short sounds read low on a 400 ms meter, so also judge by ear) |
| Whoosh | 12-15 LU under the hit it leads to |
| UI confirm / move / back | peak -15 / -24 / -18 dBFS |
| Ambience | -38 to -42 LUFS |

[TESTED] Finisher, smash, tilt, jab and KO over music at these levels sum to +1.8 dBTP before limiting, so a master limiter is needed but works only a little. Busy excerpt: -14.9 LUFS over 6 s.

### 9.2 Godot buses [facts SOURCED from the Godot docs on GitHub, layout INFERENCE]

```
Master  <- limiter, ceiling -1 dB
  Music  <- compressor, sidechain = Hits: threshold -12, ratio 2, attack_us 2000, release_ms 220  (dips: jab 3, tilt 3.6, smash 4.6, finisher 5 dB, calculated)
         <- low-pass filter, normally open, for KO and pause
  Hits   (impacts, KO)
  Moves  (whooshes, specials, movement)
  Voice
  UI
  Amb
```

- The compressor's `sidechain` property takes the name of another bus. Attack range is 20 to 2000 **microseconds**, release 20 to 2000 ms. [SOURCED: https://raw.githubusercontent.com/godotengine/godot-docs/stable/classes/class_audioeffectcompressor.rst]
- Buses only send to the left. A silent bus switches off after a few seconds. [SOURCED: https://raw.githubusercontent.com/godotengine/godot-docs/stable/tutorials/audio/audio_buses.rst]
- The player's volume slider must sit on a different bus from the ducking. [SOURCED-X: search summary of ducking guides]
- `AudioStreamRandomizer`: default mode is random without repeats; `random_pitch_semitones` and `random_volume_offset_db` are built in. [SOURCED: https://raw.githubusercontent.com/godotengine/godot-docs/stable/classes/class_audiostreamrandomizer.rst] Use 4 takes per hit, 0.6 semitones, 1 dB.
- WAV imports default to QOA compression. Set hits and UI to **PCM**, because the first 2 ms are the sound. Do not use "normalize", because it destroys our level ladder. [default SOURCED: https://raw.githubusercontent.com/godotengine/godot-docs/stable/tutorials/assets_pipeline/importing_audio_samples.rst; advice INFERENCE]
- Files must start on sample 1: no leading silence. Trigger on the same tick as the hit stop.
- The docs suggest adding reverb on buses instead of in the files. For hits we bake a small, quiet room into the file (decay time 0.5 s, but 27-34 dB under the dry hit) and add none on the bus, so hits stay tight. [INFERENCE]

### 9.3 Hit stop and sound
- The screen freezes, the sound keeps playing, and the main part should be over before motion resumes. [SAK 167]
- Check: time to -10 dB must be less than the hit stop. With the formula in file 03 section 11.3 and our test sounds [TESTED sounds, freeze recomputed] [CORRECTED: was 1 frame shorter per row]:

| Hit | Damage | Hit stop | Sound at -10 dB | OK |
|---|---|---|---|---|
| Jab | 3% | 7 f = 117 ms | 59 ms | yes |
| Tilt | 8% | 11 f = 183 ms | 100 ms | yes |
| Smash | 15% | 15 f = 250 ms | 180 ms | yes |
| Finisher | 20% | 19 f = 317 ms | 215 ms | yes |
| Projectile, 5% (x0.7) | 5% | 6 f = 100 ms | about the jab sound, 59 ms | yes |

- Launch sound starts when the freeze **ends**, not on contact. The two events must be separate: *crack*, (freeze), *whoosh*. [INFERENCE]
- Looping weapon sounds (beam, engine) pause or drop 12 dB during the freeze. [INFERENCE]
- Rapid multi-hits: cut to 60-80 ms so each one is heard. [principle SAK 167, number INFERENCE]
- Cinematic finish: music through a low-pass falling from 20 kHz to 500 Hz in 80 ms and -8 dB, then the launch, then open again over 300 ms on the next bar line. [INFERENCE]

## 10. Impact design

Fighting-game hits should be exaggerated; real punches sound like slaps. [SAK 089]

Guides agree on the layers, and roughly on the numbers: crack 2-6 kHz, body 60-200 Hz for 80-250 ms, transient high-passed so layers do not fight. Windows: 0-30 ms transient, 30-150 ms body, then tail. These are blogs, not a standard. [SOURCED-X: https://soundi.si/en/guide/sfx-design-tips.html and https://violetrecording.com/how-to-design-weapon-sounds/]

### 10.1 Our five layers, all driven by one value `p` (0 = jab, 1 = finisher) [INFERENCE, TESTED]

| Layer | Synthesis | p = 0 | p = 1 |
|---|---|---|---|
| 1 Crack | White noise, high-pass 1.8 kHz, +6 dB at 3.5 kHz | decay 3 ms, -5 dB | 7 ms, -2 dB |
| 2 Body | Sine with falling pitch, tanh drive | 340 to 130 Hz in 10 ms, decay 30 ms, drive 6 dB | 300 to 62 Hz in 22 ms, decay 85 ms, drive 16 dB |
| 3 Crunch | Pink noise, low-pass falling | 6.8 to 1.8 kHz, decay 15 ms, -6 dB | 9.6 to 1.1 kHz, decay 60 ms, 0 dB |
| 4 Sci-fi sweetener | FM bell, ratio 1.414 | 1450 Hz, 20 ms, -20 dB | 620 Hz, 90 ms, -13 dB |
| 5 Sub | Sine 82 to 42 Hz | off | decay 100 ms, -16 dB |
| Glue | Low shelf at 160 Hz, tanh drive, short room | 0 dB, 3 dB, -34 dB | -5 dB, 9 dB, -27 dB |

`p` = clamp(launch speed / speed that kills at the edge, 0, 1). So the sound tells you how dangerous the hit was. Quantise to 4 levels x 4 takes = 16 files per element.

**What I learned by testing.** My first version followed the usual advice (big sub, long body). It measured badly: finisher and smash peaked 80-160 ms late, and removing everything under 180 Hz (a TV speaker) cost up to 7 LU. The fix was not more bass but more saturation on the body and more mid crunch. Now -6 dB of the peak is reached within 1 ms, and the TV loss is 1.9 LU for the finisher.

### 10.2 Elements: change layers 3 and 4 only [INFERENCE]

| Element | Crunch | Sweetener |
|---|---|---|
| Kinetic, fist | as above | Low knock, modes at 185 and 331 Hz |
| Blade | Noise band 4-9 kHz with a fast up-sweep, body -8 dB | Metal modes at 1 : 2.76 : 5.40 : 8.93 of 900 Hz, 180 ms (free-bar ratios [KNOWLEDGE]) |
| Ion, electric | Noise gated by a 90-140 Hz square, random gaps | Saw pair with ring modulation, 5 random pitch jumps in 80 ms |
| Plasma | Brown noise with slow flutter, 200 ms | FM with falling index 6 to 0 |
| Gravity | Crack -6 dB, low and round. A 150 ms reversed-noise suck starts 40 ms **after** the hit, never before it | Down-glide 400 to 60 Hz, 250 ms |
| Cryo | Short noise grains, 8 in 60 ms | High FM bells, ratio 3.5, spread pitch |

Special cases: **sweet spot** = +1 level and a bright fifth on top. **Perfect shield** = no body, two FM bells a fifth apart, 250 ms, -3 dB, the clearest sound in the game after KO. **Shield hit** = body only, low-pass at 1.2 kHz.

### 10.3 Movement and air

| Sound | Recipe |
|---|---|
| Swing whoosh | Noise through a band-pass that rises with the arc: centre 1.6 kHz (light) or 480 Hz (heavy), up to 2.4-3.6x at the peak; peak at 62% of the length; 120-380 ms. Align the peak with the smear frame |
| Launch | Starts loud within 8 ms, then falls: three detuned saws 700-1500 Hz to 140 Hz plus air noise 6 kHz to 900 Hz, 350-900 ms. Rises again with the danger line near the ring edge |
| Jump / land | Jump quieter than landing [SAK 032]. Land = 80-140 Hz knock + 20 ms noise + sole material. Unique steps for every fighter [SAK 032] |
| Dash | Whoosh, short, + thruster puff (noise at 300-900 Hz, 90 ms) |

### 10.4 KO blast
Sequence (fits file 02 section 6): 2 f of near silence (duck all to -20 dB), then at the edge: finisher hit +3 dB; at +30 ms a saturated noise blast falling from 7.2 kHz to 220 Hz, 380 ms decay; plus a **bright major chord** of FM bells (root, fifth, octave, third, fifth); room of 1.3 s at -26 dB. Total 2.0 s, -20 dB after 0.5 s, so the match goes on. The chord makes a KO a celebration rather than a disaster, which is the tone we want. Tune the chord to the key of the current music track (render 12 versions or pitch-shift). [INFERENCE, TESTED]

## 11. Announcer, voices, UI

**Announcer.** We cannot record actors, and synthetic speech from code will sound cheap. Options [INFERENCE]:

| Option | Verdict |
|---|---|
| Formant-synthesised speech saying words | No. The uncanny result destroys the premium feel |
| **"Arena signal" language:** short musical phrases for 3-2-1-GO, KO, last stock, match end, each always with large kinetic type | **Yes, the default.** Cheap, unique, needs no translation |
| **Crowd over radio:** noise shaped by vowel filters (formants near 700 / 1100 / 2500 Hz [KNOWLEDGE]), 40-60 voices with random pitch and start | **Yes.** Swells with damage, danger and KO. Gives the world an audience |
| Vocoded or robotic station voice for single words | Maybe, as a character with a deliberately synthetic voice. Prototype before promising |
| Each fighter's name as a 1.2 s **sound logo** (their leitmotif's first notes on their instrument) | **Yes.** Used on select, victory and ultimate |

Street Fighter 6 shows that fans value live commentary, but it relied on real commentators. [SOURCED-X: https://www.theouterhaven.net/street-fighter-6-to-feature-real-time-commentary-during-matches/]

**Fighter voices.** Smash keeps battle lines short and rare, and checks that voices do not mask each other. [SAK 107] For us: non-speech efforts made from a pulse source through 3 formant filters, one distinct "throat" per fighter (robot, beast, helmet radio, choir). Prefer fighters whose nature **justifies** a synthetic voice. That is a real design argument for the roster.

**UI.** One small instrument for all UI: a clean FM tone, tuned to the menu music (D major). Move = 1 note, 12 ms decay, -24 dB. Confirm = root, fifth, octave, 55 ms apart. Back = two notes falling a fourth. Error = the same note twice, muted, never a buzzer. Fighter confirm = a real impact at p = 0.6 plus their sound logo. Rate-limit "move" to one per 40 ms.

## 12. Music: bright heroic sci-fi

### 12.1 What is sourced
- Battle music averages 130-170 BPM, a few tracks near 200; tempo follows the speed of the game, not the genre. [SAK 025]
- Arrangement rules in Smash: an intro that leaves room for "3, 2, 1, GO", large dynamic shifts, a climax near the end, a length that fits a match of 2 to 2.5 minutes with little looping. The melody must stay hummable and unchanged. [SAK 127]
- One main theme, arranged throughout. Too many songs means none is remembered. [SAK 069]
- Many Ultimate tracks reuse the melody of "Lifelight" (menu, Battlefield, Final Destination and others). [SOURCED-X: https://ssbwiki.com/Lifelight]
- Rising fifths and fourths, brass and triplet pick-ups are the usual markers of heroism in Williams' Star Wars and Superman themes. [SOURCED-X: https://filmmusicnotes.com/?p=1818, https://filmmusicnotes.com/?p=2326, https://www.classicfm.com/discover-music/periods-genres/film-tv/john-williams-secret-music-trick/]
- Do not aim at a reference so closely that it becomes a cheap copy. State the quality wanted and the famous feature that must **not** be used. [SAK 222]

### 12.2 Tempo that locks to the engine [TESTED arithmetic]

| BPM | Samples per beat (48 kHz) | Frames per beat (60 fps) | Use |
|---|---|---|---|
| 120 | 24000 | 30 | Title, menus, results |
| 144 | 20000 | 25 | Main battle theme |
| 150 | 19200 | **24** | Fast battle, versus screen. Menu animation can lock to the beat (12 / 24 f) |
| 160 | 18000 | 22.5 | Acrobat stage, last-stock version |

Only choose tempos with a whole number of samples per beat (also 125, 128). Then every bar and loop point is exact.

### 12.3 Harmony and melody [INFERENCE and KNOWLEDGE]
- Home key **D major** (brass and saws sit well; the UI uses the same). Colour note: raised 4th (Lydian, G#) = wonder of space. Lift chord: C major (flat VII) = adventure.
- Progressions: `D | A/C# | C | G` (heroic walk down) ; `D | E/D | G/D | D` (Lydian lift) ; bridge `Bm | G | Em | A` ; final lift: whole-tone modulation D to E.
- Villains: the **same** motif in D Phrygian or with a flat 5, half speed, low brass, still proud and catchy. Bright tone means villains are fun.
- Motif: at most 6-8 notes, one leap of a fourth or fifth, then steps, one unusual note (the G#). Draft shape, degrees: `5, 1 2 | #4 - 5 | 3 2 5`. Avoid the opening 1-5 followed by a 4-3-2 triplet: that is Star Wars.
- Density rule: the melody lives at 500 Hz to 2 kHz and hits crack at 2-6 kHz. Keep hats and bright saws 3 dB lower than feels right, so hits always win.

### 12.4 Palette
Three groups, always all three: **human** (brass, choir-like pads, timpani, snare), **machine** (supersaw, FM bass, arpeggio, gated noise), **world** (one odd source per stage: glass bells, radio blips, solar wind noise).
Per fighter: one lead instrument + one rhythm cell. Bruiser: low brass, half-time. Acrobat: plucked FM and 16ths. Power user: choir pad and wide saw. Gadget expert: broken-up arpeggio, percussion from tools.

### 12.5 Form of a battle track at 150 BPM

| Part | Bars | Time | Content |
|---|---|---|---|
| Intro | 4 | 0:00 | Rising, no melody. "3-2-1-GO" lands on bar 3-4; downbeat of A on GO + 1 beat |
| A | 16 | 0:06 | Main theme, brass |
| A' | 16 | 0:32 | Theme with counter-line and full drums |
| B | 16 | 0:58 | Contrast, minor side, lead synth |
| Break | 8 | 1:23 | Drums out, pads and arpeggio. Big dynamic drop |
| Build | 8 | 1:36 | Snare, rising filter |
| C | 16 | 1:49 | Climax, theme a whole tone higher, choir |
| Turn | 8 | 2:14 | Back to the home key |
| Loop | 88 bars = 140.8 s | 2:27 | Jump to A |

Vertical layers with `AudioStreamSynchronized` (up to 32 streams in step, volume per stream [SOURCED: https://raw.githubusercontent.com/godotengine/godot-docs/stable/classes/class_audiostreamsynchronized.rst]): base, melody, **danger layer** (someone over 100% or last stock). Fade by one bar. Track changes (results, sudden death) with `AudioStreamInteractive` on `NEXT_BAR`. [SOURCED: https://raw.githubusercontent.com/godotengine/godot-docs/stable/classes/class_audiostreaminteractive.rst] Set `bpm`, `bar_beats` and `beat_count` on the Ogg import; `loop_offset` is in seconds. [SOURCED: https://raw.githubusercontent.com/godotengine/godot-docs/stable/classes/class_audiostreamoggvorbis.rst]

### 12.6 Seamless loops
- Pure loop (menus): render the loop plus its reverb tail, then add the tail onto the start. Measured step at the seam 0.005, against a normal step of 0.010 per sample: inaudible. The mastering chain must run over **two** copies and keep the second, so the limiter's state also matches. [TESTED]
- Intro + loop in one file: render `intro + body + first 2 bars of the body again`, and set `loop_offset = intro + 2 bars`. After 2 bars all tails are dead, so end of file and loop point are the same audio. No doubled file size. [INFERENCE, logic checked, not played in Godot]

### 12.7 Track list for the project [INFERENCE]
Main theme (title), menu version (120), select loop (stems per fighter fade in), versus sting (8 beats), battle 1 (144), battle 2 (150), last-stock layer, results (heroic, 8 bars + loop), 8 sound logos, KO chord set. All from one motif.

## 13. Synthesis in Python with numpy

Environment check [TESTED]: Python 3.13, numpy 2.5, ffmpeg 6.1 with `libvorbis`, `ebur128`, `loudnorm`, and gcc are present. **No scipy, no numba, no soundfile.** Everything below runs with numpy alone.

| Topic | Rule | Measured |
|---|---|---|
| Rate | 48 kHz, float64 inside, 16-bit with TPDF dither out | |
| Static EQ | RBJ biquad formulas [SOURCED: https://raw.githubusercontent.com/shepazu/Audio-EQ-Cookbook/master/Audio-EQ-Cookbook.txt] evaluated as a frequency response and applied by FFT. Exact and fast, no sample loop | 2.6 ms per filter on 1 s of sound |
| FFT size | **Always pad to a power of two.** | One FFT of 1.25 M samples: 440 ms unpadded, 83 ms padded to 2.1 M. The 8-bar render fell from 17 s to 8 s |
| Moving filters | State-variable filter in a loop | Python 83 ms for 5 s; the same loop in a 6-line C file through ctypes 2.9 ms (29x), equal to 3e-16 |
| Oscillators | polyBLEP saw, or additive | alias energy at 2.1 kHz: naive -12.8 dB, polyBLEP -28.5 dB. For high leads use additive or 2x oversampling |
| Saturation | tanh at 4x oversampling | alias at 18 dB drive: -21 dB without, **-94 dB** with |
| Noise colour | Shape white noise in the FFT: -3 dB/oct pink, -6 brown | |
| FM | Ratio 1 or 2 = brass, bass; 1.414 or 3.5 = metal, sci-fi; index falls with an envelope of 30-120 ms | |
| Reverb | Convolution with made-up impulse responses: 4 early taps (7-29 ms), then noise in 3 bands, high band dying 3x faster, different noise left and right. Hits RT 0.5 s, music 1.6 s, KO 1.3 s | |
| Reverb alternative | Freeverb delays at 44.1 kHz: combs 1116 1188 1277 1356 1422 1491 1557 1617, all-passes 556 441 341 225, right side +23 [SOURCED: https://raw.githubusercontent.com/sinshu/freeverb/main/Components/tuning.h]. Convolution sounds better offline and is easier | |
| Sidechain in the render | Kick times are known, so draw the gain curve directly: -4 dB, 70 ms recovery on bass and pads | |
| Multi-band | Low-pass and high-pass twice, mid = rest, so the sum is exact. Saturate mid by 3 dB, high +1.5 dB | |
| Limiter | 3 ms look-ahead, running minimum, 80 ms release, box smoothing, ceiling -1.3 so true peak stays under -1 | |
| Loudness | BS.1770 K-weighting, 400 ms blocks, 75% overlap, gates -70 LUFS and -10 LU [SOURCED: https://raw.githubusercontent.com/csteinmetz1/pyloudnorm/master/pyloudnorm/meter.py] | Mine agrees with ffmpeg `ebur128`: -14.2, -14.6, -16.0 on three files |
| Speed | One impact 40-60 ms, KO 0.3 s, 13 s of music 8 s | |

Making synthetic sound expensive [INFERENCE]:
1. Nothing static: every held note gets drift (3-6 cents), vibrato that starts late (0.25 s), a filter that follows the envelope.
2. Never one oscillator: 3 voices for brass, 5-7 for pads, panned.
3. Humanise: +/-6 ms timing, +/-10% velocity on everything except kick and downbeats.
4. Brass = saw + low-pass opening with loudness (cut-off about 250 Hz + 5x the note frequency at full level) + 20 ms attack + small pitch scoop of -30 cents.
5. Same room for all music groups at different amounts; that glues them.
6. Every layer ends in a fade. In my first test two layers were cut off hard at the end of their buffer. The level meters did not show it, only the spectrogram did.

### 13.1 Automatic gate for every sound file [TESTED on our set]

| Check | Limit |
|---|---|
| Time to reach -6 dB of the peak, impacts | 5 ms or less |
| Time to -10 dB | less than that hit's hit stop |
| Loss of max momentary loudness with a 24 dB/oct high-pass at 180 Hz (TV speaker) | 4.5 LU or less |
| True peak | -1 dBTP or less |
| Spread between the 4 takes | 1 LU or less (measured 0.5) |
| Leading silence | 0 samples |
| Spectrogram | look at it: `ffmpeg -i x.wav -lavfi showspectrumpic=scale=log:fscale=log out.png`. No vertical edge at the end |

I cannot listen to audio. These gates catch technical faults, not bad taste. **A person must judge the first set of impacts and the main theme by ear.** Plan that as an approval point in Stage 2.

---

## 14. What this means for the pitch

1. **Give every fighter one drag part and one swap-heavy part** (hands, mask, weapon head). It hides that the body is a rig.
2. **Prefer designs that justify stylised voices:** robot, beast, helmet radio, choir-like alien. Avoid two or more fighters who need natural human speech.
3. **Armour in rigid plates over soft joints** animates well in code: plates do not deform, joints and cloth do. All-metal or all-skin bodies are harder.
4. **Mirror-safe design:** no text, no one-sided logo, no feature that matters only on the left.
5. **Each fighter = one instrument + one rhythm cell + one element.** Put it in the pitch line for each fighter.
6. **World with an audience** (tournament, broadcast, festival) justifies radio crowds, signal phrases and celebratory KOs. This solves the missing announcer. File 02 reached the same conclusion.
7. **The name should become a sound:** 2-3 syllables that match the first notes of the main motif.
8. **Heavies need tools that touch the ground** (hammer, anchor, big fists) so recovery poses show weight. Acrobats need long limbs or tails so arcs are visible.
9. **Faces visible or a mask with real expression** (light-eyes, brow plates), otherwise the pain pose loses half its force.

## 15. Gaps

| Not verified | What would settle it |
|---|---|
| [CORRECTED: Cartwright's and the Xrd talk have since been read as transcripts.] Exact wording of Fornace's silhouette article, the Rivals 2 guide and the Dead Cells articles. I saw excerpts only | Allow `media.gdcvault.com`, `www.ggxrd.com`, `fornace.medium.com`, `rivals2.com`, `80.lv`, `gamedeveloper.com` in the environment's network settings, or paste the text |
| Team Cherry on animation: nothing found | An interview with Ari Gibson about animation |
| How Smash, Street Fighter 6 or Rivals build their hit sounds in layers: no developer source found | CEDEC or GDC audio talks |
| Current text of Sony ASWG-R001; Nintendo's own loudness rule | The Sony PDF; Nintendo's developer portal (needs an account) |
| Aerial shake direction | **Settled**: all directions (title card and narration in transcript 047) [CORRECTED] |
| Whether the sounds are **good**, not only correct | A person listening |
| The intro + loop trick and the sidechain settings inside Godot | A 5-minute test project |
| All [INFERENCE] frame values | Playtests |

## 16. Sources

Opened and read: https://github.com/flossbud/sakurai-game-design (notes 014, 019, 025, 028, 032, 036, 047, 049, 054, 056, 061, 062, 069, 077, 089, 091, 106, 107, 121, 127, 142, 150, 166, 167, 179, 181, 185, 194, 204, 210, 222, 225, 236, 251, 257; transcripts 047, 077, 167), the Godot docs pages, pyloudnorm, Freeverb tuning and the RBJ cookbook linked above.
Seen as search excerpts only: every link marked [SOURCED-X].

---

## Appendix. Tested reference code (numpy only)

Copied from the files I ran. Starting point for `tools/audio/`. `music.py` is a technical test of voices, side-chain, loop folding and mastering. Its melody is a placeholder and must not become the theme.

### synth.py

```python
import numpy as np, wave
SR = 48000
rng = np.random.default_rng(7)
def db(x): return 10.0**(x/20.0)
def t_(d): return np.arange(int(d*SR))/SR

# ---------- filters (static: RBJ biquad applied in the FFT domain, no loop) ----------
def rbj(kind, f0, Q=0.7071, gain=0.0):
    w=2*np.pi*f0/SR; c,s=np.cos(w),np.sin(w); al=s/(2*Q); A=10**(gain/40)
    if kind=='lp': b=[(1-c)/2,1-c,(1-c)/2]; a=[1+al,-2*c,1-al]
    elif kind=='hp': b=[(1+c)/2,-(1+c),(1+c)/2]; a=[1+al,-2*c,1-al]
    elif kind=='bp': b=[al,0,-al]; a=[1+al,-2*c,1-al]
    elif kind=='pk': b=[1+al*A,-2*c,1-al*A]; a=[1+al/A,-2*c,1-al/A]
    elif kind=='ls':
        q=2*np.sqrt(A)*al
        b=[A*((A+1)-(A-1)*c+q),2*A*((A-1)-(A+1)*c),A*((A+1)-(A-1)*c-q)]
        a=[(A+1)+(A-1)*c+q,-2*((A-1)+(A+1)*c),(A+1)+(A-1)*c-q]
    elif kind=='hs':
        q=2*np.sqrt(A)*al
        b=[A*((A+1)+(A-1)*c+q),-2*A*((A-1)+(A+1)*c),A*((A+1)+(A-1)*c-q)]
        a=[(A+1)-(A-1)*c+q,2*((A-1)-(A+1)*c),(A+1)-(A-1)*c-q]
    return np.array(b)/a[0], np.array(a)/a[0]
def filt(x, *specs, tail=0.25):
    """filt(x, ('hp',80), ('pk',3000,1.2,4)) - exact causal IIR response via FFT"""
    n=len(x); N=1<<int(np.ceil(np.log2(n+int(tail*SR))))
    z=np.exp(-2j*np.pi*np.arange(N//2+1)/N); H=1.0
    for s in specs:
        b,a=rbj(*s); H=H*(b[0]+b[1]*z+b[2]*z*z)/(a[0]+a[1]*z+a[2]*z*z)
    return np.fft.irfft(np.fft.rfft(x,N,axis=0)*(H if x.ndim==1 else H[:,None]),N,axis=0)[:n]
def svf(x, fc, Q=0.8, mode='lp'):
    """time-varying TPT state-variable filter, fc may be an array. Plain Python loop."""
    fc=np.broadcast_to(fc,x.shape); g=np.tan(np.pi*np.minimum(fc,SR*0.45)/SR); k=1/Q
    a1=1/(1+g*(g+k)); a2=g*a1; a3=g*a2; s1=s2=0.0
    out=[0.0]*len(x); X=x.tolist(); A1=a1.tolist();A2=a2.tolist();A3=a3.tolist()
    m={'lp':0,'bp':1,'hp':2}[mode]
    for i in range(len(X)):
        v3=X[i]-s2; v1=A1[i]*s1+A2[i]*v3; v2=s2+A2[i]*s1+A3[i]*v3
        s1=2*v1-s1; s2=2*v2-s2
        out[i]= v2 if m==0 else v1 if m==1 else X[i]-k*v1-v2
    return np.array(out)

# ---------- sources ----------
def noise(d, color=0.0):
    """color = spectral slope in dB/oct: 0 white, -3 pink, -6 brown"""
    n=int(d*SR); S=np.fft.rfft(rng.standard_normal(n)); f=np.fft.rfftfreq(n,1/SR); f[0]=f[1]
    y=np.fft.irfft(S*(f/1000.0)**(color/6.0206),n); return y/np.sqrt(np.mean(y**2))*0.25
def sweep(f): return np.sin(2*np.pi*np.cumsum(f)/SR)
def env(d, a, dec):
    """linear attack, exponential decay, and a cosine fade over the last 25 % so no layer is ever cut off"""
    t=t_(d); e=np.minimum(t/max(a,1e-5),1.0)*np.exp(-np.maximum(t-a,0)/dec)
    return e*np.where(t>.75*d,.5+.5*np.cos(np.pi*(t-.75*d)/(.25*d)),1.0)
def fm(d, fc, ratio, idx, idx_dec): 
    t=t_(d); return np.sin(2*np.pi*fc*t+idx*np.exp(-t/idx_dec)*np.sin(2*np.pi*fc*ratio*t))
def modes(d, freqs, decs, amps):
    t=t_(d); return sum(a*np.exp(-t/dd)*np.sin(2*np.pi*f*t+rng.uniform(0,6.28)) for f,dd,a in zip(freqs,decs,amps))
def saw(f, n, phase=0.0):
    """polyBLEP saw, f scalar or array"""
    f=np.broadcast_to(f,(n,)); dt=f/SR; p=(phase+np.cumsum(dt))%1.0; y=2*p-1
    m=p<dt; q=p[m]/dt[m]; y[m]-=2*q-q*q-1
    m=p>1-dt; q=(p[m]-1)/dt[m]; y[m]-=q*q+2*q+1
    return y
def supersaw(f, d, voices=7, cents=14):
    n=int(d*SR); L=np.zeros(n);R=np.zeros(n)
    for i,u in enumerate(np.linspace(-1,1,voices)):
        s=saw(f*2**(u*cents/1200),n,rng.uniform()); th=(u+1)*np.pi/4
        L+=np.cos(th)*s; R+=np.sin(th)*s
    return np.stack([L,R],1)/np.sqrt(voices)

# ---------- shaping ----------
def up2(n): return 1<<int(np.ceil(np.log2(n)))      # always FFT power-of-two lengths (numpy was ~5x slower on an awkward size)
def upsample(x, os):
    N=up2(len(x)+2048); X=np.fft.rfft(x,N,axis=0); P=np.zeros((N*os//2+1,)+x.shape[1:],complex); P[:len(X)]=X
    return np.fft.irfft(P,N*os,axis=0)*os
def sat(x, drive_db=6, bias=0.0, os=4):
    """tanh saturation, oversampled so it does not alias; normalised so full scale stays full scale"""
    g=db(drive_db); y=np.tanh(g*upsample(x,os)+bias)-np.tanh(bias); N=len(y)//os
    Y=np.fft.rfft(y,axis=0)[:N//2+1]/os; return np.fft.irfft(Y,N,axis=0)[:len(x)]/np.tanh(g)
def make_ir(d=0.6, rt_lo=0.5, rt_hi=0.18, pre=0.008, er=((.007,.5),(.013,.4),(.019,.33),(.029,.25))):
    n=int(d*SR); t=t_(d); out=[]
    for ch in range(2):
        y=np.zeros(n)
        for lo,hi,rt in ((80,400,rt_lo),(400,2500,(rt_lo+rt_hi)/2),(2500,11000,rt_hi)):
            y+=filt(noise(d),('hp',lo),('lp',hi))*10**(-3*t/rt)
        p=int(pre*SR); y=np.concatenate([np.zeros(p),y])[:n]
        for k,(dt,g) in enumerate(er): y[int((dt+0.0011*ch*(k+1))*SR)]+=g
        out.append(y)
    ir=np.stack(out,1); return ir/np.sqrt((ir**2).sum(0).mean())
def convolve(x, ir):
    if x.ndim==1: x=np.stack([x,x],1)
    n=len(x)+len(ir)-1; N=1<<int(np.ceil(np.log2(n)))
    return np.fft.irfft(np.fft.rfft(x,N,axis=0)*np.fft.rfft(ir,N,axis=0),N,axis=0)[:n]

# ---------- metering / mastering ----------
def kweight(x):
    # 48 kHz coefficients of ITU-R BS.1770: shelf then high-pass
    n=len(x); N=1<<int(np.ceil(np.log2(n+SR//4))); z=np.exp(-2j*np.pi*np.arange(N//2+1)/N)
    H=1
    for b,a in (((1.53512485958697,-2.69169618940638,1.19839281085285),(1,-1.69065929318241,0.73248077421585)),
                ((1,-2,1),(1,-1.99004745483398,0.99007225036621))):
        H=H*(b[0]+b[1]*z+b[2]*z*z)/(a[0]+a[1]*z+a[2]*z*z)
    return np.fft.irfft(np.fft.rfft(x,N,axis=0)*H[:,None],N,axis=0)[:n]
def lufs(x, block=0.4):
    if x.ndim==1: x=x[:,None]
    y=kweight(x); B=int(block*SR); 
    if len(y)<B: y=np.concatenate([y,np.zeros((B-len(y),y.shape[1]))])
    c=np.concatenate([np.zeros((1,y.shape[1])),np.cumsum(y**2,0)]); s=np.arange(0,len(y)-B+1,B//4)
    z=((c[s+B]-c[s])/B).sum(1); L=-0.691+10*np.log10(z+1e-15)
    g=L>-70; 
    if not g.any(): return -np.inf,L.max()
    r=-0.691+10*np.log10(z[g].mean())-10; g&=L>r
    return -0.691+10*np.log10(z[g].mean()), L.max()     # integrated, max momentary
def truepeak(x, os=4): return 20*np.log10(np.abs(upsample(x,os)).max()+1e-12)
def limiter(x, ceil_db=-1.0, look=0.003, rel=0.08):
    """look-ahead brickwall: windowed-min gain, exponential release, then box smoothing"""
    c=db(ceil_db-0.3); pk=np.abs(x).max(1) if x.ndim>1 else np.abs(x)
    g=np.minimum(1.0,c/np.maximum(pk,1e-9)); L=int(look*SR)|1
    sw=np.lib.stride_tricks.sliding_window_view(np.pad(g,(L//2,L//2),constant_values=1),L).min(1)
    k=float(np.exp(-1/(rel*SR))); out=[0.0]*len(sw); s=1.0
    for i,v in enumerate(sw.tolist()):
        s = v if v<s else 1-(1-s)*k if 1-(1-s)*k<v else v
        out[i]=s
    ker=np.ones(L)/L; sm=np.convolve(np.pad(np.array(out),(L//2,L//2),mode='edge'),ker,'valid')
    sm=np.minimum(sm,1); return x*(sm[:,None] if x.ndim>1 else sm)
def write(path,x):
    if x.ndim==1: x=x[:,None]
    d=(rng.random(x.shape)-rng.random(x.shape))/32768
    y=np.clip(np.round((x+d)*32767),-32768,32767).astype('<i2')
    with wave.open(path,'wb') as w: w.setnchannels(x.shape[1]);w.setsampwidth(2);w.setframerate(SR);w.writeframes(y.tobytes())
```

### sounds.py (impacts, whoosh, launch, KO, UI, report)

```python
import time, synth; from synth import *
IR=make_ir()
lerp=lambda a,b,p:a+(b-a)*p
def seed(s): 
    synth.rng=np.random.default_rng(s); return synth.rng
def finish(out, peak_db, fade=0.02, hp=28):
    k=int(np.nonzero(np.abs(out).max(1)>1e-4)[0][-1])+1; out=out[:k]; fo=min(k,int(fade*SR)); out[-fo:]*=np.linspace(1,0,fo)[:,None]
    out=filt(out,('hp',hp)); return limiter(out*db(peak_db)/np.abs(out).max(),-1)
def norm(x): return x/np.abs(x).max()
def impact(p, s=0):
    r=seed(1000+s); L=lambda a,b:lerp(a,b,p); D=L(.16,.60); t=t_(D); v=2**(r.uniform(-1,1)/12)
    tr=norm(filt(noise(D)*env(D,.0002,L(.003,.007)),('hp',1800),('pk',3500*v,1,6),('lp',14000)))
    f1=L(130,62)*v; f=f1+(L(340,300)*v-f1)*np.exp(-t/L(.010,.022))
    bo=norm(sat(sweep(f)*env(D,.0006,L(.030,.085)),L(6,16)))              # saturation = harmonics a TV can play
    cr=norm(filt(svf(noise(D,-3)*env(D,.0004,L(.015,.060)),L(1800,1100)+L(5000,8500)*np.exp(-t/L(.010,.028)),.9),('hp',220)))
    sw=fm(D,L(1450,620)*v,1.414,L(1.5,5),.03)*env(D,.001,L(.020,.090))
    su=np.sin(2*np.pi*np.cumsum(42+40*np.exp(-t/.03))/SR)*env(D,.003,.10)*max(0,(p-.45)/.55)
    dry=db(L(-5,-2))*tr+db(L(-7,-7))*bo+db(L(-6,0))*cr+db(L(-20,-13))*sw+db(-16)*su
    dry=sat(filt(dry,('ls',160,.7,L(0,-5)),('pk',900,.7,L(0,3)),('pk',2600,.9,3)),L(3,9)); out=convolve(dry,IR)*db(L(-34,-27)); out[:len(dry)]+=dry[:,None]
    return finish(out,L(-6.5,-1.5))
def whoosh(p, s=0, up=True):
    r=seed(2000+s); D=lerp(.12,.38,p); t=t_(D)/D; pk=.62 if up else .30
    e=np.where(t<pk,(t/pk)**2.2,((1-t)/(1-pk))**1.6); c=lerp(1600,480,p)*2**(r.uniform(-2,2)/12)
    fc=c*(1+lerp(1.4,2.6,p)*e); a=svf(noise(D),fc,lerp(1.6,2.4,p),'bp'); b=svf(noise(D),fc*2.7,1.2,'bp')*.35
    m=(a+b)*e; pan=np.linspace(-.35,.35,len(m)); y=np.stack([m*np.cos((pan+1)*np.pi/4),m*np.sin((pan+1)*np.pi/4)],1)
    return finish(y,lerp(-20,-13,p),.01,90)
def launch(p,s=0):
    r=seed(3000+s); D=lerp(.35,.9,p); t=t_(D); f=lerp(700,1500,p)*np.exp(-t/(D*.55))+140
    tone=svf(sum(saw(f*m,len(t),r.uniform()) for m in (.994,1,1.007))/3,f*3,1.1)*env(D,.01,D*.35)
    air=svf(noise(D),900+5200*np.exp(-t/(D*.4)),1.3,'bp')*env(D,.02,D*.4)
    y=convolve(.35*norm(tone)+.8*norm(air),IR)*.16; y[:len(t)]+=(.35*norm(tone)+.8*norm(air))[:,None]; return finish(y,lerp(-16,-10,p))
def ko(s=0):
    seed(4000+s); hit=impact(1.0,50+s); D=1.6; t=t_(D); n=len(t); out=np.zeros((int(2.6*SR),2)); out[:len(hit)]+=hit*db(3)
    bl=svf(noise(D,-4)*env(D,.002,.38),220+7000*np.exp(-t/.10),.8); bl=norm(sat(filt(bl,('hp',70),('pk',700,.7,5)),10))
    ch=np.zeros((n,2))
    for i,m in enumerate((1,1.5,2,2.5198,3)):            # heroic major chord shimmer: root 5th 8ve M3 5th
        ch+=np.stack([fm(D,440*m*(1+.002*k),2.0,3.0,.12)*env(D,.004,.45) for k in(-1,1)],1)/(1+i*.4)
    lay=bl[:,None]*db(-8)+norm(ch)*db(-15); o=int(.030*SR); out[o:o+n]+=lay
    w=convolve(lay.mean(1),make_ir(1.4,1.3,.5,.02))*db(-26); w=w[:len(out)-o]; out[o:o+len(w)]+=w
    return finish(sat(out,4),-1.0,.15)
def ui(kind):
    seed(5); A=587.33                                    # D5: same tonic as menu music
    if kind=='move':   d=.05; y=fm(d,A*2,1.0,.8,.01)*env(d,.0008,.012); pk=-24
    if kind=='ok':
        d=.30; n=int(d*SR); y=np.zeros(n)
        for k,(st,m) in enumerate(((0,1),(.055,1.5),(.110,2))):
            i=int(st*SR); q=fm(d-st,A*m,2.0,1.6,.05)*env(d-st,.001,.07); y[i:i+len(q)]+=q
        pk=-15
    if kind=='back':
        d=.18; n=int(d*SR); y=np.zeros(n)
        for st,m in ((0,1.0),(.05,.749)): i=int(st*SR); q=fm(d-st,A*m,1.0,1.0,.03)*env(d-st,.001,.04); y[i:i+len(q)]+=q[:n-i]
        pk=-18
    z=convolve(y,IR)*.10; z[:len(y)]+=y[:,None]; return finish(z,pk,.01,150)
def report(name,y):
    m=y.mean(1); S=np.abs(np.fft.rfft(m))**2; fr=np.fft.rfftfreq(len(m),1/SR); T=S.sum(); b=lambda lo,hi:10*np.log10(S[(fr>=lo)&(fr<hi)].sum()/T+1e-12)
    e=np.sqrt(np.convolve(m**2,np.ones(96)/96,'same')); pk=e.argmax()/SR*1000; first=np.nonzero(e>e.max()*.5)[0][0]/SR*1000; d20=np.nonzero(e>e.max()*.1)[0][-1]/SR*1000
    d10=np.nonzero(e>e.max()*.316)[0][-1]/SR*1000; tv=filt(filt(y,('hp',180)),('hp',180)); loss=lufs(y)[1]-lufs(tv)[1]
    print(f'{name:10s} {len(y)/SR*1000:5.0f}ms -6dB@{first:5.1f} peak@{pk:5.1f} -10dB@{d10:4.0f} -20dB@{d20:5.0f} | <150 {b(0,150):5.1f} 150-2k {b(150,2000):5.1f} >2k {b(2000,24000):5.1f} | maxM {lufs(y)[1]:5.1f} LUFS TVloss {loss:4.1f} LU TP {truepeak(y):5.2f}')
if __name__=='__main__':
    for nm,p in (('jab',.05),('tilt',.35),('smash',.75),('finisher',1.0)): y=impact(p); report(nm,y); write(nm+'.wav',y)
    for nm,p in (('whoosh_L',.1),('whoosh_H',.9)): y=whoosh(p); report(nm,y); write(nm+'.wav',y)
    for nm,p in (('launch_M',.4),('launch_X',1.)): y=launch(p); report(nm,y); write(nm+'.wav',y)
    T=time.time(); y=ko(); print('ko render',round(time.time()-T,2),'s'); report('ko',y); write('ko.wav',y)
    for k in('move','ok','back'): y=ui(k); report('ui_'+k,y); write('ui_'+k+'.wav',y)
```

### music.py

```python
import time, sys, synth; from synth import *; from sounds import norm
synth.rng=np.random.default_rng(3)
BPM=148; BARS=8; spb=60/BPM; N=int(round(BARS*4*spb*SR)); tail=int(2.5*SR); T0=time.time()
def hz(m): return 440*2**((m-69)/12)
bus={k:np.zeros((N+tail,2)) for k in('drums','bass','pad','lead')}
def put(b,x,beat,g=1.0):
    i=int(round(beat*spb*SR)); 
    if x.ndim==1:x=np.stack([x,x],1)
    e=min(len(x),N+tail-i); bus[b][i:i+e]+=g*x[:e]
def adsr(n,a,d,s,r):
    t=np.arange(n)/SR; T=n/SR; return np.minimum(t/a,1)*np.where(t<a,1,s+(1-s)*np.exp(-(t-a)/d))*np.clip((T-t)/r,0,1)
def brass(m,d):
    n=int(d*SR); f=hz(m)*(1+.004*np.sin(2*np.pi*5.2*np.arange(n)/SR)*np.clip(np.arange(n)/SR/.25-.6,0,1))
    x=sum(saw(f*2**(c/1200),n,synth.rng.uniform()) for c in(-7,0,6))/3; e=adsr(n,.022,.18,.72,.07)
    return svf(x,250+ (hz(m)*5)*e**1.6,.9)*e
kick=norm(sat(sweep(48+170*np.exp(-t_(.3)/.018))*env(.3,.0008,.09),8)); 
sn=norm(filt(noise(.25)*env(.25,.0004,.06),('hp',900),('pk',2200,.8,5)))*.8+norm(modes(.25,(185,331),(.05,.035),(1,.6)))*.6
hat=norm(filt(noise(.06)*env(.06,.0003,.014),('hp',7500)))
# I  V/3  bVII  IV | I  V/3  bVI  bVII  in D  (mixolydian lift, picardy-free)
prog=[(38,(62,66,69,74)),(37,(61,64,69,73)),(36,(60,64,67,72)),(43,(62,67,71,74)),(38,(62,66,69,74)),(37,(61,64,69,73)),(34,(58,62,65,70)),(36,(60,64,67,72))]
for b,(root,ch) in enumerate(prog):
    o=b*4
    for q in range(4): put('drums',kick,o+q,.9 if q%2==0 else .75)
    for q in(1,3): put('drums',sn,o+q,.55)
    for e in range(16): put('drums',hat,o+e/4,.16 if e%2 else .10)
    for e in range(8):
        d=.5*spb*.9;n=int(d*SR); m=root+(12 if e in(3,6) else 0)
        x=saw(hz(m),n)*.6+np.sin(2*np.pi*hz(m-0)*np.arange(n)/SR)*.7; put('bass',svf(x,220+1500*np.exp(-np.arange(n)/SR/.09),1.0)*adsr(n,.003,.1,.6,.02),o+e/2,.42)
    for m in ch:
        d=4*spb; n=int(d*SR); x=supersaw(hz(m),d,5,12); e=adsr(n,.06,.8,.75,.12)[:,None]; put('pad',filt(x,('lp',3200),('hp',200))[:n]*e,o,.10)
# lead: rising fifth, then sixth (call), answer
mel=[(0,1.5,62),(1.5,.5,69),(2,2,71),(4,1.5,69),(5.5,.5,73),(6,2,76),(8,1.5,72),(9.5,.5,76),(10,1,79),(11,1,76),(12,3,74),(15,1,71),
     (16,1.5,62),(17.5,.5,69),(18,2,71),(20,1.5,69),(21.5,.5,73),(22,2,76),(24,1.5,77),(25.5,.5,74),(26,2,70),(28,1,72),(29,1,76),(30,2,79)]
for bt,l,m in mel: put('lead',brass(m,l*spb*.96),bt,.5); put('lead',brass(m-12,l*spb*.96),bt,.28)
print('voices rendered',round(time.time()-T0,1),'s for',round(N/SR,1),'s of audio')
ir=make_ir(1.8,1.6,.7,.018)
def rev(x,g): return convolve(x,ir)[:N+tail]*g
# sidechain: gain curve from kick times (offline, exact)
duck=np.ones(N+tail); tt=np.arange(int(.22*SR))/SR; dip=1-(1-db(-4))*np.exp(-tt/.07)
for q in range(BARS*4): i=int(round(q*spb*SR)); duck[i:i+len(tt)]=np.minimum(duck[i:i+len(tt)],dip)
mix=bus['drums']+ (bus['bass']+bus['pad'])*duck[:,None]+bus['lead']+rev(bus['pad'],.05)+rev(bus['lead'],.045)+rev(bus['drums'],.012)
loop=mix[:N].copy(); loop[:tail]+=mix[N:N+tail]           # fold the tail into the head = seamless
# 3-band glue: split with matched LP/complement, saturate low-mid lightly, normalise, limit (process 2 copies, keep 2nd)
x=np.concatenate([loop,loop]); lo=filt(filt(x,('lp',180)),('lp',180)); hi=filt(filt(x,('hp',4200)),('hp',4200)); mid=x-lo-hi
pk=np.abs(mid).max(); x=lo+sat(mid/pk,3)*pk+hi*db(1.5)
x*=db(-16-lufs(x)[0]); print('limiter in TP',round(truepeak(x),2)); x=limiter(x,-1.0)
out=x[N:]; print('LUFS',[round(v,2) for v in lufs(np.concatenate([out,out]))],'TP',round(truepeak(out),2),'crest',round(20*np.log10(np.abs(out).max()/np.sqrt((out**2).mean())),1))
j=np.concatenate([out[-3:],out[:3]])[:,0]; print('seam step',np.abs(np.diff(j)).max().round(4),'typical step',np.abs(np.diff(out[:,0])).mean().round(4),'p99.9',np.quantile(np.abs(np.diff(out[:,0])),.999).round(4))
write('loop.wav',out); print('total',round(time.time()-T0,1),'s')
```

### svf.c (optional speed-up: `gcc -O2 -shared -fPIC -o svf.so svf.c -lm`, call through ctypes)

```c
#include <math.h>
void svf(const double*x,const double*fc,double Q,double sr,int mode,double*y,long n){double s1=0,s2=0,k=1/Q;
 for(long i=0;i<n;i++){double f=fc[i];if(f>sr*.45)f=sr*.45;double g=tan(M_PI*f/sr),a1=1/(1+g*(g+k)),a2=g*a1,a3=g*a2;
 double v3=x[i]-s2,v1=a1*s1+a2*v3,v2=s2+a2*s1+a3*v3;s1=2*v1-s1;s2=2*v2-s2;y[i]=mode==0?v2:mode==1?v1:x[i]-k*v1-v2;}}
```
