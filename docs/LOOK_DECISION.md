# Look decision: modern materials and light

26 December 2026. **A recommendation. It counts once the owner says yes to question 1.** Until then `CLAUDE.md` and `STYLE_GUIDE.md` stand.
Marks: [measured] here, [opened] page read, [search text] summary only, [estimate] our judgement.

## 1. The answer in ten lines

1. **Can we look like a modern platform fighter? At playing distance, nearly. Close up, not yet.** Two critics gave the test 6.4 and 6.0 of 10 for "modern".
2. **Engine: stay on Godot.** We look flat because we switched light off on purpose. The engine can do more. Unreal stays planned for the later computer game.
3. **What makes the difference:** real light and shadow, metal, cloth and skin, glow, new bodies. The black lines go.
4. **Already good:** the arena's depth, Humph, the force of a hit.
5. **Not good enough:** Skip has a doll's face. High Five sinks into the planet behind him. Shadows are weak at playing distance.
6. **What we need:** nothing to buy or download now. We need your eye and your phone.
7. **What it costs:** $0 for programs. The price is work: four fighters, arena and effects are made again.
8. **What it cannot do:** match a big console game. Human faces will stay behind longest. In the browser there are no true mirror floors, light beams or live bounced light.
9. **What nobody knows:** speed on a phone, and how it moves. The test is still pictures. Its phone version loads 48 MB, today's game 19 MB before the title.
10. **Next:** one moving fighter on your phone. Only then the rest.

## 2. What stays, what changes, what goes

| | |
|---|---|
| **Stays** | Designs, colours and poses of the cast. Arena layout, planet, ring, moon. Rules, timing, camera, computer opponents, touch controls, menu structure, sound, music, story |
| **Changes: bodies** | All four built again on skeletons. In the test only Skip has none. Qualm is untested |
| **Changes: animation** | Timing and key poses stay. New: hair, coat and mantle that swing |
| **Changes: effects** | Lit fire and smoke with a dark side. The hit point stays visible |
| **Changes: interface** | The test's thin panels and glowing core replace the bolts |
| **Changes: style guide** | Out: ink lines, three hard tones, the ban on soft shading and glow. In: one sun, matt cloth and skin, shine only on metal, glass, eyes and shard. Behind the fight lightness 20 to 30, lit bodies 45 or more [estimate, step 1 tests it]. Joyful colour around it. Natural people, clear outlines and "filled = it hurts here" stay |
| **Thrown away** | Flat shaders, black outline, today's Skip model and flat arena surfaces, old portraits and gauge, the test's frozen bodies. Its light, materials, arena and scripts are kept |

## 3. Engines

| Engine | Price, licence | Verdict |
|---|---|---|
| **Godot 4.8, browser** | Free, MIT | **Take.** Chromium shows the same picture as the desktop [measured]. Safari and Firefox not tried |
| Godot, strongest renderer | Free, MIT | No. Not in browsers [opened], double work beside Unreal |
| **Unreal Engine 5** | 5% above $1 million [search text] | **Later,** computer game. In browsers only experimental [search text] |
| **Three.js** | Free, MIT | **Plan B.** More light effects. A third of our code translated, most of the rest new [measured] |
| Unity | Free below $200,000, then $2,310 per person and year [search text] | No. Full rebuild, no clear gain on phones |
| Godot with WebGPU, by a volunteer | Free, MIT | Watch. Phones not confirmed [opened] |

## 4. Shopping list

| Item | Price, licence | Size |
|---|---|---|
| **Needed, already here** | | |
| Godot 4.8 | Free, MIT | 139 MB |
| Blender 5.3.1 | Free, GPL. What we make is ours [search text] | 919 MB |
| **Worth money, later, only after a yes** | | |
| Illustrator paints over the first fighter | $1,200 to 2,400 [estimate] | - |
| Character artist, one figure | $2,000 to 5,000 [search text]. Head alone: not found | - |
| Animator corrects 48 hit poses | $1,600 to 3,800 [estimate] | - |
| **Free, but needs a yes** | | |
| Three.js, for plan B | MIT | 19 MB |
| Base body for human anatomy | CC0 [search text] | 49 MB |
| **Refused** | | |
| Hunyuan3D | Licence excludes EU, UK, South Korea [opened] | not found |
| Motion data of Ubisoft and Bandai Namco | Not for commercial use [opened] | not found |
| Mixamo, Quaternius, other packs | Free, but break our rule "all art made by us" | not found |
| Meshy, Tripo, Rodin | $20 to 30 a month [search text]. Same rule, much rework | online |

