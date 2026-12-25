# HYPERGIANT

Working title since 25 December, may change again, and so may the tag line: the client will workshop both. In the game they stand only in `game/project.godot` (`config/name`, `config/description`); the logo builds itself from it (`src/ui/logo.gd`). Also in `web/index.html`, `web/manifest.webmanifest`, `game/export_presets.cfg`. Repository, folder and font names keep the first title, Sundertow.

## THEME CHANGE, 25 December, evening. It wins over every older line, also over the text of the task you are working on.
The client: "More sci-fi and space themed too, I'm not sure the bolts or theming like that match the vibe I want", and before that: a more serious look overall, villains menacing.
- **Out:** bolts, screws, brass, copper boilers, rivets, sawn metal, worn enamel, wood, canvas awnings, little houses, ivy, sailing boats, pastel toy look, a giant's body parts. Make no new ones, in no department. Do not spend time on polishing old ones.
- **In:** real science fiction and space. Working premise: the hypergiant, the largest star in the sky, burst, and shards of its heart chose a few people. Each fighter carries one star shard in one limb, weapon or machine: that is where the coloured light (aura) comes from. Heroes want to light the star again, villains want its power for themselves. Damage percent = how unstable your core is. Lives = cores.
- **Material:** pearl white and graphite armour and hulls, deep space blue, glowing plasma lines and cores in the fighter's own colour, crystal, hologram light, thin orbits and ellipses, planets, rings, moons, asteroids. Still bright, clear, cel-shaded with ink lines, never grey corridors.
- **If you are in the middle of a task:** finish everything that has nothing to do with the theme (rules, camera, hit sizes, training, moves page, touch, load size, layout). Where your task asks for a bolt, a brass plate, a boat or anything else of the old theme, build the function with plain shapes and colours from `theme_kit.gd`, so that the new look can be laid over it, and say in your report where. HUD: the gauge is a glowing core that gets more unstable with damage, not a bolt. The stage gets a completely new picture from another team: do not repaint the old one.
- The new style guide follows in `docs/STYLE_GUIDE.md`.

An original cel-shaded platform fighter in Godot 4.8. Bright, heroic, science fiction in space. All art, sound and music are made here, by code. No bought or downloaded assets, except open-licence fonts.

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
