# UI look: the burst star
Pictures: `out/world/ui_*.png`. Drawing code to copy numbers from: `art/concepts/world/ui*.py` (all flat polygons). Units: 1920 x 1080. W = visible width (`App.room`; 2337 on a phone of 844 x 390). Nothing of this is in the game yet.
**Idea.** One star burst. Its light is one long line, thick at the star, thin at the end. That line is the crossbar of the logo, the top edge of every plate, the ultimate meter and the needle of the clock. Logo star, damage gauge and lives are one drawing: a dark shell with light inside.
**Rules.** One accent per plate, and it is the fighter's or the player's colour. Gold only for what starts something. No glow blur, no gradients, no scan lines, no made-up readouts, no frames round frames. Ornament: at most one large ellipse or arc per screen.

## Colours (`theme_kit.gd`, constants)
| Now | New | Use |
|---|---|---|
| `INK` | `#0B0A1E` | outlines, words on bright plates |
| `SHEET2` / `SHEET` | `#0A0F2C` / `#121A45` | page, its second tone |
| `GLASS` / `INK2` | `#1D2757` / `#2A2F4C` | plate at rest / plate that is not possible (words `#7E88B5`) |
| `RIM` / `TRACE` | `#8E9DDC` / `#2B3872` | line of light at rest / orbits |
| `PAPER` / `PAPER2` | `#F4F5FC` / `#B4BEE0` | words, chosen plate / lower half of cut words, second words |
| `PICK` / `PICK2` | `#FFD65A` / `#FFAA2B` | plate that starts something, light of the logo |
| new `EMBER`, `EMBER2`, `WINE` | `#FF6B2C` `#D9362B` `#7A1B3F` | burst star only |
| `HEAT` (steps, no blend) | 0 `#F4F5FC`, 50 `#FFE08A`, 100 `#FFA62B`, 150 `#FF5A3C` | damage number |
| `PLAYER`, `CPU` | unchanged | plates P1 to P4 |
| `BRASS*`, `TOMATO*`, `CHARGE*`, `BAY*` | delete | the meter takes the pale tone of the fighter |

Fighters: shard, dark, pale, bay. Skip `#2E9BFF #1455B8 #A9DBFF #123F86`; High Five `#FF4F7B #B3204F #FFB3C6 #7A1746`; Humph `#17D39B #0B8264 #A6F7DC #0B5B52`; Qualm `#B9C9FF #5666B8 #F1F4FF #15172E`. Belongs in each fighter's data file as `ui`. Skip and Qualm are provisional until their drawings are chosen.

## Letters
`art/concepts/world/ui_letters.json` has the layout of `game/assets/fonts/glyphs.json` (cap 700 of 1000, `poly`, `small`, `kern`, the same characters) and two more cuts: `body` (logo) and `bar`. `UiKit._load` can read it as it is. Set `UiParts.SLANT` 0.30 (unchanged). The number uses `small` at every size. TTF and `web/display.woff` still have to be built from it with `art/ui/build_font.py`. Body text stays Inter.
Sizes (capital height): head 66, call 70 to 82, plate 36 to 40, table 34, smallest 31 (= 11 points on a phone). Inter at least 32.

## Shapes
| Shape | Proportion |
|---|---|
| Plate | Rectangle, only the lower right corner cut: 0.30 x height up, 0.60 x height along. Height at least 123, gap 23 |
| Line of light, at rest | On the top edge, 4 thick at the left, 1.2 at the right, colour `RIM` |
| Line, chosen | From 40 left of the plate to 90 right of it, 12 thick to 1.5, accent colour; star at the left corner (radius 40 across, 36 up, white core half as large). Plate pearl, words ink |
| Call plate (FIGHT, REMATCH) | 141 high, gold, right quarter gold 2 behind a slanted edge; white line 14 to 2, from 60 to 90 left to 160 to 200 right; star 70 x 25 |
| Tag (P1, CPU 4) | Plate 40 to 52 high in the player's colour, word 31 to 34 in ink, 14 left and right |
| Needle star | Four hollow points, `r(a) = (abs(cos)^(2/p) + abs(sin)^(2/p))`-type curve, see `glint()`, p 2 to 2.5 |
| Orbit | Ellipse, height 0.24 x width, tilted -13 degrees, line 3 |
| Bay edge (select) | Pearl wedge 14 wide at the top, 4 at the bottom, slope 0.2 |
| Outline of words on a picture | ink, 0.06 x capital height, at least 5 |

