# Sculpting a fighter (`art/fighters/<id>/model.js`) or prop (`art/props/<id>/model.js`)

The best example is `art/fighters/skip/model.js`. Helpers are in `art/sculpt/lib.glsl` (ell, cap, box, cyl along y, tor in xy, tube, lock, ribbon, bez, smin, smax, rX, rY, rZ, sph). Older tips: `docs/archive/sculpt_v1/README.md`.

- Space: front +z, up +y, NEAR side (toward the camera when facing right) = -x. Rest pose: standing, arms straight down. Scale: 18 u = 1.8. So a 14 u fighter is 1.4 tall in total.
- `bones: {name: {parent, pos, chain?, index?, dir?, aim?, aimDefault?}}`. Required: pelvis chest head, uarm farm hand _n/_f, thigh shin foot _n/_f. Extra bones are free. `aim: true` bones are posed by `w` (weapons).
- `parts: [{name, bone, mat, sdf, bound: [[x,y,z], r], res, ink, sides, tag, chain, box, blend}]`. `sdf` is GLSL using `p` in the bone's local space and must return a distance. `sides: true` makes _n and _f, authored with +x outward. Keep `bound` tight but never cut the shape. `tag` groups parts the game can hide.
- `materials: [{name, base, type, sh1?, sh2?, hi?, line?}]`, types cloth skin metal glow hair glass enamel. Index 0 is a dummy.
- `paint`: GLSL `vec4 paint(int part, vec3 p, vec3 n, int expr)`, `part` = index in the expanded part list. Alpha 0 none, 1 lit, 2 unlit. Faces go here: eyes, brows and mouth per expression 0 idle, 1 attack, 2 hurt, 3 ko, 4 happy, 5 blink, 6 shout. It runs in WebGL2 **and** Godot: declare loop variables, use `int` loops, no `#define`.
- `stance`: the fighter's default pose. `palettes`: 4, the first is the default; each is `{name, mats: {index: "#hex"}}`.
- Layers at the same depth flicker: keep at least 0.006 between skin, cloth and trim.
- The game mesh is `model.bin`, a compact form (version 2: 16 bit places on one grid per file, step 1/32768 of a unit or the largest part / 65535, brotli). One writer for sculpts and props, `art/sculpt/mesh_bin.mjs` (layout in its head), one reader, `game/src/view/mesh_bin.gd`. A tool with its own geometry calls `write(file, {pos, nor, loc, col, idx})` from it. Old files still load; `node art/sculpt/mesh_bin.mjs pack <file>` makes them small, `info` shows what is inside. A fighter of 107,000 triangles is 0.5 MB.
- Limits: 24 materials, 96 parts, 60k vertices for a fighter, 15k for a prop.

Commands:
```
node art/sculpt/sculpt.mjs render <id> <pose|{json}> out.png --scale .6
node art/sculpt/sculpt.mjs sheet  <id> poseA,poseB out.png --scale .4 --cols 4 [--silhouette]
node art/sculpt/sculpt.mjs mesh   <id> [--kind props] [--fast]   # writes the game files, about 3 s and 6 to 9 s for packing; --fast packs in half a second, a quarter larger
art/shot.sh res://src/tools/pose_sheet.gd -- <id> <poses> out.png 4 480   # the real game shader, about 3 s
```
Prefer `mesh` plus the Godot sheet: it is ten times faster than `sheet` and it is what players see.
