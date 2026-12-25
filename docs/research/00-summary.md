# 00. Research brief: the 25 rules to build by

Checked 2026-12-25. This is the short version of files 01 to 07. If a number here and a number there differ, this page is wrong: tell the lead.

**Marks.** [SOURCED: link] = the page says it. [SUB nnn] = official English subtitles of Sakurai episode nnn, https://github.com/flossbud/sakurai-game-design/tree/main/episodes/transcripts . [TESTED] / [COMPUTED] = we ran it. [INFERENCE] = our own choice, tune it. **[file.section]** = where the detail is. 1 u = one game unit, f = frames at 60 per second.

## Design

1. **One or two words describe each fighter, and nobody else can do what they do.** Start neutral, then push a few traits as far as they still work. [SUB 206] [01.4]
2. **Danger sits right next to reward.** Every strong option has a visible, close-by risk. [SUB 006, 08:05] [01.3]
3. **Balance by making strengths and weaknesses bigger.** Too strong: lengthen the follow-through or shrink the hitbox, keep the signature power. [SUB 247]
4. **One attack button, one special button, plus a direction.** No motion commands. Damage adds up, the KO is a launch off the stage. [SOURCED: https://smashboards.com/threads/sakurai-talks-about-the-origins-of-super-smash-bros-in-latest-creating-games-video.518188/] [01.2]
5. **Never raise a losing player's attack or cut their knockback.** The meter may fill faster for them, and a visible handicap option is fine. [SUB 202]

## Combat numbers

6. **Knockback** `KB = (((p/10 + p*d/20) * 200/(w+100) * 1.4) + 18) * growth/100 + base`, `p` = percent after the hit. Launch speed `0.03*KB` u/f, minus 0.051 per frame. [SOURCED: https://kuroganehammer.com/Smash4/Formulas] It reproduces 8 measured Ultimate values. [COMPUTED] [03.1]
7. **Hitstun:** below KB 80, `floor(0.4*KB) - 1`. From KB 80, tumble plus the launch speed-up (up to 6x). It blasts off, then hangs. Within 1 frame of the game's observed values. [SOURCED: https://github.com/rubendal/SSBU-Calculator] [COMPUTED] [03.1.7]
8. **Hit freeze** `floor((damage*0.65 + 6) * move * element)`, max 30. 3% = 7 f, 15% = 15 f, 20% = 19 f. Electric x1.5, shield x0.67. [SOURCED: https://www.ssbwiki.com/Hitlag] Projectiles x0.7. [INFERENCE] [03.11.3]
9. **Feel constants:** jump start 3 f, 55% of the jump height in the first 4 f, input buffer 9 f. [SOURCED: https://www.ssbwiki.com/Short_hop , https://dragdown.wiki/wiki/SSBU/Movement , https://www.ssbwiki.com/Buffer] Ledge-run-off jump grace 4 f. [INFERENCE] [03.11.7, with ready jump values]
10. **Match:** 3 stocks, stage 160 u wide, blast zones x +-240, top 190, bottom -140. Smash attacks KO at 80-110% on weight 100. Ultimate meter 100 points: +0.35 per 1% taken, +0.25 per 1% dealt, nothing over time, kept through a KO. [INFERENCE, near https://kuroganehammer.com/Ultimate/Stages] [03.11.8]

## Animation

11. **Frame 1 of every action is already a big new pose.** No easing in. [SUB 036]
12. **The hit lands 1/4 to 1/3 into the move** (1/5 for the fastest), total under 60 f, and **the follow-through is the longest part**. [SUB 077]
13. **Draw the contact pose first.** Hit freeze turns it into the picture players remember. [SUB 062] [07.3]
14. **Snap between key poses, never let the engine blend them.** Hold a pose 2-3 f, move position, camera and effects every frame. [SUB 150] [INFERENCE for 2-3 f] About 110 poses per fighter. [07.5]
15. **First damage frame is an extreme pain pose.** The victim shakes, the attacker barely. Sideways on the ground, all directions in the air. Only the picture moves, never the hitbox. [SUB 047, 142]

## Visuals

16. **Shape before shader.** Tapered, angular forms look like anime, capsule limbs look like a mobile game with the same shader. Every fighter must read as a black shape at 64 px. [TESTED] [SUB 243] [05.1]
17. **Two main tones, a small third, one thin rim light.** Lit 50-65%, shadow 25-40%, deep shadow 5-10%. Shadow colours are chosen per material, not multiplied down. [INFERENCE, method SOURCED: https://www.4gamer.net/games/216/G021678/20140703095/index_2.html] [05.3]
18. **Each fighter carries their own light**, and lines vary: contour 0.8% of fighter height (1.5-6 px), thicker on the shadow side, inner lines half as thick and coloured. [SOURCED for the light: https://www.4gamer.net/games/216/G021678/20150317055/] [INFERENCE for widths]
19. **Keep background lightness out of L\* 45-65 behind the fight.** Red, cobalt and violet vanish there. Use at most 42 or at least 70. Things you can stand on stand out, everything else steps back. [TESTED] [SUB 030]
20. **Hit marks:** at the real contact point, solid shapes with a dark part, short, never covering the fighter, and moving on during the freeze. Only energy glows. [SUB 131] [02.4]

## Audio

21. **Loudness follows importance:** KO, hits and perfect shield, explosions, specials, dodges, whiffs, landings, walking. [SUB 032]
22. **Hits peak at once with a short tail.** The main body ends inside the freeze. The launch sound starts when the freeze ends. [SUB 167] [INFERENCE for the launch] [07.10]
23. **One theme, many arrangements, 130-170 BPM.** Use 144, 150 or 160, which give whole samples per beat. Music file -16 LUFS on a bus at -5 dB, match around -18. [SUB 025] [TESTED] [07.9, 07.12]

## Technical

24. **3D models under a flat 2D look, gameplay strictly 2D.** Beat 2D cut-out parts in our side-by-side test. [TESTED] [06.2] Godot 4.8 (4.7.2 as retreat), Forward+ first; Compatibility has no HDR 2D. [SOURCED: https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html] [06.4]
25. **Own simulation at 60 fixed ticks, whole frames only.** No CharacterBody2D, no seconds, no engine particles for main effects. Freeze is a counter per fighter. Stats and moves in JSON (schema 03.11.12), CPU players use the same input data as people and react after 14 f or more. [INFERENCE, CPU delay backed by SUB 221] [06.6, 03.13]

## Needs a decision or an action

| What | Who | Why now |
|---|---|---|
| OK for 3D models under a 2D look | User | The brief says "2D cel-shaded". Everything in Visuals and Technical hangs on it. Show `img/06-test-3d-cel.png` next to `img/06-test-svg-cutout.png` |
| Allow the Godot download (engine and export templates) | User | Godot is not on this machine. Stage 2 cannot start without it |
| Play each build and listen to the sound | User | Nobody can judge real-time feel or sound quality inside this container |
| Name and look-alike check for the pitch | Lead | Not done yet. For an alien with jetpack and blaster, see the Crypto row in 04 section 9 |

## Least certain

- All [INFERENCE] numbers are starting values. No one has played them.
- Vertical KO percents are probably 10-15% too high in our simulation. [03.14]
- The look is proven on rough test dummies only. A human face, hair and cloth in 3D are untested. [06.12]
- Exact shake sizes and hit-mark timing were not found in any text. They need frame-by-frame viewing of the videos. The Xrd shade threshold is now known: 90 degrees, shifted per vertex. [05.2.3] [CORRECTED]
- How much of all this was really opened, and how much is search text: see `RESEARCH_AUDIT.md`.
