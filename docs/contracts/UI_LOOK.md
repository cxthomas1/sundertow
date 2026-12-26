# UI look: the burst star
Pictures: `out/world/ui_*.png`. **Numbers: `art/concepts/world/ui_look.json`** (colours, core, HUD, fighters), letters `ui_letters.json`, burst `ui_burst.json`, same folder. **Code to copy: `game/src/tools/ui_look_test.gd`, class `Look`**: `light`, `glint`, `blunt`, `text`, `plate`, `glass`, `chosen`, `big_call`, `touch_button`, `star`, `beam`, `logo`, `core`, `number`, `burst_star`. It is checked against the pictures (`ui_look_compare.png`). Copy the numbers into `game/data/ui/look.json`: `art/` is not in the exported game.
Units 1920 x 1080, y down. W = visible width (2337 on a phone of 844 x 390). `[x, y, w, h]` = rectangle. cap = height of the capitals. Accent = the player's or fighter's colour.
**Idea.** One star burst. Its light is one line, thick at the star, thin at the end. It is the crossbar of the logo, the top edge of every plate, the ultimate, the needle of the clock and every edge one can stand on.
**Rules.** Light is white with a gold rim, or a rim in the accent. A gold *plate* only for what starts something (FIGHT, REMATCH). Flat colours: no blur, no gradients, no scan lines, no made-up readouts, no frame in a frame. One large ornament per screen. Never by colour alone.

## Colours (`theme_kit.gd`)
| Today | New | Use |
|---|---|---|
| `INK` | `#0B0A1E` | outlines, words on bright plates |
| `SHEET2`, `SHEET` | `#0A0F2C`, `#121A45` | page, its second tone |
| `GLASS`, `INK2` | `#1D2757`, `#2A2F4C` | plate at rest, plate not possible (word `#7E88B5`, no light) |
| `RIM`, `TRACE` | `#8E9DDC`, `#2B3872` | quiet words, orbits |
| new `LIGHT`, `LIGHT_RIM` | `#FFFFFF`, `#FFC766` | the line of light and its rim |
| `PAPER`, `PAPER2` | `#F4F5FC`, `#B4BEE0` | words and chosen plate, lower half of cut words |
| `PICK`, `PICK2` | `#FFD65A`, `#FFAA2B` | gold plate, its right quarter and the rim of chosen light |
| new `EMBER`, `EMBER2`, `WINE` | `#FF6B2C`, `#D9362B`, `#7A1B3F` | burst star only |
| `HEAT`, three steps, no blend | from 0 `#F4F5FC`, 100 `#FFA62B`, 150 `#FF5A3C` | damage number |
| new `EMPTY`, `METER` | `#1B2247`, `#39457F` | empty life or sign, empty part of the ultimate |
| `PLAYER`, `CPU` | unchanged | P1 to P4 |
| `BRASS*`, `TOMATO*`, `CHARGE*`, `BAY*` | delete | fighter colours come from the data: shard, dark, pale, bay |

## Shapes (h = height of the plate)
| Shape | Exact |
|---|---|
| Plate | Only the lower right corner is cut: 0.30 h up, 0.60 h along. At least 123 high, gap 23 |
| Light `(x0, y, x1, w0, w1, rim)` | Trapezoid, w0 thick at x0, w1 at x1, in the rim colour; on it a white one to 94% of the length, 0.46 w0 to 0.30 w1 |
| At rest | plate `GLASS`, light on the top edge, y + 2, 4.5 to 1.4, gold rim, word pearl |
| Chosen | plate pearl, word ink, light from 40 left to 90 right of the plate, 13 to 1.8, rim accent (menus: gold 2); star on the left corner: 46 x 42 rim, 26 x 26 white |
| Call plate | 141 high, gold, from 74% of the width gold 2 behind an edge leaning 0.36 h; light 80 left to 180 right, 15 to 2; star 72 x 30 and 58 x 22; word ink, cap 70 to 82 |
| Tag (P1, CPU 4) | plate in the player's colour, 40 to 52 high, cut 0.26 h; word ink, cap 31 to 34, 15 in |
| Star `glint(rx, ry, p)` | each quarter: x = rx (1 - t)^p, y = ry t^p, six steps, p 2.6 |
| Outline of words on a picture | ink, round corners, 5 at cap 31, 6 at 66, 9 at 112 |
| Bay edge (select) | pearl wedge, 14 wide at the top, 4 at y 738, leaning 0.2 to the left going down |

