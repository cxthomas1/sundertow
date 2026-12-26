# HIGH FIVE: look, for the sculptor

**Drawing to follow: `out/concepts/v3/high_five.png`.** It is the figure the client approved (`docs/concepts/v2/high_five.png`: body, helmet, armour, colours, pose) with the old theme taken off. The client has not seen version 3 yet. The drawing wins over this page. Source with every measure: `art/concepts/v3/high_five.py` (1 model unit there = 0.787 u here). Heights below are taken from that model, scaled so that the tip of the crest is at 20 u. Old and new side by side: `out/concepts/v3/before_after.png`.

**In one line:** a knightly hero machine with a dark visor and one high crest, whose right forearm is older and whiter than the rest of him, because a piece of a star lives in it.

**What is new in version 3 (all of it is in the drawing):**
- **Right forearm:** clean pearl plates, no bolt, no chips, no ivory tone, no rivets. The star shard sits in the outer plate.
- **Joints:** dark gaps and pistons, so that he reads as a machine and not as a man in armour.
- **Lamps:** slot and bar instead of five equal fields.
- **Aura:** starts in the shard, no longer a line round the whole forearm.
- **Go Big:** forearm, hand and sword in hard light, coral ink instead of black.

## Size in u
Crest tip 20. Helmet 15.2 to 17.6. Shoulder joint 13.8. Belt 9.6. Hip 8.9. Knee 5. Ankle 1.1. Sole 0. That is 7.3 heads without the crest: long legs, broad shoulders, normal hands and feet. The hurtboxes in `fighter.json` fit these heights.

## Large shapes, from the top
1. **Helmet:** 1.8 wide, 2.4 high. Cobalt shell with a brow that comes to a shallow point, two cheek plates with a pearl edge that meet at the chin, an ear piece on each side with a coral light. Behind it one dark glass visor with two slanted eyes of light. The chin is closed by the cheek plates, no separate block.
2. **Crest:** one blade, 4.8 long, 0.4 thick, from the brow up and back. Night blue with a pearl edge. **Five lamps in one line** along it, throw at the brow, quick at the tip.
3. **Lamps:** each stands across the crest, 0.28 wide, 0.45 from one to the next. **Dark: a slot 0.16 long. Lit: a bar 0.48 long, three times as long,** in its colour with a thin white core. Slot and bar start at the same line, 0.23 below the outer edge of the crest, and the bar grows from there across it. Build each as its own part or bone, so that the view can change the length. The order never changes.
4. **Shoulders:** large pointed plates, 7.7 u across both, pearl edge, two layers below. A coral field with a point on the right one only.
5. **Chest:** 4.0 wide, runs to a waist of 1.8. One coral stripe with pearl edges from his left shoulder down to the right. Pearl collar. No lamp on the chest. Dark flexible suit from the ribs to the belt.
6. **Mantle:** hangs from the left shoulder over the back, down to the thigh. Outside deep blue, inside coral, thin pearl edge. It swings freely, opens in Stand Tall, splits for the back jets.
7. **Right arm, the shard arm** (same length as the left arm, 1.7 wide below the elbow, 1.3 at the wrist):
   - Graphite elbow ring in two steps with a dark groove between them. It keeps its size in Go Big.
   - **Outer plate** 0.12 thick, with one flat field down the middle. Three channels of coral light (0.06 of light in a dark channel 0.10 wide) meet at the shard: two run up to the elbow, one down to the wrist. They divide the plate into three large faces, nothing smaller.
   - **Star shard:** six-sided, long and pointed, 0.7 wide and 1.26 long, in a dark bed (0.87 by 1.42), flush with the plate, its middle 0.96 below the elbow. White centre, six cut faces, coral edge. Long on purpose: a regular hexagon looks like a bolt head again.
   - **Inner plate** with one seam and one short line of light. Between the two plates, front and back, a dark gap with a **piston**: graphite cylinder 0.27 thick, bright rod 0.13.
   - Pearl cuff 1.5 wide and 0.38 long, a ring of coral light in the gap above it, two graphite wrist rings below it, pearl hand with graphite knuckles.
