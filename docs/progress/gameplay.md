# Gameplay programmer

## 26 December: own numbers, legs, edge, CPU, training
- All numbers of the fight are our own now: `docs/contracts/TUNING.md` (value, why, measured before and after). Own launch formula in `combat_math.gd`, every constant in `rules.json`.
- Skip: about 10% less damage, endings 2 to 4 frames longer, forward heavy down (KO from 89% in the middle, was 78%), KO power moved to b_air, f_air and u_air. The down air is a finish off stage from about 60% (it was one from 20 to 40%).
- Stretched legs can be hit up to the shin, the head follows the lean: `limbs` and `head` in `moves.json`, worked out by `src/tools/limb_boxes.gd`. Run it again for the new Skip.
- A direction up to 2 frames after the attack button still counts.
- CPU: `cpu_plan.gd` looks for the jump and air attack that really meets the other one; follow-ups, edge guard, levels in `data/cpu_levels.json`.
- Training mode: `sim_practice.gd`. New fighters: `docs/contracts/KIT_NEEDS.md`.
- Tests new: `t_body`, `t_practice`, `t_cpu`. By hand: `qa_cpu`, `qa_formulas`, `qa_balance` and the others follow the new numbers.

## Done before
- `game/src/sim/` complete for one fighter. Page: `game/src/sim/README.md`. 99 tests, about 28 s, all pass.
- CPU players rewritten: `src/ai/cpu_player.gd` (intentions, no input reading: it sees the match as late as its level says), `cpu_eye.gd`, `move_table.gd` (measures reach and speed from the move data), habits in `data/fighters/skip/ai.json`.
- Damage of Skip's moves up by 18% (heavies 7%), growth of the KO moves up by 6%, so a bolt no longer takes two minutes.
- Events `footstep` and `fast_fall`. Effects and sound use them.
- Search for loops: `tests/t_loops.gd`, with a perfect attacker (`looper.gd`) against somebody who escapes sensibly.
- Skip after the shoe change: boxes fitted to the drawn shoe, nothing under the floor at Go Big, entrance fixed, Go Big shoe drawn 3.4 times as large (reach in the rules unchanged at 2.5).
- Eyebrows in the hair colour, white specks under the sole gone (they were small cut-outs in the sole), 16 new portraits.
- Aura: drawn flame tongues behind the shoe (`shaders/aura.gdshader`), calm at rest, larger when she strikes.
- Camera: 20% of the screen height for a fighter up close, 9.1% at the widest. It opens at once and closes in only after a quiet moment.

## Next
- A person has to play it: reflexes and pressure per level, pace, zoom.
- Kits for the next fighters; give each an `ai.json`.

## Known problems
- Level 1 to 3 matches between two CPUs are slow: a core lasts about 105 s at level 3.
- At level 8 the CPU still falls by itself now and then on the way back (9 of 181 KOs).
- Punishing a miss has not become better (about 20% within 30 frames, as before).
- Her way back without a double jump is as strong as before. The critic wanted it a little weaker.
- `s_special_off` (side special without the shoe) comes up rarely: not in every set of 6 or 7 matches.
- Camera: for up to about a second after somebody comes back from far away, fighters close together can be under 14% (lowest seen 10.8%).
- Full charge `f_heavy` right at the ledge KOs from 42%. From 0% nothing KOs.
