# VFX

Code: `game/src/view/fx/`, shaders: `game/shaders/fx/`, numbers and colours: `game/src/view/fx/fx.json`, pictures: `game/src/tools/fx_sheet.gd` (usage in its head).

## Done
- `FxLayer`: `setup(sim)`, `on_events(sim, events)`, `tick(sim)`, `warm()`, signals `shake`, `screen_flash`, `impact_frame`. Under a parent with `fighters` (MatchView) `setup()` finds the views and warms up by itself.
- Hit marks: 7 types, 4 levels, along the launch angle, running on through the freeze. Block, parry, clash, launch burst, speed trail with smoke rings.
- Dust: dash, skid, land, heavy land, jump, double jump, run steps, tech, knockdown. Landing dust stands behind the fighter so the boot stays visible.
- Shield (cracks below 46%), shield break, charge, Go Big, dodge pictures, ledge, respawn disc, meter full, KO from the screen edge with the star core, final hit, ultimate start.
- Skip: sweep of every kick from the real foot bone, thrust mark for straight blows, boot trail and lace, Rocket Heel, Skipping Stone, heel drop, shoe shadow, the giant shoe itself (`FxShoe`, her own boot model; it steps aside if `view/articles/other_shoe.gd` appears), stomp and crater.
- Size of a hit (`fx.json`, `hit`): 0 small, 1 from `middle` damage, 2 from `strong` damage, 3 only for heavies, Go Big, ultimates and the hit that takes a life. The victim is drawn in three flat violet tones for `struck_frames`, `push` u further out while the picture stands still, and behind the one who strikes.
- The shield is a cut crystal with seven corners (`fx_shield.gd`), fed by the star core on its rim. No bolts, brass or enamel in any effect: the colour family `brass` is now `star`.
- Aura: only data, `game/data/aura.json` (what each number means stands in the file). `aura_look.gd` shows it close up.
- Outline passes on a fighter (`FighterModel`): `set_xray` draws what is hidden behind a platform in the player's colour, `set_rim` a thin pale line outside the ink before a dark picture (`StageView.rim`, and by itself while the final hit or an ultimate darkens the stage).
- Camera (`camera_rig.gd`, `game/data/camera.json`): the lowest part of the picture belongs to the HUD, `fighter_size` for phones, faster only while somebody flies away from a hit, `set_cut` for the close-up of the ultimate. `view_shot.gd` makes contact sheets of real matches.
- `reduce_flashes = true` turns off impact frames and screen flashes. Limit for both together: 2 in a second.

## Checked
- `soak 4500` (random buttons, real simulation and views, 3 matches): no script errors, node count flat, at most 2 flashes in a second (impact frames counted), nothing baked after `warm()`.
- Cost on this CPU: `warm()` about 0.8 s once, tick 0.3 to 0.5 ms on average, worst 1.9 ms in one run and 5.1 ms in another (shared cores).
- On The Open Palm with the real simulation: ultimate, final hit and KO, thrown boot, lace, rocket, heel drop, blocks. `MatchScene` with HUD runs (`capture.gd`).
- Parry, clash, shield break, tech and the hit types Skip does not have were only seen in the sheet with made-up events, not in a match.

## Known problems
- Speed and feel in motion, and GPU cost, cannot be judged here.
- Black parts of the marks vanish on the dark violet background; the light parts carry the shape.
- The crescent of a thrust drifts a little far from the boot on `d_heavy`.
- A hull whose tone lies near the threshold `split_near` gets speckled in the impact frame.
- `fx_sheet.gd` prints "Pages in use" and "Leaked instance dependency" when it quits. No nodes are lost during play; cause not found.

## Next
- Look at it in motion on a real machine: length of the marks, amount of shake, density of the charge comets.
- Colour families for the next fighters (steam, beam, electric, bite are ready).