People we hire must hand over all rights in writing.

## 5. Order of work

Shares of the work for the new look [estimate]. A failed gate stops the next step.

| # | Step | Gate | Share |
|---|---|---|---|
| 0 | Rewrite `CLAUDE.md` and style guide. Stop making ink-line art | Owner says yes | 3% |
| 1 | High Five moves in a real match: idle, run, heavy hit, fall. Better contrast and shadow. Shown with and without a thin coloured line | In grey, body and planet 15 lightness steps apart (chest today 30 against 31 [measured]). Near 60 pictures a second on the owner's phone. Owner picks the line | 15% |
| 2 | Skip's head, hair and boot | Owner likes her as portrait, close and in the match. Two rounds at most | 12% |
| 3 | Arena final and small | Edges found at once. Game data under 24 MB | 10% |
| 4 | Bodies of Skip, Humph, Qualm | Beside the drawing, a fresh critic finds no serious fault | 25% |
| 5 | All moves, hair, cloth | Hit frames unchanged, rules tests pass | 20% |
| 6 | Effects, interface, portraits | A hit never hides a fighter | 10% |
| 7 | Phone finish | 30 minutes on an iPhone and a mid-price Android: no reload, no missing fighter | 5% |

## 6. Phones

**Nothing was measured on a phone.** The test's phone version: 152,000 triangles, about 110 MB of pictures in memory [measured here].

| Risk | Plan |
|---|---|
| Too slow, too hot | Fighters towards 12,000 triangles (now about 22,000), simpler platforms, planet as a finished picture. The game already lowers its picture size by itself |
| Download too big | Load arena and fighters one by one |
| iPhone reloads the page, Android loses figures | Known browser faults. Test in step 1 |
| Thin bright edges flicker | Wider, softer edge light |

**Weak phones** get the same rules and the same look with less: a dark spot under the feet instead of a live shadow, drawn glow, smaller 3D picture. The old flat look is not kept beside it.

**If that still stays under 50 pictures a second:** compare the same scene in Three.js on the same phone, after a yes to the download. If the fault is faces, hands or poses, a new engine changes nothing.

## 7. Questions for the owner

1. **Is this the direction?** See `out/look_test/before_after.png`. Yes, or keep the drawn look and make it richer?
2. **Now or after the foundation?** You asked for both. Our advice: steps 0 and 1 now while rules and menus carry on, the rest after your phone test.
3. **If Skip's face fails two more rounds, who helps?** A paid artist, the free base body, or nobody? Our advice: a paid artist.

## Sources

- Godot renderers: https://github.com/godotengine/godot-docs/blob/stable/tutorials/rendering/renderers.rst
- Godot with WebGPU: https://github.com/komm64/godot-webgpu
- Three.js: https://github.com/mrdoob/three.js
- Unreal: https://dev.epicgames.com/documentation/unreal-engine/unreal-engine-5-9-release-notes
- Unity: https://tech-insider.org/unity-vs-unreal-engine-2026/
- Blender: https://www.blender.org/support/faq/
- Base body: https://www.blender.org/download/demo-files/
- Hunyuan3D: https://raw.githubusercontent.com/Tencent-Hunyuan/Hunyuan3D-2.1/main/LICENSE
- Motion data: https://github.com/ubisoft/ubisoft-laforge-animation-dataset https://github.com/BandaiNamcoResearchInc/Bandai-Namco-Research-Motiondataset
- Prices of people: `docs/research/future/06-better-art.md`
