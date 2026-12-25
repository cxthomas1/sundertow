# 06 - Building this in Godot 4 with code-made art

Written 2026-12-25. For the person (or agent) who builds Stage 2 and 3.

## How to read the marks

- **[SOURCED: url]** - the claim is in a web search result for that page. I could not open pages in full: `docs.godotengine.org` and `godotengine.org` are blocked from this container, so I read search extracts, not whole pages. Re-check exact property names in the editor.
- **[KNOWLEDGE]** - from my own background knowledge, not checked.
- **[INFERENCE]** - my reasoning.
- **[MEASURED]** - I ran it in this container today (section 2). No Godot was used; Godot is not installed.
- **[CORRECTED]** - changed in the fact-check pass of 2026-12-25. The Godot claims were compared with the documentation source on GitHub (`godotengine/godot-docs`, `stable` branch, which is 4.8).

---

## 1. Decisions in one page

| Question | Decision | Why |
|---|---|---|
| Fighter art | **Procedural 3D meshes, cel-shaded, drawn as if 2D, in real time** | Best result in a side-by-side test (section 2). Volume, twist and foreshortening come free; the same skeleton gives every pose |
| Stage, UI, effects, faces | **Drawn 2D**: SVG rendered to PNG in Chromium, plus numpy painting, plus shader-drawn effect shapes | Vector drawing is crisp and controllable where nothing has to rotate |
| Fallback 1 | Same models, pre-rendered to sprite frames with normal and mask maps | Keeps all art work if real-time 3D gives trouble |
| Fallback 2 | SVG cut-out parts on Bone2D/Polygon2D | Only if the user rejects 3D outright. It reads as a mobile game |
| Scene layout | One 3D world, long-lens Camera3D, fighters on the plane z = 0, painted stage layers at real depths, UI on a CanvasLayer | Parallax, zoom and shake all come from one camera |
| Engine | **Godot 4.8-stable**, with 4.7.2 as the safe retreat | Section 3 |
| Renderer | **Forward+**, if it passes the day-one smoke test; shaders written so Compatibility also works | Section 4 |
| Simulation | Own 60 Hz tick, plain data, no CharacterBody2D | Section 6 |
| Hit freeze | Integer counter per entity | Section 6 |
| Animation | Own pose files (JSON) and a small evaluator, not AnimationTree | Section 5 |
| Move data | JSON, checked by a Python schema script | Section 7 |
| Sound | numpy to WAV, ffmpeg to OGG for music | Section 10 |

**This needs the user's yes.** The brief says "2D cel-shaded". The recommended look is 2D and the play is 2D, but the fighters are 3D models underneath, like Guilty Gear Xrd. Say so in the pitch.

**Stage 2 blocker.** Godot is not on this machine, and the container's network settings allow package registries plus one unrelated host only [MEASURED: environment settings]. I found no official Godot package on PyPI or npm [SOURCED: search returned only snap, direct download and source build; https://docs.godotengine.org/en/stable/engine_details/development/compiling/compiling_for_linuxbsd.html]. Someone must allow the download host before Stage 2. Official builds are on https://github.com/godotengine/godot/releases and https://godotengine.org/download/archive/4.8-stable/. Export templates are also needed to hand over a runnable Windows build [KNOWLEDGE].

---

## 2. The test: same character, two pipelines [MEASURED]

I built one generic test dummy both ways, by code only, and looked at the results. It is a pipeline test, not a character proposal.

| | A. Layered SVG cut-out | B. Procedural 3D + cel shader |
|---|---|---|
| Author input | ~12 parts, hand-written paths with 3 tones each | 29 parts as distance-field shapes, turned into meshes with numpy |
| Build time | Chromium screenshot 76 ms | 1.2 s for all meshes, 0.1 s to pose |
| Clean line and shape | **Better.** Fists, visor and highlights look deliberate | Lumpy in places; ink lines a little jagged |
| Light direction | Wrong as soon as a limb rotates: the painted shadow turns with it | Right in every pose |
| Torso twist, fist toward camera | Not possible without redrawing the part | Free |
| Second pose | Joints show seams; looks like a paper puppet | Looks like a new drawing |
| First impression | Good mobile game | Frame from a cel-animated fighter |
| After one fix pass | - | Separate fingers, helmet blades, thigh armour, cleaner ring: about 25 changed lines |

Verdict: **B wins on the thing the user cares about most (not a mobile game)**. A wins on flat graphic detail, so use A's method for eyes, decals, UI, logos and stages.

What B did *not* prove: a human face, hair, cloth, or final quality. The dummy was helmeted, thin and rough.

Pictures (test dummy only, do not reuse the design; the first try looked too close to a famous blue robot hero):
- `/home/user/platform-fighter/docs/research/img/06-test-3d-cel.png` - 3D, after one fix pass
- `/home/user/platform-fighter/docs/research/img/06-test-svg-cutout.png` - SVG cut-out

Code, in scratch space that may be cleared: `/tmp/claude-0/s/105515422491/scratchpad/pipe/` (`it2/mesh.py`, `page.html`, `svg.py`).

### Software rendering speed in this container [MEASURED]

Three figures of 67k triangles each, two passes (ink hull + cel), plus an edge and downsample pass, WebGL2 in Chromium:

