# Sculpt: how we draw characters in code

Every character is a set of 3D signed-distance shapes, ray-marched once and then inked and cel-shaded in 2D (`engine.js`). No downloaded assets.

    node render.mjs chars/<name>.js out.png [scale] [W] [H] ['{"camera":{...}}']
    # draft: scale 0.5 (about 5 s). final: scale 1.5, W=1000 H=1200

A character file exports `{ materials, glsl, camera, light?, ink?, bloom? }`.
* `materials`: index = id. `{base, type, sh1?, sh2?, hi?}`; type is cloth, skin, metal, glow, hair or glass. Leave sh1/sh2 out and the engine derives hue-shifted shadows (toward violet). Index 0 is unused.
* `glsl` defines `void scene(vec3 p)` which calls `U(distance, id)` once per solid, and `vec4 paint(int id, vec3 p, vec3 n)` for flat painted detail (eyes, stripes, emblems, panel lines). Return alpha 0 for no paint.
* Axes: y up, x right, z toward the viewer. Feet near y=0, a normal hero is about 1.8 tall. Fighters face screen right in a three-quarter view.
* Helpers are in `lib.glsl`: ell, cap (round cone between joints), box, cyl (along y), tor (ring in xy), tube, lock (tapered hair or horn), ribbon (scarf, cape, blade), smin/smax (blend k), rX rY rZ.

## Working method
1. Set joints first (hip, knee, ankle, shoulder, elbow, wrist, head) as vec3 values and check the pose at scale 0.4 before adding detail. Look for one clear line of action.
2. Make a local frame per body part, as `H(p)` and `T(p)` do in the examples: subtract the position, then rZ, then rY. Paint the face in head space where +z is the face.
3. Join shapes of the same material with smin so they become one inked form. Different ids meet with an ink line.
4. Big shapes, then medium, then small. Leave rest areas. Detail collects at the face, the hands and the signature item.
5. Render, look at the PNG, fix, repeat. Expect 8 or more rounds.

## Known traps
* `ell` and `ribbon` are not exact distances: very thin ones (under 0.012) show holes. Keep thickness at 0.014 or more.
* `abs(x)` mirroring is fine, but do not put a shape across the mirror seam with a wrong distance.
* smax cuts (`smax(a, -b, k)`) make collars, coats and mouths. A shell is `abs(d)-thickness`.
* Rim light comes from the back right. Dark materials need it to read; do not use pure black.
* Skin needs type skin, or shadows go grey.
* Head too small or limbs too thin reads as a doll. Hands, feet and head are 15 to 30% larger than life.
* Cost grows with the number of U() calls: 120 is fine, 250 is slow.
