# Style guide (everyone: art, effects, UI, sound)

**One line:** a bright, heroic space adventure drawn like a high-end anime feature: solid 3D form, hand-inked line, flat decisive shadows.
**Test for everything:** would this be mistaken for a mobile game? If yes, it is wrong.

## Shape
1. Silhouette first. Every fighter reads as a black shape at 64 px. One signature part nobody else has, and it is big.
2. Cut flat planes and corners into forms. Tapered, angular shapes look like anime; capsules and balls look like toys. Vary thick and thin.
3. Heroes: open curves, upward lines. Villains: hooks, wedges, closed heavy shapes. Everyone keeps a little humour.
4. Materials: worn enamel paint, cream canvas, brass, copper, glass, rope. One round brass bolt on every former part of the giant.

## Colour
| | Dominant 60% | Support 30% | Accent 10% |
|---|---|---|---|
| Skip | sun yellow #FFC928 | cream #FBF2DE | tomato #E8392C |
| Humph | pistachio #A4E08C | copper, apricot skin | cherry red taps |
| High Five | cobalt #2B4FD0 | cream #F4EEE0 | coral-pink beam #FF4F7B |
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
Hand-drawn shapes: solid, sharp, with a dark part and a light part, on 2s, gone in 8 to 16 frames. Hit marks sit at the real contact point and never hide the fighter. Each fighter has an effect colour family: Skip yellow-white with red lace streaks, Humph white steam with cherry, High Five coral-pink beam with five-colour sparks, Morsel bone chips and slate dust. No soft round particles, no lens flares, no generic glow.

## Interface
An exploded drawing of a machine, painted in flat enamel. Big plain capitals, straight part lines, brass bolts, plenty of empty space. Panels slide apart in 8 frames and lock with a click. No candy buttons, no glow, no gradients with bevels, no rounded pill shapes everywhere. Cream #FBF2DE paper, ink #1A0F24, one accent per screen. Text never under 22 px at 1080p.

## Sound
One theme, many arrangements, 144 / 150 / 160 BPM. Brass, organ, drums, handclaps, big and optimistic. Hits peak at once with a short tail. Loudness order: KO, hits and parry, explosions, specials, dodges, whiffs, landings, steps. The KO ping is a single clear brass bolt.

## Aura
The giant's part of each fighter burns with a flat, drawn aura (`shaders/aura.gdshader`, `aura` in the model file): two layers, no blur, tongues that lean away from the motion, one colour per palette that stands out from both the fighter and the sky. Rest 0.7, attack 1.0, Go Big 1.5. No oversized body parts.

## Shield
One word for it everywhere: **shield**. A see-through, faceted shell of energy in the player's colour, held by one brass bolt (the user's choice, 2026-12-25). Flat facets, light edges, a slow current that climbs it, clear in the middle so the fighter keeps their colours. It cracks pane by pane and gets smaller as it wears down. Never a smooth, glossy, round bubble.
