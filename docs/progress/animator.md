# Animator progress

Files: `game/data/fighters/_common/anim.json` (shared), `game/data/fighters/skip/anim.json` (Skip). Tools: `game/src/tools/anim_sheet.gd` (chosen frames, hitboxes, silhouettes, boot off, box dolls), `game/src/tools/anim_check.gd` (numbers).

## Done
- Common set: every anim in the contract. Looked at on Skip and on three box dolls (`_mech`, `_alien`, `_jaw`).
- Skip: own version of 52 anims, all moves in `moves.json`, three `_charge` loops, `idle_off`, `run_off`. Contact poses checked against the hitboxes with `anim_sheet ... box`.
- Checked: normal colour, black silhouette, boot off, boot at Go Big size.
## Next
- See everything in the running match once the simulation drives it: timing, ledge climb position, throw paths with a victim, walk speed against foot slide.
- Skip still uses the common hurt, launch, tumble, tech, getup, air and spot dodge, grab, dash grab, ledge climb, dizzy, held, special fall. They work, but have no Skip personality.
## Known problems
- Lace goes through the floor, and the Go Big boot sinks a little: both need the view (see `REQUESTS.md`).
- Feel at 60 frames per second is not judged: not possible in this container.

## How to
`art/shot.sh res://src/tools/anim_sheet.gd -- skip "f_smash@1,10,14,21;idle/10;=proud" /absolute/out.png 6 320 box` (flags: box, sil, off, flip, span=3.4). Give absolute paths: the tool runs inside `game/`.
