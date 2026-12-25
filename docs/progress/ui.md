# UI: progress

**Look decided (25 Dec):** an exploded machine drawing in flat enamel. Every part is a polygon, sharp at any size. Words are sawn in two and lock.

The game runs from loading to rematch: `game/src/main.tscn` (App).

## Tools
- Font: `python3 art/ui/build_font.py --proof` (writes the ttf files, `glyphs.json` and `out/ui/font_proof.png`).
- Portraits: `art/shot.sh res://src/tools/portraits.gd -- skip all` (framing in `assets/ui/portraits/bust.json`). Run again after a change to Skip's mesh, then `godot --headless --path game --import`.
- HUD pictures: `art/shot.sh res://src/tools/hud_shot.gd -- $PWD/out/ui all` (cases starting with `a_` are contact sheets of one animation).
- Pictures of any screen: `SHOT_TIMEOUT=115 art/shot.sh res://src/app/app_shot.gd -- $PWD/out/app "until:title,60,title.png,F,30,menu.png"`. It presses keys, pads and the mouse; the steps are listed at the top of the file. It prints the smallest letters on each picture. Own settings file, not exported.
- Icon: `art/shot.sh res://src/ui/icon.gd -- $PWD/game/src/ui/icon.png`.
- App tests: `tests/t_app.gd`, 8 tests. Need two lines in `run_tests.gd` (REQUESTS.md).

## Files
HUD: `hud.gd` (Hud), `hud_block.gd` (one player), `hud_kit.gd` (kit window, one drawing per fighter), `hud_timer.gd`, `hud_banner.gd` (announcements), `hud_marks.gd` (tags, edge bubbles), `hud_part.gd`.
Kit: `theme_kit.gd` (UiKit: colours, type, plates, bolts, timing), `ui_shape.gd` (sharp polygons), `ui_parts.gd` (keys, pad buttons, prompts, gauge, device pictures), `logo.gd`, `blades.gd` (the cut between screens), `backdrop.gd` (living stage behind menus), `showcase.gd` (fighters drawn large).
Screens in `ui/screens/`: `ui_screen.gd` is the base; loading, title, menu, select, match, pause, results, options, controls, credits.
App in `src/app/`: `app.gd` (screens, sound, match), `menu_input.gd` (all devices to menu actions), `settings.gd` (rules for every value, `user://settings.json`), `roster.gd` (fighters and stages from the folders).

## Decisions
- Ultimate meter is pale cyan, used for nothing else. Full = the name plate turns into one bright plate that says ULTIMATE, and rays turn behind the bust.
- The bolt: 0% flush, 150% almost out and loose, KO flies off. A new one screws in on respawn.
- From 150% the figures get a cream line as well as deep red, because deep red alone disappears in grey.
- Blocks fade to 35% when a fighter is behind them, and leave during ultimates and at GAME.
- Four players: small blocks, bolts above three are written as "bolt x N".
- Smallest letters 28 px at 1080p, except licence text. A name that would be squeezed too hard with four players is left out; the bust shows who it is.
- Fighter select: slanted bays with the fighter at full height, no grid and no hand cursor. Every player walks through the lines of the own bay. An empty place is one narrow JOIN column with the button to press.
- Only the player who paused moves the pause menu. Enter, Esc, arrows and the mouse always work.
- Gamepad gone: another device takes over with its attack button, or "back" opens the usual menu for everybody.
- After a pause three bolts count down (45 frames).
- A button can hold one action. If the new button already belongs to another action, the two change places, so no action is left without a button.
- A damaged settings file: every good value is kept, every bad one becomes the standard value.

## Done
Everything above, for keyboard only, gamepad only and mouse only (each tested up to a running match). From the last KO to the next fight: 210 frames (3.5 s) when REMATCH is pressed at once. Seven matches in a row do not grow the number of objects or the memory.
Exports: Linux started here with a virtual display, played from loading to GO!. Windows and web export without errors but were not started.

## Next
Kit windows for Humph (tank), High Five (lamps), Morsel (full mouth) in `hud_kit.gd`. Stage choice, once there is a second stage (today a random one from the folder).

## Known problems
- Movement, sound, speed and feel were never judged: still pictures only, no GPU, no speakers.
- Real gamepads were never connected. All pad input is made-up events, and button pictures follow positions, not a brand.
- Loading took 17 s to 30 s here without a GPU, depending on how busy the machine was; the longest step is the rehearsal match. Not known on real hardware.
- With four players the names of CPUs are left out in the HUD, and every CPU tag says CPU in the same grey.
- The browser tab still shows the engine's icon, and the window is dark for a moment before the cream loading screen (REQUESTS.md).
