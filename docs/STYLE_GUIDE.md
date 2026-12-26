# Style guide (everyone: art, effects, UI, sound)

**One line:** a grand space adventure drawn like a high-end anime feature: solid 3D form, hand-inked line, flat decisive shadows, star light.
**Out since 25 December:** bolts, screws, brass, copper boilers, rivets, enamel, wood, canvas, rope, houses, boats, ivy, pastel toys, body parts of a giant.
**Test for everything:** would this be mistaken for a mobile game? If yes, it is wrong.


## Rule for every character, present and later (client, 26 December)
On Skip's first head: "Her face has to be fixed. And the hair is too tall. Make her look more like this face wise. It's too extreme." Then: "In general going forward for all characters this rule should be applied."
**The aim in one sentence (client, 26 December): "Characters have to look natural like real people while keeping the look of our world."** Real people underneath, our ink, flat light and star light on top.
- **Body:** real anatomy and proportions, a head about a seventh of the height for adults, neck, shoulders, elbows, knees, wrists and hands where they belong and in their real size. Weight stands on a foot. Clothes hang, fold and pull as cloth does.
- **Face:** real distances between eyes, nose and mouth; eyes a little larger than life at most; ears, lids, lips and nostrils exist even where only a line hints at them. People differ as real people do: age, build, nose, jaw, skin.
- **Movement:** balance, weight and breath of a real body between the big fighting poses.
- **Aliens and machines** (Humph, Qualm, High Five): bones, muscles or joints that could work, eyes that look at something, the same calm.
- **Our world stays:** ink lines, three hard tones, clear colours, the star shard and its light, strong clothes and armour with a clean outline. Natural does not mean photo, grey or detailed skin.
1. **Nothing extreme.** Faces are natural, clean and calm at rest: few planes, one clear shadow shape, no grimace, no deep lines, no hard jaw for its own sake. People look their age. Attack and hit faces stay in the same face.
2. **Hair and headgear keep the size of a real head.** Hair lies close to the skull, nothing towers. Volume goes to the sides, to the ends or into movement, never up.
3. **The attitude comes from pose, clothes, light and what they do,** not from a loud face.
4. **Villains stay menacing,** by the same rule: calm, still, beautiful or severe, eyes as the brightest point, face partly in shadow. Menace is control, not a distorted face.
5. **Pictures of real people give a type and a mood, never a likeness.** Nobody in this game may be recognised as a real person.
High Five and Humph are approved and stay as they are; the rule holds for their faces in motion and for every new costume. Every artist, sculptor and animator checks their work against these five points before it is shown.

## Shape
1. Silhouette first. Every fighter reads as a black shape at 64 px. One signature part nobody else has, and it is big.
2. Cut flat planes and corners into forms. Tapered, angular shapes look like anime; capsules and balls look like toys. Vary thick and thin.
3. Heroes: open curves, upward lines, face to the light. Villains: hooks, points and closed shapes that lean towards the opponent, face half in shadow, eyes as the brightest point. Everybody looks serious.
4. Materials: pearl-white and coloured hull plates, graphite, dark flexible suit, technical cloth and leather, crystal, glass, plasma. Every fighter has exactly one star shard: a small crystal core with a white centre in the fighter's own colour.

## Colour
| | Dominant 60% | Support 30% | Accent 10% |
|---|---|---|---|
| Skip | sun yellow #FFC928 | cream #FBF2DE | tomato #E8392C |
| Humph | pistachio skin #B4DC8C | plum suit, copper-coloured plates | amber eyes, mint fuel |
| High Five | cobalt #2B4FD0 | night blue, pearl white | coral beam and mantle #FF4F7B |
| Qualm | near black and deep space | cold star light | set by the new design |
| Morsel | bone #F1E8D3 | slate #38405A | cherry check #D8283C |

- Lights are warm, shadows turn violet, back light is pale cyan (#8FE0FF). Ink is violet-black #1A0F24, never pure black.
- Behind the fight, background lightness stays at L* 70 or more (or 42 or less). Never 45 to 65. Backgrounds have less contrast and less saturation than fighters and no ink outline. What you can stand on has a clear light top edge.
- Player colours for HUD and rings: P1 coral #FF5A4E, P2 blue #2F8FFF, P3 amber #FFB01F, P4 green #27B36A, CPU grey-violet #8D86A3.

## Shading (done by the shader, do not paint it in)
Lit 50 to 65%, shadow 25 to 40%, deep shadow 5 to 10%, one thin rim on the side away from the key light. Shadow colours are chosen per material. No soft gradients on fighters. Highlights are hard shapes. Only energy glows.
Outline: 0.8% of fighter height (1.5 to 6 px), heavier on the shadow side. Inner lines are thinner and coloured.

## Movement
Snappy, then held. Poses change in steps; position, camera and effects move every frame. Impact order: contact pose, freeze, flash shape, launch, trail, dust. Shake is directional and short.

## Effects
Hand-drawn shapes: solid, sharp, with a dark part and a light part, on 2s, gone in 8 to 16 frames. Hit marks sit at the real contact point and never hide the fighter. Each fighter has an effect colour family: Skip blue fire with yellow-white, Humph mint plasma with white, High Five coral beam with five-colour sparks, Qualm cold star light with pieces of rock and ice. **Law for every effect: dashed = not yet, filled = it hurts exactly here.** No soft round particles, no lens flares, no generic glow.

## Interface
Instruments of a very good starship: deep space blue and graphite glass, one or two thin lines of light, orbits and ellipses as the only ornament, big plain capitals, plenty of empty space. Panels arrive in 8 frames along an orbit or a straight line and lock with a short pulse of light. The damage gauge is a glowing core that gets more unstable. No bolts, no paper, no candy buttons, no hexagon wallpaper, no lines of fake computer text, no cyan on everything: the accent is the fighter's colour. Text never under 22 px at 1080p.

## Sound
One theme, many arrangements, 144 / 150 / 160 BPM. Heroic brass and drums carried by synthesisers, wide and bright. Hits peak at once with a short tail. Loudness order: KO, hits and parry, explosions, specials, dodges, whiffs, landings, steps. The KO: the core goes out, a short pull inwards and then one clear high star tone.

## Aura
The shard of each fighter burns with a flat, drawn aura (`shaders/aura.gdshader`, `aura` in the model file): two layers, no blur, tongues that lean away from the motion, one colour per palette that stands out from both the fighter and the sky. Rest 0.7, attack 1.0, Go Big 1.5. It comes from the core, not from the whole limb. No oversized body parts.

## Shield
One word for it everywhere: **shield**. A see-through, faceted shell of energy in the player's colour (the user's choice, 2026-12-25), fed by the fighter's core. Flat facets, light edges, a slow current that climbs it, clear in the middle so the fighter keeps their colours. It cracks pane by pane and gets smaller as it wears down. Never a smooth, glossy, round bubble.

## Space behind the fight
Real astronomy is the source: nebulae, ring systems, moons with craters, comets with two tails, star clusters, the thin blue edge of an atmosphere. Big calm areas, one main thing per picture. Colour is allowed to be bold. If the background is dark (L* 42 or less), fighters get a thin pale outer line outside the ink so that they never sink into it. Stations and platforms look built and used by people who can fly: clean hull plates, few large panels, light along the edge you can stand on. Never grey corridors, never pipes and vents as decoration.