**Needles.** `UiShape` loses its soft rim at corners under 60 degrees, so needles get steps. Send every light, star and leak through `blunt()` first (cuts the tip flat, 0.3 px). `UiShape` wants outer loops not clockwise, holes clockwise.
**Letters.** `ui_letters.json` has the layout of `glyphs.json` and replaces it. Cuts: `poly` from cap 60 (middle bars lie free), `small` under it, `body` for the logo. Smallest cap 31 (11 points on a phone). Longer text stays Inter, at least 32.

## Core (`Look.core`)
Outline = `cut` of the fighter, radius 1. One plate per side, open in the middle (0.40). Shell `#46508A` towards the light (up left), `#2A3160`, `#171C3E`, each with 10% shard colour; outer 13% of a plate lighter by 16, 7, 0%. Ink 0.085 r. Under the plates: shard colour, a quarter pale.
| State | From | Plates out | Turn | Light leaks (x r) | Heart | A pulse every |
|---|---|---|---|---|---|---|
| Whole | 0 | 0 | 0 | none, thin seams | diamond 0.30 | none |
| Cracked | 50 | 0.20, only the two at the top | 7 | 1, straight up, 1.46 | star 0.36 | 60 frames |
| Leaking | 100 | 0.17 | 6 | 3, to 1.50 | star 0.46 | 36 |
| Critical | 150 | 0.36, size 0.86 | 15 | 5 or 6, to 1.80 | star 0.66 | 20 |

Pulse every n frames: b = (1 - (t mod n) / n)^2.2. Plates out x (1 + 0.5 b), leaks x (1 + 0.08 b), heart x (1 + 0.35 b). Shape only, no flash, at most 3 a second.
Number (`Look.number`): pearl and whole to 99; from 100 orange with one cut (rises 0.105, 0.20 cap over the base line, gap 0.045 cap); from 150 red, gap 0.06, halves 0.05 cap to the right and left, pearl line 0.025 cap. No percent sign.
Life: outline of the fighter in shard colour, dark shell 0.75, white diamond 0.58 x 0.42, ink 0.25 r. Gone: `EMPTY`, line `RIM`, no diamond.

## HUD block (origin = middle of the core; right half of the screen = mirror image, words and digits are not mirrored)
Core r 48. Number cap 92, x 100, base +32. Ultimate x 92, y +49, 372 long, 13 to 5 thick, ink 5 round it: `METER`, over it the shard colour, over it white at 52% thickness; it fills away from the core. Full: star 50 x 34 at the end, and the name becomes ULTIMATE. Tag x 96, y +63, 40 high, cap 31; name 12 beside it, cap 31. Orbit: arc of 128 to 232 degrees on the outer side, `PAPER2` 3.5 on ink 11 (both / root of the scale). Spare lives on it round 180 degrees: all lives = core + spares; more than 3: one spare and `x N`. Kit sign x 100 + width("888") + 18, y -12, 60 high, no frame: Skip boot, High Five five lamps, Humph tank, Qualm two echoes (`kit()` in `ui_match.py`).
| Players | Scale | y | Core x | Life r | Orbit r, step | Tag + name at most | Kit |
|---|---|---|---|---|---|---|---|
| 2 | 1.0 | 966 | 130, W-130 | 16.5 | 82, 34 | 500 | 1.0 |
| 3, 4 | 0.72 | 974 | 92, 580, W-580, W-92 | 18.5 | 84, 36 | 340 outside, 296 inside | 0.72 |
| 2 touch | 1.0 | 966 | 566, W-631 | 18.5 | 84, 36 | 470 | 1.0 |
| 3, 4 touch | 0.60 | 974 | 572, 890, W-955, W-637 | 26 | 92, 40 | tag only | none |

