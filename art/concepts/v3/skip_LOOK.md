# SKIP, the star thief: notes for the sculptor
Pictures: `out/concepts/v3/skip.png`, `skip_figure.png`, `skip_faces.png`. Code and every colour: `skip.py` (`MATS`, `SETS`). Colours below: lit / shade / deepest.
Unit = game unit, she is 16 u with hair. Near = her right (picture left, sculpt -x). Far = her left: boot, reel and line are on the far leg. Sizes are taken from the drawing, about +-0.1 u.

## Proportions
- 6.5 heads. Skull 2.3 u, hair adds 1 u on top. Heights: chin 12.7, shoulders 11.7, belt 8.4, hip 8, knee 4.8, ankle 1.6.
- Shoulder joints 2.6 u apart, waist 2 u, hip pushed over the standing leg. Thigh about 15 % wider than shin, calf tapers. Neck narrow, under the skull.
- Stance: weight on the near back leg, near fist on the belt, far foot forward, chin slightly up.

## Layers, inside to outside
1. Suit collar: soft dark cloth #43395c / #2d2444 / #1e1633, standing, closed. Steel lock ring at its foot #c3c8de / #8286aa. No bare V-neck.
2. Flight shirt: cream cloth #f6ecdc / #c6b3c2 / #8f7da0, one front seam. Trousers: graphite cloth #575072 / #3a3356 / #251d3c, ribbed over and under the knee.
3. Ochre on the legs: seam stripe outside, padded knee panels with three seams, coat colour. One dark loop on the far thigh, red clip.
4. Harness strap from near hip to far shoulder: dark cloth, one red clip.
5. HALF COAT, ochre cloth #f0a51e / #b96a1a / #77401f, matt. Far side torn off under the ribs, ragged edge. Near side runs into one long tail. Lining and lapels night blue #262c58 / #1a1c42 / #13132f.
6. Coat marks: near upper arm a darker round where the badge was, three cut threads; cream name tape hanging from the near chest; stitched shoulder tab. Sleeves rolled under the elbow, two dark rank rings each.
7. Folded visor on the chest: amber glass #ff8f14, lower part #d8480c, 2.3 x 0.8 u, on two graphite arms hinged at the lock ring, graphite brow bar below. A visor on arms, never goggles on a band.
8. Belt graphite #524f70 / #34304e / #201b36, steel and red buckle, one pouch, no holster. Far hip: reel, 1.1 u across, red line #e83b2d / #a5162f / #6d0e2f to a clip on the boot blade.

## Hair: blonde wolf cut #f9e09a / #cf9750 / #8d5638, light #fffbe2, roots = deepest tone, contour #54291f
Short torn crown, layers at cheek and jaw, long thin ends in the neck. Locks that move, each with its own chain:
- `crown_n`, `crown_f`: one short torn cap each side of the parting, stiff, bounce only. `side_n`, `side_f`: long part over the ear, 1 bone each.
- `fringe_n`, `fringe_f`: curtain fringe from the parting, longest at the cheekbone, ends outwards, 2 bones each. Two loose strands between them, no bones.
- `jaw_n`: layer on cheek and jaw, 1 bone. `neck_1` to `neck_4` near and `neck_5`, `neck_6` far: ends 1.5 to 2.5 u long, 3 bones each, first to catch the wind.
- No side shave, ponytail, row of spikes or bob. Tips differ in length: even tips look like a saw.

## Face and hands
- Skin #f8d2b6 / #d99a92 / #a5667a, few freckles #dd9f80 on nose and near cheek. Lips #d8877c. Brows #99632f. Eyes grey-green #86ab8c / #4c7466, upper lid heavy.
- Rest: near mouth corner up, far corner level, lips closed, near brow up, near lower lid slightly up. Attack: brows down, teeth, chin forward. Hit: near eye shut, mouth open, neck ends fly across the cheek.
- Half gloves in dark cloth, graphite plate on the back, bare finger ends, red line at the cuff, bare forearm up to the roll.
- Ship key on the far first finger: steel ring, red strap, graphite card 0.4 x 0.6 u with one yellow line of light. Hangs straight down, 1.7 u in all, with air between it and the fist.

## The boot (far foot): 3.2 u nozzle to toe, 4 u to the tip of the blade, narrow shaft
- Shell pearl #f1eef4 / #b3b1d3 / #7371a3, sole and nozzle graphite. Three toe plates, separate heel and toe blocks with an open arch.
- Shin blade in front, calf shell behind, ochre strap with red tab across both. Three vanes at the heel, blue leading edge, each hinged at its root: closed in rest, spread in the kick.
- Shard window at the ankle, 0.9 u, graphite rim, three pearl claws. Six-sided crystal 0.7 u with a clear white middle. Light #59c1ff / #1c8dff / #1463c9. Thin blue lines run out from it.
- Fire starts only at the nozzle or the shard. Go Big: boot and fire 2.5 times, hard light (`HARD` in `skip.py`), white rim.
- Boot off: slim graphite inner shoe, ochre sole; the red line stays tied to the boot. Near foot always: plain graphite boot, 2.1 u long, two red straps.

## Coat tail: near side only
Ochre outside, lining inside with thin star chart #6b7fc4 (orbits, dots). About 7 u long, 2 chains of 4 bones, hem torn in three points. Lags one beat behind the hip. Keep the far leg free of it.

## At 64 px must read
Light hair with side ends, ochre coat, one long tail, white boot with blue light, dark legs with ochre knees, red line, key on its cord.
## Close-ups only
Freckles, stitches, cut threads, name tape, star chart, plate lines on the gloves, claws, marks on the key.

## Three more suits (skin and boot shell stay). Order: coat; lining; shirt; hair; straps and line; visor; star light
- MOON DUST: #dde3ef / #9ca6c9; #7a2540; #4d5274; copper blonde #f0a964 / #b9653e; #ff8a2a; #38c8e8; blue as before.
- NOVA: #8558cf / #573394; #e8b32e; cream; ash blonde #f3ead6 / #bfa594; #ffc42e; #ff5aa8; pink #f0409c.
- NIGHT SHIFT: #4b4f6e / #32354f; #f0a51e; cream; honey #dcb164 / #9a6a3c; #58d67a; #ffb020; green #1fd488. Trousers light #c6cbdd / #8d93b5.
