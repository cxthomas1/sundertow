# HIGH FIVE: look, for the sculptor

**Approved by the client: `docs/concepts/v2/high_five.png`. The drawing wins over this page.** Body, helmet, armour, colours and pose stay as drawn. Source with every measure: `art/concepts/v2/high_five.py` (1 model unit there = 0.787 u here). Heights below are taken from that model, scaled so that the tip of the crest is at 20 u.

**In one line:** a knightly hero machine with a dark visor and one high crest, whose right forearm is older and whiter than the rest of him, because a piece of a star lives in it.

**Change against the drawing (new theme, after it was drawn):**
- The brass bolt on the forearm becomes the **star shard**: a small six-sided crystal core, 0.9 u, white centre, coral edge, set flush in the same place.
- Chips, dents and ivory tone on that forearm go. It is clean pearl white with two fine panel lines. The rivets on the dark elbow ring go too.
- The words on the sheet about a giant's hand are out of date. He is a machine, the shard chose him.

## Size in u
Crest tip 20. Helmet 15.2 to 17.6. Shoulder joint 13.8. Belt 9.6. Hip 8.9. Knee 5. Ankle 1.1. Sole 0. That is 7.3 heads without the crest: long legs, broad shoulders, normal hands and feet. The hurtboxes in `fighter.json` fit these heights.

## Large shapes, from the top
1. **Helmet:** 1.8 wide, 2.4 high. Cobalt shell with a brow that comes to a shallow point, two cheek plates with a pearl edge that meet at the chin, an ear piece on each side with a coral light. Behind it one dark glass visor with two slanted eyes of light. The chin is closed by the cheek plates, no separate block.
2. **Crest:** one blade, 4.8 long, 0.4 thick, from the brow up and back. Night blue with a pearl edge. **Five lamps in one line** along it, throw at the brow, quick at the tip.
3. **Lamps:** each stands across the crest, 0.42 wide. **Dark: a slot 0.18 long. Lit: a bar 0.54 long, three times as long,** in its colour with a small white core. Build each as its own part or bone, so that the view can change the length. The order never changes.
4. **Shoulders:** large pointed plates, 7.7 u across both, pearl edge, two layers below. A coral field with a point on the right one only.
5. **Chest:** 4.0 wide, runs to a waist of 1.8. One coral stripe with pearl edges from his left shoulder down to the right. Pearl collar. No lamp on the chest. Dark flexible suit from the ribs to the belt.
6. **Mantle:** hangs from the left shoulder over the back, down to the thigh. Outside deep blue, inside coral, thin pearl edge. It swings freely, opens in Stand Tall, splits for the back jets.
7. **Right arm, the shard arm:** dark elbow ring, pearl white forearm 2.9 long and 1.8 wide with a cuff, pearl hand. Same length as the left arm.
8. **Left arm:** slim cobalt forearm, 1.4 wide, night-blue hand.
9. **Hips and legs:** belt with a small coral bar, four hip plates that swing up to 20 degrees, thigh plates, pointed kneecap with a pearl diamond, smooth greave with one fin at the calf. Shoe 3.2 long with a pearl toe cap.
10. **Sword:** hilt 2.9 long with pommel and grip, cobalt guard 2.5 wide with one hook. Flat coral blade 0.6 wide, slanted tip, pale core. Length from the kit: 6.6 at rest, 11 in sword moves, 22 for the long blade.

## Colours (light / shade)
| Where | Light | Shade |
|---|---|---|
| Cobalt plates | #2F55DE, hard highlight #9DB4FF | #1D329C |
| Night, suit and joints | #3A3F7C | #232352 |
| Pearl, edges, toe caps, right forearm and hand | #F6F0E4, highlight #FFFFFF | #C6BBCF |
| Graphite, elbow ring | #5D5876 | #393350 |
| Coral, stripe, field, mantle inside | #FF4F7B | #C42B65 |
| Mantle outside | #263A9E | #1A2468 |
| Blade and aura | #FF4F7B, pale #FFB3C4, core #FFFDF6 | edge #8C1747 |
| Eyes | #FFF6DC, edge #FF7D98 | - |
| Lamps, throw to quick | #FF4A3D #FFBE2E #3FD07A #37B4FF #FF86C8 | dark slot #23234F |

## Details
- **Aura:** coral, only round the right forearm and hand. Flat pointed tongues that lean away from where he looks, a pale layer inside. Rest 0.7, heavies 1.0, five lit 1.2, Go Big 1.5.
- **Face:** the visor never opens. The eyes do the talking: calm (low), set (slanted), hit (wide and uneven), KO (out), blink (one thin line). No mouth, no brows, no smile.
- **Jets (not drawn, a proposal):** two flat slots on the back under the mantle and one in each heel, dark at rest.
- **Tags:** `sword` (hilt and blade together, so that they vanish for palm strikes, grabs and the beam), `mantle`, `lamps`.
- **Extra bones:** `blade` (hand_n, aim), `lamp0` to `lamp4` (head), mantle chain (chest), hip plates, shoulder plates.
- **Go Big:** forearm, hand and sword grow together from the elbow.

## Must not get lost
1. The high crest with five bars in one line.
2. The one pearl white forearm against all that blue, holding a sword that is really held.
3. The dark visor with two slanted lights, and the coral inside of the mantle behind him.

## Avoid
A V-shaped fin or two horns on the brow. A chin block. A round light on the chest. White, red, blue and yellow as body colours. Red with gold. Wings. Rows of small lights elsewhere on him, they would drown the five lamps. A hand on the head, a smiling mask, a podium. Bolts, brass, chipped paint. Visor, knight, beam sword and mantle together are crowded ground: compare the black shape and the head with pictures of known hero robots and armoured knights before the sculpt.