Three players leave out the third place. Tag and name are drawn at 1 / scale, so they stay cap 31. With 3 and 4 the word in the tag is at most 105 wide: CPU 4 gets narrower but keeps its number, or two of them differ by colour only. 0.60: ultimate 232 long. Measured at the worst (888, all lives, ultimate full, strongest pulse): y 886 to 1072, 9 units between the middle blocks, 14 on a phone. HUD SIZE may only make it smaller.
Clock: cap 50, middle W/2, base 71, ink 7; light from 24 to 244 beside the digits, y 45, 6.4 thick to a needle. Last ten seconds `#FF5A3C`, scale 1.3.
Marks: tag 40 high, cap 31, its needle 26 down to the head. Outside the picture: eight-sided window r 58 in the player's colour with the face, needle towards the fighter to 1.75 r, `2 M` cap 31 under it.

## Touch (`game/data/ui/touch.json` is the source; ours and theirs agree)
Ink under a button 28%, under the stick 22%; 10% within 4 frames while a fighter is behind it. Down: the colour at 80%, ring white, sign ink. Ring 6, sign and word (cap 31, ink 5) never fade. Middle from the right and lower edge in points, size: ATTACK 148/70 92, HEAVY 106/158 74, SPECIAL 56/92 74, JUMP 236/112 76, SHIELD 42/178 66, GRAB 128/232 62, ULTIMATE 54/252 64 (added by the web team, only while the meter is full; not in the pictures). Stick 112/104 from the left, 128, knob 62.

## Screens
| Screen | Exact |
|---|---|
| Title | Page, burst r 500 at (W/2 - 20, 640), villain left at W/2 - 500, 860 high, facing the star, rim `#B9C9FF` 5 on that side; deck (`deck()` in `ui_scene.py`) from W/2 + 150 to the right edge, line of light y 1030; hero at W/2 + 460, 740 high, foot 1022, rim `#FFF1C2`. Logo middle W/2, base 250, cap 116, outline 9 `SHEET2`, reach 2.2 and 1.6. Chosen plate `[96, 918, word + 104, 104]` PRESS ANY BUTTON, on touch `[150, 899, word + 104, 123]` TAP TO START, cap 40. Over the running arena: the same without burst and deck |
| Select | Places as today. Bays to y 738, light 17 to 5 in the player's colour on top; tag y 34; name cap 66, base 178 (touch 234, under BACK), HERO or VILLAIN cap 31, 50 lower. READY and LEVEL plates y 595, 123 high. Colours: no plate, four diamonds 66 apart (21 x 27, chosen 31 x 40 pearl with the colour inside), two arrows, ink 6 round each, y 449 to 572, all of it can be touched. Tiles 186 x 123, y 762, gap 23, nine fit; free place `#10183F` with an empty life. Row below y 929: cores `[28, 380]`, time `[431, 250]`, STAGE `[704, 300]`, MOVES `[1027, 220]`, FIGHT `[1290, 911, 602, 141]`; phone: margin 130, x and w scaled to fit |
| Results | Name cap 112, base 312, WINS cap 84, base 440, in the pale tone, light beside it. Table x 60, w 1000, rows 70 high, 78 apart from y 540, winner pearl; columns 590, 714, 846, 978, heads cap 31. REMATCH `[60, 890, 520, 141]`, FIGHTER SELECT `[610, 899, 230, 132]`, MAIN MENU `[863, 899, 230, 132]`. Winner at x 1545, 860 high, foot 1004; burst r 540 at (1770, 380); deck from 1190, light y 1012 |
| Other pages | Page of two tones (`space()`), plates as above, one arc `TRACE` 3 |

