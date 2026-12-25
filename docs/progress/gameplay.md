# Gameplay programmer

## Done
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
- `f_heavy` is Skip's best move: 11 to 22% of all damage, KO at 78% from the middle without charge.
- `s_special_off` (side special without the shoe) comes up rarely: not in every set of 6 or 7 matches.
- Camera: for up to about a second after somebody comes back from far away, fighters close together can be under 14% (lowest seen 10.8%).
- Full charge `f_heavy` right at the ledge KOs from 27%. From 0% nothing KOs.