8. **Left arm:** slim cobalt forearm, 1.4 wide, night-blue hand.
9. **Hips and legs:** belt with a small coral bar, four hip plates that swing up to 20 degrees, thigh plates, pointed kneecap with a pearl diamond, smooth greave with one fin at the calf. Shoe 3.2 long with a pearl toe cap.
10. **Joints:** one piston on the inner side of each thigh (cylinder 0.31 thick, rod 0.17, from below the hip to above the knee), two thin ones at the front of the waist (0.22 and 0.12). Dark gaps 0.12 wide round thigh and upper arm. Two pistons can be left out in the game mesh (waist), the ones on the thighs not.
11. **Sword:** hilt 2.9 long with pommel and grip, cobalt guard 2.5 wide with one hook. Flat coral blade 0.6 wide, slanted tip, pale core. Length from the kit: 6.6 at rest, 11 in sword moves, 22 for the long blade.

## Colours (light / shade)
| Where | Light | Shade |
|---|---|---|
| Cobalt plates | #2F55DE, hard highlight #9DB4FF | #1D329C |
| Night, suit and joints | #3A3F7C | #232352 |
| Pearl, edges, toe caps, right forearm and hand | #F6F0E4, highlight #FFFFFF | #C6BBCF, deep #8D82A8 |
| Graphite, elbow and wrist rings, cylinders | #5D5876 | #393350 |
| Bright piston rods | #C3C8E4 | #7E82AE |
| Dark gaps, bed of the shard, dark slots | #1B1734 | - |
| Star shard | centre #FFFDF6, faces #FFB3C4 #FFA3BA #FF7D9E #E63E6C | edge #FF4F7B |
| Hard light (Go Big) | #FFFAF6 #FFB9CA #FF7496 | #FFC9D5 #FF7F9F #E8436F, ink #A81F55 |
| Coral, stripe, field, mantle inside | #FF4F7B | #C42B65 |
| Mantle outside | #263A9E | #1A2468 |
| Blade and aura | #FF4F7B, pale #FFB3C4, core #FFFDF6 | edge #8C1747 |
| Eyes | #FFF6DC, edge #FF7D98 | - |
| Lamps, throw to quick | #FF4A3D #FFBE2E #3FD07A #37B4FF #FF86C8 | dark slot #1B1734 |

## Details
- **Aura:** coral #FF4F7B with a pale layer #FFC0CD inside. **Every tongue starts in the shard**, runs behind the arm and leans up and away from where he looks: five flat pointed tongues of different length, the longest 5.4 u from the shard. It stays behind the body. Hand and wrist carry none. Rest 0.7, heavies 1.0, five lit 1.2, Go Big 1.5.
- **Face:** the visor never opens. The eyes do the talking: calm (low), set (slanted), hit (wide and uneven), KO (out), blink (one thin line). No mouth, no brows, no smile.
- **Jets (not drawn, a proposal):** two flat slots on the back under the mantle and one in each heel, dark at rest.
- **Tags:** `sword` (hilt and blade together, so that they vanish for palm strikes, grabs and the beam), `mantle`, `lamps`.
- **Extra bones:** `blade` (hand_n, aim), `lamp0` to `lamp4` (head), mantle chain (chest), hip plates, shoulder plates.
- **Go Big:** forearm, hand and sword grow together from the elbow, 2.5 times in the drawing, **in hard light**: the same plates in white and coral, coral ink. The grown hand stands at the end of the grown forearm, never inside it. The elbow ring stays as it is.

## Must not get lost
1. The high crest with five bars in one line.
2. The one pearl white forearm against all that blue, holding a sword that is really held.
3. The dark visor with two slanted lights, and the coral inside of the mantle behind him.

## Avoid
A V-shaped fin or two horns on the brow. A chin block. A round light on the chest. White, red, blue and yellow as body colours. Red with gold. Wings. Rows of small lights elsewhere on him, they would drown the five lamps. A hand on the head, a smiling mask, a podium. Bolts, brass, chipped paint, a shard as a regular hexagon. Visor, knight, beam sword and mantle together are crowded ground: compare the black shape and the head with pictures of known hero robots and armoured knights before the sculpt.
