class_name SimStates
extends RefCounted
## Runs the states: what happens when one ends, and the ground or air speed a state asks for. Moves are in sim_moves.

## First step of a fighter's tick: one frame further, and on to the next state when this one is over.
static func advance(sim: MatchSim, f: SimFighter) -> void:
	f.state_frame += 1
	if f.parry_left > 0: f.parry_left -= 1
	if f.state == "attack": SimMoves.advance(sim, f); return
	if f.state == "hurt":
		if f.hitstun <= 0: _hitstun_over(f)
		return
	if f.state_len > 0 and f.state_frame > f.state_len: _over(sim, f)

static func _over(sim: MatchSim, f: SimFighter) -> void:
	match f.state:
		"jumpsquat":
			SimActions.jump(sim, f, "short" if f.jump_released or f.inp.pending(SimInput.ATTACK) or f.inp.pending(SimInput.CSTICK) else "full")
		"dash":
			var on := f.inp.stick.x * f.facing >= sim.rules.run_stick
			f.set_state("run" if on else "idle")
		"roll_f": f.facing = -f.facing; f.vel = Vector2.ZERO; f.go_free()
		"shield_stun":
			if f.inp.held[SimInput.SHIELD]: f.set_state("shield"); f.state_frame = sim.rules.shield_min_hold
			else: sim.emit("shield_off", {"fighter": f.index, "at": f.center()}); f.set_state("shield_drop", sim.rules.shield_drop)
		"shield_break": f.shield = sim.rules.shield_after_break; f.go_free()
		"ledge_climb", "ledge_roll": SimLedge.arrive(f); f.go_free()
		"ledge_jump": SimLedge.arrive(f, false); SimActions.jump(sim, f, "full"); f.vel.x = f.facing * float(sim.rules.ledge_jump.vx)
		_: f.go_free()

static func _hitstun_over(f: SimFighter) -> void:
	f.repeat_free = 0
	if f.grounded: f.tumble = false; f.set_state("idle")
	else: f.set_state("tumble" if f.tumble else "fall")

## Speed that a state wants, before gravity. Sets f.vel only.
static func drive(sim: MatchSim, f: SimFighter) -> void:
	var r := sim.rules; var x := f.inp.stick.x; var d := f.data; var tr := f.stat("traction", d.traction)
	match f.state:
		"attack": SimMoves.drive(sim, f); return
		"walk":
			var want := f.stat("walk", d.walk) * clampf(remap(absf(x), r.walk_stick, r.dash_stick, 0.3, 1.0), 0.3, 1.0) * f.facing
			f.vel.x = move_toward(f.vel.x, want, r.walk_accel)
		"dash": f.vel.x = f.stat("dash", d.dash) * f.facing
		"run": f.vel.x = move_toward(f.vel.x, f.stat("run", d.run) * f.facing, r.run_accel)
		"skid": f.vel.x = move_toward(f.vel.x, 0.0, tr * r.skid_traction_mult)
		"spot_dodge": _window(f); friction(f, tr, r)
		"roll_f", "roll_b", "tech_roll", "getup_roll": _window(f); f.vel.x = _slide(f)
		"tech", "getup", "tech_wall":
			_window(f)
			if f.state == "tech_wall": f.vel = Vector2.ZERO
			else: friction(f, tr, r)
		"air_dodge":
			_window(f)
			if f.dodge_dir != Vector2.ZERO:
				var n := float(f.state_data.move)
				# fast at first: the distance is the sum of a falling line
				f.vel = f.dodge_dir * float(f.state_data.dist) * 2.0 * (n - f.state_frame + 0.5) / (n * n) if f.state_frame <= int(n) else Vector2(f.vel.x * 0.9, f.vel.y)
			else: _drift(f, r, 0.3)
		"shield", "shield_stun":
			friction(f, tr, r)
			if f.state == "shield":
				f.shield -= r.shield_drain
				if f.shield <= 0.0: break_shield(sim, f)
		"ledge_climb", "ledge_roll", "ledge_jump": _window(f); f.vel = Vector2.ZERO
		"hurt": pass
		"jump", "double_jump", "fall", "tumble": _drift(f, r, 1.0)
		"special_fall": _drift(f, r, r.special_fall_drift)
		"shield_break", "down", "land", "ledge_trump", "clash", "grab_release", _:
			if f.grounded: friction(f, tr, r)
	if f.shield < r.shield_max and not f.is_shielding() and f.state != "shield_break": f.shield = minf(r.shield_max, f.shield + r.shield_regen)

