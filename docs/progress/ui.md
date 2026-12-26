# UI: progress

**Look (new theme, 26 Dec):** instruments of a starship. Deep space blue, graphite glass plates with one thin line of light, orbits as the only ornament, star yellow for what is chosen, the player's colour in fighter select and pause. Every part is a polygon, sharp at any size.
**Where to change it:** colours in `theme_kit.gd`, block "menus" (`SHEET`, `SHEET2`, `TRACE`, `GLASS`, `RIM`, `PICK`, `PICK2`, `BAY`, `BAY_CPU`); shapes in `ui_parts.gd`, block "shapes that carry the look" (`page`, `plate`, `back`, `core`, `orbits`, `call_plate`, `lid`, `burst`, `rail`). No screen has its own plates; the only colours outside are those of the actions (`COLORS` in `controls_screen.gd`, `TOUCH_COL` in `ui_parts.gd`). The HUD and the logo still have the old look (not done here).

The game runs from loading to rematch: `game/src/main.tscn` (App).

## Tools
- Font: `python3 art/ui/build_font.py --proof` (writes the ttf files, `glyphs.json` and `out/ui/font_proof.png`).
- Portraits: `art/shot.sh res://src/tools/portraits.gd -- skip all` (framing in `assets/ui/portraits/bust.json`). Run again after a change to Skip's mesh, then `godot --headless --path game --import`.
- HUD pictures: `art/shot.sh res://src/tools/hud_shot.gd -- $PWD/out/ui all` (cases starting with `a_` are contact sheets of one animation).
- Pictures of any screen: `SHOT_TIMEOUT=50 art/shot.sh res://src/app/app_shot.gd -- $PWD/out/menus touch,until:title,60,title.png,tap:960:540,30,menu.png 844x390`. The size is the last argument (none = 1920x1080). It presses keys, pads, the mouse and a finger; the steps are listed at the top of the file. It prints the smallest letters on each picture.
- Icon: `art/shot.sh res://src/ui/icon.gd -- $PWD/game/src/ui/icon.png`.
- App tests: `tests/t_app.gd`, 15 tests (`run_tests.gd -- app`).

## Files
HUD: `hud.gd` (Hud), `hud_block.gd` (one player), `hud_kit.gd` (kit window, one drawing per fighter), `hud_timer.gd`, `hud_banner.gd` (announcements), `hud_marks.gd` (tags, edge bubbles), `hud_part.gd`.
Kit: `theme_kit.gd` (UiKit: colours, type, plates, bolts, timing), `ui_shape.gd` (sharp polygons), `ui_parts.gd` (keys, pad buttons, prompts, gauge, device pictures), `logo.gd`, `blades.gd` (the cut between screens), `move_guide.gd` (moves page: data and how to press each move), `backdrop.gd` (living stage behind menus), `showcase.gd` (fighters drawn large).
Screens in `ui/screens/`: `ui_screen.gd` is the base; loading, title, menu, select (also for training), match, pause, results, options, controls, moves, credits.
App in `src/app/`: `app.gd` (screens, sound, match), `menu_input.gd` (all devices to menu actions), `settings.gd` (rules for every value, `user://settings.json`), `roster.gd` (fighters and stages from the folders), `dummy.gd` (the training dummy presses buttons), `rumble.gd` (gamepads and phones).
Moves page: `data/ui/guide.json` (what all fighters share) and `data/fighters/<id>/guide.json` (names, lines, own rows, `select_pose`). A new fighter only adds its file; `app.moves_page` fails when a move is missing or a line does not fit.

## Decisions
- Ultimate meter is pale cyan, used for nothing else. Full = the name plate turns into one bright plate that says ULTIMATE, and rays turn behind the bust.
- The bolt: 0% flush, 150% almost out and loose, KO flies off. A new one screws in on respawn.
- From 150% the figures get a cream line as well as deep red, because deep red alone disappears in grey.
- Blocks fade to 35% when a fighter is behind them, and leave during ultimates and at GAME.
- Four players: small blocks, bolts above three are written as "bolt x N".
- Smallest letters 28 px at 1080p, except licence text. A name that would be squeezed too hard with four players is left out; the bust shows who it is.
- Everything is used with a thumb first: every place is at least 122 units (44 points on a phone 390 points high) with 22 between two, back is always at the upper left. `app.thumb_sizes` checks 496 places on all screens, with 1, 4 and 9 fighters.
- Fighter select: slanted bays with the fighter in its own pose. One person starts with one press: title, FIGHT, FIGHT. With more than one fighter a rail of faces appears below. From three places on, the figures are cut at the knees so that heads, tags and names stay apart.
- One person has the whole keyboard (`solo`: WASD, J K L, U I O, Space, Shift). When a second one joins, it splits into the two halves; when they leave, it goes back.
- Touch is a device of its own; prompts show a finger, not letters. HEAVY is a swipe or a hold on ATTACK there (order of the client, 26 December); an option brings the button back.
- DIRECTION + ATTACK: by feel, always a tilt, or a heavy with every full push. Dash attack, grab and ultimate stay the same. Done in `DeviceInput`, not in the simulation.
- Training offers only what works: without `sim.practice` that is the dummy's behaviour.
- Only the player who paused moves the pause menu. Enter, Esc, arrows and the mouse always work.
- Gamepad gone: another device takes over with its attack button, or "back" opens the usual menu for everybody.
- After a pause three cores count down (45 frames).
- A button can hold one action. If the new button already belongs to another action, the two change places, so no action is left without a button.
- A damaged settings file: every good value is kept, every bad one becomes the standard value.

## Done
Everything above, for keyboard only, gamepad only, mouse only and touch only (each tested up to a running match). From the last KO to the next fight: 210 frames (3.5 s) when REMATCH is pressed at once. Seven matches in a row do not grow the number of objects or the memory.
Exports: Linux started here with a virtual display, played from loading to GO!. Windows and web export without errors but were not started.

## Next
Kit windows for Humph (tank), High Five (lamps), Morsel (full mouth) in `hud_kit.gd`. Stage choice, once there is a second stage (today a random one from the folder).

## Known problems
- Movement, sound, speed and feel were never judged: still pictures only, no GPU, no speakers.
- Real gamepads were never connected. All pad input is made-up events, and button pictures follow positions, not a brand.
- Loading took 17 s to 30 s here without a GPU, depending on how busy the machine was; the longest step is the rehearsal match. Not known on real hardware.
- With four players the names of CPUs are left out in the HUD, and every CPU tag says CPU in the same grey.
- Damage that goes back or stays, frame numbers and a full meter in training wait for `sim.practice` (gameplay). The bench for them is built and tested against a stand-in.
- Vibration, touch and gamepads were only tested with made-up events, never on a device.
- The web page around the game was not tried with the new menus.
