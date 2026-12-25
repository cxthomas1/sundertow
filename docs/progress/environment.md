# Environment: The Open Palm

**Look decided (25 Dec):** hand bent back at the wrist, palm flat and open, four fingers and thumb curl up behind and beside, bell cuff stands in the clouds. Worn pale-blue enamel, brass, leather joints, finger prints on the pads, harbour town on wooden decks. Painted scenery shader (in `prop_model.gd`, `painted: true`), no ink.

## How to build
- Solid things: `node art/props/open_palm/build.mjs [body fingers platforms arms town under sails balloon prop gull boat crown teeth]` (12 s for all; kit in `art/props/kit.mjs`; writes `game/data/props/open_palm/<part>/`).
- Paintings: `node art/props/open_palm/layer.mjs art/paint/open_palm_<x>.glsl game/assets/stages/open_palm/<x>.png 2048 512` (sky 2048 1152, brush 512 512 --data).
- Pictures: `art/shot.sh res://src/tools/stage_shot.gd -- open_palm /abs/out fight,left,right,wide 1920x1080 300 crowd+grey` (needs absolute paths). Magenta = a hole in the scenery.

## Done
Everything in the task: stage data, 9 cloud and sky planes, body, fingers, platforms, town, life (mill, balloon, gulls, boats, flags, washing), foreground wisp, distant crown and teeth.

## Measured (25 Dec)
- 19 props, 158,136 triangles (budget 250,000). Stage textures about 25 MB in memory (budget 40).
- Mean L* behind the fight 84 to 91 over 11 cameras. Darkest: low corners (`rb` 84.1, 10% of pixels below 70), where the shaded underside fills the picture.
- No magenta holes at the camera limits. Slowest stage tick 0.17 ms in a 2,400 tick MatchSim run (`sim` option of stage_shot).
- `y_bottom` is -24, not -60: the solid block now ends where the palm does, so there is no invisible wall beside the narrower wrist. The rule tests gave the same failures with both values.

## Known problems
- Cream platform tops against cream cloud are the weakest contrast in grey; the dark line under the lip carries the edge.
- Far clouds still look a little like boulders at the highest camera.
- The foreground wisp can cover the bottom of the big bolt.
- Boats sometimes pass right behind the hanging houses.
- Not yet seen inside MatchView: on 25 Dec `match_view.gd` did not compile (no `FxLayer` class yet) and `cpu_player.gd` lines 120 and 151 had parse errors.
- Speed of drift, wind and gusts was only checked in stills. Frame rate was not measured on a GPU.

## Next
Polish after the lead's review.