Logo (`Look.logo`): the first I is the star, without an I it stands in the first O, else in the gap nearest 62% (`place()` in `ui_logo.py`). Letters grow from the star outwards, 1 + 0.8 d / 10 cap. Light at 0.497 cap: 0.140 cap thick at the star, 0.074 at the ends; the letters keep 0.034 cap clear. Icon: first letter 0.70 x 0.72 of the side, slit 0.09, star 0.40 up and down, light from edge to edge.
Burst (`Look.burst_star`): fronts from the file, then rings r 0.60, 0.42, 0.27 (height 0.30, tilt -24, far half thinner), two needles 0.98 r across them, core 0.088 r.

## Arriving and leaving (frames)
| What | In | Out |
|---|---|---|
| Plate | light is there first; plate slides 300 from the right inside its own rectangle, 0 to 8, stops dead; 9: light 13 thick and star, back in 6 | 6 to the left, light 2 later |
| Chosen | pearl at once, light runs out of the star in 4 | 3 |
| Bays | 8 along their edge, each 2 later | 6 |
| Words of a match | halves from both sides in 8 on the light; 9: light twice as thick | 8, the same way |
| Damage | number at once, core one full pulse (10) | |
| Life lost, new life | plates fly out 14, leaks 20 | 0 to 14 a spare flies in and grows to 48, 14 the shell closes, star 110 x 84, 20 done |
| Change of screen | two dark halves, 8, meet on the light | 8 |
| Logo | light out of the star 0 to 10, halves 4 to 12 | with the screen |

## Part, and the function of today that changes (`game/src/ui/`, screens in `screens/`)
| Part | File: function |
|---|---|
| Colours, letters, shapes | `theme_kit.gd`: constants, `_load`, `heat`, `shade`, `enamel`; delete `bolt`, `hole`, `bolt_side`, `bolt_head`, then `_bolt_parts` (`UiParts.disc` still uses its `face`) |
| Plates, core, burst, page | `ui_parts.gd`: `page`, `core`, `orbits`, `call_plate`, `lid`, `burst`, `rail`, `back`, `plate`, `stepper`, `gauge`, `pick`, `touch_button`, `stick` |
| Logo, icon | `logo.gd`: `build`, `_screw`, `_bend`, `_body`, `_side`, `_half`, `_bolt`, `_side_bolt`, `_axis`; `icon.gd` |
| Title, select, results | `title_screen.gd`: `_line`, `_call`. `select_screen.gd`: `line_rect`, `tile`, `_bays`, `_names`, `_line`, `_lines`. `results_screen.gd`: `_rect`, `_field`, `_word`, `_table`, `_menu` |
| Menu, pause | `menu_screen.gd`: `_sheet`, `_rack`, `_foot`. `pause_screen.gd`: `_sheet`, `_rows`. The other pages follow from `UiParts` |
| Block | `hud.gd`: `BASE`, `CENTERS`, `SCALES`, `_layout`, `_warm`. `hud_block.gd`: `_num`, `_rail`, `_burst`, `_kit`, `tick`, `ko`, `back`; `_bolt` becomes the core; delete `_plate`, `_bust`, `_frame`. `hud_kit.gd`: `has`, `draw`, `_boot` and one function per fighter |
| Clock, words, marks | `hud_timer.gd`: `_body`. `hud_banner.gd`: `DEF`, `_half`, `_half_ink`, `_back`, `_front`. `hud_marks.gd`: `_pin`, `_pointer`, `_bubble`, `_arrow`, `_dist` |

Words: LAST BOLT becomes LAST CORE, the rule BOLTS becomes CORES. LAST LEGS and TOPPLED! wait for the producer. No tag line in the game yet.
**Not tested:** movement, feel and speed; screens and HUD as a whole were only drawn in the browser. Drawn by Godot: logo, plates, two touch buttons, burst, core and number at 0, 60, 120, 180. The rim of `UiShape` makes everything about half a pixel fatter there. Build shapes once and keep them. Qualm's figure is a stand-in.