## Core (`HudBlock._core`, new; `UiParts.core` for lives)
Outline = the cut of the fighter (`CUT` in `ui_core.py`, 5 to 8 corners, radius 1). One plate per side, open in the middle (40%). Tones `#6C78A8 #434D7C #272E54` by direction, each with 10% shard colour; outer 13% lighter. Ink outside 0.085 x radius.
| State | From | Plates out | Turn | Light leaking (x radius) | Heart | Pulse every |
|---|---|---|---|---|---|---|
| Whole | 0 | 0 | 0 | none, only seams | diamond 0.30 | none |
| Cracked | 50 | 0.15, top two only | 5 deg | 1 up, 1.50 | star 0.34 | 60 frames |
| Leaking | 100 | 0.17 | 6 deg | 3, up to 1.56 | star 0.46 | 36 frames |
| Critical | 150 | 0.36, plates 0.86 | 15 deg | 5 to 6, up to 1.95 | star 0.66 | 20 frames |

Pulse: `b = pow(1 - (t % n) / n, 2.2)`; light x (1 + 0.18 b), plates out x (1 + 0.5 b), heart x (1 + 0.35 b). It changes shape, not brightness, and never comes more than three times a second. The ray that points up stays under 74 units, or it crosses the floor line.
Number: whole to 99; from 100 one cut (slope 0.105, 0.20 x cap above the base line, slit 0.045 x cap); from 150 the halves stand 0.05 x cap apart to each side with a pearl line 0.025 x cap round them. The cut never runs through the middle, so 0 cannot look like 8.
Life: fighter's outline, coloured rim, dark shell (0.75), white diamond (0.55). Gone: outline only.

## Block (local units, origin = middle of the core, at y 966; right half of the picture is the mirror image, words are not)
| Part | Place |
|---|---|
| Core | radius 48 |
| Orbit with spare lives | arc of radius 82, 128 to 232 degrees on the outer side, line 3.5 in ink 11; lives radius 16.5, 34 degrees apart. Core plus spares = all lives. More than 3: one spare and `x N` |
| Number | cap 92, from x 100, base line y +32 |
| Ultimate | line from x 92, length 372, y +49, 13 to 5 thick, ink 5 round it, empty `#39457F`; fills away from the core in the pale tone with a white tip. Full: white, star 48 x 32 at the end, and the word ULTIMATE instead of the name |
| Tag and name | tag from x 96, y +63, 40 high; name cap 31 beside it |
| Kit | after three digits, x 100 + width("188") + 24, 64 high, no window: Skip boot, High Five five lamps, Humph tank, Qualm two echoes |

| Players | Scale | Core x, no touch | Core x, touch |
|---|---|---|---|
| 2 | 1.0 | 130, W-130 | 566, W-631 |
| 3 | 0.72 / touch 0.60 | 92, 580, W-92 | 566, 886, W-631 |
| 4 | 0.72 / touch 0.60 | 92, 580, W-580, W-92 | 566, 886, W-951, W-631 |

At 0.72 and 0.60 tag and name keep their size (31). At 0.60 the line is 232 long, no name, no kit, y 974. Everything lies between y 886 and 1076: the lowest 18%. HUD SIZE may only make it smaller. `set_fade(0.35)` stays.

