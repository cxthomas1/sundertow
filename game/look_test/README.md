# Look test: our game with modern materials and light

This folder is a test. It is not part of the game. `web/build.py` already leaves it out. An export by hand from the editor would still take it along: for that, `look_test/*` has to be added to `exclude_filter` in all three presets of `game/export_presets.cfg` (not done here, that file belongs to the game).
Renderer: Compatibility (WebGL 2), the same as in the browser. Pictures: `out/look_test/`.

## The finished picture: three fighters, one light
| File | What it is |
|---|---|
| `scene.gd` | Puts Skip, High Five and Humph into the arena. All places and cameras are numbers in `VIEWS`. The heights are those of the real game: match 86, near 78 (the closest), far 188 (the widest), on a phone 71.7 and 156.7 (`phone`, `phone_far`). For looking at the work: close, hit, skip, skip_kick, skip_face, high_five, humph. Own view: `name:who:pose:turn:x:y:height` |
| `take.gd` | Makes the pictures: `art/shot.sh res://look_test/take.gd -- /home/user/sundertow/out/look_test match,hit`. Phone: view `phone`, size `1688x780` |
| `fighter.gdshaderinc` | What all three fighters share: a warm gold edge on the side of the star, a cold edge on the other side with a trace of the player colour. `bold` (0 for a portrait, 1 at match distance) and `far_k` (1 at the widest camera) make the edges broader |
| `energy.gdshaderinc`, `plasma.gdshader` | One recipe for all fire of the star shards: white-hot heart, coloured body with threads, dark torn edge. Used by the boot of Skip, the tank of Humph and the arm of High Five (`high_five/aura.gdshader`) |
| `sheets.py` | Puts pictures side by side: before_after, grey, detail, skip_outline |
| `quality.gd`, `lite/` | The light version for phones. `lite/make_tex.py` makes the small pictures, `lite/make_mesh.gd` the thin bodies |
| `display.gd`, `portrait.gd` | Sketch of the display: frame, marker and a thin ring on the deck in the colour of the player (as in the style guide), a glowing core in the colour of the fighter that gets more unstable with damage, small cores for lives. On a phone small panels between stick and buttons; the buttons come from `data/ui/touch.json`. `portrait.gd` takes the faces from the bodies |
| `web.gd`, `web_try.sh` | The same scene in a browser. `game/look_test/web_try.sh <scratch folder> full` or `light` exports it alone. The real game is not touched |
| `hit/` | The hit: `hit.gd` (all of it follows from the time since the blow, so it can stand or play), `make/smoke.py` makes the smoke. Smoke knows how light passes through it from six sides, so the flash lights it |
| `skip/build/` | Skip from numbers to game files: `all.sh stand`, `all.sh kick`, then `export.py`. Steps that are new: `tail.py` (shape of the coat tail), `legs.py` (large folds instead of many small ones), `hair.py` (three steps of hair, parted fringe). A new head alone: `head_bake.py 2048 7800 <pose>`, `lash.py <pose>`, `head_only.py`. The face of each pose is three numbers in `sdf.py` (`FACE`) |

Switches for `take.gd`, set before the command: `LIGHT=1` light version. `HUD=1` with display, with `TOUCH=1` the one for phones and the touch buttons. `T=0.2` the hit so many seconds later. `NOFIG=1` without fighters. `TEXLIST=1` lists the pictures and their memory. `HIDE=hair` hides parts.

**After a change to a fighter or a picture the light version has to be made again:** `make_mesh.gd -- skip_stand,skip_kick,high_five,humph`, then `make_tex.py`, then `godot --headless --path game --import`.

How the fighters stand out from the planet: **the planet is dark, the fighters are lighter and have a warm edge.** The first version did it the other way round (pale planet, dark fighters). In colour that worked, in grey it did not. Two lights reach fighters only (`board` from the front, `edge` from behind): `light_cull_mask` works for directional lights in this renderer. Cast shadows are blue, not black (`light()` in `arena/shaders/hull.gdshader`). A soft dark spot lies below every fighter, also in the air; in the air the cast shadow fades. The deck mirrors the feet a little (full version only). The small platforms throw no shadow, so the shadow on the deck is always a fighter. Picture: `out/look_test/grey.png`.

**Proposal for the style guide (not changed there):** behind the fight lightness 34 to 42. The style guide today also allows 70 and more. With real light on real materials that does not work: a pale ground swallows yellow cloth, skin and white armour.

Measured at the size of a phone (844x390), brightness 0 to 255:

| | Fighter | Behind him | Mean difference per point |
|---|---|---|---|
| Skip | 124 | 81 | 61 |
| High Five | 104 | 85 | 46 |
| Humph | 140 | 89 | 64 |

**Measured, match picture 1920x1080:**

| | Full | Light, for phones |
|---|---|---|
| Triangles seen | 244 000 | 152 000 |
| Triangles again for the shadow | 175 000 | 95 000 |
| Draws | 100 | 92 |
| Memory for textures, all together | 554 MB | 142 MB (107 MB at phone size 1688x780) |
| of that, pictures of the scene | about 440 MB | 36 MB |
| Web: data / program | 114.5 MB / 32.0 MB | 41.6 MB / 32.0 MB |
| Web, both packed with gzip | 119.2 MB | 47.7 MB |

The full version is for computers only. The light one looks almost the same: mean difference 3.6 of 255 in the match picture.

The ice is missed by the counter: about 20 000 triangles more. Speed on a real phone is not measured.

## The arena (`arena/`)
| File | What it is |
|---|---|
| `ice_road.gd` | Builds everything: camera, light, planet, ring, deck, ice, mirror in the floor |
| `shot.gd` | Makes pictures |
| `blow.gd` | One hit as a still: flash, chips, dust, own light |
| `balls.gd` | Six test balls in the arena light. Use them to check a material |
| `shaders/`, `tex/`, `mesh/` | Our own shaders, pictures, models |
| `make/calm.py` | Takes the small noise out of the clouds of the planet and paints fewer, larger bands |
| `make/` | The scripts that made pictures and models (Blender, numpy). Run order below |

Pictures:
```
art/shot.sh res://look_test/arena/shot.gd -- /tmp/look match,close,hit,far          # grey figures
art/shot.sh res://look_test/arena/shot.gd -- /tmp/look match,hit 1920x1080 guest       # with High Five
art/shot.sh res://look_test/arena/shot.gd -- /tmp/look wide:10:20:90 2340x1080 nofig    # own view, long phone
```
Views: match, close, hit, far, empty. Own view: name:x:y:height in u. Options, joined with `+`: `guest` (High Five from `../high_five`), `nofig`, `noice`, `mirror`, `noglow`, `noshadow`, `hardshadow`, `ssao`, `aces`, `filmic`.

## How to put a fighter in
```gdscript
var road = load("res://look_test/arena/ice_road.gd").new()
viewport.add_child(road)
road.setup()                              # options: {"mirror": true, "ssao": true}
road.view(Vector2(0, 28), 108)            # middle and height of the picture in u. Match camera, lens 20 degrees
fighter.position = Vector3(-16, 0, 0) * 0.1
road.enter(fighter, [Vector3(-18.5, 0, 2.8), Vector3(-13, 0, 2.8)])   # one entry per sole: x, y of the floor, half width, all in u
```
- **Scale:** 1 u = 0.1 Godot units. A fighter of 16 u is 1.6 high. Floor of the deck is y 0, side platforms y 2.7, top platform y 5.4. The fight is at z 0.
- **Direction:** the camera looks from +z to -z. Feet at the origin. A fighter who looks to the right looks to +x, turned about 30 degrees to the camera.
- **Render layers:** `enter()` puts every mesh on layers 1 and 2. 1 = seen by the camera, 2 = also seen by the mirror in the floor.
- **Materials:** `StandardMaterial3D` or a `spatial` shader **with light** (not `unshaded`), so that key light, shadow and sky work. Set ALBEDO, METALLIC, ROUGHNESS, NORMAL_MAP, AO. Cast shadows on. No ink line, no own background.
- **How bright:** the light is made for normal materials. White cloth about 0.75, white armour 0.65, skin 0.35 to 0.6, black cloth 0.03. Above 0.8 it turns into flat white.
- **Glow:** only what really shines. EMISSION above 1 starts to glow, 3 to 5 is a strong core. Glow does not light its surroundings: add a small `OmniLight3D` (range 1 to 2, energy 0.5 to 2, no shadow).
- **Fighters with their own sky or rim light** (High Five has `sky`, `rim_dir`, `rim_col`): give them ours. `sky = load("res://look_test/arena/tex/sky_light.hdr")`, `rim_dir = road.RIM_DIR`, `rim_col = road.RIM_COLOR`. In this file +z is in the middle, as Godot wants it.
- **At most 8 lamps** reach one mesh. The arena uses 4 (three along the light line, one for hits).

