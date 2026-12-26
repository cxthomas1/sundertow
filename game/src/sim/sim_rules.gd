class_name SimRules
extends RefCounted
## Match rules shared by all fighters, read from data/rules.json. Every field below must be in the file.

const PATH := "res://data/rules.json"
static var _inst: SimRules = null

# input
var buffer: int
var coyote: int
var plat_drop_buffer: int
var fast_fall_buffer: int
var tech_window: int
var tech_lockout: int
var limb_radius: float
var practice_back: int               # training: frames until damage comes back, and between two actions of a dummy
var practice_beat: int
var late_direction: int              # a direction that comes this many frames after the attack button still counts
var finger_wait: int                 # touch screen: a light attack waits this many frames at most before its hit, while the finger may still become a swipe
var finger_turn: int                 # touch screen: up to this frame a light attack that has hit nobody becomes the heavy of the same finger
var stick_dead: float
var walk_stick: float
var dash_stick: float
var run_stick: float
var heavy_stick: float
var crouch_stick: float
var flick_frames: int
var dash_heavy_window: int
var special_stick: float
var walk_to_dash: int
var plat_pass_stick: float
# match
var ready_frames: int
var over_frames: int
var over_slow: int
var respawn_wait: int
var respawn_platform: int
var respawn_invuln: int
var respawn_invuln_min: int
var respawn_y: float
var sudden_death_percent: float
var sudden_death_ready: int
# movement
var traction_fast_mult: float
var walk_accel: float
var run_accel: float
var skid_frames: int
var skid_turn_frame: int
var skid_traction_mult: float
var turn_frames: int
var jump_carry: float
var jump_drift: float
var jump_vx_max_mult: float
var jump_rise_frames: int
var jump_rise_share: float
var land_soft: int
var land_hard: int
var land_heavy_from: int
var special_fall_drift: float
var special_drift: float
var special_air_brake: float
var short_hop_damage: float
var taunt_frames: int
var push_speed: float
var until_land_max: int
var wall_slide: float
# hits: launch power -> speed, time, angle (docs/contracts/TUNING.md)
var launch_start: float
var launch_percent: float
var launch_damage: float
var launch_weight: float
var launch_speed: float
var launch_decay: float
var launch_fast: Dictionary
var hitstun_per: float
var auto_angle: Dictionary
var freeze_base: float
var freeze_damage: float
var freeze_max: int
var freeze_full: int
var stale: Array
var stale_kb_share: float
var repeat_from: int
var repeat_hitstun: int
var repeat_memory: int
var di_max_deg: float
var sdi_dist: float
var sdi_max: int
var crouch_kb: float
var crouch_hitlag: float
var meteor_ground_mult: float
var tumble_kb: float
var vertical_from: float
var vertical_to: float
var vertical_fall: float
var vertical_gravity: Array
var bounce_speed: float
var bounce_keep: float
var tech_max_speed: float
var projectile_hitlag: float
var electric_hitlag: float
var final_hitlag: float
var throw_hitlag: int
var hitlag_players: Array
var clank_range: float
var clank_frames: int
var level_kb: Array
# go big
var go_big_scale: float
var go_big_grow: int
var go_big_shrink: int
var go_big_linger: int
var go_big_reach: float
var go_big_launch: float
var go_big_target_mult: float
var go_big_clash_push: float
var go_big_clash_frames: int
var go_big_part_from: float
# shield
var shield_max: float
var shield_drain: float
var shield_regen: float
var shield_damage_mult: float
var shield_min_hold: int
var shield_drop: int
var shield_min_size: float
var shield_stun_mult: float
var shield_stun_add: float
var shield_stun_heavy: float
var shield_stun_air: float
var shield_stun_projectile: float
var shield_hitlag: float
var shield_push: float
var shield_push_max: float
var shield_push_attacker: float
var shield_grab_delay: int
var shield_break_pop: float
var shield_break_stun: int
var shield_break_min: int
var shield_after_break: float
var parry_window: int
var parry_rest: int
var parry_attacker_hitlag: int
var parry_defender_hitlag: int
# dodges, tech, get-up: {"invuln": [a, b], "total": n, "move": [a, b], "dist": u}
var spot_dodge: Dictionary
var roll_f: Dictionary
var roll_b: Dictionary
var roll_dist: float
var air_dodge: Dictionary
var air_dodge_dir: Dictionary
var dodge_stale_time: int
var dodge_stale_free: int
var dodge_stale_invuln: int
var dodge_stale_total: int
var dodge_stale_max: int
var tech: Dictionary
var tech_roll: Dictionary
var tech_wall: int
var down_min: int
var down_max: int
var getup: Dictionary
var getup_roll: Dictionary
# grab
var grab_hold_base: float
var grab_hold_percent: float
var grab_mash: int
var grab_immunity: int
var grab_release_frames: int
var grab_release_push: float
var hold_offset: Array
# ledge
var ledge_vulnerable: int
var ledge_hang_min: int
var ledge_hang_max: int
var ledge_invuln_air: float
var ledge_invuln_base: float
var ledge_invuln_percent: float
var ledge_invuln_clamp: Array
var ledge_regrab: Array
var ledge_max_grabs: int
var ledge_cooldown: int
var ledge_back_reach: float
var ledge_trump_frames: int
var ledge_trump_push: Array
var ledge_overlap: Array
var ledge_climb: Dictionary
var ledge_roll: Dictionary
var ledge_jump: Dictionary
var ledge_attack_dist: float
# picture
var steps: Dictionary
# ultimate
var meter_taken: float
var meter_dealt: float
var meter_max: float
var ultimate_press_window: int

static func get_rules() -> SimRules:
	if _inst == null:
		_inst = SimRules.new()
		_inst.reload()
	return _inst

## Read the file again (works while the game runs). Returns the names of fields the file does not have.
func reload() -> Array[String]:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	var missing: Array[String] = []
	for p in get_property_list():
		if not (p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE): continue
		var n: String = p.name
		if not d.has(n):
			missing.append(n)
			push_error("rules.json: missing " + n)
		elif p.type == TYPE_INT: set(n, int(d[n]))
		else: set(n, d[n])
	return missing