## Arriving and leaving (frames, `UiKit.away`)
| What | In | Out |
|---|---|---|
| Plate | 0 to 8 from 300 right, clipped to its own rectangle; the line of light is there first. Stops dead. 9: line 4 to 12 thick and star 44 x 36, back in 6 | 6, to the left; the line goes 2 later |
| Plate chosen | pearl at once; line runs from the star to its end in 4 | 3 |
| Bays | 8, along their slanted edge, 2 apart | 6 |
| Words of a match | halves from both sides in 8, on the line of light; lock 9: line x 2, star at the end | 8, the same way |
| Damage | number jumps as today; core gets one full pulse, 10 | |
| Life lost | plates fly outwards 14, light 20 | place stays an outline |
| Life back | 0 to 14 a spare leaves the orbit along an arc and grows to 48; 14 closes, star 110 x 84; 20 done | |
| Change of screen (`Blades`) | two dark halves, 8, meet on the line of light; pulse 1 | 8 |
| Logo | line 0 to 10 out of the star, halves 4 to 12 from both sides | with the screen |

## Part, and the function that changes
| Part | File: function |
|---|---|
| Colours, letters, outline | `theme_kit.gd`: constants, `_load`; `enamel` gets `line()` instead of rim and shade; new `taper(a, b, w0, w1)`, `glint`, `ell`; delete `bolt`, `hole`, `bolt_side`, `bolt_head`, `_bolt_parts`, `PITCH`, `BRASS*` when nobody calls them |
| Plates | `ui_parts.gd`: `plate`, `call_plate`, `stepper`, `lid`, `back`, `pick`, `rail`, `gauge` |
| Core, orbit, burst | `ui_parts.gd`: `core`, `orbits`, `burst`; page `page` |
| Logo | `logo.gd`: `build` (letters from `body`; perspective from the star outwards, 1 + 0.8 x distance / 10 cap; two `UiShape.split` with slope 0 at 0.497 cap, slit = line + 0.034 cap each side), `_half` (above pearl, below pearl 2), `_axis` (line 0.140 cap at the star, 0.074 at the ends, needle 0.9 cap), `_bolt` becomes `_star` (0.92 cap up and down); delete `_screw`, `_side_bolt`, `_side`. Star stands for the first I, else in the first O, else in the gap nearest 62% |
| Icon | `icon.gd`: first letter, same cut, star with four side points; 512, 180 (no rounding), 64 |
| Title | `title_screen.gd`: `_line`, `_call`; burst star behind the hero in `backdrop.gd` or as 2D |
| Menu, options, controls, moves | `menu_screen.gd` `_sheet`, `_rack`, `_foot`; the others follow from `UiParts` |
| Select | `select_screen.gd`: `_bays`, `_names`, `_line`, `_lines`, `_strip`, `_rail`, `_call`. Places stay. On touch the name goes 46 lower, under BACK. Tiles: 186 x 117, nine fit in 1864 |
| Block | `hud.gd`: `_layout`, `BASE`, `CENTERS`, `SCALES`, `_warm`. `hud_block.gd`: `_num`, `_rail` (tag, name, line), `_bolt` becomes `_core`, `_burst`, `_kit`, `tick`, `ko`, `back`; delete `_plate`, `_bust`, `_frame` |
| Kit | `hud_kit.gd`: `has`, `draw`, and one function per fighter; the bolt in `_boot` becomes a small core |
| Clock | `hud_timer.gd`: `_body`: cap 50, base line y 71, needle 220 to each side; last ten seconds `#FF5A3C`, scale 1.3 |
| Words | `hud_banner.gd`: `_half`, `_half_ink`, `_back`, `_front` (no bolts), `SAW` 0 |
| Marks | `hud_marks.gd`: `_pin`, `_pointer`, `_bubble`, `_arrow`, `_dist`: tag with a needle; eight-sided window radius 58 in the player's colour |
| Results | `results_screen.gd`: `_field`, `_word`, `_table` (rows 70 high, 78 apart), `_menu` |
| Touch | `ui_parts.gd`: `touch_button`, `stick`, `TOUCH_COL`; `web/shell.css`: ink at 62%, ring 6 in the colour of the action, pearl word. Places as today |

## Words that belong to the old story
LAST BOLT becomes LAST CORE. LAST LEGS and TOPPLED! are open: the producer decides (they are in `DEF`). BOLTS as a rule becomes CORES. Tag line: undecided, not in any picture.
## Not tested
Drawn with a browser, not with Godot. Movement, speed and frame rate were not judged. Stage and the figures of Skip and Qualm in the pictures are stand-ins.
