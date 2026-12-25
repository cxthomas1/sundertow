# Animation contract

Files: `game/data/fighters/_common/anim.json` (shared) and `game/data/fighters/<id>/anim.json` (wins over shared). `{"poses": {name: pose}, "anims": {name: anim}}`.

**Anim:** `{"len": 48, "loop": false, "step": 1, "keys": [[frame, "pose", "ease"], ...]}`. Eases: `snap` (jump to the pose on its frame), `out` (fast then settle), `in`, `io`, `lin`, `over` (overshoot and settle). The ease belongs to the key you are moving **to**. Move animations count in move frames, so the contact pose sits on the first active frame with `snap`.

**Pose:** `{"base": "other_pose", ...}`. Vectors are [forward, up, near]. Lengths are in leg lengths (body, feet) or arm lengths (hands), so poses transfer between bodies.
| Key | Meaning |
|---|---|
| `p` | pelvis position, up = 1 when standing |
| `pr`, `c`, `h` | pelvis, chest, head: [lean forward, twist to the camera, tilt] in degrees, absolute |
| `hn`, `hf` / `en`, `ef` | near and far hand from the shoulder / elbow direction |
| `fn`, `ff` / `kn`, `kf` | near and far ankle from the ground origin / knee direction |
| `tn`, `tf` / `rn`, `rf` | foot [toe up, yaw] / hand rotation |
| `w` | weapon aim [angle, depth, roll] |
| `ch` | trailing chain direction [fwd, up, near, curl per joint]. Leave it out to let it swing freely |
| `b`, `sc` | extra bone rotations / bone scale, for example `{"foot_n": 1.4}` smear |
| `spin`, `off`, `st` | whole body spin in degrees, offset, stretch [screen angle, amount] |
| `x` | face: idle, attack, hurt, ko, happy, blink, shout |

## Rules (from research 07)
1. Frame 1 of every action is already a big new pose. No easing in.
2. Contact pose first: draw it before anything else. Line of action from the back foot to the fist. It must read as a black shape at 64 px.
3. Anticipation 2 to 3 poses, contact on the active frame, then the follow-through is the longest part and overshoots.
4. Snap between key poses, hold 2 to 3 frames, then `out` to settle. Moving holds, never frozen statues.
5. A smear pose (stretch `st` 0.2 to 0.4, or `sc` on the striking part) one frame before contact on heavy hits.
6. First hurt frame = extreme pain pose. Tumble spins.
7. Trailing parts lag. Do not set `ch` except where the shape matters (contact frames).

## Anims every fighter needs (common versions exist, override what shows personality)
`idle walk dash run skid turn jumpsquat jump double_jump fall fast_fall land land_heavy special_fall crouch shield shield_hit dizzy roll_f roll_b spot_dodge air_dodge tech getup getup_attack down hurt_light hurt_heavy hurt_air launch tumble held ledge_hang ledge_climb ledge_roll ledge_attack grab dash_grab grab_hold pummel f_throw b_throw u_throw d_throw respawn entrance taunt win lose` plus one per move id and `<heavy>_charge`.

Check with `art/shot.sh res://src/tools/pose_sheet.gd -- <id> <pose,pose|anim:name|all> out.png [cols] [cell_px]` (about 3 s) and look at the picture.
