# VFX

Code: `game/src/view/fx/`, shaders: `game/shaders/fx/`, numbers and colours: `game/src/view/fx/fx.json`, pictures: `game/src/tools/fx_sheet.gd` (usage in its head).

## Done
- `FxLayer`: `setup(sim)`, `on_events(sim, events)`, `tick(sim)`, `warm()`, signals `shake`, `screen_flash`, `impact_frame`. Under a parent with `fighters` (MatchView) `setup()` finds the views and warms up by itself.
- Hit marks: 7 types, 4 levels, along the launch angle, running on through the freeze. Block, parry, clash, launch burst, speed trail with smoke rings.
- Dust: dash, skid, land, heavy land, jump, double jump, run steps, tech, knockdown. Landing dust stands behind the fighter so the boot stays visible.
- Shield (cracks below 46%), shield break, charge, Go Big, dodge pictures, ledge, respawn disc, meter full, KO from the screen edge with the bolt, final hit, ultimate start.
- Skip: sweep of every kick from the real foot bone, thrust mark for straight blows, boot trail and lace, Rocket Heel, Skipping Stone, heel drop, shoe shadow, the giant shoe itself (`FxShoe`, her own boot model; it steps aside if `view/articles/other_shoe.gd` appears), stomp and crater.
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
- The boat hull gets speckled in the impact frame (its tone lies near the threshold `split_near`).
- `fx_sheet.gd` prints "Pages in use" and "Leaked instance dependency" when it quits. No nodes are lost during play; cause not found.

## Next
- Look at it in motion on a real machine: length of the marks, amount of shake, density of the charge comets.
- Colour families for the next fighters (steam, beam, electric, bite are ready).
