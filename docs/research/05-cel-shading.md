# 05. Layered cel shading with a premium look

Research notes for building. Date: 2026-12-25.

## 0. How to read this file

**What was and was not checked.** Direct page access was blocked in this session (Godot docs, ggxrd.com, Game Developer, Epic's forum all failed), so every `[SOURCED]` claim comes from search-engine excerpts and summaries of the linked page, not from reading the whole page. No video was watched. Confirm a sourced number on the page before quoting it in public.

**[CORRECTED] Audit, 2026-12-25.** Two of the main sources have now been read in full as transcripts, not as excerpts: the Guilty Gear Xrd art talk and the Hi-Fi Rush toon rendering talk. See section 2.3. Everything else in this file is still excerpt only.

**Marks**
- `[SOURCED: key]` = the linked page says this, as seen in search excerpts. Keys are in section 11.
- `[KNOWLEDGE]` = background knowledge, not checked.
- `[INFERENCE]` = our conclusion or a starting value we made up.
- `[TESTED]` = we ran it here. The shader code in section 7 was compiled and rendered as GLSL ES 3.00 in headless Chrome with a small converter. **It has not been run in Godot**, because Godot is not installed yet.

**[CORRECTED] Fact-check pass, 2026-12-25: which parts of this file still hold.** Note 06 tested drawn 2D parts against procedural 3D and picked 3D. So:
- Sections 1, 3, 4, 5, 6, 8, 9 and 10 (tones, colours, lines, values, timing, tests) apply to both routes. **They are the look standard, also for the 3D fighters.**
- Section 7 (2D part shaders, CanvasGroup) is now the **fallback**, used only if the 3D look is rejected.
- In 3D, the `form` and `ctrl` maps become per-vertex data (shade bias, ink width, shine), which is what Xrd does (section 2.1).

---

## 1. The rules to build by, most important first

1. **Shape comes before shader.** We rendered the same shader on two sets of body parts (picture below). Capsule limbs still look like a mobile game with every effect switched on. Tapered limbs with flat, angular light planes look like anime. Spend art time on silhouettes and light planes first. `[TESTED]`
2. **Two main tones, a third only in occlusion, highlights as drawn shapes.** Lit, shadow 1, shadow 2, highlight. No soft gradients inside a form.
3. **The artist chooses the shadow colour.** Store the shadow colour per material. Never use `base * 0.6`.
4. **Every fighter carries their own key light.** It mirrors with facing and is tuned to the idle pose. The stage only controls the rim, the bounce and a light tint.
5. **Simplify the normals.** One clean shadow edge per body part. Edit normals to serve the drawing, not to be correct.
6. **Paint a shade bias.** Under chin, armpit, inner thigh, behind belt: always dark. Face: nearly always lit.
7. **Contour about 0.8% of fighter height, never uniform.** Thicker on the shadow side, thinner on the light side. Inner lines are half as thick and coloured from the material.
8. **The rim is thin, one-sided and fades out by the hips.** A rim all the way round looks like a sticker.
9. **Keep stage lightness out of 45-65 (CIE L\*) behind the fight.** Saturated red, cobalt and violet all sit near L\* 50 and vanish there in greyscale. `[TESTED]`
10. **Contrast order: fighters, then projectiles, then solid platforms, then near background, then far background.** `[SOURCED: FORNACE]`
11. **Glow surrounds an energy source, it never replaces its shape.** The source keeps hard edges and flat tones; only pixels above 1.0 bloom.
12. **Pose in steps, move in 60 fps.** Draw poses held for 2-6 frames; position, camera, effects and input stay at 60. Shading changes with the pose, not between poses.
13. **Swap drawings, do not only rotate them.** New hands, heads and foreshortened limbs for key poses. Pure bone tweening is the strongest "cheap 2D" signal people name.
14. **Impact frames are rare.** Finishers and ultimates only, 2 frames, never more than 3 flashes a second.
15. **Judge every asset at gameplay size, in greyscale, on the brightest and the darkest stage.**

![Same shader, two sets of body shapes](img/05-same-shader-two-shapes.png)

*Left pair in colour, right pair the same frames in greyscale. Identical shader, light and outline settings; only the part shapes, light planes and painted masks differ. This is rough test geometry, not character art. In greyscale the red armour nearly disappears against the mid-blue stage: only the contour saves it.*

---

## 2. What the references actually do

### 2.1 Guilty Gear Xrd (the main model)

| Technique | Detail | Mark |
|---|---|---|
| Two-tone threshold | Above the threshold = lit, below = shade. "either lit, or not", no value in between | [SOURCED: 4G-A, GG-PDF] |
| Two colour textures | Base = lit colour. Tint texture = how it darkens in shade. Shadow = base x tint. Colour choice stays with the artist | [SOURCED: GG-PDF, UNITY-GG] |
| Own light per character | A dedicated light vector per character that flatters the idle pose. Shading does not change with facing. In cutscenes the light moves every frame | [SOURCED: GG-PDF, 4G-GDC, 4G-B] |
| No self-shadowing | Dropped: big anime hair cast odd shadows on neck and shoulders | [SOURCED: 4G-GDC] |
| Edited normals | Face and head by hand. Clothing and hair take normals from simpler shapes (a tool called Gator) | [SOURCED: 4G-GDC, 4G-A] |
| No normal maps | Detail comes from extra vertices, about 40,000 polygons per character | [SOURCED: 4G-A, https://game.watch.impress.co.jp/docs/news/20150307_691725.html] [CORRECTED: number and second source added] |
| Vertex colour R | Shade threshold offset. 1 = standard, darker = shades sooner, 0 = always shade. Hand-made occlusion | [SOURCED: 4G-A p2] |
| Vertex colour G | How much the outline grows with camera distance | [SOURCED: 4G-A p2] |
| Vertex colour B | Outline depth (Z) offset | [SOURCED: 4G-A p2] |
| Vertex colour A | Outline thickness. 0.5 = standard, 1 = maximum, 0 = no line | [SOURCED: 4G-A p2] |
| ILM (control) texture | R = highlight strength, B = highlight size, alpha = inner lines, G = shade control. Community decoding; sources disagree on G | [SOURCED: SCRIBD-GG, GTSHADER] |
| Contour | Inverted hull: an enlarged, flipped copy behind the model. All Arc 3D fighters since Xrd use it | [SOURCED: ASW-LINE] |
| Inner lines | Drawn as straight horizontal and vertical beams in the texture, with UVs lined up to them, so they stay sharp up close. Line weight comes from the UV layout | [SOURCED: GG-PDF, 4G-GDC] |
| Smoke and dust | Not lit; shading painted in. Dust was modelled frame by frame | [SOURCED: 4G-A, 4G-B] |
| Animation | No interpolation, every pose keyed by hand, no physics. Rendered at 60 fps. Hold length set per pose in the move script | [SOURCED: 4G-B, 4G-GDC, CGW-ASW, https://game.watch.impress.co.jp/docs/news/20150307_691725.html] [CORRECTED: "about 15 poses a second" removed as a fact. It rests on one unclear Wikipedia hit and no developer source] |
| Imperfection | "the secret is to deform the mesh every key frame" | [SOURCED: GG-PDF excerpt] |

**Take from it:** threshold + bias + artist shadow colour + own light + coloured inner lines + variable contour + stepped poses.
**Change for 2D:** no vertex colours, so bias and highlight live in a mask texture. The inverted hull becomes a widened silhouette behind the whole fighter.

### 2.2 The others

| Work | Useful fact | Use it as |
|---|---|---|
| Dragon Ball FighterZ | Measured: camera, UI and background at 60 fps, characters at about 10-20 poses a second [SOURCED: GN-DBFZ]. Uses limited animation because more frames would look more 3D [SOURCED: GAMESTAR] | Upper and lower limit for our hold lengths |
| Guilty Gear Strive | A system to override shading on single body parts and weapons, even when physically wrong [SOURCED: UE-STRIVE] | Per-part light override for ultimates and win poses |
| Orbitals (2026, sci-fi retro anime) | Moving cel parts and effects stepped at about 12 fps, some at 6. Bloom masked so the glowing surface stays cel-shaded and the glow surrounds it. Film grain, halation, slight chromatic aberration as last pass [SOURCED: UE-ORB] | Closest match to our theme. Study it so we do **not** look like it |
| Hi-Fi Rush | Simple two-tone lit/shade from a key light (two key lights were needed in the end [CORRECTED]). Comic shader: halftone dots in light, hatching in shade. Coloured shadows by zone, not black. Whole world is toon, 60 fps [SOURCED: HFR-80, HFR-NOTES] | Shadow colour set per stage zone |
| Skullgirls | About 5 greys drawn as a shading layer over line art, merged with colour by a shader because plain grey "looks muddy". Shading is done by clean-up artists, not animators [SOURCED: SG-CLEAN]. Palettes give each area a colour range and allow cool highlights with warm shadows [SOURCED: SG-PAL] | Proof that shadow colour must be a ramp, not grey multiply |
| Ori 2 | Close to 30,000 hand-painted light-direction maps. Six directions per asset, combined into a pseudo normal map. Scripted versions looked artificial [SOURCED: ORI-INV, ORI-TG] | Our baked normals need hand correction, not only a generator |
| Dead Cells | 3D models rendered to 2D sprites to avoid redrawing [SOURCED: DC-GD] | Fallback pipeline if 2D parts fail |
| Hades | Moved from painterly to pen and ink, partly because it was faster to produce [SOURCED: HADES-MCV]. 3D models rendered into large sets of 2D frames [SOURCED: HADES-STEAM, quoted in a forum] | Bold ink shapes save time and look expensive |
| Cuphead | Drawn on paper, animated on ones at 24 fps, watercolour backgrounds, grain scanned from real film [SOURCED: CUP-UNITY, CUP-DT] | Ink characters against a soft painted background: two different surfaces separate layers |
| Hollow Knight / Silksong | Foreground, middle, background; foreground is often black silhouettes [SOURCED: HK-MED]. Silksong layers sit on a real Z axis [SOURCED: SILK-80] | Black foreground shapes at the frame edge |
| Rayman Legends | Added dynamic light that brightens or silhouettes characters [SOURCED: RAY-WIKI, cut-off excerpt] | Not enough detail found to copy |
| Spider-Verse | Mostly on twos. Smears instead of motion blur. Smears and ink lines worked for one, maybe two frames, longer was distracting. Colour split instead of depth blur [SOURCED: SV-CB, SV-FX] | Smear length limit |
| Promare (Trigger) | Designs and colours kept as simple as possible because of CG. Fire is pink and green so it reads as unusual [SOURCED: TRIG-AH, TRIG-OTA] | Give each energy type a colour nobody expects |
| Rivals of Aether 2 | Team said readability problems with some palettes got worse in the new 3D style [SOURCED: RIV2-FAQ]. No shader breakdown found | Test palettes for readability, not only beauty |
| Dan Fornace (Rivals) | Contrast and saturation ranked: characters, projectiles, solid stage, near background, far background. Black outlines also help [SOURCED: FORNACE] | Section 4 |
| Sakurai | Draw the light, not the object [SOURCED: SAK-NL]. One search summary also credits him with raising highlight contrast on dark figures; a second search did not find that in the article, so treat it as unconfirmed. Flashy effects must not outshine the characters [SOURCED: SAK-GN] | Dark villains need bright highlights |
| Smash Ultimate | Crisp shading reads better when zoomed out; lighting adapts to camera distance [SOURCED in note 01: https://www.famitsu.com/news/201909/09182823.html] | Zoom-dependent line and light settings |
| TV anime paint | Standard set: base, highlight, shadow 1, shadow 2, plus a near-black shadow for eyes and heavy lines [SOURCED: BONE-X] | Exactly our band count |

### 2.3 Two talks read in full [CORRECTED: added by the audit]

**Guilty Gear Xrd** (Junya Motomura, GDC 2015). [READ: XRD-TALK]

Confirmed as written in 2.1: lit or not with nothing between, base x tint texture, own light per fighter, no self-shadowing, edited normals with Gator, no normal maps, about 40,000 triangles, one vertex colour channel for the shade threshold and three for the outline, inverted hull, inner lines as straight beams, no interpolation, no simulation, mesh deformed on every key.

New, and useful for us:
- **The base threshold is 90 degrees** between surface and light, shifted per vertex. That is the number file 00 called "not found". Per-fighter values were not given.
- **The outline shell uses its own, automatically computed normals,** separate from the hand-edited shading normals. If we edit normals, keep both sets, or the outline tears.
- **The light set is the same on every stage.** They did not want a move to look different from stage to stage. Backgrounds are pre-baked. So our stage tint and rim must never move the main shadow edge.
- **Shadow colour tells the material.** Less solid means lighter shade, tinted by what is inside: skin goes red.
- Three textures per fighter, one 2K and two 1K. Highlights reuse base and tint colour. The threshold also hand-paints the shadows that self-shadowing would have made.
- Shapes that change a lot, such as Milia's hair and Zato's shadow, are several meshes switched in turn. Jump smoke is a new mesh for every frame.

**Hi-Fi Rush** (Kosuke Tanaka and Takashi Komada, GDC 2024). [READ: HFR-TALK]

- **Faces do not use vertex normals.** Three reasons: no smooth curve, the shadow breaks when the face moves, artists cannot steer it. Instead: turn a light around the head in 5-degree steps, bake 36 shadow pictures, retouch them by hand, merge them into **one threshold texture**. In the game, the horizontal angle between head and light decides which part is lit, mirrored for the other side. Method first shown by miHoYo in 2018. **Best candidate for our faces.** [INFERENCE]
- **Soft falloff is what looks like a 3D engine.** Light fades in cut-out steps, dots or lines instead.
- Shadow colours come from hand-painted colour volumes placed in the level. Character light and stage light are two separate systems.
- The player and giant bosses each get their own shadow-only light. The other characters get soft capsule shadows, which would look wrong in a realistic game but pass in this style.

---

## 3. Fighter shading spec

All numbers here are `[INFERENCE]` starting values, tuned once against our test render, unless marked.

### 3.1 Tone bands

| Band | Share of the body | Edge | Notes |
|---|---|---|---|
| Lit (base) | 50-65% | - | Clean flat colour |
| Shadow 1 | 25-40% | Hard, 1 px anti-aliased | Below about 20% the figure reads as flat vector art; our first test had clearly too little (judged by eye) |
| Shadow 2 | 5-10% | Hard | Occlusion only: under chin, armpits, behind belt, gaps between fingers |
| Highlight | 1-4% | Hard, drawn shape | Metal, visor, hair, polished armour. Never on skin except nose and lip |
| Bounce | 2-5% | Hard | Only inside shadow 1, on the underside, in the stage colour |
| Rim | 1-3% | Hard | Stage back light |

Gradients are allowed in one place only: a slow head-to-feet tint across the **whole** figure (feet x (0.80, 0.80, 0.93)), never inside a part.

### 3.2 Shadow colours: formula

Work in OKLCH (lightness L, chroma C, hue H). `[TESTED]`: computed by script. Where a colour did not fit sRGB, chroma was lowered until it did.

```
shadow1: L * r,        C * 1.00,  hue moved 14 degrees
shadow2: L * r * 0.74, C * 0.88,  hue moved 24 degrees
r:       skin 0.86 | cloth, white 0.80 | saturated paint 0.76 | metal 0.68
hue move: H from 25 to 115 (skin, orange, yellow) -> toward RED
          every other hue                       -> toward BLUE-VIOLET (285)
neutral (C < 0.03): force C = 0.035 (shadow2: 0.045), H = 285, so white and grey get violet shadows
highlight: L + 0.14 (max 0.98), C * 0.5, hue 10 degrees toward yellow (95)
line:      L = 0.20 + 0.12 * L, C = min(C * 0.6, 0.08), shadow2 hue
```

| Material | Lit (L\*) | Shadow 1 | Shadow 2 | Highlight | Inner line |
|---|---|---|---|---|---|
| light skin | `#f2b48c` (78) | `#d08c75` (65) | `#91574e` (43) | `#ffeedf` | `#45221d` |
| dark skin | `#8d5638` (42) | `#7a3f31` (34) | `#542220` (21) | `#a38975` | `#391918` |
| white cloth | `#f4f2ee` (96) | `#b1b1ca` (73) | `#747491` (50) | `#f9f8f6` | `#303041` |
| hero red | `#e8402f` (53) | `#aa0235` (36) | `#6f022f` (22) | `#e99a7e` | `#461221` |
| cobalt | `#2f6bff` (50) | `#422bcc` (32) | `#35018e` (19) | `#71a8eb` | `#241e4b` |
| violet | `#8a4bff` (49) | `#5415d4` (32) | `#360191` (19) | `#b893e8` | `#241f4b` |
| teal | `#18c7b2` (72) | `#0a8788` (51) | `#025860` (34) | `#aee8d4` | `#013237` |
| yellow | `#ffcf33` (85) | `#c28505` (60) | `#895202` (40) | `#fff9e2` | `#452700` |
| lime | `#8fe04a` (82) | `#00a43e` (59) | `#046b40` (39) | `#e7ffb8` | `#01381f` |
| gunmetal | `#4a5266` (35) | `#2b2b3f` (18) | `#191929` (9) | `#747b85` | `#21212c` |

The shader makes shadow 2 as `shadow 1 x deep_mul`, which lands close to this table; paint the exact value only where it matters.

Checks: lit to shadow 1 should be 12-25 L\* apart. Below 10 the shading disappears at normal zoom. Yellow must go to amber, never to green. Dark skin steps are small (8), so give dark-skinned and dark-suited fighters stronger highlights and rim.

### 3.3 Lines

| Line | Width | Colour |
|---|---|---|
| Outer contour | 0.8% of on-screen fighter height, clamp 1.5-6 px. x1.5 on the shadow side, x0.5 on the light side | One deep violet-navy, about `#130d24`. Not pure black |
| Part overlap (arm over chest) | Half the contour, only where the tones on both sides match | Material line colour |
| Inner detail (seams, fingers, mouth) | 0.3-0.5% of height, tapered at both ends, with gaps | Material line colour |
| Cloth and hair edges in light | None. Let the tone change do it | - |

At 240 px tall the contour is about 2 px. At the shared default size of 180 px (note 03 section 11.1) the rule gives the 1.5 px minimum, so compare 1.5 and 2 px in the first test. [CORRECTED: scale added] In our first test 1.2% plus a wide rim looked heavy and toy-like; 0.8% did not. `[TESTED, one opinion]`

### 3.4 Rim, highlight, bounce, contact shadow

- **Rim:** 0.7% of height, on the side **away** from the key light, from slightly above. Full strength at the head, gone at the hips. It comes from the finished silhouette, so joints never show it. Note 02 had the rim on the key-light side and now follows this rule [CORRECTED], because in our render a rim on a lit white sleeve barely showed and a rim on shaded blue and grey did.
- **Rim colour** belongs to the stage (sunset stage = amber, ice moon = cyan). Player identity uses the HUD, not the rim.
- **Highlight shape:** a drawn diamond, streak or broken bar. A round blob from the light formula is the "candy" look. Animate by swapping or hiding it per pose.
- **Bounce:** stage floor colour at 35%, only in shadow 1, only on surfaces facing down.
- **Contact shadow:** flat ellipse, one tone, floor-shadow colour (never black). Width 0.9 x stance, height 0.16 x width, opacity 0.55 on the ground, fading to 0.15 at 1.5 body heights. Plus a 3-4 px dark core under each planted foot. The ellipse tells the player where they will land, so keep it on all platforms.

### 3.5 Material classes (this is what stops "plastic")

| Class | Shadow 1 | Highlight | Extra |
|---|---|---|---|
| Matte cloth | Big calm shapes | none | 2-3 fold wedges in shadow 2 |
| Hard armour | Straight, angular planes | Sharp streak next to an edge | Thin light line along bevels |
| Dark metal | Nearly black | Two streaks, one cool, one warm | High contrast |
| Glass, visor | Inverted: dark on top, light below | Hard diagonal bar | No inner lines |
| Skin | Soft-cornered shapes, small step | none | Face shadow drawn by hand per head drawing |
| Hair | 3-5 big locks, pointed | Broken bar | No strands |
| Energy | Unshaded, 3 flat tones: white core, hue, deep hue | - | Value above 1.0, the only thing that blooms |

---

## 4. Value, saturation and depth budget

Extends and tightens the value table in note 02 section 5.2 (that one allows backgrounds up to 50-55, which our test shows is too close to saturated reds and blues). `[INFERENCE]` except the ranking `[SOURCED: FORNACE]`.

| Layer | L\* | Chroma (OKLCH) | Contrast inside the layer | Lines | Haze mix | Blur at 1080p |
|---|---|---|---|---|---|---|
| Sky, nebula | 25-42 or 75-92 | up to 0.10 | 15 | none | 0.80 | painted soft |
| Far (planet, city) | 28-42 or 72-88 | 0.08 | 15 | none | 0.65 | 3-4 px |
| Mid (station, ships) | 25-40 or 70-85 | 0.07 | 20 | tone edges only | 0.45 | 1.5-2 px |
| Near, behind platform | 20-38 | 0.06 | 25 | thin, one tone darker | 0.20 | 0-1 px |
| Platform side | 20-35 | 0.05-0.08 | 25 | coloured, 1.5 px | 0 | 0 |
| Platform walkable edge | 80-95 | 0.03-0.08 | - | crisp | 0 | 0 |
| **Fighters** | full 10-98 | 0.12-0.25 | 60+ | ink contour | 0 | 0 |
| Projectiles | core 95+ | up to 0.28 | 50 | dark edge | 0 | 0 |
| Foreground frame | 4-10 | 0.02 | 5 | none | 0 | 4-8 px |

- **The dead zone.** Behind the area where fighters move, avoid L\* 45-65. Red 53, cobalt 50 and violet 49 all live there. Our test stage measured 40-61 behind the fighters and the red armour merged in greyscale. Choose per stage: **deep** (at most 42) or **high-key** (at least 70, low chroma). High-key is the better way to be "bright and heroic".
- **Haze:** `layer = mix(layer, haze_colour, h)` with the table's `h`. Haze colour = sky colour at the horizon, never grey. Lerp in one direction only: farther is closer to the haze colour in lightness, chroma and hue.
- **Saturation budget:** about 60% calm, 30% medium, 10% full chroma, and the full-chroma share belongs to fighters, projectiles and damage numbers. A strongly coloured accent in the background sits above head height or is dropped.
- **Different surface:** fighters are inked and flat. Backgrounds are painted, line-free and textured. This separates them even at equal brightness.
- **Parallax must not carry contrast:** moving high-contrast detail behind the fight looks like a hit effect.

### Bloom and finish

- Project setting HDR 2D on, glow threshold 1.0. A 4.4 developer log reports that without HDR 2D any plain white glowed even at threshold 1.0, and used values of about 1.3 for glowing parts [SOURCED: GODOT-GLOW].
- Only energy materials exceed 1.0: idle trim 1.2, projectile core 1.6, ultimate 2.5. White cloth stays below 1.0 (ours is 0.96), so it never blooms.
- Bloom radius small (first 3 levels), intensity 0.3-0.5. If the shape of the source is unreadable with bloom on, the bloom is too strong.
- Final pass, all subtle: grade per stage, 2-3% grain stepped at 12 fps, corner darkening of at most 8%. Colour split only for 4-6 frames on a KO. No depth blur on the play plane.

---

## 5. Timing that belongs to the look

| Item | Value at 60 fps | Mark |
|---|---|---|
| Pose hold, idle and walk | 4-6 frames | [INFERENCE], within the 10-20 poses a second measured for FighterZ [SOURCED: GN-DBFZ] |
| Pose hold, startup and follow-through | 2-3 frames | [INFERENCE] |
| Contact pose | held for the hit freeze (see note 02) | - |
| Cloth, hair, antennae | step every 5 frames (12 a second) | [INFERENCE], same rate as Orbitals [SOURCED: UE-ORB] |
| Smear drawing | 1 frame, 2 for a very heavy weapon. Never on the contact frame | [CORRECTED: was 2-5 frames, taken from film timing. Our strikes last 2-4 frames in total, so note 07 section 4 wins] [INFERENCE] |
| Impact frame | 2 frames: black body with white line, then white body with black line. Finisher or ultimate only | [INFERENCE]. One weak source gives 1-3 frames [SOURCED: IMPACT-ARH] |
| Hit tint, normal hit | victim 45% toward the attacker's effect colour on frame 1, 20% on frames 2-3 | [INFERENCE] |
| Hit tint, heavy hit | dark navy 60% on frame 1, pale effect colour 70% on frames 2-3, then off | [INFERENCE], follows "alternate light and dark, never plain white" from note 02 (episode 223) [CORRECTED: was 221] |
| Flash safety | at most 3 light/dark changes a second over a large area. "Screen flash effects" slider | [KNOWLEDGE], naming advice [SOURCED: GAG] |

- Held poses are visual only. Hurtboxes, movement and input run every tick.
- Light direction may change only when the pose changes. A shadow edge sliding between poses gives the puppet away.

---

## 6. What makes 2D art look like a mobile game, and the fix

Forum discussions name these causes for "Flash-like" or "cheap": flat drawings tied to bones (paper doll), automatic in-betweens with even timing, very clean lines, thick outlines with two-tone shading, over-bright artificial colour, and characters that do not match the background. Some posters add that mobile games trained people to read the style as cheap [SOURCED: ERA, ERA-TRAD, GAF]. The rest of the table is `[INFERENCE]`.

| Tell | Why it reads cheap | Counter-measure | Pass test |
|---|---|---|---|
| Uniform outline | Automatic stroke, no light in it | Taper by light direction, coloured inner lines, gaps in lit cloth | Width ratio of shadow to light side at least 2:1 |
| Capsule and circle limbs | Vector primitives, no anatomy | Tapered limbs, off-centre bulge, angular planes, big gloves and boots | Black silhouette names the fighter at 64 px |
| Default gradients | Shading by tool, not by decision | Flat bands. One gradient over the whole body only | No soft gradient inside any part |
| Grey or black shadows | Looks dirty, no light colour | Section 3.2 hue shift | Shadow hue differs by at least 10 degrees |
| Round white shine | Candy, bubble or gem look | Drawn highlight shape, only on hard materials | No oval highlight anywhere |
| Glow on everything | Hides weak shapes, lowers contrast | Only energy above 1.0. At most 5% of the frame blooms in neutral play | Turn bloom off: the picture must still work |
| Pillow shading | Light from the viewer, no direction | One key from upper front, one rim from behind | Light direction can be named from one part alone |
| Low value order | Everything equally bright and saturated | Section 4 table | Greyscale at 320x180: find all fighters in 1 second |
| Puppet tweening | Parts slide at constant speed around pins | Stepped poses, drawing swaps, mesh change on key poses, overlap 2-4 frames late | Step through: silhouette changes on every held pose |
| Visible joint circles | Shows the rig | Joints under pads, cuffs, belts; tone continues across the joint | No round elbow or knee |
| Straight front or perfect side view | Easy to rig, no depth | Three-quarter view, far limbs smaller and one tone darker | Far arm and near arm differ |
| Same stroke on hero, stage and UI | Sticker sheet | Ink on fighters, paint in backgrounds, own language for UI | - |
| Mirror symmetry | Asset-flip look | One asymmetric design feature per fighter | - |
| Even detail everywhere | No focus | Detail at face, hands and signature item; calm torso and legs | Squint: eye goes to the face or weapon |
| Big head, big eyes, tiny body | Typical casual-game proportions | Head slightly large so it reads when zoomed out (5-6.5 heads tall), but adult limbs, hands and jaw | - |
| Particle confetti | Stock effects | Few, large, drawn shapes with hard edges | - |
| Rounded, glossy buttons with drop shadows | App-store UI | Flat, angled panels, strong type, no bevel | - |

---

## 7. Shader recipe for Godot 4

### 7.1 Which route

| Route | For | Against | Choice |
|---|---|---|---|
| Godot `Light2D` + `light()` | Built in. `light()` replaces the default lighting; normal maps go to `NORMAL_MAP` [SOURCED: GODOT-CI] | Runs per light, so two lights give extra bands. Stage lights would control the face. Flipped sprites had reversed normals (issue 70517, closed for milestone 4.0) [SOURCED: GODOT-FLIP] [CORRECTED: status added] | Only for stage props |
| **Own light in `fragment()`** | One light per fighter, full control, same result everywhere | We pass light data ourselves | **Fighters** |
| Shading painted into drawings | Best per frame | Every pose needs its own drawing; light cannot change | Face drawings and special poses |

So: own light, plus hand-painted bias, plus painted faces. Xrd made the same choice with a light per character.

### 7.2 Files per fighter

One atlas layout, four textures, all parts at 2x size of 1080p default zoom.

| File | Channels | Import |
|---|---|---|
| `base` | RGB lit colour, A coverage | colour, lossless, mipmaps on |
| `shade` | RGB absolute shadow 1 colour | colour, lossless, mipmaps on |
| `form` | R, G = normal (x right, **y up**, 0.5 = flat), B = inner-line coverage | data, lossless, mipmaps on, no "fix alpha border" |
| `ctrl` | R = highlight strength (drawn shape), G = shade bias (0.5 neutral; 1 always lit; 0.18 or lower never lit: shadow 1 where the surface faces the light, shadow 2 where it faces away), B = highlight size (1 = shape comes only from the mask) | same as `form` |

- Store the **absolute** shadow colour, not a multiplier. It behaves the same with HDR 2D on or off, and each palette can choose freely.
- Since our art is made in code, one generator writes all four from the same shapes.

**Making the normals**
1. Give each part a left and right outline. Position across the part `d` runs from -1 to 1.
2. Hard parts: three flat planes. `d < -0.42`: nx = -0.80. Middle: nx = 0.10. `d > 0.5`: nx = 0.80. This is the setting in our better test.
3. Soft parts: `nx = 0.95 * d`, but keep the shadow edge a single clean curve.
4. No roll-off at the ends of a limb. Otherwise each joint gets its own shadow edge and shows the rig.
5. Add a slight bend (5-8 degrees) inside each flat plane. A perfectly flat plane jumps from lit to dark in one frame while rotating.
6. Then edit by hand with the bias mask: chin, armpits, face.

### 7.3 Nodes

```
Fighter (Node2D, view only)          reads the simulation; no CharacterBody2D [CORRECTED, see note 06 section 6]
+- VisualRoot (Node2D)               scale.x = facing, hit shake, squash
   +- Skeleton2D                     bones only, stepped poses
   +- Body (CanvasGroup)             group.gdshader, own material per fighter
      +- FarArm, FarLeg, Torso, ...  Sprite2D parts, part.gdshader, one shared material per fighter
```

- Keep parts **flat** under the CanvasGroup and copy bone transforms onto them, so draw order can change per pose.
- Change draw order with node order, not `z_index`: users report that children with a changed z_index drop out of the group's shader [SOURCED: GODOT-CGZ].
- `fit_margin` and `clear_margin` default to 10 [SOURCED: GODOT-CG]. Set both to at least `outline_px * 1.5 / zoom + 2`.
- Flip with `VisualRoot.scale.x = -1`, not `flip_h`. The shader's axes come from the node transform, so mirroring is handled.
- Per-instance uniforms work in 2D since 4.4: scalar and vector types only, no textures, at most 16 [SOURCED: GODOT-INST]. Use them for per-part overrides.

### 7.4 Part shader: tone bands, highlight, bounce, inner lines

```glsl
shader_type canvas_item;
render_mode unshaded; // we light in fragment(); Light2D/light() is not used on fighters

uniform sampler2D shade_tex : source_color, filter_linear_mipmap, repeat_disable; // absolute first-shadow colour
uniform sampler2D form_tex : filter_linear_mipmap, repeat_disable; // RG = normal (x right, y up), B = inner-line coverage
uniform sampler2D ctrl_tex : filter_linear_mipmap, repeat_disable; // R = highlight strength, G = shade bias (0.5 neutral), B = highlight size

group_uniforms light;
uniform vec3 key_dir = vec3(0.42, -0.62, 0.66);   // canvas space: x right, y DOWN, z to viewer; normalised by script
uniform vec3 bounce_dir = vec3(-0.35, 0.90, 0.25);
uniform vec3 bounce_col : source_color = vec3(0.32, 0.55, 0.85);
uniform float bounce_amt : hint_range(0.0, 1.0) = 0.35;
group_uniforms ramp;
uniform float t_shade : hint_range(0.0, 1.0) = 0.62; // below this = shadow 1
uniform float t_deep : hint_range(0.0, 1.0) = 0.20;  // below this = shadow 2 (occlusion only)
uniform float bias_strength : hint_range(0.0, 1.0) = 0.60;
uniform vec3 deep_mul : source_color = vec3(0.74, 0.68, 0.82);
uniform vec3 line_mul : source_color = vec3(0.50, 0.38, 0.50);
uniform vec3 spec_tint : source_color = vec3(1.0, 0.97, 0.88);
group_uniforms gradient;
uniform vec3 low_mul : source_color = vec3(0.80, 0.80, 0.93); // legs sink slightly toward stage ambient
uniform float root_y = 0.0;       // canvas y of the feet
uniform float char_height = 240.0;

varying vec2 ax;
varying vec2 ay;
varying float wy;

void vertex() {
	ax = normalize((MODEL_MATRIX * vec4(1.0, 0.0, 0.0, 0.0)).xy);
	ay = normalize((MODEL_MATRIX * vec4(0.0, 1.0, 0.0, 0.0)).xy);
	wy = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).y;
}

float band(float v, float t) { // hard edge, one pixel of anti-aliasing at any zoom
	float w = max(fwidth(v) * 0.75, 0.006);
	return smoothstep(t - w, t + w, v);
}

void fragment() {
	vec4 base = texture(TEXTURE, UV);
	vec3 shade = texture(shade_tex, UV).rgb;
	vec4 form = texture(form_tex, UV);
	vec4 ctrl = texture(ctrl_tex, UV);

#ifdef SKINNED // Polygon2D deformed by Bone2D: rebuild the axes from UV gradients
	vec2 ux = normalize(vec2(dFdx(UV.x), dFdy(UV.x)));
	vec2 uy = normalize(vec2(dFdx(UV.y), dFdy(UV.y)));
#else          // rigid Sprite2D part
	vec2 ux = normalize(ax);
	vec2 uy = normalize(ay);
#endif
	vec2 t = form.rg * 2.0 - 1.0;
	vec2 nxy = t.x * ux - t.y * uy;
	vec3 n = vec3(nxy, sqrt(max(0.0, 1.0 - dot(nxy, nxy))));

	float v = dot(n, key_dir) * 0.5 + 0.5 + (ctrl.g - 0.5) * 2.0 * bias_strength;
	float lit = band(v, t_shade);
	float mid = band(v, t_deep);

	vec3 deep = shade * deep_mul;
	float b = band(dot(n, bounce_dir), 0.72) * mid * (1.0 - lit) * bounce_amt;
	vec3 dark = mix(mix(deep, shade, mid), bounce_col, b);
	vec3 col = mix(dark, base.rgb, lit);

	vec3 h = normalize(key_dir + vec3(0.0, 0.0, 1.0));
	float s = band(dot(n, h), mix(0.998, 0.70, ctrl.b)) * ctrl.r * lit; // shape comes from the painted mask
	col = mix(col, spec_tint, s);

	col = mix(col, shade * line_mul, form.b);
	float g = clamp((root_y - wy) / char_height, 0.0, 1.0);
	col *= mix(low_mul, vec3(1.0), smoothstep(0.0, 0.55, g));
	COLOR = vec4(col, base.a);
}
```

For parts bent by bones (`Polygon2D` on a `Skeleton2D`), add `#define SKINNED` above the uniforms. Then the axes come from the UV gradients, because the node transform does not know about bone bending `[KNOWLEDGE]`. `Polygon2D` also has no normal map slot of its own, so a custom shader is needed anyway [SOURCED: GDQ].

### 7.5 Fighter shader: contour, rim, hit tint, impact frame

```glsl
shader_type canvas_item;
render_mode unshaded; // goes on the fighter's CanvasGroup; fit_margin and clear_margin must exceed outline_px + 2

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear;

group_uniforms contour;
uniform float outline_px = 3.0;                 // script: clamp(0.008 * height_on_screen_px, 1.5, 6.0)
uniform vec3 outline_col : source_color = vec3(0.075, 0.05, 0.14);
uniform float outline_taper : hint_range(0.0, 0.8) = 0.50;
uniform vec2 shade_side = vec2(-0.56, 0.83);    // unit vector pointing AWAY from the key light, canvas space
group_uniforms rim;
uniform vec2 rim_dir = vec2(-0.80, -0.60);      // unit vector toward the stage back light
uniform float rim_px = 2.0;                     // script: 0.007 * height_on_screen_px
uniform float rim_low_y = 1.0;                  // SCREEN_UV.y of the hips: rim fades out below this
uniform float rim_top_y = 0.0;                  // SCREEN_UV.y of the head
uniform vec3 rim_col : source_color = vec3(0.55, 0.92, 1.0);
uniform float rim_energy = 1.0;                 // > 1.0 only blooms with HDR 2D on
group_uniforms state;
uniform vec3 ambient_mul : source_color = vec3(1.0);
uniform vec3 flash_col : source_color = vec3(1.0);
uniform float flash_amt : hint_range(0.0, 1.0) = 0.0;
uniform int impact_mode = 0;                    // 0 normal, 1 white body / black line, 2 black body / white line

float body(vec2 uv) { return textureLod(screen_texture, uv, 0.0).a; }

void fragment() {
	vec2 px = SCREEN_PIXEL_SIZE;
	vec4 c = textureLod(screen_texture, SCREEN_UV, 0.0);
	float a = c.a;
	vec3 rgb = a > 0.0001 ? c.rgb / a : vec3(0.0); // group buffer is premultiplied

	float o = 0.0;
	for (int i = 0; i < 16; i++) {
		float ang = TAU * float(i) / 16.0;
		vec2 d = vec2(cos(ang), sin(ang));       // from this pixel toward the body
		float r = outline_px * (1.0 + outline_taper * dot(-d, shade_side));
		o = max(o, body(SCREEN_UV + d * r * px));
		o = max(o, body(SCREEN_UV + d * r * 0.5 * px));
	}

	float rim = a * smoothstep(0.35, 0.65, 1.0 - body(SCREEN_UV + rim_dir * rim_px * px));
	rim *= 1.0 - smoothstep(rim_top_y, rim_low_y, SCREEN_UV.y);
	rgb *= ambient_mul;
	rgb = mix(rgb, rim_col * rim_energy, rim);
	rgb = mix(rgb, flash_col, flash_amt);
	vec3 line = outline_col;
	if (impact_mode > 0) {
		rgb = vec3(impact_mode == 1 ? 1.0 : 0.0);
		line = vec3(impact_mode == 1 ? 0.0 : 1.0);
	}
	COLOR = vec4(mix(line, rgb, a), max(a, o));
}
```

### 7.6 Script side

```gdscript
# Runs once per rendered frame, after the pose is applied.
func update_cel(fighter, stage, cam_zoom: float) -> void:
	var f := float(fighter.facing)                      # 1 right, -1 left
	part_mat.set_shader_parameter("key_dir", Vector3(0.42 * f, -0.62, 0.66).normalized())
	part_mat.set_shader_parameter("bounce_col", stage.floor_bounce)
	part_mat.set_shader_parameter("root_y", fighter.visual_root.global_position.y)
	part_mat.set_shader_parameter("char_height", fighter.height)
	var h: float = fighter.height * cam_zoom              # height on screen in pixels
	group_mat.set_shader_parameter("outline_px", clampf(0.008 * h, 1.5, 6.0))
	group_mat.set_shader_parameter("rim_px", clampf(0.007 * h, 1.0, 5.0))
	group_mat.set_shader_parameter("rim_dir", stage.back_light_dir)     # screen fixed, NOT mirrored
	group_mat.set_shader_parameter("rim_col", stage.rim_color)
	group_mat.set_shader_parameter("shade_side", Vector2(-0.56 * f, 0.83).normalized())
	# rim_top_y / rim_low_y: screen position of head and hips divided by viewport height
```

Per move, the data file may override `key_dir` for single poses (ultimate, victory). Default: never.

### 7.7 What we tested, and what broke `[TESTED]`

- All shader variants compile as GLSL ES 3.00. Converter, scene and test atlas are throwaway scripts, not part of the project.
- **Rotation and mirroring are correct.** A sphere part was drawn at 0, 37, 90, 143 and 250 degrees, normal and mirrored. At 0 and 90 degrees and mirrored: 0.00% of pixels differ. At other angles 4-7% differ, at tone edges, at the silhouette corners and in one speckled strip (next point). With the axis code removed on purpose, 46% differ, so the test does detect the error.
- The `SKINNED` variant gives the same result as the rigid one for rigid parts. It was not tested on a really bent mesh.
- **Speckle:** where a surface is almost flat and sits exactly on a threshold, 8-bit normals flicker. The minimum edge softness of 0.006 in `band()` reduces it but does not remove it. Keep plane angles away from the threshold: with the default key light, avoid `n . key` close to 0.24 (shadow 1) and -0.60 (shadow 2).
- **Default thresholds give the target tone shares.** Over all camera-facing normals with neutral bias: 60% lit, 37% shadow 1, 3% shadow 2 (computed). The rest of shadow 2 comes from the bias mask.
- The render assumed linear colour, as with HDR 2D on. Multiplied tints should look nearly the same with it off; mixed colours (bounce, rim edge) will differ slightly.

### 7.8 Godot traps

1. With HDR 2D on, 2D renders in linear colour. Every colour uniform and colour texture needs `source_color`, or it looks washed out [SOURCED: GODOT-ENV, GODOT-SL]. Never put `source_color` on `form` or `ctrl`.
2. Vertical derivative direction can be reversed in the Compatibility renderer `[KNOWLEDGE, unchecked]`. Only the `SKINNED` path uses it. Add a start-up test: one part with an arrow-shaped shadow, compared with a stored picture.
3. **Renderer choice:** HDR 2D needs Forward+ or Mobile [SOURCED: https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html]. **[CORRECTED]** The build container does have a software Vulkan driver, lavapipe, at `/opt/lavapipe` (checked), so Forward+ may work there. Note 06 section 4 has the test order. If it fails, screenshots have to use Compatibility. Keep a fallback look: outline and bands identical, glow drawn as a soft sprite behind energy parts. Decide this before Stage 2.
4. The group shader reads 34 texels per pixel over the fighter's rectangle. Fine for 4 fighters on a desktop GPU `[INFERENCE]`; measure it.
5. `MODEL_MATRIX` is documented as local space to world space, with the canvas/camera transform as a separate later step, so `root_y` should work [SOURCED: GODOT-CI] [CORRECTED: was unchecked]. One forum user reports seeing something else, so test it once with a moving camera.
6. A CanvasGroup copies the screen buffer, so effects drawn between body parts must be children of the group.
7. The latest stable is **4.8** (10 December 2026, see note 06) [CORRECTED: was 4.7]. HDR **output** came with 4.7, not for Compatibility [SOURCED: GODOT-47].

---

## 8. Palette swaps

- Make each palette in the generator: change the lit colours, let section 3.2 make shadow 1, highlight and line, correct by hand, then write new `base` and `shade`. `form` and `ctrl` stay shared. No palette shader needed.
- Avoid an index-colour texture: linear filtering mixes the index numbers at edges and gives wrong colours.
- 8 palettes per fighter: default, 5 hue variants, 1 team-safe light, 1 dark. Every palette must pass the greyscale test on all stages. Rivals 2's team named this readability problem too [SOURCED: RIV2-FAQ].
- Two players with the same fighter: force different palettes with at least 15 L\* difference in the largest area.
- Rim and effect colour do not change with the palette, so attacks stay readable.

---

## 9. Quality gate for each fighter

1. Solid black at 64 px: recognisable, no confusion with the other seven.
2. Greyscale at 320x180 on the darkest and brightest stage: found within 1 second.
3. Bloom off, rim off, highlight off: still looks good. If not, fix the drawing.
4. Shadow 1 covers 25-40% of the body in idle, walk and contact pose.
5. Full rotation of each limb: no flicker, no shadow edge at joints.
6. Facing left and right: face equally bright.
7. Frame by frame through one attack: silhouette changes on every held pose, at least one drawing swap.
8. 1080p, 1440p and 4K, minimum and maximum zoom: contour between 1.5 and 6 px.
9. Colour-blind filters: teams and projectiles still separate.

---

## 10. What this means for the pitch

- **Sci-fi suits our method.** Pads, cuffs, collars and mechanical joints hide the rig. Every fighter should have hard covers at shoulders, elbows, knees and wrists.
- **Avoid as main design feature:** fur, loose long capes, transparent bodies, many thin tentacles, soft round bodies. They need gradients or many redrawn frames. One controlled cloth piece per fighter is enough.
- **Give each fighter a value signature, not only a hue.** Largest area light (70+) or dark (under 38), with the saturated mid colour as second. A fully red, cobalt or violet costume sits in the dead zone.
- **Suggested spread:** 3 light-dominant, 2 dark-dominant, 3 split light/dark. Dark villains need metal highlights and a bright signature item.
- **Heroes and villains can differ in light logic:** heroes warm key and violet-blue shadows, villains cooler key and red-violet shadows. Subtle, but it works on the select screen.
- **Two or three material classes each,** from section 3.5. A bruiser in dark metal, an acrobat in matte cloth with visor, a power user with energy parts, a gadget expert with hard armour and glass.
- **One unexpected energy colour each,** in the spirit of Promare's pink and green fire.
- **At least half the stages high-key** (sunlit orbit, cloud city, ice ring, dawn moon). This makes the game bright and heroic and avoids the usual black-and-neon space look.
- **Keep distance from Orbitals.** It is a 2026 space adventure in retro 80s anime style with grain and halation. We should go cleaner and more angular, with no retro film look as the main identity.

---

## 11. Sources

All seen as search excerpts only, except XRD-TALK and HFR-TALK.

| Key | Page |
|---|---|
| XRD-TALK | https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/yhGjCzxJV3E.txt (machine transcript of the GDC talk, **read in full**) |
| HFR-TALK | https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/gdBACyIOCtc.txt (machine transcript of the GDC talk, **read in full**) |
| GG-PDF | https://www.ggxrd.com/Motomura_Junya_GuiltyGearXrd.pdf (GDC 2015 handout; talk: https://gdcvault.com/play/1022031/GuiltyGearXrd-s-Art-Style-The) |
| 4G-A | https://www.4gamer.net/games/216/G021678/20140703095/ (page 2: .../index_2.html) |
| 4G-B | https://www.4gamer.net/games/216/G021678/20140714079/ |
| 4G-GDC | https://www.4gamer.net/games/216/G021678/20150317055/ |
| CGW-ASW | https://cgworld.jp/special-feature/202508-asw.html |
| JP-WIKI | https://ja.wikipedia.org/wiki/GUILTY_GEAR_Xrd_-SIGN- (15 poses a second; which result stated it was not fully clear) |
| ASW-LINE | https://www.docswell.com/s/ASW_Academy/5LVY67-GG-Toonline-Eng |
| SCRIBD-GG | https://www.scribd.com/document/354898858/GuilltyGearXrd-shader-pdf (unofficial) |
| GTSHADER | https://github.com/gabriel01913/GabrielToonShader/blob/main/Manual/GTShader_Manual.md (unofficial) |
| UNITY-GG | https://discussions.unity.com/t/guilty-gear-xrd-shader-test/650399 (community) |
| UE-STRIVE | https://www.unrealengine.com/developer-interviews/how-guilty-gear--strive--hits-an-ultra-combo-with-groundbreaking-visuals-and-gameplay |
| GN-DBFZ | https://gamersnexus.net/guides/3218-dragon-ball-fighter-z-xbox-one-x-fps-benchmarks |
| GAMESTAR | https://www.gamestar.de/artikel/dragon-ball-fighterz,3325366.html |
| UE-ORB | https://www.unrealengine.com/tech-blog/stepping-inside-a-retro-anime-inspired-game-a-look-into-the-rendering-of-orbitals |
| HFR-80 | https://80.lv/articles/the-making-of-hi-fi-rush-s-3d-toon-rendering-style (talk: https://gdcvault.com/play/1034330/3D-Toon-Rendering-in-Hi) |
| HFR-NOTES | https://www.foth.top/article/gdc-2024-hifirush-toonrendering-notes/ (third-party notes) |
| SG-CLEAN | https://skullgirls.com/?p=114 and https://skullgirls.com/?p=118 |
| SG-PAL | https://skullgirls.com/2011/09/a-rather-refined-palette/ |
| ORI-INV | https://www.inverse.com/gaming/ori-will-of-the-wisps-interview |
| ORI-TG | https://www.thegamer.com/ori-and-the-will-of-the-wisps-artists-hand-painted-30000-light-maps/ |
| DC-GD | Dead Cells pipeline: https://80.lv/articles/case-study-dead-cells-character-art-pipeline |
| HADES-MCV | https://mcvuk.com/business-news/behind-the-art-of-hades-we-value-artistic-integrity-and-excellence-in-artistic-craft-at-supergiant-however-were-first-and-foremost-a-game-design-lead-team/ (the search summary did not name which of its results held the pen-and-ink point) |
| HADES-STEAM | https://steamcommunity.com/app/1145360/discussions/0/1738883810796606862 |
| CUP-UNITY | https://unity.com/made-with-unity/cuphead |
| CUP-DT | https://digitaltrends.com/gaming/cuphead-producer-interview |
| HK-MED | https://medium.com/3d-environmental-art/the-art-of-hollow-knight-f4c05dda3882 |
| SILK-80 | https://80.lv/articles/hollow-knight-silksong-s-game-world-isn-t-actually-2d |
| RAY-WIKI | https://en.wikipedia.org/wiki/Rayman_Legends |
| SV-CB | https://creativebloq.com/features/how-into-the-spider-verse-got-its-mind-blowing-look |
| SV-FX | https://www.fxguide.com/?p=244678 |
| TRIG-AH | https://animeherald.com/interview/colors-visuals-action-trigger-talks-to-anime-herald/ |
| TRIG-OTA | https://otakuusamagazine.com/power-promare-interview-studio-trigger/ |
| RIV2-FAQ | https://rivals2.com/faq |
| FORNACE | https://fornace.medium.com/dan-fornaces-10-tips-for-making-a-fighting-game-e2c982da2396 |
| SAK-NL | https://www.nintendolife.com/news/2019/12/sakurai_discusses_drawing_light_not_objects_in_final_famitsu_column_of_2019 |
| SAK-GN | https://gonintendo.com/contents/12076-sakurai-discusses-visual-effects-and-character-prominence-in-his-latest-video |
| BONE-X | https://x.com/bd_publishing/status/1770744766201762181 |
| IMPACT-ARH | https://www.arhfoundation.org/impact-frames-meaning (weak source) |
| GAG | https://gameaccessibilityguidelines.com/avoid-flickering-images-and-repetitive-patterns/ |
| ERA | https://www.resetera.com/threads/hand-drawn-animated-game-visuals-being-called-flash-like-or-cheap.140627/ |
| ERA-TRAD | https://www.resetera.com/threads/traditionally-hand-animated-2d-games-are-rare-creations-that-deserve-celebration-and-recognition.557506/ |
| GAF | https://www.neogaf.com/threads/what-exactly-does-looks-like-a-flash-game-mean.383343/ |
| GODOT-CI | https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/canvas_item_shader.html |
| GODOT-SL | https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/shading_language.html |
| GODOT-ENV | https://docs.godotengine.org/en/stable/tutorials/3d/environment_and_post_processing.html |
| GODOT-CG | https://docs.godotengine.org/en/stable/classes/class_canvasgroup.html |
| GODOT-CGZ | https://forum.godotengine.org/t/how-to-adjust-canvasgroup-shader-to-work-with-z-indexed-nodes/84057 |
| GODOT-INST | https://github.com/godotengine/godot/pull/99230 |
| GODOT-FLIP | https://github.com/godotengine/godot/issues/70517 |
| GODOT-GLOW | https://initdotdev.itch.io/puzzle-crossing/devlog/903593/finally-glowing-with-godot-44 |
| GODOT-47 | https://digitalproduction.com/2026/06/23/godot-4-7-turns-up-hdr/ |
| GDQ | https://gdquest.com/tutorial/godot/2d/lighting-with-normal-maps/ |

---

## 12. Open gaps

| Not verified | What would settle it |
|---|---|
| Whether both shaders compile and look the same in Godot | First job in Stage 2: load them in a test scene and compare with the picture above |
| Xrd's outline and hold values, poses per second. Threshold **settled**: 90 degrees plus a per-vertex offset (2.3) [CORRECTED] | The GDC handout |
| What the ILM green channel does | Conflicting community notes; the handout or the 4Gamer pages in full |
| Skullgirls' blend formula and in-game lighting | Full blog posts, comments, or a developer talk |
| Hi-Fi Rush rim and outline. Face shadow **settled** (2.3) [CORRECTED] | GDC bonus slides |
| Rivals of Aether 2 shading | No breakdown found. Developer posts or in-game captures |
| Rayman Legends, Hades and Gainax details | Only thin excerpts. Artist talks or art books |
| Whether issue 70517 (flipped normals) is fixed | **Settled**: closed, milestone 4.0 [CORRECTED] |
| Behaviour of `SKINNED` on a truly bent `Polygon2D`, and in Compatibility | A Godot test scene |
| Our own widths, tone shares and value ranges | Tuned on one rough test figure. Retune on the first real fighter |
