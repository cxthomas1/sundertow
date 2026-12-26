class_name SimFighter
extends RefCounted
## One fighter in a match: all state, and small questions about it. The rules that change it live in
## sim_actions (what a press starts), sim_states (what a state does), sim_moves, sim_motion, sim_hits, sim_grab, sim_ledge.

const NOWHERE := -9999                 # surface number in the air

# who
var index := 0
var id := ""
var data: FighterData
var kit: Kit
var team := 0
var palette := 0
var cpu_level := 0
var inp := SimInput.new()

# place
var pos := Vector2.ZERO                # between the feet, on the ground line
var prev_pos := Vector2.ZERO
var vel := Vector2.ZERO                # own movement
var kb_vel := Vector2.ZERO             # launch movement, added to vel
var facing := 1
var grounded := true
var platform := -1                     # platform index, -1 = main floor or air
var surface := NOWHERE                 # see SimStage

# match
var percent := 0.0
var stocks := 3
var meter := 0.0
var shield := 60.0
var dead := false
var ko_frame := -1
var respawn := 0                       # frames until the return, then frames left on the platform
var stats := {"dealt": 0.0, "taken": 0.0, "kos": 0, "falls": 0, "hits": 0}

# state
var state := "idle"
var state_frame := 1                   # first tick of a state = 1
var state_len := 0                     # ends after this many frames, 0 = open end
var state_data := {}                   # numbers of a dodge, roll, get-up (from rules.json)
var anim := "idle"
var anim_frame := 0.0
var rot := 0.0                         # body rotation in degrees while thrown
var vars := {}                         # public kit values

# move
var move := {}
var move_frame := 0
var move_open := false                 # kit.move_end is still to be called
var hit_list := {}                     # victim * 100 + hit group -> true
var landed_hit := false                # this move touched somebody (also on shield)
var staled := false                    # this move is already in the stale queue
var holding := false                   # a heavy is being held
var charge_frames := 0
var charge := 0.0
var hold_frames := 0                   # extra frames of an "until_land" move
var finger_frames := 0                 # frames this move has waited for a finger to make up its mind
var short_hop := false                 # weaker aerials until landing or double jump
var go_big := false
var big := 1.0
var big_frames := 0
var boxes: Array = []                  # active hitboxes of this tick: [{h, a, b, pa, pb, r}], see SimMoves.build_boxes
var stale: Array = []                  # last moves that hit, newest first

# hurt
var hitlag := 0
var hitlag_total := 0
var hitlag_victim := false
var hitstun := 0
var tumble := false
var invuln := 0
var launch_angle := 0.0
var launch_kb := 0.0
var launch_pending := false            # the launch starts when the freeze ends
var launch_vertical := false
var virt := 0.0                        # launch frames left, their number, and the fast-forward factor (CombatMath)
var virt_last := 0.0
var virt_top := 1.0
var no_tech := false
var sdi_count := 0
var sdi_mult := 1.0
var hurt_level := 0
var last_attacker := -1
var last_attacked := -9999             # match frame
var repeat_id := ""                    # same move again and again on this fighter
var repeat_by := -1
var repeat_count := 0
var repeat_free := 0                   # frames since the last hitstun

# movement
var jumps_left := 1                    # jumps left in the air
var rise_frames := 0                   # fast first part of a jump
var rise_g := 0.0
var jump_released := false
var coyote := 0
var fast_falling := false
var drop_through := NOWHERE            # platform that is being passed
var airtime := 0
var air_dodged := false
var air_used := {}                     # move id -> uses in this airtime
var fall_lag := 0                      # landing lag of the special fall
var dodge_count := 0
var dodge_timer := 0
var dodge_dir := Vector2.ZERO

# defence
var parry_left := 0
var parry_ok := true
var last_raise := -9999

# grab and ledge
var grab_target := -1
var grabbed_by := -1
var grab_time := 0.0
var grab_immune := 0
var ledge := -1                        # 0 left, 1 right
var ledge_count := 0                   # grabs since the last landing or hit
var ledge_wait := 0
var ledge_from := Vector2.ZERO
var ledge_surface := -1                # ground block of the right ledge

func set_state(s: String, length := 0, d := {}) -> void:
	state = s; state_frame = 1; state_len = length; state_data = d
	if s != "attack" and s != "charge": move = {}; move_frame = 0; holding = false; charge = 0.0; charge_frames = 0
	if s != "special_fall": fall_lag = 0

func go_free() -> void: set_state("idle" if grounded else "fall")
func at_frames(a: Array) -> bool: return state_frame >= a[0] and state_frame <= a[1]
func center() -> Vector2: return pos + Vector2(0, data.height * 0.5)
## Offset with x = forward -> world point.
func world(o: Vector2) -> Vector2: return pos + Vector2(o.x * facing, o.y)
func stat(n: String, v: float) -> float: return kit.stat(self, n, v)
func alive() -> bool: return not dead
func is_shielding() -> bool: return state == "shield" or state == "shield_stun"
func in_hurt() -> bool: return state == "hurt" or launch_pending
## Can not be touched by hits: dodges, ledge, respawn, being thrown.
func untouchable() -> bool: return dead or invuln > 0 or state == "respawn" or state == "thrown" or state == "entrance"
func crouching() -> bool: return state == "crouch" or (state == "attack" and move_frame <= 1 and move.get("slot", move.id) == "d_tilt")

func shield_ball(r: SimRules) -> Vector3:
	var c := world(data.shield_center)
	return Vector3(c.x, c.y, data.shield_radius * lerpf(r.shield_min_size, 1.0, clampf(shield / r.shield_max, 0.0, 1.0)))

## Capsules that can be hit, x = forward from pos. The big part of Go Big is separate: see SimMoves.big_part.
func hurtboxes() -> Array:
	if state == "down": return data.down_hurtboxes
	if state == "crouch": return data.crouch_hurtboxes
	return data.hurtboxes if move.is_empty() else move.hurt.get(move_frame, data.hurtboxes)

## Take back everything that comes back with solid ground, a ledge or a hit.
func refresh_air() -> void:
	jumps_left = data.jumps - 1 + int(stat("extra_jumps", 0.0)); air_dodged = false; air_used.clear()

## For determinism checks.
func hash_values() -> Array:
	return [pos.x, pos.y, vel.x, vel.y, kb_vel.x, kb_vel.y, facing, grounded, percent, stocks, meter, shield, state, state_frame, move_frame,
		hitlag, hitstun, invuln, jumps_left, ledge, grab_target, grabbed_by, big, charge, respawn, dead, stale.hash(), vars.hash(), finger_frames]
