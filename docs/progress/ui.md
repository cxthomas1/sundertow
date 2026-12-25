# UI: progress

**Look decided (25 Dec):** an exploded machine drawing in flat enamel. Every part is a polygon, sharp at any size. Words are sawn in two and lock.

## Tools
- Font: `python3 art/ui/build_font.py --proof` (writes the ttf files, `glyphs.json` and `out/ui/font_proof.png`).
- Portraits: `art/shot.sh res://src/tools/portraits.gd -- skip all` (framing in `assets/ui/portraits/bust.json`). Run again after a change to Skip's mesh, then `godot --headless --path game --import`.
- HUD pictures: `art/shot.sh res://src/tools/hud_shot.gd -- $PWD/out/ui all` (cases starting with `a_` are contact sheets of one animation).

## Files
`theme_kit.gd` (UiKit: colours, type, plates, bolts, timing), `ui_shape.gd` (sharp polygons), `hud.gd` (Hud), `hud_block.gd` (one player), `hud_kit.gd` (kit window, one drawing per fighter), `hud_timer.gd`, `hud_banner.gd` (announcements), `hud_marks.gd` (tags, edge bubbles), `hud_part.gd`.

## Decisions
- Ultimate meter is pale cyan, used for nothing else. Full = the name plate turns into one bright plate that says ULTIMATE, and rays turn behind the bust.
- The bolt: 0% flush, 150% almost out and loose, KO flies off. A new one screws in on respawn.
- From 150% the figures get a cream line as well as deep red, because deep red alone disappears in grey.
- Blocks fade to 35% when a fighter is behind them, and leave during ultimates and at GAME.
- Four players: small blocks, stocks above three are written as "bolt x N".
- Letter heights at 1080p: damage 92 (63 with four players), timer 40, names 25 (22 with four), tags 23.

## Done
Font, Inter, UiKit, HUD for 1 to 4 players, announcements, portraits for four palettes (large, attack, happy, hurt). A full match with real MatchSim ran from READY to GAME with the HUD. HUD cost without a GPU here: about 0.2 ms a frame on average, single frames up to 8 ms (first drawing of a word, on a busy machine).

## Next
Menus with the same kit. Kit windows for Humph (tank), High Five (lamps), Morsel (full mouth) in `hud_kit.gd`. `Hud.user_scale` (HUD size) and `Hud.show_tags` need an options menu.

## Known problems
- Movement was judged from still frames only, never in real time.
- Not yet run inside MatchView: `fx_layer.gd` did not compile at 19:20 (line 235, still being written). Seen over the real Open Palm with `hud_shot.gd -- <dir> full,mid 1920x1080 stage`: reads well.
- Long names (MISS DIRECT, KING CAPUT) are squeezed hard with four players.
- With several CPU players every tag says CPU in the same grey. Only costume and bust tell them apart.
- Skip's eyebrows stay red in every palette (model paint).
