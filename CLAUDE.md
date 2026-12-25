# HYPERGIANT

Working title since 25 December, may change again, and so may the tag line: the client will workshop both. In the game they stand only in `game/project.godot` (`config/name`, `config/description`); the logo builds itself from it (`src/ui/logo.gd`). Also in `web/index.html`, `web/manifest.webmanifest`, `game/export_presets.cfg`. Repository, folder and font names keep the first title, Sundertow.

An original cel-shaded platform fighter in Godot 4.8. A giant came apart and its body parts woke up as people. Bright, heroic, funny. All art, sound and music are made here, by code. No bought or downloaded assets, except open-licence fonts.

## Read first
- What we make: `docs/ROSTER.md`. How it looks and sounds: `docs/STYLE_GUIDE.md`.
- Who owns which files, sim classes, events, move data: `docs/contracts/ARCHITECTURE.md`.
- Posing and animation: `docs/contracts/ANIMATION.md`. Sculpting: `docs/contracts/SCULPT.md`.
- Order of work and handoffs: `docs/PIPELINE.md`. Rules with sources: `docs/research/00-summary.md`, numbers in `docs/research/03-mechanics.md` section 11.

## Commands
```
godot --headless --path game -s res://tests/run_tests.gd                      # rules, must pass before you finish
art/shot.sh res://src/tools/pose_sheet.gd -- skip stand,punt out/x.png 2 480   # look at poses with the game shader
node art/sculpt/sculpt.mjs mesh <id>                                          # sculpt -> game mesh
```
`art/shot.sh <script> args` runs any Godot tool with a virtual display and stops on the first script error. Run `godot --headless --path game --import` once after adding a new `class_name` or asset.

## Rules
1. The simulation never touches nodes, rendering, sound or `Input`. The view never changes the simulation.
2. All timing in whole frames at 60 per second. All chance from the simulation's seeded `rng`.
3. Numbers live in JSON, not in code. Move stats must be tunable without touching a script.
4. Look at every picture you make before you call it done. Say what is wrong with it, fix it, look again.
5. Test what you build. Report failures as failures.
6. Stay in your own files. Needs from others go in `docs/contracts/REQUESTS.md`.
7. GDScript: tabs, static types where they help, `class_name` on shared classes. In `:=` with an Array or Dictionary element, write the type instead.
8. Four CPU cores and no GPU here. One render at a time per person, no loops of renders, keep checks under a minute. Real-time speed and feel cannot be judged in this container: say so, never claim it.
9. Original work only: `docs/ORIGINALITY.md`. Nothing that could be mistaken for another property, and no other game's words for ours.
