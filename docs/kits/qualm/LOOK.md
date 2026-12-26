# QUALM. What the rules need from the drawing

The old look page was thrown out on 26 December 2026: the client did not choose that design. Three new ones are being drawn. **Hair, face, clothes, colours and materials: nothing here, the chosen drawing decides.** When it is chosen, this page gets the measurements. Until then this list has to be true for every design.

## Fixed by the kit
1. **Height 19 u** from the floor to the top of the head, 1.4 u of it is air under her. Normal, heroic proportions. Things that stand up higher (hair, collar, objects) are allowed and never count.
2. **What can be hit:** body from 1.1 to 16.2 u with half width 3.4, head from 13.4 to 19.2 with half width 2.6, 0.4 u forward. Head and body of the drawing have to lie there. **Long hair, a cloak and the three objects are never a hurtbox**, so they must not look like the body: thinner, more broken up, or darker.
3. **She never touches the ground**, in no pose. Feet hang.
4. **Arms and hands have to be readable at 64 px.** Every move is a gesture: flat palm, two fingers, back of the hand, closed hand, arms in a V, arms crossed. Bare air between hand and object in every contact pose.

## The three objects
| Object | Size at rest | Has to show |
|---|---|---|
| Moon: large piece of a broken moon | about 5 u, at least 1.6 times the small shard | The stolen star shard burns in it: core, aura and the only light of its own. A crack where it can part into two halves (d heavy). It fits under her like a bowl (up special). **Grows 2.5 times in Go Big**, for one blow |
| Comet: head and tail | head about 2 u, tail about 4 u | Direction, at once: blunt head, pointed tail |
| Small shard | about 3 u | Clearly not the other two in black. **With her or gone is the most important sign of the kit** |

- At rest they stay within 9 u of the middle of her body. Outline in black: she and three separate things, with sky between them.
- Never round dark balls, never a five-pointed star, never an even ring behind the head, never two things left and right of the head (horns, wings). Pieces of the night sky only, nothing from the earth.
- Other floating bits: dust at most, small and close.

## For the skeleton
- `big.part` and `big_bones` say `moon`: the bone has to have this name. The other two: `comet` and `small`.
- Each one hangs on an arm that nobody sees. Suggestion: three bones of 7 u from the middle of the chest (`moon_a`, `moon_b`, `moon_c`, then `moon`), because contact lies up to 18 u from her and 25 u above the floor. Plain rotations in `b` then reach every place.
- `moon` needs two halves (`moon_l`, `moon_r`) for d heavy.
- Tag `small` hides the small shard while the light is out.

## Effects take from the drawing
One cold light colour for core, aura, stroke edge and eyes, and one near-black for the stroke core. It has to stand apart from Skip (yellow), Humph (pistachio, plum) and High Five (cobalt, coral), and be readable beside player colours 2 (blue) and 4 (green). Not red, orange or purple.
