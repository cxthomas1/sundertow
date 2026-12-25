# 03 - Platform fighter mechanics, with numbers

Research date: 2026-12-25. Unit: 1 u = one Smash game unit. All timings are at 60 frames per second.

## 0. How to read this file

| Mark | Meaning |
|---|---|
| [SOURCED: url] | A page says this. |
| [KNOWLEDGE] | From background knowledge, not checked today. |
| [INFERENCE] | Our own reasoning or design choice. |
| [COMPUTED] | Output of our own small simulation, using sourced formulas plus stated assumptions. |

**Limit on the sourcing.** Direct page fetches were blocked (tried ssbwiki.com and dragdown.wiki). Every [SOURCED] number was read from search-engine extracts of that page, not from the full page. Most are community measurements or datamines, not official Nintendo numbers. Items that need a second look are in section 14.

**[CORRECTED] Fact-check pass, 2026-12-25.** All example numbers were recomputed in Python. Two readable code sources were added: the community Ultimate calculator (https://github.com/rubendal/SSBU-Calculator/blob/gh-pages/js/formulas.js , MIT licence, by rubendal) and a hitstun script with in-game measurements (https://gist.github.com/TheComet/6aea3d26cd822e4b5cc983e19f11cc89). **[SUB nnn]** = official English subtitles of Sakurai episode nnn at https://github.com/flossbud/sakurai-game-design .

Short names: SW = ssbwiki.com, UFD = ultimateframedata.com, KH = kuroganehammer.com, DD = dragdown.wiki.

**Audit, 2026-12-25: which formulas were seen in code.** The calculator file was opened and compared. These numbers in sections 1 to 6 match it exactly: knockback 1.4 / 18 / 200/(w+100), launch speed 0.03, decay 0.051, hitstun 0.4 x KB rounded down minus 1, tumble at 32 frames, crouch 0.85 (hitlag 0.67), hitlag 0.65 x damage + 6 with a cap of 30, electric 1.5, the hitlag table by player count, rage up to 1.1 between 35 and 150%, shieldstun 0.8 with 0.725 / 0.33 / 0.29 and + 2, nine staling slots with 0.3 of the effect on knockback, DI 0.17 rad, LSI 1.095 / 0.92. One thing this file lacks: the code never lets the hitstun value drop below 5 before it subtracts 1. **Limits:** this is a fan calculator, not Nintendo. **Not seen in any opened source:** the frame data, weights, speeds, dodge, ledge and shield health numbers in sections 5 to 10. They are search extracts of wikis.

**If you only read one part, read section 11 (our rule set).** Sections 1-10 are the evidence.

---

## 1. Knockback

### 1.1 The formula (Melee onward)

```
KB = ( ( ( (p/10 + p*d/20) * 200/(w+100) * 1.4 ) + 18 ) * s + b ) * r
```
- `p` = target percent **after** the hit's damage is added. `d` = damage of the hit. `w` = target weight.
- `s` = knockback growth / 100 (KBG). `b` = base knockback (BKB). `r` = product of all other multipliers (crouch, rage, launch rate, and so on). [SOURCED: https://www.ssbwiki.com/Knockback]
- N64 version uses `w` directly as a multiplier in place of `200/(w+100)`. [SOURCED: https://www.ssbwiki.com/Knockback]
- **Checked [CORRECTED: evidence added].** The constants 1.4, 18 and 200/(w+100) are in https://kuroganehammer.com/Smash4/Formulas and https://gist.github.com/TheComet/6aea3d26cd822e4b5cc983e19f11cc89 . That script lists 8 hitstun values measured in Ultimate (4 damage, BKB 40, KBG 80, weight 93, at 30-45%). Our formula gives all 8 exactly, once its extra counted hitlag frame is allowed for. [COMPUTED]
- Weight 100 gives a factor of exactly 1.0, so tune every move against a weight-100 dummy. [INFERENCE]

| Weight | 62 | 75 | 85 | 100 | 110 | 125 | 135 |
|---|---|---|---|---|---|---|---|
| Growth factor | 1.235 | 1.143 | 1.081 | 1.000 | 0.952 | 0.889 | 0.851 |

(Direct arithmetic on 200/(w+100).)

### 1.2 Multipliers in `r`

| Multiplier | Melee | Smash 4 | Ultimate | Source |
|---|---|---|---|---|
| Crouching target | 0.667 | 0.85 | 0.85 | https://www.ssbwiki.com/Knockback , https://www.ssbwiki.com/Paralyze |
| Hit while charging a smash | 1.2 | 1.2 | removed | https://www.ssbwiki.com/Knockback |
| Rage | none | up to 1.15 | `1 + (p-35)/115*0.1`, from 35%, max 1.1 at 150% | https://www.ssbwiki.com/Rage |
| Launch rate (match rule) | - | - | default 1.0, 0.5 to 2.0 in 0.1 steps | https://www.ssbwiki.com/Rules |
| Meteor on a grounded target | - | - | 0.8 (target bounces) | https://www.ssbwiki.com/Meteor_smash |

### 1.3 Set knockback

- Ignores target percent and move damage, but still depends on weight. [SOURCED: https://www.ssbwiki.com/Knockback]
- Standard implementation: run the same formula with `p = 10` and `d = set value`. [SOURCED: https://www.ssbwiki.com/Knockback] [CORRECTED: was KNOWLEDGE]
- Rage does not affect set-knockback hits in Ultimate. [SOURCED: https://www.ssbwiki.com/Rage]
- Use it for multi-hit linkers, wind boxes and jab 1-2. [INFERENCE] Sakurai confirms the use: the early hits of Mario's Super Jump Punch have fixed knockback and only the last hit scales, so every hit connects at any percent. A special modifier also makes the launch follow the attacker's movement, which helps aerial strings land. [SUB 145, 02:18 and 00:48] [CORRECTED: added]

### 1.4 Launch speed and decay

- `launch_speed = KB * 0.03` u/frame. It then drops by `0.051` u/frame every frame until it is zero. [SOURCED: https://www.ssbwiki.com/Knockback]
- Decay is applied along the launch direction. Knockback velocity and the fighter's own velocity (gravity, drift) are stored separately and added. [KNOWLEDGE]

### 1.5 Launch angle

- 0 = straight away from the attacker, 90 = up, counter-clockwise. [SOURCED: https://dragdown.wiki/wiki/SSBU/Mario]
- "Sakurai angle" is stored as 361. In Ultimate: grounded target gets 0 degrees below KB 60, rising to 38 degrees at KB 88. Airborne target always gets 38. [SOURCED: https://www.ssbwiki.com/Sakurai_angle]
- A plain 0-degree hit becomes 32 degrees at KB 120 or more in Ultimate. [SOURCED: https://www.ssbwiki.com/Angle]
- Why it matters: one "default" angle gives safe low-percent pokes and real knock-off at high percent with no extra data. [INFERENCE]

### 1.6 Vertical launches in Ultimate

- For launch angles 70 to 110 degrees, every fighter uses fall speed 1.8 until hitstun ends. Launch gravity depends only on weight. [SOURCED: https://www.ssbwiki.com/Gravity , https://www.ssbwiki.com/Falling_speed]
- Derived formula: `g_vertical = 0.000336 * weight + 0.042`. It reproduces all 8 table values we read to six decimals (for example weight 78 = 0.068208, weight 127 = 0.084672). [COMPUTED from https://www.ssbwiki.com/Gravity]
- Effect: fast fallers no longer survive vertical hits for longer. Weight alone decides. Good for readability. [INFERENCE]

### 1.7 "Balloon" knockback (Ultimate's launch curve)

What sources say:
- When hitstun passes about 31-32 frames, the launch is **played faster**. A speed multiplier between 1x and 6x is chosen by where the hitstun value sits between 30 and 80, then decays each frame. [SOURCED: https://www.ssbwiki.com/Hitstun]
- [CORRECTED] The wiki says the exact decay formula is not known [SOURCED: https://www.ssbwiki.com/User:DrakRoar/SSBU_tumble_hitstun , https://dragdown.wiki/wiki/SSBU/System_Mechanics/Hitting_the_Opponent], but the community calculator contains one [SOURCED: https://github.com/rubendal/SSBU-Calculator/blob/gh-pages/js/formulas.js]. We tested it: it matches the wiki's observed table to within 1 frame on all 7 rows. The game itself may still differ slightly.
- Above KB 200, hitstun grows by `(KB - 200) * 0.25`. [SOURCED: https://www.ssbwiki.com/Hitstun]

**Use this model [CORRECTED: replaces our first one].** Each real frame consumes `m` "virtual" launch frames:

```
last = floor(0.4 * KB) - 1                      # virtual frames
top  = 1 + 5 * clamp((last - 30) / 50, 0, 1)    # 1x to 6x. Only if KB >= 80, else top = 1
frame = last;  real = 0
while frame > 0:                                # real = hitstun in real frames
    m = max(1, top * clamp((frame - 0.3*last) / (0.7*last), 0, 1))
    frame -= m;  real += 1                      # last step may overshoot, that is fine
```

| KB | Smash 4 hitstun | Ultimate, observed (SW table) | New model | Old model |
|---|---|---|---|---|
| 80.9 | 32 | 31 | 31 | 31 |
| 90.7 | 36 | 33 | 34 | 34 |
| 100.6 | 40 | 35 | 35 | 36 |
| 120.3 | 48 | 38 | 38 | 39 |
| 150.7 | 60 | 42 | 43 | 43 |
| 198.1 | 79 | 48 | 49 | 46 |
| 219.6 | 87 | 53 | 53 | 48 |

Observed column: [SOURCED: https://www.ssbwiki.com/User:DrakRoar/SSBU_tumble_hitstun]. New model: within 1 frame everywhere, also above KB 200, so the extra `(KB - 200) * 0.25` term is not needed on top.

What was wrong with the old model: its written code (`remaining = 0.4*KB`) gave 33, 35, 37, 40, 44, 47, 49. The printed column needs a floor and one frame taken off the final count, and the text did not say so. It also fell 5 frames short at KB 220. KO percents with the new model move by 0 to 3 points, so the KO columns in 11.10 stay valid. [COMPUTED]

**Key property:** the path is the same shape, only faster. So kill percents barely change if you tune the curve. You can change "feel" and "balance" separately. [INFERENCE]

---

## 2. Hitstun, tumble, tech

- Base hitstun = `floor(KB * 0.4)`, minus 1 frame in Ultimate. [SOURCED: https://www.ssbwiki.com/Hitstun]
- Tumble starts at KB 80 (32 frames of hitstun). [SOURCED: https://www.ssbwiki.com/Hitstun , https://www.ssbwiki.com/Tumbling]
- Brawl let players air dodge after 13 frames and attack after 25 frames of hitstun. That broke combos. Ultimate uses windows of about 40 (dodge) and 45 (aerial), and only once launch speed is under 2.5 or 2, so with the launch speed-up it practically never happens. [SOURCED: https://www.ssbwiki.com/Hitstun , https://www.ssbwiki.com/Frame_data] [CORRECTED: speed condition added]
- Ground tech window: 20 frames in Melee, 8 in Smash 4, 11 in Ultimate. After a missed input there is a 40-frame lockout (30 in Smash 4). The Ultimate lockout is not separately confirmed. [SOURCED: https://www.ssbwiki.com/Tech]
- In Ultimate a hit cannot be teched if launch speed at the surface is 6 u/frame or more. [SOURCED: https://www.ssbwiki.com/Tech , https://www.ssbwiki.com/Lucario_(SSBU)/Techs]
- Meteors: Ultimate has no meteor cancel and no tech on a grounded meteor. [SOURCED: https://www.ssbwiki.com/Meteor_smash]

---

## 3. Hitlag (hit freeze)

| Game | Formula | Cap |
|---|---|---|
| Melee | `floor(d/3 + 3)` | 20 [KNOWLEDGE for the cap] |
| Ultimate | `floor(floor(floor((d*0.65 + 6) * h * e * s) * p) * c)` | 30 frames |

[SOURCED: https://www.ssbwiki.com/Hitlag]

- `h` = per-hitbox hitlag multiplier.
- `e` = electric, 1.5x for attacker and victim (Melee: victim only). [CORRECTED: confirmed on the Hitlag page for every game after Melee]
- `s` = 0.67 on shield.
- `p` = player-count factor: 3 players 0.925, 4 players 0.862, 5 0.812, 6 0.775, 7 0.752, 8 0.75. Not applied to hitlag of 10 frames or less, then it grows linearly to full strength at 30: `H * (1 - (H - 10)/20 * (1 - factor))`. The 30-frame cap is applied before this step. [CORRECTED: values, blend and order added]
- `c` = 0.67 against a crouching target, for both fighters in Ultimate.
- Projectiles: the attacker gets no hitlag.

| Damage | 2 | 5 | 8 | 10 | 12 | 15 | 18 | 20 | 25 |
|---|---|---|---|---|---|---|---|---|---|
| Ultimate frames | 7 | 9 | 11 | 12 | 13 | 15 | 17 | 19 | 22 |
| Electric 1.5x | 10 | 13 | 16 | 18 | 20 | 23 | 26 | 28 | 33 -> 30 cap |
| Melee frames | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 9 | 11 |

Ultimate freezes hits about twice as long as Melee. That is a large part of its "heavy" feel, and it hides longer art holds. [INFERENCE]

---

## 4. DI, LSI, SDI, crouch cancel

| Mechanic | Rule | Source |
|---|---|---|
| DI (trajectory) | Read stick on the last hitlag frame. Perpendicular input rotates the launch most, parallel does nothing. Melee max about 18 degrees. Smash 4 max 0.17 rad = 9.74 degrees. Ultimate reuses the last Smash 4 system, and the Ultimate calculator uses the same 0.17 rad. [CORRECTED: second source, https://github.com/rubendal/SSBU-Calculator/blob/gh-pages/js/formulas.js] | https://www.ssbwiki.com/Directional_influence |
| LSI (launch speed) | Stick up = x1.095, stick down = x0.92. Only on tumble hits. No effect for angles 65-115 and 245-295. | https://www.ssbwiki.com/Directional_influence , https://www.ssbwiki.com/Knockback |
| SDI (during hitlag) | Each new stick flick shifts the body. 6 u in 64 and Melee. Per-move multiplier from Brawl onward. | https://www.ssbwiki.com/Smash_directional_influence |
| ASDI | Small shift at the end of hitlag if the stick is held. 3 u in Melee. | same |
| Shield SDI | About 0.67 of a normal pulse, horizontal only. | same |
| Crouch cancel | x0.667 KB in Melee, x0.85 in Smash 4 and Ultimate. Hitlag x0.67. | https://www.ssbwiki.com/Crouch_cancel |

---

## 5. Defence

### 5.1 Shield (Ultimate)

| Item | Value |
|---|---|
| Max health | 50. Shields take 1.19x damage, so about 42 effective |
| Drain while held | 0.15 per frame (9 per second) |
| Regeneration | 0.08 per frame (4.8 per second) |
| Health after a break | 37.5 |
| Minimum hold | 3 frames |
| Drop lag | 11 frames (7 in Smash 4) |
| Shield break stun | `400 - percent` frames |

[SOURCED: https://www.ssbwiki.com/Shield , https://www.ssbwiki.com/Stun]

- Shieldstun = `floor(0.8 * d * t * m * p + 2)`. `t` = 0.725 smash, 0.33 aerial, 1 otherwise. `p` = 0.29 for projectiles. `m` = per-move multiplier. The 0.29 counts only when `t` and `m` are both 1. The aerial 0.33 does not apply to landing hitboxes or grab aerials. [SOURCED: https://www.ssbwiki.com/Shieldstun] [CORRECTED: conditions added]
- Defender pushback = `(shieldstun + 1) * 0.09 * shield`, max 1.3. Attacker pushback = `d * 0.04 + 0.025`. [SOURCED: https://www.ssbwiki.com/Shield]
- Advantage on shield = `shieldstun - (total_frames - hit_frame)`. For landing aerials = `shieldstun - landing_lag`. [COMPUTED] Checked against published Mario values: jab -14, f-tilt -13, u-smash -20, f-smash -20, d-smash back hit -21, b-air -2. All six match. (Published values: https://ultimateframedata.com/mario , https://dragdown.wiki/wiki/SSBU/Mario)
- Grab out of shield is 4 frames slower than normal. [SOURCED: https://dragdown.wiki/wiki/SSBU/System_Mechanics/Defense]
- Jump, up smash and up special can be done straight from shield without drop lag. [KNOWLEDGE]

### 5.2 Perfect shield (Ultimate)

- Triggers if the hit lands in the first 5 frames of the 11-frame **drop** animation, so you release shield as the hit lands. Earliest possible is frame 4 after raising. [SOURCED: https://www.ssbwiki.com/Perfect_shield]
- Direct hit: attacker gets +14 hitlag, defender +11, so the defender gains 3 frames. Indirect hit (disjointed weapon): +14 / +2. Projectile: defender +8. [CORRECTED: last two added] [SOURCED: https://www.ssbwiki.com/Perfect_shield]

### 5.3 Dodges (Ultimate examples)

| Dodge | Fox | Mario | Bowser |
|---|---|---|---|
| Spot dodge: intangible / total (cancel into attack / full) | 3-14, 18/23 | 3-17, 20/25 | 3-18, 23/28 |
| Forward roll | - | total 29 (back 34) | 4-16, total 32 |
| Neutral air dodge | 2-26, total 38 | 3-29, total 52 | 4-32, total 46 |
| Directional air dodge | - | - | 4-22, total 63-95 by angle |

[SOURCED: https://ultimateframedata.com/fox.php , https://ultimateframedata.com/mario , https://ultimateframedata.com/bowser]. The extracts were partly scrambled, so treat single cells as plus or minus a few frames.

- One air dodge per airtime. Reset by landing, being hit or grabbing the ledge. [SOURCED: https://dragdown.wiki/wiki/SSBU/System_Mechanics/Defense]
- Landing lag: neutral 10 frames, directional 11 to 19 (earlier landing = more lag). [SOURCED: https://www.ssbwiki.com/Air_dodge]
- Dodge staling: up to 5 levels. Repeated dodges get slower and less intangible. [SOURCED: https://dragdown.wiki/wiki/SSBU/Defense , https://www.ssbwiki.com/Air_dodge]

### 5.4 Grabs and throws

- Hold time = `90 + 1.7 * percent` frames. Each mash input removes 8 frames (14.4 for buttons in Smash 4 and Ultimate). Minimum 19 frames. [SOURCED: https://www.ssbwiki.com/Grab , https://www.ssbwiki.com/Button_mashing]
- Pummel: 1.0-1.6%, mostly 1.3%, lasts 5-7 frames with high hitlag. [SOURCED: https://www.ssbwiki.com/Pummel]
- Regrab immunity: 60 or 70 frames after release. [SOURCED: https://www.ssbwiki.com/Grab]
- Bowser: grab frame 8 of 40, dash grab 11 of 48. [SOURCED: https://ultimateframedata.com/bowser]
- Shield grab comes out on frame 10-12 for most fighters. [SOURCED: https://ultimateframedata.com/ike , https://ultimateframedata.com/pt_charizard]
- Ultimate throws run at the same speed on every weight. [SOURCED: https://www.ssbwiki.com/Throw]

### 5.5 Armor and priority

- Armor types: damage threshold or knockback threshold. Bowser's passive armor ignores KB of 19 or less. [SOURCED: https://www.ssbwiki.com/Armor , https://www.ssbwiki.com/Passive_armor]
- Clank: two ground hitboxes within 9% both stop and rebound. If one is more than 9% stronger it wins. Aerials do not clank with ground moves or aerials, but do clank with projectiles. [SOURCED: https://www.ssbwiki.com/Priority]
- Counters: 1.2x returned damage, limit 8 to 50% (Marth). Reflectors: 1.5x (Fox). [SOURCED: https://www.ssbwiki.com/Counter , https://www.ssbwiki.com/Reflector_(Fox)]

---

## 6. Staling and other damage multipliers

- Queue of the last 9 moves that hit. Reductions are added together. Fresh bonus 1.05. [SOURCED: https://www.ssbwiki.com/Stale_Moves]
- Ultimate reductions by slot: `0.09, 0.08545, 0.07635, 0.0679, 0.05945, 0.05035, 0.04255, 0.03345, 0.025` (total 0.5305). Shield hits also stale, at 0.85 of the slot value. [SOURCED: https://www.ssbwiki.com/Stale_Moves]
- Short-hop aerials deal 0.85x until landing or double jump. [SOURCED: https://www.ssbwiki.com/Super%20Smash%20Bros.%20Ultimate]
- 1v1 with items off: 1.2x damage. That hit's own knockback is computed before the multiplier, so it does not change. Later hits do fly further, because the target's percent is higher. [SOURCED: https://www.ssbwiki.com/1v1_multiplier] [CORRECTED: was "mostly does not change"]
- In Ultimate only 0.3 of the staling or fresh bonus enters the knockback formula, not all of it. [SOURCED: https://www.ssbwiki.com/Knockback , https://gist.github.com/TheComet/6aea3d26cd822e4b5cc983e19f11cc89] [CORRECTED: added]
- Smash charge: up to 60 frames for 1.4x, then can be held for 120 more frames with no extra power. [SOURCED: https://www.ssbwiki.com/Smash_attack , https://www.ssbwiki.com/Down_smash]

---

## 7. Movement

### 7.1 Inputs and jumps

- Jumpsquat: 3 frames for all (Kazuya 7). [SOURCED: https://www.ssbwiki.com/Short_hop]
- Short hop: release jump before jumpsquat ends, or press two jump buttons, or jump + attack together. [SOURCED: https://www.ssbwiki.com/Super%20Smash%20Bros.%20Ultimate , https://dragdown.wiki/wiki/SSBU/Movement]
- Full hops cover **at least 55% of their height in the first 4 frames**. [SOURCED: https://dragdown.wiki/wiki/SSBU/Movement] This is why Ultimate's jumps feel instant rather than floaty.
- Heights (full / short): Mario 36.33 / 17.54, Bowser 33 / 15.7, Fox 35 / 16.4. Air jump: Mario 36.33, Bowser 32.61, Fox 37. [SOURCED: https://www.ssbwiki.com/Jump , https://www.ssbwiki.com/Short_hop , https://www.ssbwiki.com/Double_jump]
- Input buffer: 9 frames, plus "hold to buffer" (hold any time before the window and it still fires). [SOURCED: https://www.ssbwiki.com/Buffer]
- Coyote time: Celeste uses 5 frames according to secondary sources. Maddy Thorson describes the technique but gives no number in what we read. [SOURCED: https://gamerant.com/celeste-coyote-time-mechanic-platforming-impact-hidden-mechanics/ , https://maddymakesgames.com/articles/celeste_and_forgiveness/index.html] Ultimate has it only as a 1-frame trick. [SOURCED: https://www.ssbwiki.com/Coyote_jump , found by file 04] [CORRECTED: was "none"]
- Fast fall: +60% fall speed for almost everyone. Flick down at or after the apex. [SOURCED: https://www.ssbwiki.com/Fast_fall , https://dragdown.wiki/wiki/SSBU/Movement]

### 7.2 Dash, run, dash-dance

- Initial dash and run are separate speeds. The dash lasts 7 to 15 frames by fighter, and a pivot dash adds 2. [SOURCED: https://www.ssbwiki.com/Dash]
- Dash-dance = repeated direction flips inside the initial dash. [KNOWLEDGE]
- Letting go of the stick from a run causes a skid that blocks shield and some attacks. [SOURCED: https://dragdown.wiki/wiki/SSBU/Movement] In Ultimate most ground attacks can still be done out of a run. [KNOWLEDGE]

### 7.3 Landing

- Auto-cancel: landing during the first or last frames of an aerial gives only the normal landing (about 2-6 frames). [SOURCED: https://www.ssbwiki.com/Auto-canceling]
- Bowser: hard landing 6, soft landing 2. [SOURCED: https://ultimateframedata.com/stats]
- Ultimate cut aerial landing lag by about 40% for most of the cast. [SOURCED: SmashWiki, probably the Ultimate or Helpless page, the extract did not say which] Typical results: Mario n-air 6 and b-air 6 [SOURCED: https://www.ssbwiki.com/Mario_(SSBU)], Ganondorf 10-16 [SOURCED: https://ultimateframedata.com/ganondorf].
- Special fall (helpless): entered after most recovery specials. The fighter can only drift until landing, ledge or hit. [KNOWLEDGE]

### 7.4 Ledge

- Intangibility on grab (Ultimate): `60 * airtime/300 + 44 - 44 * percent/120` frames. Airtime capped at 300 frames, percent at 120. **[CORRECTED: gap closed]** The formula counts from the end of the 19-frame grab animation, which is also intangible. The quoted 23 to 123 frames is the total with those 19. 123 = 104 + 19 fits exactly. A normal early grab gives about 63 = 44 + 19. [SOURCED: https://www.ssbwiki.com/Edge]
- 2-frame: exactly two vulnerable frames before intangibility starts. [SOURCED: https://www.ssbwiki.com/Edge]
- Trump: grabbing an occupied ledge gently pushes the holder off. No edge-hogging. [SOURCED: https://www.ssbwiki.com/Edge]
- Regrab without landing or being hit: no hang intangibility. Get-up options keep 0.8x, then 0.5x, then none. Max 6 grabs. [SOURCED: https://www.ssbwiki.com/Edge]

---

## 8. Match rules and stage size

| Item | Value | Source |
|---|---|---|
| Final Destination: blast zones | x +-240, top 180, bottom -140 | https://kuroganehammer.com/Ultimate/Stages |
| Battlefield: blast zones | x +-240, top 192, bottom -140 | same |
| Pokemon Stadium 2 | x +-250, top 180, bottom -125 | same |
| Ledges | FD and BF about +-80. PS2 +-93.8. Smashville about +-69.7 | same |
| Camera bounds | BF x +-170, y -80 to 130. FD x +-180, y -60 to 130 | same |
| Respawn platform | Leaves after 5 s. Invincible 120 frames after drop, down to 60 the longer you wait | https://www.ssbwiki.com/Revival_platform |
| Tournament set | 3 stocks, 6-8 minutes | https://www.ssbwiki.com/Tournament_rulesets_(SSBU) |
| Final hit zoom ("Finish Zoom") | Plays when a hit will **likely** produce the game-winning KO. Red background, fixed sound, zoom on impact point, brief slow motion | https://www.ssbwiki.com/Final_Zoom |
| Ultimate meter | 2000 points: +4 per second, +9 per 1% taken, +3 per 1% dealt. Full after about 220% taken or 660% dealt. Must be used within 20 s. Most are 0.7x power | https://www.ssbwiki.com/Final_Smash_Meter |
| Sudden death | Tied players restart at 300% | [KNOWLEDGE] |

Ratios worth keeping [INFERENCE]: side blast zone = 3x the half-stage, ceiling = 2.4x, floor = 1.75x. The camera stops well before the blast zone, so a flying body leaves the frame before it dies.

---

## 9. Fighter attribute ranges (Ultimate, sourced)

| Fighter | Weight | Dash | Run | Air speed | Gravity | Fall |
|---|---|---|---|---|---|---|
| Bowser | 135 | 2.255 | 1.971 | 1.155 | 0.125 | 1.77 |
| Donkey Kong | 127 | 2.09 | 1.873 | 1.208 | 0.085 | 1.63 |
| Ganondorf | 118 | 1.87 | 1.34 | 0.83 | 0.108 | 1.65 |
| Samus | 108 | 1.87 | 1.654 | 1.103 | 0.075 | 1.33 |
| Ike | 107 | 1.815 | 1.507 | 1.134 | 0.092 | 1.65 |
| Snake | 106 | 1.76 | 1.595 | 0.987 | 0.08 | 1.73 |
| Captain Falcon | 104 | 1.98 | 2.552 | 1.218 | 0.12 | 1.865 |
| Mario | 98 | 1.936 | 1.76 | 1.208 | 0.087 | 1.5 |
| Zelda | 85 | 1.958 | 1.43 | 1.092 | 0.071 | 1.35 |
| Sheik | 78 | 2.178 | 2.42 | 1.155 | 0.15 | 1.75 |
| Fox | 77 | 2.09 | 2.402 | 1.11 | 0.23 | 2.1 |

[SOURCED: https://www.ssbwiki.com/Weight , /Dash , /Air_speed , /Gravity , /Falling_speed]

Extremes: lightest Pichu 62, floatiest Jigglypuff (gravity 0.053, fall 0.98), fastest run Sonic 3.85, best air speed Yoshi 1.344, max air acceleration 0.04 (Ganondorf) to 0.08 (Mario) to 0.098 (Yoshi). [SOURCED: same pages plus https://www.ssbwiki.com/Air_acceleration]

Reading it [INFERENCE]:
- Weight 75-90 light, 91-106 medium, 107-120 heavy, 121-135 super-heavy.
- Heavies are **not** always slow. Bowser out-runs Mario. Pick one clear weakness per heavy, not "slow at everything".
- Initial dash varies little (1.76 to 2.3). Run speed varies a lot (1.34 to 3.85). So neutral feels fair while identity shows in long movement.

---

## 10. Move frame data (Ultimate, sourced)

| Move | Active | Total | Dmg | Angle | BKB | KBG | Landing lag |
|---|---|---|---|---|---|---|---|
| Mario jab 1 | 2-3 | 19 | 2.2 | 361 | 20 | 30 | |
| Mario jab 3 | 3-4 | 33 | 4 | 361 | ? | ? | |
| Mario f-tilt | 5-7 | 25 | 7 | 361 | 55 | 70 | |
| Mario u-tilt | 5-11 | 29 | 5.5 | up | 28 | 130 | |
| Mario f-smash far/close | 15-17 | 47 | 17.8/14.7 | 361 | 25 | ~100/105 | |
| Mario u-smash | 9-12 | 39 | 14 | 83 | 32 | 94 | |
| Mario d-smash front/back | 5-6 / 14 | 43 | 10/12 | 32/30 | ? | ? | |
| Mario n-air | 3 | 45 | ? | ? | ? | ? | 6 |
| Mario u-air | 4-7 | 30 | 7 | 75 | 10 | 135 | 7 |
| Mario b-air clean/late | 6-7 / 8-10 | 33 | 10.5/7 | 361 | 12/7 | 106/90 | 6 |
| Mario f-air | 16 | 59 | ? | ? | ? | ? | ? |
| Mario b-throw | - | - | 11 | ? | 70 | 66 | |
| Mario fireball | 17 | 49 | 5 | | | | |
| Mario up special | 3 (invulnerable 3-6) | 30 | 5+hits | | | | |
| Fox jab 1 / u-tilt / u-smash | 2 / 3 / 8 | 17 / 27 / 55 | | | | | |
| Fox b-air | 9-11 | ? | 13 | 30 back | 20 | 88 | |
| Bowser f-tilt | 10-14 | 37 | 13 | 361 | 45 | ? | |
| Bowser f-smash | 22-23 | 69 | 23 | 361 | 25 | ? | |
| Ganondorf jab / f-tilt / d-tilt | 7 / 10 / 10 | 26 / 39 / 35 | | | | | |
| Ganondorf f-smash | 29 | 69 | 24 | fwd | 61 | 75 | |
| Ganondorf b-air | 10-12 | 35 | 17-18.5 | 361 | 40 | 86 | 11 |
| Ganondorf neutral special | 70 | 117 | | | | | |
| Samus charge shot min/max | from frame 3 when charged | 31 / 60 | 5 / 28 | | | | full charge takes 125 frames |
| Samus missile / super | - | 54 / 57 | 8 / 12 | | | | |

Sources: https://ultimateframedata.com/mario , /fox.php , /bowser , /ganondorf , /samus.php ; https://dragdown.wiki/wiki/SSBU/Mario , /Ganondorf/Data , /Bowser/Data , /Samus ; https://www.ssbwiki.com/Mario_(SSBU)/Neutral_attack/Hit_1 , /Forward_tilt , /Up_tilt , /Forward_smash , /Up_smash , /Up_aerial , /Back_aerial , /Back_throw ; https://www.ssbwiki.com/Fox_(SSBU)/Back_aerial ; https://www.ssbwiki.com/Ganondorf_(SSBU)/Forward_smash . "?" = not found.

**Typical ranges, light to heavy** [INFERENCE from the rows above]

| Slot | Startup | Total | Damage | Job |
|---|---|---|---|---|
| Jab 1 | 2-7 | 17-26 | 2-4 | get off me |
| F-tilt | 5-10 | 25-39 | 7-13 | poke |
| U-tilt | 3-8 | 27-35 | 5-9 | combo / anti-air |
| D-tilt | 5-10 | 22-35 | 5-12 | low poke / starter |
| F-smash | 12-29 | 45-69 | 14-24 | kill |
| U-smash | 8-20 | 39-61 | 14-24 | kill up |
| D-smash | 5-15 | 43-60 | 10-15 | both sides |
| N-air | 3-8 | 40-47 | 6-12 | safest aerial |
| B-air | 6-11 | 33-40 | 10-18 | kill aerial |
| U-air | 4-9 | 30-34 | 6-13 | juggle |
| Grab / dash grab | 6-8 / 9-11 | 34-40 / 42-48 | - | beats shield |

---

## 11. RULE SET FOR OUR GAME (starting values)

Everything here is [INFERENCE] or [COMPUTED] unless marked. All values go into data files.

### 11.1 Base

- 60 fixed ticks per second. All gameplay timing is integer frames, never seconds. Rendering may interpolate.
- 1 u = 10 px at default zoom on a 1080p screen. Stage 160 u = 1600 px. Default view = 192 x 108 u.
- **One scale for all files [CORRECTED: added, the notes had five different fighter heights].** A standard fighter is 18 u = 180 px = 17% of the screen height at default zoom. Small 15 u, super-heavy 23 u. The camera may zoom in until the fighter is 22% high and out until it is 9%. Draw and test art at 180 px, silhouettes also at 64 px. [INFERENCE]
- Frame order each tick: read input -> buffer -> hitlag check (skip rest if frozen) -> state logic -> movement -> collision -> hit detection -> apply hits -> camera and effects.
- At KB 200 with the 6x multiplier the body moves about 35 u (350 px) in **one frame** [COMPUTED]. So use swept collision against walls, ground and blast zones, and draw a stretched smear or trail for these frames.

### 11.2 Knockback and hit reaction

| Rule | Start value | Why |
|---|---|---|
| Knockback | Formula 1.1 exactly | Proven. Every number in section 10 can be used as a sanity check |
| Launch speed / decay | 0.03 / 0.051 | same |
| Hitstun | KB < 80: `floor(0.4 * KB) - 1` real frames. KB >= 80: the loop in 1.7 [CORRECTED: the -1 was missing here] | same |
| Launch speed-up | loop in 1.7: up to 6x, ends at 30% of the virtual frames [CORRECTED: was the old model] | Strong hits explode, then hang. This is the premium look |
| Gravity during speed-up | runs on **real** frames, not fast-forwarded | Gives more sensible vertical kills in our simulation |
| Vertical launches (70-110) | fall 1.8, gravity `0.000336*w + 0.042` | Weight alone decides vertical survival |
| Tumble | KB >= 80 | |
| Default angle | 361 rule: 0 deg under KB 60, up to 38 at KB 88 | |
| Hitstun cancel | none | Clear rule: you act when hitstun ends |
| Launch rate | match option 0.8 / 1.0 / 1.2 | |
| Rage, charge-interrupt bonus, 1v1 multiplier | **left out** | Hidden rules. We are mostly 1v1, so put the damage into the moves directly |

### 11.3 Hitlag

- `floor((d*0.65 + 6) * h * e)`, cap 30. Electric/plasma `e` = 1.5. On shield x0.67. Projectile: only the victim freezes, default `h` = 0.7. More than 2 players: factor `p` from section 3, after the cap. **This is the only hitlag formula in the project.** [CORRECTED: file 02 carried a second one]
- Multi-hit moves: `h` = 0.4-0.6 per hit, 1.5+ on the last hit.
- The victim shakes, the attacker holds the key pose. Projectiles, particles and the background keep moving at reduced speed.
- Final hit: victim freeze x1.5 plus the zoom in 11.8.

### 11.4 DI

- DI: max 10 degrees, read on the last hitlag frame, only on tumble hits.
- No LSI. It is invisible to most players and complicates tuning.
- SDI-lite: each new stick flick in hitlag moves the body 1.5 u, max 3 flicks. Per-move multiplier.
- Crouch: KB x0.85, hitlag x0.67.

### 11.5 Shield and parry

Keep a shield. Rivals of Aether had none, partly to cut defensive options and partly to cut throw animations [SOURCED: https://ogiuemaniax.com/tag/blocking/]. But our target feel is Smash, and shield / grab / attack is a triangle new players already know. In our world it is an energy barrier, which also gives a strong visual.

| Rule | Value |
|---|---|
| Health / drain / regen | 50 / 0.15 / 0.08 per frame. Shield damage 1.2x |
| Shieldstun | `floor(0.8*d*t + 2)`, t: smash 0.725, aerial 0.33, projectile 0.29, else 1 |
| Pushback | defender `(stun+1)*0.09` max 1.3 u/frame, attacker `d*0.04` |
| Raise / min hold / drop | frame 1 / 3 / 11 |
| Out of shield, no drop lag | jump, up smash, up special, grab (+4 frames) |
| Break | stun `300 - percent`, min 120 frames, shield back at 75% |
| **Parry** | **hit lands within 4 frames of raising the shield.** Attacker +14 hitlag, defender free at once. No shield damage |
| Anti-mash | no parry if the shield was raised in the last 30 frames |

Why press-parry and not Ultimate's release-parry: "press as it hits" is easier to explain on one screen. If playtests show it is too strong, switch to release-parry by changing one flag.

### 11.6 Dodge, grab, ledge

| Rule | Value |
|---|---|
| Spot dodge | intangible 3-16, total 24 (attack cancel from 20) |
| Roll | intangible 4-15, total 30 (back 33) |
| Neutral air dodge | intangible 3-27, total 45, landing lag 10 |
| Directional air dodge | intangible 3-18, total 65, moves about 25 u, landing lag 18. No special fall |
| Dodge staling | after 2 dodges in 60 frames: intangibility -4, total +4 per extra dodge, max 3 levels |
| Grab / dash / pivot | active 7-8 of 36 / 10-11 of 44 / 11-12 of 40. Heavies +1, longer reach |
| Hold time | `90 + 1.7*percent`, mash -8 per input. Pummel 1.2% per 8 frames |
| Regrab immunity | 60 frames |
| Throws | same speed on all weights. Weight still changes knockback |
| Tech | window 11, lockout 40. Not possible at 6 u/frame or more |
| Missed tech | get up, roll left/right, or get-up attack. Forced get-up after 180 frames |
| Ledge grab | 2 vulnerable frames, then intangible `60*airtime/300 + 44 - 44*percent/120`, clamp 20-90 |
| Ledge options | climb, roll, jump, attack, drop. Intangible for the climb. x0.8, x0.5, then none on regrabs |
| Ledge trump | yes. Max 5 grabs without landing or being hit |
| Ledge auto-snap | only when moving down, or during a recovery move, and facing or within 8 u |

Throw production note: do not animate 8 x 8 pairs. Each throw defines one attacker animation plus a victim **path** (position + rotation per frame), with one generic "held" and one "tumble" pose per fighter.

### 11.7 Movement feel

| Rule | Value |
|---|---|
| Jumpsquat | 3 frames for all |
| Jump rise | 55% of the height in 4 frames, then normal gravity |
| Short hop | release within 3 frames, or jump + attack. Damage x0.9 (Ultimate 0.85) |
| Buffer | 9 frames, tap or hold, newest input wins. The only buffer value in the project [CORRECTED: file 01 said 6, file 04 said 6-8] |
| Coyote time | 4 frames, **ground jump only**, only when walking or running off an edge |
| Platform drop | tap down. Buffered 6 frames |
| Fast fall | x1.6 at or after apex. Also buffered during hitlag |
| Initial dash | 10-14 frames, reversible at any frame (dash-dance). Any ground move from run |
| Air drift | full air speed in 12-18 frames |
| Special fall | after recovery specials. Drift 80%, landing lag 20-30. Can grab ledge |

**Jump numbers [COMPUTED] [CORRECTED: added, because file 01's worked example reached only 34% in 4 frames, not 55%].** Each frame: `y += v`, then `v -= launch_g` for the first 4 frames, `v -= gravity` after that. For height `H` and normal gravity `g`:

```
v4       = -g/2 + sqrt(g*g/4 + 0.9*g*H)     # speed left after 4 frames
launch_g = (0.55*H - 4*v4) / 10
v0       = v4 + 4*launch_g
```

| Archetype (11.9) | v0 (u/frame) | launch_g | v4 | Height after 4 frames |
|---|---|---|---|---|
| A | 6.39 | 1.143 | 1.82 | 18.7 of 34 |
| B | 6.44 | 1.174 | 1.74 | 18.7 of 34 |
| C, D | 6.90 | 1.297 | 1.71 | 19.8 of 36 |
| E | 6.92 | 1.315 | 1.66 | 19.8 of 36 |
| F | 7.21 | 1.418 | 1.54 | 20.4 of 37 |
| G | 7.05 | 1.214 | 2.19 | 20.9 of 38 |
| H | 7.38 | 1.348 | 1.99 | 21.5 of 39 |

Use the same three lines for the short hop, with the short height.

### 11.8 Match

- Default: 3 stocks, 7 minutes. Tie = 300% sudden death, one stock.
- Blast zones for the first stage: x +-240, top 190, bottom -140, ledge +-80. Camera bounds x +-175, y -70 to 130.
- Respawn: 60 frames after KO, platform up to 300 frames, then 120 frames invincible, minus 1 per 3 frames waited, min 60.
- Ultimate meter: 100 points. +0.35 per 1% taken, +0.25 per 1% dealt, no passive gain. At about 110% taken and dealt per stock that is 66 points, so one ultimate per 1.5 stocks. The meter survives a KO. No time limit once full. **The only meter rule in the project** [CORRECTED: file 01 had 0.35 dealt / 0.60 taken and halving, file 04 used Ultimate's rates with passive gain]. More for damage taken than dealt agrees with Sakurai: the Final Smash Meter charges faster for losing players, while attack and knockback are never adjusted for them [SUB 202].
- **Final hit zoom:** on hit, if the victim is on the last stock, simulate the launch with the *best* survival DI. If it still crosses a blast zone, play the zoom. This is cheap because the launch is deterministic. It never lies to the player. (Smash's own zoom ignores the victim's stick input and stages in the way, so it can be wrong. [SOURCED: https://www.ssbwiki.com/Final_Zoom] [CORRECTED: added])

### 11.9 Fighter archetypes (8 slots for the pitch)

| Archetype | Weight | Dash | Run | Air speed | Gravity | Fall / fast | Full / short hop (u) | Full hop airtime |
|---|---|---|---|---|---|---|---|---|
| A Colossus (super-heavy) | 130 | 2.00 | 1.60 | 1.05 | 0.115 | 1.75 / 2.80 | 34 / 16 | 47 |
| B Bruiser (heavy, fast on ground) | 115 | 2.10 | 1.95 | 1.00 | 0.105 | 1.65 / 2.64 | 34 / 16.5 | 49 |
| C All-rounder (hero) | 100 | 1.95 | 1.80 | 1.18 | 0.095 | 1.60 / 2.56 | 36 / 17.5 | 53 |
| D Weapon duelist | 94 | 2.00 | 1.85 | 1.15 | 0.095 | 1.60 / 2.56 | 36 / 17.5 | 53 |
| E Gadgeteer (traps, drones) | 96 | 1.85 | 1.60 | 1.08 | 0.090 | 1.55 / 2.48 | 36 / 17.5 | 54 |
| F Power user / zoner (floaty) | 92 | 1.85 | 1.50 | 1.12 | 0.075 | 1.35 / 2.16 | 37 / 18 | 61 |
| G Acrobat (fast faller) | 80 | 2.20 | 2.40 | 1.12 | 0.150 | 1.85 / 2.96 | 38 / 18.5 | 45 |
| H Skirmisher (air mobility) | 76 | 2.15 | 2.20 | 1.28 | 0.120 | 1.75 / 2.80 | 39 / 19 | 50 |

Airtimes [COMPUTED] with the 55%-in-4-frames jump.

### 11.10 Baseline move set (weight-100 all-rounder)

[CORRECTED: recomputed independently. "On shield" was exact, KO% agree within 5 points. The hitstun column now uses the new loop in 1.7; values at 50% and 100% moved by 0 to 2 frames.] "On shield" and KO% are [COMPUTED]. KO% = no DI, no player action, weight 100, stage from 11.8, from centre / from 10 u inside the ledge. Good DI adds about 11-14 percentage points to smash and b-air kills, and about 30 to a b-throw at the edge.

| Move | Active | Total | Land lag | Dmg | Angle | BKB | KBG | Hitlag | On shield | Hitstun at 0/50/100% | KO% centre / edge |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Jab 1 | 3-4 | 18 | | 2.5 | 361 | 20 | 25 | 7 | -11 | 8/10/12 | - |
| Jab 2 | 3-4 | 20 | | 2.5 | 361 | 20 | 25 | 7 | -13 | 8/10/12 | - |
| Jab 3 | 4-5 | 32 | | 4.5 | 361 | 45 | 95 | 8 | -23 | 24/33/36 | 284 / 216 |
| Dash attack | 8-12 | 38 | | 9 | 55 | 60 | 70 | 11 | -21 | 29/36/40 | 224 / 198 |
| F-tilt | 7-9 | 28 | | 9 | 361 | 35 | 90 | 11 | -12 | 21/34/39 | 187 / 144 |
| U-tilt | 6-10 | 28 | | 6.5 | 92 | 35 | 115 | 10 | -15 | 23/34/39 | 174 |
| D-tilt | 6-8 | 24 | | 6 | 75 | 45 | 60 | 9 | -12 | 22/28/34 | - |
| F-smash | 16-18 | 48 | | 16 | 361 | 30 | 100 | 16 | -21 | 26/40/48 | 95 / 71 |
| U-smash | 11-15 | 44 | | 14 | 88 | 35 | 97 | 15 | -23 | 26/38/46 | 103 |
| D-smash | 8-9, 17-18 | 44 | | 12 | 30 | 35 | 90 | 13 | -28 | 23/36/42 | 132 / 101 |
| N-air | 5-8, late 9-20 | 42 | 7 | 8 / 5 | 361 | 25 | 90 | 11 | -3 | 17/30/37 | 223 / 177 |
| F-air | 10-13 | 40 | 10 | 11 | 45 | 25 | 95 | 13 | -6 | 19/34/41 | 169 / 133 |
| B-air | 8-10 | 36 | 9 | 12.5 | 361 | 22 | 100 | 14 | -4 | 20/36/43 | 132 / 103 |
| U-air | 6-9 | 32 | 8 | 8 | 80 | 15 | 120 | 11 | -4 | 16/33/39 | 164 |
| D-air (meteor) | 14-17 | 48 | 14 | 12 | 275 | 20 | 90 | 13 | -9 | 17/34/40 | offstage |
| F-throw | - | - | | 8 | 45 | 60 | 60 | | | 28/35/38 | 293 / 219 |
| B-throw | - | - | | 10 | 45 | 65 | 70 | | | 32/37/41 | 194 / 141 |
| U-throw | - | - | | 7 | 90 | 70 | 62 | | | 32/36/39 | 243 |
| D-throw | - | - | | 6 | 75 | 70 | 45 | | | 30/34/36 | combo |

Auto-cancel windows: frames 1-3 and the last 25% of the aerial.

**Weight check, F-smash at the edge** (no DI / best DI) and U-smash:

| Weight | 75 | 85 | 95 | 100 | 110 | 125 | 135 |
|---|---|---|---|---|---|---|---|
| F-smash | 60 / 70 | 65 / 74 | 69 / 79 | 71 / 82 | 76 / 87 | 82 / 94 | 86 / 99 |
| U-smash | 87 | 93 | 100 | 103 | 109 | 118 | 125 |

**Scaling by archetype**

| | Startup | Total | Damage | Reach |
|---|---|---|---|---|
| Super-heavy | +25%, side smash +45% [CORRECTED 25 Dec, cast comparison] | +15%, side smash +30% [CORRECTED 25 Dec, cast comparison] | x1.4 | x1.3 |
| Heavy | +5-10%, side smash +20% [CORRECTED 25 Dec, cast comparison] | +5% [CORRECTED 25 Dec, cast comparison] | x1.2 | x1.15 |
| Medium | 1 | 1 | 1 | 1 |
| Light | -15-25% | -10-15% | x0.75-0.8 | x0.85 |
| Weapon user | +10-15% | +10% | x1.0, tip x1.25, close x0.8 | x1.4 |

Warning: damage counts twice, because it is also inside the knockback formula. A 24-damage F-smash with 30/95 kills weight 100 from the ledge at 40% [COMPUTED]. At 23 damage with 30/75 the same move kills at 64% (74% with DI), which is still early but fair for a 26-frame startup. So for heavy smashes use KBG 70-78. A 12-damage light F-smash with 30/100 kills at 100% from the ledge.

**Specials, starting templates**

| Type | Active | Total | Dmg | Notes |
|---|---|---|---|---|
| Fast projectile | 14-17 | 45-50 | 5-6 | low KB, max 2 on screen |
| Charge shot | 3 when stored | 31-55 | 5 to 24 | 110-frame charge, storable, stagger if hit |
| Trap / drone | 12 | 40 | 4-10 | max 1-2 placed, HP 8 |
| Command dash | 12-20 | 50 | 8-11 | -20 or worse on shield |
| Armor punch | 24-60 | 70-110 | 18-28 | armor from frame 8 |
| Reflector | 4 | 35 | 3 | 1.3x returned |
| Counter | 5-28 | 60 | 1.2x, min 9 | loses to grab |
| Recovery (up) | 5-9 | special fall | 6-10 | about 65-85 u total travel, invulnerable 3-6 on some |
| Ultimate | 10, freeze 40 | - | 35-45 total | must hit to start the cinematic, can be dodged |

### 11.11 Balance targets

| Target | Value |
|---|---|
| Kill range on W100 with good DI | smash 80-110%, kill aerial 110-140%, throws 150%+ |
| Clean hits per stock | 12-16 |
| Stock length | 50-80 seconds |
| Best combo off a grab at 0% | 25-35% |
| No infinite | same-move repeat must drop by the 3rd hit through staling and hitstun |
| Best unsafe-on-shield punish | anything at -15 or worse loses to grab or up smash |

Staling: use the 9 Ultimate slot values, fresh 1.05. Damage **and** knockback use the staled damage. (Our simplification. Ultimate puts only 0.3 of it into knockback. [CORRECTED: note added])

### 11.12 Move data shape

```json
{
  "id": "f_smash", "slot": "f_smash", "total": 48, "landing_lag": 0,
  "charge": {"frame": 6, "max": 60, "hold": 60, "mult": 1.4},
  "hitboxes": [
    {"id": 0, "frames": [16, 18], "bone": "hand_r", "offset": [6, 0], "radius": 5.0,
     "damage": 16, "angle": 361, "bkb": 30, "kbg": 100, "set_kb": 0,
     "hitlag": 1.0, "sdi": 1.0, "shieldstun": 1.0, "effect": "plasma", "sfx": "hit_heavy", "priority": 1}
  ],
  "autocancel": [], "armor": null, "invuln": null, "cancel": {"on_hit": [], "from": 0},
  "motion": [{"frames": [10, 16], "vx": 1.2}]
}
```
Hitboxes should be capsules swept between frames. Data must be reloadable while the game runs.

---

## 12. Rivals of Aether: what is different

| Topic | Rivals 1 | Rivals 2 |
|---|---|---|
| Shield | none | yes: 50 HP, drain 0.2083/frame, regen 0.0333/frame, plus part of damage dealt returns as shield |
| Universal grab | none | yes |
| Parry | active after 3 frames, for 8 frames. Recovery unknown on the wiki | active 6-13 vs hits, 3-13 vs projectiles. Attacker stunned 40-100 frames by distance |
| Ledge grab | none | yes [KNOWLEDGE] |
| KB formula | `BKB + KBG * percent * weight_adj * 0.12` | speeds in cm per frame |
| Hitstun | `mult * (BKB*(adj*2.4+1.6) + KBG*percent*adj*0.312)` | tumble at 26 cm/frame. Shieldstun `0.8*D + 1 + E` |

Sources: https://mizuumi.wiki/w/Rivals_Of_Aether/System , https://rivals-academy.pages.dev/library/glossary , https://dragdown.wiki/wiki/RoA2/System_Mechanics/Defense , https://dragdown.wiki/wiki/RoA2/System_Mechanics/Hitting_the_Opponent , https://tvtropes.org/pmwiki/pmwiki.php/VideoGame/RivalsOfAether

- In Rivals 1 the weight value works the other way: a higher `knockback_adj` = lighter. [SOURCED: https://rivalsofaether.com/player-variables/]
- Rivals 1 knockback is linear and does not include the move's damage. That makes moves far easier to tune. Smash's formula gives damage two jobs. [INFERENCE]
- Rivals has per-move hitpause as `base + scaling` (for example 6 + 0.10). [SOURCED: https://wiki.gbl.gg/w/Rivals_Of_Aether/Zetterburn]

What to borrow [INFERENCE]: a parry that visibly stuns the attacker, wall jumps for all, and one strong gimmick per fighter. What to skip: no-shield, no-ledge.

---

## 13. CPU opponents

### 13.1 What others do

- **Smash.** Levels 1-9 map to an internal 0-100 value: 0, 15, 21, 31, 42, 48, 60, 75, 100. High levels air dodge and perfect shield almost frame-perfectly. Ultimate's CPU chases offstage for edge-guards. AI difficulty was lowered in patch 1.2.0 after complaints. [SOURCED: https://www.ssbwiki.com/Artificial_intelligence]
- **Street Fighter 6 (CEDEC 2024, Naohiro Yasuhara).** Actions are "cards", grouped in tactical decks by situation. Higher level = more decks. A separate execution skill can make inputs fail. A pressure gauge lowers accuracy, more so at low levels. Level 6 has few tactics but clean execution, level 7 has better tactics but unstable execution. [SOURCED: https://automaton-media.com/en/news/street-fighter-6s-cpu-is-designed-to-feel-pressured-just-like-a-human-and-make-input-mistakes/]
- **SmashBot (Melee).** Strategies -> Tactics (edge-guard, recover, punish) -> Chains (exact button sequences). [SOURCED: https://github.com/altf4/SmashBot]
- **Machine learning.** Agents can beat professionals, but an outside expert put the reaction time of the first ones at about 33 ms. Adding human-like delay makes performance drop sharply unless the agent predicts ahead. [SOURCED: https://www.csail.mit.edu/node/2736 , https://arxiv.org/abs/1702.06230 , https://arxiv.org/pdf/1810.07286]. Not needed for us.

- **Sakurai, "Computer-Controlled Players" [SUB 221] [CORRECTED: added].** Reactions faster than a human feel extremely unfair (00:44). Ultimate's CPUs have a "reflex" delay so they cannot react at once (03:31). They read positions, status and tables of each move's reach and timing, also the opponent's (02:20, 02:41). They are tuned to attack more, and are weaker at defence as a result (03:52). A CPU that shields or dodges everything would be no fun (04:38).

### 13.2 Our design [INFERENCE]

This matches the points above: delayed perception, tables from hitbox data, block rate well under 100%.

The CPU outputs a **virtual controller**, the same input struct as a player. No cheating on physics.

1. **Perception.** Ring buffer of world states. The CPU sees the opponent as they were `reaction` frames ago, but its own state live. It moves the old position forward using the old velocity.
2. **Situation.** One of: neutral, advantage (opponent in hitstun or above), disadvantage, offstage recovery, edge-guard, ledge trap, on ledge, tech situation, ultimate ready.
3. **Tactic deck.** Each situation has 4-10 cards with a utility score: distance fit, frame advantage, percent (kill or combo), risk, repetition penalty, fighter personality weight. Pick by weighted random from the top 3.
4. **Chain.** Card -> input script, for example "dash, short hop, b-air, fast fall".
5. **Execution.** Timing error and drop chance. A pressure value (own percent, recent hits taken, last stock) increases both.

| CPU level | 1 | 3 | 5 | 7 | 9 |
|---|---|---|---|---|---|
| Reaction delay (frames) | 45 | 32 | 24 | 18 | 14 |
| New decision every (frames) | 40 | 28 | 20 | 14 | 10 |
| Timing error (+- frames) | 12 | 8 | 5 | 3 | 1 |
| Dropped inputs | 30% | 18% | 10% | 5% | 2% |
| Blocks a reactable attack | 5% | 20% | 40% | 60% | 75% |
| Parry attempt | 0 | 0 | 3% | 10% | 20% |
| Uses correct survival DI | 0 | 25% | 50% | 80% | 95% |
| Edge-guard depth | never | stage edge | ledge | offstage | deep |
| Cards available | 25% | 50% | 70% | 90% | 100% |

Level 9 stays at 14 frames (233 ms), near human visual reaction time [KNOWLEDGE: about 250 ms], so it feels strong but fair.

Must-have pieces, in build order:
1. **Recovery solver.** Simulate own drift + double jump + up special each 5 frames with the real physics code, and pick the latest safe moment. A CPU that dies on its own is the most visible failure.
2. **Spacing.** Auto-generated table per move from the hitbox data: reach box, startup, safety. The CPU then works for every fighter without hand-written ranges.
3. **Kill check.** Use the final-zoom simulation to pick kill moves when a hit would KO.
4. **Combo check.** After a hit, list moves whose startup + travel time is less than remaining hitstun.
5. **Anti-loop.** Halve the score of any card used twice in the last 5 picks.
6. **Personality file** per fighter: aggression, zoning, grab rate, taunt chance.

Free bonus: run CPU vs CPU matches headless overnight and log KO percent, stock length and move usage per fighter. That is our first balance tool, and a crash test.

---

## 14. Gaps and doubts

| Item | Status | What would settle it |
|---|---|---|
| Exact balloon formula | **Mostly settled** [CORRECTED]: calculator formula, within 1 frame of the observed table | frame count in the game; not needed for us |
| Vertical KO% in our simulation | U-tilt simulates at 181% on Mario weight. SW says it KOs at 160% | in-engine test on a ported dummy. Treat our vertical KO% as about 10-15% too high |
| Set knockback constant (p = 10) | **Settled** [CORRECTED] | SW Knockback page |
| DI max in Ultimate (9.74 deg) | two community sources agree [CORRECTED] | frame test in the game |
| Ledge intangibility total | **Settled**: formula + 19 frames [CORRECTED]. Open: why the quoted minimum is 23 and not 19 (perhaps a minimum airtime) | SW Edge page |
| Extra launch speed for fast fallers | The calculators add `5 * (gravity - 0.075)` to upward launch speed for tumble hits outside 70-110 degrees. Not in our rules. Add it if fast fallers drop out of diagonal launches too early [CORRECTED: added] | https://github.com/rubendal/Sm4sh-Calculator/wiki/Documentation , in-engine test |
| Tech roll and get-up frames | not found | UFD per-fighter pages, "misc" section |
| Mario n-air, f-air, d-tilt, d-smash KB values | not found | SW move pages |
| Grab frame data general range | only Bowser sourced (8 of 40) | UFD per-fighter pages |
| Rivals 1 parry recovery, DI angle, hitpause | not found | Rivals Academy sheet, Mizuumi System page |
| Patch age | Some extracts are 1-5 years old. Ultimate's last balance patch was 13.0.1 [KNOWLEDGE], so most should be final | UFD |

To read the pages directly, these hosts must be allowed in the session's network settings: www.ssbwiki.com, dragdown.wiki, ultimateframedata.com, kuroganehammer.com.