## Turn a dodge's protected frames into f.invuln.
static func _window(f: SimFighter) -> void:
	var w: Array = f.state_data.get("invuln", [0, 0])
	if f.state_frame == int(w[0]): f.invuln = maxi(f.invuln, int(w[1]) - int(w[0]) + 1)

## Speed along the ground of a roll: fast start, soft end, "dist" u in total.
static func _slide(f: SimFighter) -> float:
	var a := int(f.state_data.move[0]); var b := int(f.state_data.move[1]); var n := float(b - a + 1); var k := f.state_frame - a
	if k < 0 or f.state_frame > b: return 0.0
	return f.dodge_dir.x * float(f.state_data.dist) * 2.0 * (n - k - 0.5) / (n * n)

static func friction(f: SimFighter, tr: float, r: SimRules) -> void:
	f.vel.x = move_toward(f.vel.x, 0.0, tr * (r.traction_fast_mult if absf(f.vel.x) > f.data.walk else 1.0))

static func _drift(f: SimFighter, r: SimRules, part: float) -> void:
	var x := f.inp.stick.x; var top := f.stat("air_speed", f.data.air_speed) * part
	if absf(x) >= r.walk_stick:
		var want := x * top
		if absf(f.vel.x) > top and signf(f.vel.x) == signf(x): f.vel.x = move_toward(f.vel.x, want, f.data.air_friction)
		else: f.vel.x = move_toward(f.vel.x, want, f.stat("air_accel", f.data.air_accel) * lerpf(0.5, 1.0, absf(x)))
	else: f.vel.x = move_toward(f.vel.x, 0.0, f.data.air_friction)
static func air_drift(f: SimFighter, r: SimRules, part: float) -> void: _drift(f, r, part)

static func break_shield(sim: MatchSim, f: SimFighter) -> void:
	var r := sim.rules; f.shield = 0.0
	f.set_state("shield_break", maxi(r.shield_break_min, r.shield_break_stun - int(f.percent)))
	SimMotion.leave_ground(f); f.vel = Vector2(0, r.shield_break_pop)
	sim.emit("shield_break", {"fighter": f.index, "at": f.center()})

## Roll from the floor (tech or get-up) to one side.
static func floor_roll(_sim: MatchSim, f: SimFighter, s: String, side: int, d: Dictionary) -> void:
	f.dodge_dir = Vector2(side, 0); f.vel = Vector2.ZERO; f.set_state(s, int(d.total), d); _window(f)

## The floor was hit while tumbling: tech, or fall down.
static func floor_hit(sim: MatchSim, f: SimFighter, speed: float) -> void:
	var r := sim.rules; var x := f.inp.stick.x
	f.hitstun = 0; f.tumble = false; f.kb_vel = Vector2.ZERO; f.vel = Vector2.ZERO
	if can_tech(f, r, speed):
		f.inp.age[SimInput.SHIELD] = -1
		if absf(x) >= 0.5: floor_roll(sim, f, "tech_roll", int(signf(x)), r.tech_roll)
		else: f.set_state("tech", int(r.tech.total), r.tech); _window(f)
		sim.emit("tech", {"fighter": f.index, "at": f.pos}); return
	f.set_state("down"); sim.emit("knockdown", {"fighter": f.index, "at": f.pos, "speed": speed})

## A press while tumbling is good for tech_window frames. Then the next presses do not count until tech_lockout is over.
static func tech_press(f: SimFighter, r: SimRules) -> void:
	if not f.inp.pressed[SimInput.SHIELD] or not f.tumble: return
	if f.inp.tech_lock > 0: f.inp.shield_age = SimInput.NONE
	else: f.inp.tech_lock = r.tech_lockout

static func can_tech(f: SimFighter, r: SimRules, speed: float) -> bool:
	return f.inp.shield_age <= r.tech_window and speed < r.tech_max_speed and not f.no_tech