| Resolution | lavapipe | SwiftShader |
|---|---|---|
| 1280x720 | 130 ms/frame | 93 ms/frame |
| 1920x1080 | 206 ms/frame | 154 ms/frame |
| 1920x1080, 2x supersampled | 525 ms/frame | 381 ms/frame |

At 270k triangles per figure, 720p on lavapipe took 424 ms. So triangle count matters here: work at 30k-70k per fighter.

Estimate for a full Godot frame with stage, glow and effects: 0.3-0.8 s at 1080p, so a 10-second 60 fps clip takes about 3-8 minutes [INFERENCE]. Record at 720p for motion checks and 1080p for approval shots. **Never judge real-time feel from this container.** Judge timing from fixed-step video, and performance on the user's PC.

---

## 3. Engine version

- **4.8-stable came out 10 December 2026** and is marked latest [SOURCED: https://github.com/godotengine/godot/releases/tag/4.8-stable, https://godotengine.org/download/archive/4.8-stable/]. 4.7 came out 18 June 2026, followed by 4.7.1 and 4.7.2 [SOURCED: https://godotengine.org/article/maintenance-release-godot-4-7-2/].
- 4.8 is two weeks old and has no maintenance release that I could find. Nothing we need is 4.8-only (its new `Trail3D` node is a useful extra, see section 9). [CORRECTED: exception added] If anything odd shows up, drop to 4.7.2 and do not spend a day on it [INFERENCE].
- Pin the exact version in `CLAUDE.md` and in the test script.

What changed that matters to us:

| Version | Change | Effect here |
|---|---|---|
| 4.4 | Pipelines detected and precompiled at load (Forward+ and Mobile) [SOURCED: https://docs.godotengine.org/en/stable/tutorials/performance/pipeline_compilations.html] | No first-hit stutter in Forward+ |
| 4.5 | Stencil buffer, with an outline preset (`STENCIL_MODE_OUTLINE`) and an x-ray preset; marked experimental [SOURCED: https://docs.godotengine.org/en/stable/classes/class_basematerial3d.html]. [CORRECTED: "on all three renderers" was not found on either docs page, so test it] | Second option for silhouettes |
| 4.6 | Glow blends before tonemapping; Screen is the new default and is clearly brighter than the old Soft Light. 4.8 defaults: intensity 0.3, strength 1.0, HDR threshold 1.0 [CORRECTED: values added; the environment tutorial still names Soft Light and is out of date] [SOURCED: https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.6.html] | Old glow tutorials give wrong numbers |
| 4.6 | 3D IK: TwoBoneIK3D, FABRIK3D, CCDIK3D [SOURCED: https://godotengine.org/releases/4.6/] | IK exists for 3D skeletons, not 2D ones |
| 4.6 | 2D renderer batching rework, 1.1x-7x in GPU-bound cases (dev-snapshot figure) [SOURCED: https://godotengine.org/article/dev-snapshot-godot-4-6-dev-5/] | Cheaper UI and 2D effects |
| 4.7 | Keyboard events now report device 16 and mouse 32; joypads keep 0-15 [SOURCED: https://github.com/godotengine/godot/pull/116274, https://github.com/godotengine/godot/blob/master/core/input/input_event.h] | Old "keyboard is device 0" code breaks silently |
| 4.7 | HDR display output for 2D and 3D; not on Compatibility [SOURCED: https://phoronix.com/news/godot-4.7-released, https://docs.godotengine.org/en/4.7/tutorials/rendering/hdr_output.html] | Optional extra, not a goal |
| 4.8 | Makima curve interpolation [SOURCED: https://godotengine.org/releases/4.8/] | Less overshoot than cubic; easy to copy into our own evaluator |
| 4.8 | **New projects ignore gamepads while the window is not focused** (`input_devices/joypads/ignore_joypad_on_unfocused_application`) [SOURCED: https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.8.html] [CORRECTED: added] | Good default for players. Automated tests with a virtual gamepad under Xvfb may get no input until the window has focus |
| 4.8 | Alt+Enter toggles fullscreen by default [SOURCED: https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.8.html] [CORRECTED: official source] | Do not add our own Alt+Enter toggle, or it fires twice |

---

## 4. Renderer: what each gives, and the risks

| Feature | Compatibility (OpenGL) | Mobile | Forward+ |
|---|---|---|---|
| MSAA for 2D | No | Yes | Yes |
| HDR 2D viewport | **No** [CORRECTED: confirmed in the 4.8 table] | Yes | Yes |
| Compute shaders | No | Yes | Yes |
| Depth texture in shaders | Yes | Yes | Yes |
| Normal-roughness texture | No | No | **Yes** |
| Pipeline precompile | No: warm up by drawing each effect once at load | Yes | Yes |
| Glow | Own simpler version | Full | Full |

[SOURCED: https://docs.godotengine.org/en/4.8/tutorials/rendering/renderers.html (MSAA 2D, compute, depth); https://docs.godotengine.org/en/4.7/tutorials/rendering/renderers.html (HDR 2D row, seen for 4.6 and 4.7, cut off in the 4.8 extract); https://docs.godotengine.org/en/stable/tutorials/shaders/screen-reading_shaders.html (normal-roughness); https://docs.godotengine.org/en/stable/tutorials/performance/pipeline_compilations.html]

Notes:
- Compatibility glow hides Levels, Normalized, Strength, Blend Mode, Mix and Map, and always blends as Screen [SOURCED: https://docs.godotengine.org/en/stable/tutorials/3d/environment_and_post_processing.html].
- A docs issue says HDR 2D *does* now switch Compatibility to a float buffer, against the official table [SOURCED: https://github.com/godotengine/godot-docs/issues/10896]. The 4.8 table still says not supported, so plan without it. [CORRECTED]
- The docs say Compatibility is usually good enough for 2D [SOURCED: 4.8 renderer page]. We are not a normal 2D game: we want strong glow, clean edges and no stutter.

### Software rendering reality

- `--headless` uses a dummy renderer: **no images at all** [SOURCED: https://ask.godotengine.org/150510/godot-headless-not-same-godot-window-cant-render-the-backend]. One report says Movie Maker with `--headless` crashes on 4.7.2 (search extract, exact repository not identified). Use `--headless` for import, export and simulation tests only.
- Pictures need Xvfb plus a software driver. The route with the most working examples is OpenGL: `xvfb-run ... --rendering-driver opengl3 ... --write-movie` [SOURCED: https://github.com/nomud-work/vigil-crypt, a Godot 4.7 scene whose meshes, textures and sounds are all made in code].
- Software Vulkan has a bad history with Forward+: crashes in 2023 [SOURCED: https://github.com/godotengine/godot/issues/82435] and a wrong editor grid [SOURCED: https://github.com/godotengine/godot/issues/92653]. More recently one project booted 4.7.2 Forward+ on lavapipe under Xvfb with clean logs [SOURCED: https://github.com/nurockplayer/eddington-1919/pull/255]. Another found the reverse of the old advice: llvmpipe OpenGL crashed, lavapipe drew the scene [SOURCED: https://github.com/Kokanee25/Western/issues/1634].
- **This container already has both.** Mesa llvmpipe for OpenGL, lavapipe (Vulkan 1.4) at `/opt/lavapipe/lvp_icd.json`, and SwiftShader at `/opt/swiftshader-llvm-fast/` [MEASURED]. Those two libraries are marked internal, do not ship: use them for rendering here, never in a build.

### Decision and test order

Pick **one** renderer for screenshots and for the shipped game. If the user approves shots from one renderer and plays another, the approval means nothing.

1. Smoke test Forward+ on lavapipe: cel mesh + ink hull + glow + screen-reading shader + 10 s movie.
2. If it crashes, looks wrong, or takes over 2 s/frame at 720p, try **Mobile** on lavapipe (same driver family, lighter).
3. If that fails, use **Compatibility** on llvmpipe, and fake HDR glow with our own additive glow sprites and blur pass.

Write shaders for the shared subset from the start: unshaded, own light direction, no compute, no normal-roughness texture. Then step 3 costs hours, not weeks.

### Commands to start from (untested here; Godot not installed)

```bash
# import assets, no display needed
godot --headless --path game --import
# simulation tests, no display needed
godot --headless --path game --script res://tests/run_all.gd
# video, OpenGL path
xvfb-run -a -s "-screen 0 1920x1080x24" godot --path game --rendering-method gl_compatibility \
  --rendering-driver opengl3 --audio-driver Dummy --resolution 1280x720 \
  --fixed-fps 60 --quit-after 600 --write-movie /tmp/out.avi -- --scene=showcase
# video, Forward+ path
VK_ICD_FILENAMES=/opt/lavapipe/lvp_icd.json xvfb-run -a -s "-screen 0 1920x1080x24" \
  godot --path game --rendering-method forward_plus --rendering-driver vulkan ...
```

- `--import` implies `--editor` and `--quit`; `--headless` already sets the dummy audio driver [SOURCED: https://docs.godotengine.org/en/4.8/tutorials/editor/command_line_tutorial.html].
- Movie writers: AVI (MJPEG, 4 GB limit), PNG sequence + WAV (lossless, slow), OGV (editor builds only) [SOURCED: https://docs.godotengine.org/en/stable/classes/class_moviewriter.html]. Use PNG+WAV for approval shots, AVI for checks. ffmpeg with libx264, libvorbis and libtheora is installed [MEASURED].
- Movie Maker forces the same delta every frame, however slow the render [SOURCED: same page]. So a 0.5 s/frame render still gives a correct 60 fps video. It uses its own audio driver that captures game sound to the file [SOURCED: https://godotengine.org/article/movie-maker-mode-arrives-in-godot-4/]: this is how we check sound with no sound card.
- Anything timed by the wall clock breaks when recording runs slow. Count ticks, never seconds [SOURCED: a CI project hit this; fits the point above].
- Stills: `await RenderingServer.frame_post_draw`, then `get_viewport().get_texture().get_image().save_png(path)` [KNOWLEDGE].
- Build a `showcase` scene that plays scripted inputs and saves named frames. Every review then uses the same shots.

---

## 5. Art pipelines compared

Scores out of 10 are my judgement for *an AI author who writes code and checks renders* [INFERENCE, informed by section 2].

| Pipeline | Still | Motion | Fix cost | 8 fighters | Main failure |
|---|---|---|---|---|---|
| Vector drawing live in `_draw()` | 4 | 4 | low | 5 | Flat, jagged, slow in GDScript |
| SVG parts, rigid cut-out (Node2D) | 6 | 4 | low | 6 | Puppet look; light rotates with limbs |
| SVG parts + normal/mask maps + Polygon2D skinning | 7 | 5 | high | 4 | Better light, still no twist; hand-weighting meshes in code |
| **Procedural 3D, cel-shaded, real time** | **8** | **9** | medium | **8** | Faces, lumpy anatomy, CG look if normals are careless |
| Same 3D, pre-rendered to sprites | 8 | 7 | medium | 6 | Memory; fixed angles; no close-ups |
| Drawn frame by frame as SVG | 5 | 3 | very high | 1 | Hundreds of consistent figure drawings; not realistic |

Why 3D suits a code author:
- Work is numbers and shapes that can be checked by rendering, not freehand anatomy. A 2026 benchmark of models writing procedural 3D code found that many rounds of look-and-fix was the main driver of success [SOURCED: https://arxiv.org/abs/2606.01057]. It did not test characters.
- I found no benchmark on AI-drawn SVG *characters* in poses. The weak score is from my test, not from literature.

Shipped games that back the approach:
- **Guilty Gear Xrd**: 3D models built specially for custom cel shaders; tiny errors in surface normals show as big blotches [SOURCED: https://www.ggxrd.com/Motomura_Junya_GuiltyGearXrd.pdf]. About 40k triangles per character, no normal maps, and key poses without interpolation [SOURCED: https://game.watch.impress.co.jp/docs/news/20150307_691725.html] [CORRECTED: the triangle count moved to this better source]. Full, smooth animation was tried and dropped because it looked more 3D (search extract of the talk). The model is flipped like a sprite when it turns [SOURCED, forum summary: https://www.neogaf.com/threads/guilty-gear-xrds-artstyle-gdc-talk.1026430/]. Roughly 500 bones per character on average, said by the speaker himself [SOURCED, opened: https://raw.githubusercontent.com/dklassic/GDC-transcript/HEAD/static/src/transcript/yhGjCzxJV3E.txt] [CORRECTED: was second-hand]. Each pose is held for a chosen number of game frames [SOURCED, forum: https://polycount.com/discussion/comment/2107579]. Stage and camera stay at 60 fps.
- **Dead Cells**: 3D models rendered to 2D sprites with paired normal maps, because redrawing every change by hand cost too much [SOURCED: https://www.jikguard.com/news/art-design-deep-dive-using-a-3d-pipeline-for-2d-animation-in-dead-cells]. This is our fallback 1.

### Recommended pipeline, step by step

1. **Model** (Python + numpy, offline). Each body part is a distance-field shape: tapered capsules, ellipsoids, rounded boxes, cut and smoothly merged. Surface nets turns it into a mesh. Normals come from the field itself, so they are smooth and exact. Soft suit = one skinned mesh; armour = rigid parts, one bone each.
2. **Budget**: 30k-70k triangles, 40-80 bones, 25-60 parts per fighter.
3. **Per-vertex data**: colour id, ink width, shine, emission. Few textures: one decal atlas (eyes, emblems, panel lines) from SVG.
4. **Export** as `.glb` (Python can write it directly) or as raw arrays that a Godot tool script turns into ArrayMesh + Skin. Prefer `.glb`: runtime-built skinned meshes are badly documented and people report invisible meshes [SOURCED: https://forum.godotengine.org/t/surfacetool-generated-mesh-not-visible-if-using-setbones-setweights/48250].
5. **Normals and compression**: Godot may compress mesh normals on import. If cel edges look blocky, turn on the "disable compression" import option [KNOWLEDGE; a commit note mentions blocky normals as the symptom].
6. **Ink outline**: second pass, front faces culled, vertices pushed along the normal by a fixed number of pixels. Give each part its own hull: that also draws the inner lines between parts. Splitting vertices at hard edges tears the hull open [SOURCED: https://forum.godotengine.org/t/inverse-hull-outlines-on-meshes-with-custom-normals/145554], so keep vertices shared and round every edge slightly in the distance field. Skinning moves NORMAL and TANGENT but not CUSTOM channels, so if outline normals must differ from shading normals, store them in TANGENT [KNOWLEDGE].
7. **Cel shading**: unshaded material, one light direction in *view* space, so the shadow shape stays designed when the camera moves. Tones: lit, shadow, deep shadow, highlight, rim, bounce.
8. **Faces**: the biggest risk. Smooth simplified head, normals bent toward a plain ellipsoid, eyes and mouth as swapped SVG decals (about 8 expressions). Or a visor.
9. **Extras in motion**: per-bone scale for squash, stretch and oversized fists; smear meshes; own spring chains for scarves, antennae and cables, stepped once per tick so they obey hit freeze.

Values that worked in the test (start here, then tune):

| Item | Value |
|---|---|
| Lit/shadow threshold on dot(N, L) | 0.12 |
| Deep shadow threshold | -0.38 |
| Shadow colour | **Per material, from file 05 section 3.2** [CORRECTED: the test used base x (0.56, 0.55, 0.80) + (0.02, 0.02, 0.06), one tint for every colour: yellow then goes to olive brown, while file 05 wants amber] |
| Deep shadow colour | same [CORRECTED: the test used base x (0.34, 0.33, 0.58) + (0.01, 0.01, 0.05)] |
| Bounce from below, in shadow only | + (0.10, 0.16, 0.36) x facing-down amount |
| Highlight | dot(N, half vector) > about 0.95, armour only |
| Rim | 1 - N.z > 0.62, on the back-light side; colour (0.55, 0.85, 1.0) |
| Edge softness | `fwidth(x) * 0.75` each side of every threshold |
| Outline width | **0.8% of the fighter's height on screen, clamp 1.5-6 px** (file 05 section 3.3), times a per-part factor of 0.5-1.2 [CORRECTED: was 0.4% of screen height. The test figure was about 700 px tall, so 3-4 px there is about 0.5% of its height. On a 180 px fighter 4 px would be 2.2%, far too heavy] |
| Ink colour | 30% of (base x 0.18) + 70% of dark navy, not black |
| Light, view space | (0.55, 0.75, 0.62) normalised |
| Model turn from pure profile | about 30 degrees toward the camera |

Godot shader sketch (untested):

```glsl
shader_type spatial;
render_mode unshaded, cull_back;
global uniform vec3 key_dir_view;
float st(float e, float x){ float w = fwidth(x) * 0.75; return smoothstep(e - w, e + w, x); }
void fragment(){
    vec3 n = normalize(NORMAL);            // view space
    float d = dot(n, normalize(key_dir_view));
    vec3 base = COLOR.rgb;                 // vertex colours are not converted from sRGB for you: convert once, here or on export [CORRECTED]
    vec3 s1 = base * vec3(0.56, 0.55, 0.80), s2 = base * vec3(0.34, 0.33, 0.58); // placeholder: look up the material's own shadow colours
    ALBEDO = mix(s2, mix(s1, base, st(0.12, d)), st(-0.38, d));
}
```

MSAA smooths silhouettes but not lines drawn inside a shader, so the `fwidth` softening is required [KNOWLEDGE]. Set tonemapping to Linear so palette colours reach the screen unchanged [KNOWLEDGE].

### How this fits with note 05 (cel shading)

- Note 05 assumes 2D drawn parts and lists 3D-to-sprite as the fallback. This note reverses that, because of the side-by-side test in section 2. **[CORRECTED: resolved]** 3D is the working choice, because file 05 judged its shader only on flat test shapes while this file compared both routes side by side, and the project's concept-art tool (`/home/user/platform-fighter/tools/sculpt`) already sculpts in 3D. **It stays provisional until the user says yes to 3D models under a 2D look.** File 05's tones, ink, value ranges, stepped poses and per-character light are the look standard.
- Take over two of its findings here: angular, tapered light planes beat round capsules, so cut flat planes into the distance fields and do not stop at my round dummy; and store a chosen shadow colour per material instead of the multipliers in the table above, which are only a start.
- Its rule "swap drawings, do not only rotate" becomes: swap hands, heads and smear meshes, and stretch bones on key poses.

### Fallback 1 numbers: pre-rendered sprites [INFERENCE]

45 actions x 10 drawn poses = 450 frames. At 512x512: 1.05 MB raw or 0.26 MB as BC7. One fighter = 118 MB for colour, about double with a normal/mask map. Four fighters = roughly 0.9 GB before trimming empty space, about half that after. Usable on a PC, but close-ups for ultimates need separate renders.

### Fallback 2 notes: 2D rigs in Godot

- Polygon2D bends badly without extra inner points and weights painted for them; changing bones means setting the rest pose and syncing again [SOURCED: https://docs.godotengine.org/en/4.8/tutorials/animation/2d_skeletons.html].
- **2D IK**: SkeletonModificationStack2D is still marked experimental in 4.8, "may be changed or removed" [SOURCED: https://docs.godotengine.org/en/4.8/classes/class_skeletonmodificationstack2d.html]. Do not build on it. Two-bone IK is ten lines of cosine rule.
- For real 2D lighting, CanvasTexture holds a normal map and a custom `light()` replaces Godot's own [SOURCED: https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/canvas_item_shader.html].

### SVG rule for everything 2D

Render SVG to PNG in **Chromium**, never through Godot's importer. Godot rasterises SVG on import and does not support filters or full SVG [SOURCED: https://forum.godotengine.org/t/working-with-svg-best-practices/133133, https://forum.godotengine.org/t/svg-sprites-in-godot/82504]. Chromium gives blur, noise and blend modes, and renders in under 0.1 s [MEASURED]. Render at 2x the largest on-screen size.

### Why one 3D world and not a SubViewport per fighter

Godot supports the SubViewport route [SOURCED: https://docs.godotengine.org/en/4.8/tutorials/rendering/viewports.html], but transparent SubViewports darken edges unless drawn with premultiplied alpha [SOURCED: https://forum.godotengine.org/t/subviewport-with-transparent-background-darkening-sprites/142900], each needs its own resolution that fights with camera zoom, and glow and depth no longer agree. A single 3D world avoids all three. Keep SubViewports for character select and portraits.

**Scale [CORRECTED: added, the notes mixed units].** The simulation works in `u` (file 03). The view uses 1 u = 0.1 Godot units, so a standard fighter of 18 u is 1.8 units tall. The default view is 108 u = 10.8 units high. [INFERENCE]

Camera: field of view 15-25 degrees, so the stage reads flat but layers still slide [INFERENCE]. At 20 degrees, the default view needs a camera distance of D = 10.8 / (2 x tan 10) = 30.6 units. [COMPUTED] A layer at depth z behind the fight moves on screen at `D / (D + z)` of fighter speed, where D is camera distance: at D = 20, z = 20 gives half speed.

### Animation data

Own system, for four reasons: the pose must be a pure function of (state, frame); it must stop during hit freeze; text files are easy for an AI to write and review; and hit volumes can be baked from it.

```json
{ "id": "jab1", "frames": [
  {"at": 1,  "pose": "jab_windup",  "ease": "hold"},
  {"at": 4,  "pose": "jab_hit",     "ease": "snap", "smear": "arc_small", "scale": {"handR": 1.35}},
  {"at": 7,  "pose": "jab_follow",  "ease": "out_cubic"},
  {"at": 14, "pose": "idle_a",      "ease": "in_out"} ] }
```

- A **pose** = root offset + rotation for pelvis, chest and head + one aim direction per limb bone. That is about 15 small vectors. My three test poses read correctly on the first try [MEASURED].
- Hold drawn poses for 2-3 ticks in normal actions and 1 tick in fast ones; move the root, camera and effects every tick. This is the Xrd effect. Judge idles and runs by eye: they may need smoothness.
- Stage 2 minimum per fighter: about 45 actions. Reuse poses across actions; plan about 110 unique poses per fighter [INFERENCE] [CORRECTED: was 80-120, file 07 says 110-130].
- AnimationPlayer stays useful for UI and cameras. AnimationTree is not needed.
- **Bake** hurt and hit capsules from the poses to 2D per frame, offline. The simulation then never touches a skeleton.

---

## 6. Simulation: fixed 60 Hz, own physics

**Do not use CharacterBody2D or Area2D for the fight.** Godot physics uses floats and is not suited to deterministic simulation [SOURCED: https://www.gdquest.com/library/glossary/deterministic_simulation], signals arrive in engine order, and a platform fighter needs its own rules for ledges, drop-through and hit freeze anyway.

Project settings:

| Setting | Value | Reason |
|---|---|---|
| `physics_ticks_per_second` | 60 | Default is already 60 |
| `physics_jitter_fix` | 0 | Docs advise 0 with custom interpolation or netcode |
| `max_physics_steps_per_frame` | 8 | Default. Below about 60/8 = 7.5 fps the game slows down |
| physics interpolation | off | We do our own |
| `Input.use_accumulated_input` | false | Otherwise similar events are merged until the frame is drawn |

[SOURCED: https://docs.godotengine.org/en/stable/classes/class_engine.html, https://docs.godotengine.org/en/stable/classes/class_input.html]

Structure:

```gdscript
# Match.gd - the only node with gameplay in _physics_process
func _physics_process(_dt):
    var inputs = input_sampler.take()   # one InputFrame per player
    sim.step(inputs)                    # plain data, no nodes, no delta
    view.on_events(sim.events)          # sounds, sparks, shake
func _process(_dt):
    view.draw(sim)                      # reads only
```

Order inside `sim.step`: (1) store inputs in the buffer; (2) entities in hit freeze only count down and read freeze-time inputs; (3) state machine, `frame += 1`; (4) speeds; (5) move and collide, swept against ground and platforms; (6) hit capsules against hurt capsules; (7) resolve all hits together, so trades are fair; (8) blast zones; (9) emit events.

Rules:
- Time is integer ticks everywhere. No `delta`, timers, tweens or `await` in the simulation.
- Own seeded random generator, stored in the match state.
- Go through players in a fixed order; never rely on scene-tree or dictionary order.
- Godot's Vector2 is 32-bit while GDScript floats are 64-bit [KNOWLEDGE]. Pick one for positions and stick to it. Floats are enough for local play. Online rollback between different machines would need fixed-point; it is out of scope, but this split keeps that door open.
- **Test**: record inputs, replay twice, compare a hash of the state every tick. Run CPU against CPU headless for thousands of ticks to catch stuck states.

Displays above 60 Hz: blend the *root position* between the last two ticks, keep poses stepped. Blending shows the past and adds a little delay [SOURCED: https://docs.godotengine.org/en/stable/tutorials/physics/interpolation/physics_interpolation_introduction.html], at most one tick (16.7 ms). Offer it as an option.

### Hit freeze per entity

- Each fighter, projectile and hit effect has `freeze: int`. While above 0 its state frame, speed and pose stay put.
- Attacker and victim freeze; everyone else, the camera, the music and the UI keep going. `Engine.time_scale` slows everything that uses delta [SOURCED: https://uhiyama-lab.com/en/notes/godot/hit-feedback-hitstop/], which is wrong with four fighters. It also does not change the tick rate [SOURCED: Engine class page].
- During freeze: the victim shakes (drawing offset only, size from file 02 section 2.5, flipping each tick, fading; sideways only on the ground, both axes in the air) [CORRECTED: a second shake size stood here], the attacker holds the contact pose, sparks start at once, and inputs are still buffered.
- Bigger hits may add a short *view-only* effect: background dims, camera pushes in. Formulas for freeze length belong in the mechanics notes.

### Shake

Keep a `trauma` value from 0 to 1. Offset = max offset x trauma squared x smooth noise; fade in 0.2-0.5 s [KNOWLEDGE]. Push along the launch direction first, then noise. Never let shake move the simulation. Give it a slider in options.

---

## 7. Move data

**Use JSON for moves, poses and fighter stats.** It diffs cleanly, a Python script can check and chart it without Godot, and it can reload while the game runs. `.tres` gives typed fields in the editor, but nobody will be clicking in the editor here [INFERENCE]. Use `.tres` for things Godot owns: materials, themes, bus layout.

```json
{ "id": "nair", "category": "air", "total": 38, "landing_lag": 7,
  "autocancel": [[1, 2], [32, 38]], "anim": "nair",
  "hits": [
    {"active": [5, 9],  "bone": "footR", "radius": 0.28, "damage": 9.0, "angle": 361,
     "kb_base": 30, "kb_growth": 90, "freeze_mult": 1.0, "fx": "hit_mid", "sfx": "kick_m"},
    {"active": [10, 20], "bone": "footR", "radius": 0.22, "damage": 6.0, "angle": 361,
     "kb_base": 20, "kb_growth": 80, "freeze_mult": 1.0, "fx": "hit_light", "sfx": "kick_s"}],
  "movement": [{"at": 3, "vel_y": 0.0, "mode": "set"}] }
```

(The numbers only show the format; they are not balance values.)

**[CORRECTED] Three files had three schemas. The one to build is file 03 section 11.12** (`bkb`, `kbg`, `set_kb`, `hitlag`, sizes in `u`), plus `anim`, `cancel_frame` (first frame another action is allowed) and `anim_end` (last frame of the picture). `frames` and `active` are inclusive at both ends, and the first frame of a move is 1.

- Godot reads every JSON number as a float [KNOWLEDGE]: convert frame counts to `int` on load.
- Load once into typed classes. A misspelled key must stop the game with file and field name, not default to 0.
- Python checks: active frames inside total, known bones, known effect and sound names, a frame-advantage table for review.
- Confirm that `.json` files are included in exported builds [KNOWLEDGE: easy to miss].

---

## 8. Input for two local players

- **Do not route gameplay through InputMap.** Read devices directly each tick: `Input.get_joy_axis(device, axis)`, `Input.is_joy_button_pressed(device, button)`, `Input.is_physical_key_pressed(key)`. This also avoids the 4.7 device-number change. Keep InputMap for menus.
- Also catch presses in `_input()` and hold them until the next tick, or a tap shorter than 16.7 ms is lost [INFERENCE].
- One `InputFrame` = stick x/y, second stick, button bits. CPU players and replays produce the same thing. The simulation cannot tell them apart.
- Players join by pressing a button; the slot stores `{type: pad, device}` or `{type: keys, layout: 1 or 2}`. On disconnect, pause and ask.
- Use *physical* key codes, so layouts survive AZERTY and QWERTZ [KNOWLEDGE].
- **Two players on one keyboard**: many keyboards lose or invent keys once three are held in the wrong pattern; two at once is the only safe number [SOURCED: https://deskthority.net/wiki/Rollover]. Modifier keys are usually wired separately [KNOWLEDGE]. So: few buttons per player, remapping, and a key test screen. Recommend a gamepad for player 2.
- Suggested keys: P1 `WASD` + `F G H` + `Left Shift` + `Space`; P2 arrows + numpad `1 2 3` + `Right Ctrl` + numpad `0`, with `, . /` for keyboards without a numpad.
- Keyboards have no light tilt, so give strong attacks their own button.
- Stick: radial dead zone about 0.2; "smash" flick = past 0.8 within 3 ticks of leaving 0.3, as a setting from 2 to 5 [INFERENCE; tune by hand] [CORRECTED: one value with file 01].

---

## 9. Effects and particles

- GPUParticles2D: `emit_particle()` works on Forward+ and Mobile only [SOURCED: https://docs.godotengine.org/en/stable/classes/class_gpuparticles2d.html]; 3D particle trails are not in Compatibility [SOURCED: https://docs.godotengine.org/en/stable/tutorials/3d/particles/trails.html].
- CPUParticles2D is close in features, slower in bulk, and gets no new features [SOURCED: https://docs.godotengine.org/en/latest/tutorials/2d/particle_systems_2d.html].
- **Main effects should be our own meshes**, driven by tick number: impact stars, crescent slashes, shock rings, ink smoke puffs, speed lines. Cel-shaded effects are *shapes with hard edges and two or three tones*, not soft dots. Soft round particles are a big part of the mobile look [INFERENCE].
- Shape life by shader threshold: animate the cut-off on a noise texture so smoke breaks apart in hard-edged pieces.
- Own meshes also obey hit freeze and replay the same way every time. Use built-in particles only for dust, embers and stars in the background.
- **`Trail3D`, new in 4.8** [CORRECTED: added]: draws a ribbon behind a moving node, flat or facing the camera, limited by time or length, with width and colour curves. Limits: one active trail per node, and its colours cannot go above 1.0, so glow must come from the material. Renderer support is not stated. [SOURCED: https://docs.godotengine.org/en/stable/classes/class_trail3d.html] It runs on real time, not on our tick, so it will not stop during hit freeze [INFERENCE]. Fine for a quick test of launch trails; use our own tick-driven ribbon mesh in the final version.
- Pool everything; draw each effect once off-screen at load. Compatibility needs this to avoid stutter [SOURCED: pipeline page].
- Screen reading (heat haze, shock-wave bend): Godot copies the screen the first time a 2D node asks for it; later nodes see the same old copy unless a BackBufferCopy sits between them [SOURCED: https://docs.godotengine.org/en/stable/tutorials/shaders/screen-reading_shaders.html]. In 3D, transparent objects never appear in that texture [SOURCED: https://docs.godotengine.org/en/latest/tutorials/shaders/shader_reference/spatial_shader.html], so do bends as one full-screen pass at the end.
- Glow: only energy, visors and impact cores go above 1.0. Threshold 1.0 with HDR; armour and backgrounds stay below. Glow everywhere looks cheap.

---

## 10. Sound and music from code

**Buses**: Master (hard limiter) <- Music, SFX, Impact, Voice, UI, Ambience.
- Compressor on Music with its side-chain set to Impact, so music dips under big hits. Attack 20-2000 microseconds, release 20-2000 ms, threshold -60 to 0 dB [SOURCED: https://docs.godotengine.org/en/stable/classes/class_audioeffectcompressor.html]. Start with 3-4 dB of dip and 150 ms release.
- AudioEffectHardLimiter on Master, ceiling about -1 dB.
- AudioStreamPolyphonic plays many sounds through one player, 32 voices by default [SOURCED: https://docs.godotengine.org/en/stable/classes/class_audiostreampolyphonic.html]. Use one per category, with a cap per sound.
- `AudioStreamWAV.load_from_file()` loads WAVs at run time [SOURCED: https://docs.godotengine.org/en/stable/classes/class_audiostreamwav.html], handy while tuning.

**Hit sound recipe** [KNOWLEDGE], **replaced by the tested one in file 07 section 10** [CORRECTED]: click (3-8 ms of filtered noise) + body (sine dropping from about 180 to 50 Hz over 80-150 ms) + texture (metal ring, energy zap or cloth) + a short tail. Heavier hit = lower, longer, more tail. Make 3-5 variants, with +/-5% pitch at play time. Start the sound on the tick freeze begins.

**Music**: numpy synth (saw stacks, FM bells, plucked strings, noise drums, FFT reverb) to 48 kHz WAV, then OGG with ffmpeg.
- Choose tempos with a whole number of samples per beat, so loops are exact at 48 kHz: 120 = 24000, 125 = 23040, 128 = 22500, 144 = 20000, 150 = 19200.
- For a clean loop, render it twice in a row and keep the second pass, so reverb tails wrap.
- Make layers (drums, bass, chords, lead) as separate files of the same length, to add layers on the last stock.
- Check by eye and number, since nobody can listen here: spectrograms, peak level, loudness with ffmpeg's `ebur128`. Aim for -16 LUFS per music **file**, played on a bus at -5 dB; the whole match should land at -18 (file 07 section 9.1). [CORRECTED: levels aligned]
- **Honest limit**: synthesised music can be good in an electronic style. Realistic orchestra, guitar or singing will sound fake. An AI author also cannot hear the result, so a human ear must approve it.

---

## 11. Order of work for Stage 2

| Gate | Pass when | If not |
|---|---|---|
| G0 | Pinned Godot runs here | Ask the user to allow the download host |
| G1 | 10 s smoke movie on Forward+/lavapipe looks right, under 2 s/frame at 720p | Mobile, then Compatibility |
| G2 | One fighter in one key pose at 1080p looks premium next to the style guide | Fix the model and shader. **Do not animate yet** |
| G3 | Idle, run and one strong attack in motion, with freeze, sparks and shake | Fix timing and poses |
| G4 | All 45 actions, one full stage, sound | - |

Run G2 before writing move code. It is the cheapest place to find out that the look fails.

With 4 cores, software rendering uses all of them [INFERENCE from llvmpipe's threading]. Parallel agents should write code and data at the same time but take turns to render.

---

## 12. Risks, worst first

1. **Faces and hair in 3D by code.** Untested. Prefer visors, masks and non-human heads in the first four fighters.
2. **User rejects 3D under a 2D look.** Ask in Stage 1 with a picture.
3. **Godot cannot be downloaded here.** Ask now.
4. **Forward+ on software Vulkan crashes.** Gate G1; shared-subset shaders.
5. **CG look**: fully smooth motion, uneven normals, thin lines. Held poses, distance-field normals, bold lines.
6. **Feel cannot be judged here.** No real-time play in this container. The user must play each build.
7. **Music quality.** Electronic style, human approval.
8. **4.8 is new.** 4.7.2 is the retreat.

## 13. What I could not check

- Any Godot code or command here: Godot is not installed. The first smoke test settles it.
- HDR 2D in Compatibility: **settled**, listed as not supported in 4.8. [CORRECTED]
- Whether the stencil outline preset and `Trail3D` work on Compatibility: test.
- GPUParticles2D trails in Compatibility: test.
- Outline, vertex-colour and per-character light details of Xrd: **mostly settled** by 4Gamer, see file 05 section 2.1. The base threshold is 90 degrees, shifted per vertex (file 05 section 2.3). Values per fighter are still unknown. [CORRECTED]
- Whether GitHub downloads work from this container: not tried, since the task said not to download.
- Real performance on the user's PC: unknown hardware.