## The light
| Light | From | Job |
|---|---|---|
| Key, warm white, with shadow | left, high, in front | shape and cast shadow |
| Star, gold, no shadow | left, behind | warm edge |
| Cold blue, no shadow | right, behind | cold edge, lifts the fighter off the planet |
| `board` and `edge`, fighters only | front, and behind left | lift the fighters off the picture without touching the deck |
| Three small lamps, gold | front edge of the deck | the light line shines on feet and legs |
| Sky picture `sky_light.hdr` | all round | soft light and all reflections: planet, ice, star, plus broad soft lights behind the camera |
| `deck_light.png`, `small_light.png` | baked in Blender | shade in the seams (alpha), warm light of the light lines on the hull (colour) |

## Making it again
```
PY=/opt/blender/venv/bin/python3; W=<work folder>; cd game/look_test/arena/make
$PY planet_map.py $W 4096          # about 3 minutes -> planet.png
$PY ring_plate.py $W 1.28 40       # about 6 minutes -> ring.exr, 60 000 pieces of ice, one layer per light
$PY plates.py space ../tex 1.28    # gas, stars, moon, remnant of the hypergiant
$PY plates.py ring $W/ring.exr ../tex   # takes the grain out first (denoiser that is part of Blender)
$PY sky_light.py $W/planet.png ../tex/sky_light.hdr
$PY surfaces.py ../tex             # ceramic, metal, ice
$PY deck.py $W 2048 24             # model and bakes, 5 to 10 minutes -> deck.glb, small.glb, *_AO.npy, *_GLOW.npy
$PY light_map.py $W ../tex         # packs the bakes
$PY props.py ../mesh               # ice pieces near and far, grey figures
```
Then copy `planet.png` to `tex/`, `deck.glb` and `small.glb` to `mesh/`, and run `godot --headless --path game --import`.
A new shape of the deck needs a new bake: the places on the light picture change with it.

## What it costs
The arena alone, first version, at 1920x1080 in this container (no graphics card). Newer numbers with all fighters stand at the top.

| | Match picture, 4 grey figures | With High Five |
|---|---|---|
| Triangles seen | 127 000 | 156 000 |
| Triangles again for the shadow | 79 000 | 108 000 |
| Draw calls seen | 71 | 81 |
| Texture memory, all together | 237 MB | 296 MB |

- Deck 43 512 triangles, side platform 14 700 (used three times), ice 159 pieces in 6 draws (22 000), planet and its air about 25 000. The counter of Godot counts a swarm of ice only once: `shot.gd` prints 20 000 too few.
- Our own pictures are 132 MB of that: they are not compressed in the full version.
- Download: about 10 MB as WebP plus 1.8 MB models. The planet alone is 4.7 MB.

**Done in the light version:** pictures half as wide and high and packed (Basis Universal), shadow picture 2048, thinner bodies and deck, planet with fewer pieces, deck throws no shadow. **Next, if a phone is still too slow:** the planet as a finished picture instead of a live ball; simpler side platforms (4 000 triangles are enough at match distance); far bodies for the shadow; fewer materials per fighter; glow at half size. `mirror` and `ssao` are off already.

## Known limits
- Glow, shadows, sky reflections, tone curve and colour all work in Compatibility. Reflections of the picture itself (SSR), bounced light and depth of field do not exist there.
- The floor reflects the baked sky. The fighters appear in it only in the full version (`mirror`, a second small picture of the fighters per frame).
- White edges against a dark ground still show small steps at 1080p: this renderer has only multi-sample smoothing (4x), no smoothing afterwards. On a phone with two or three points per point it does not show.
- `skip/jet.gdshader` and `humph/jet.gdshader` are no longer used.
- `blow.gd` is the first try at a hit, a still. The newer one is `../hit/hit.gd`.
- The planet turns slowly in `advance(dt)`. The ring does not turn: it is a finished picture.
- Runs in Chromium 159 with WebGL 2 and gives the same picture (mean difference 1.0 of 255 in the match picture). Not tried in Safari, Firefox or on a phone.
- The bodies are stills in fixed poses. None of them moves yet.
- Skip close up: small tears in the rolled sleeve cuffs, a doubled jaw line on the left, thin and straw-like hair ends, a jagged zip on the collar. At match distance they do not show.
- Skip against her approved sheet (`skip_outline.png`): less hair at the sides, the hand with the key lower, the coat tail shorter and higher.
- These pictures in `out/look_test/` show the **earlier** state and were not made again: all `arena_*.png`, all `high_five_*.png`, `skip_back`, `skip_boot`, `skip_coat`, `skip_game`, `skip_ready` and the folder `humph/`.
