class_name SimLedge
extends RefCounted
## Catching the ledge, hanging, and the ways back up. While f.ledge >= 0 this file sets the position.

static func _reachable(sim: MatchSim, f: SimFighter, side: int) -> bool:
	var r := sim.rules; var l := sim.stage.ledge(side); var out := (l.x - f.pos.x) if side == 0 else (f.pos.x - l.x); var up := l.y - f.pos.y; var reach := f.data.ledge_reach
	var looks := f.facing == (1 if side == 0 else -1)
	if f.inp.stick.x * (1 if side == 0 else -1) < -0.3: return false        # pushing away from it
	return out >= r.ledge_overlap[0] and out <= reach.x * (1.0 if looks else r.ledge_back_reach) and up >= r.ledge_overlap[1] and up <= reach.y + 2.0

## Falling past a ledge, or inside a recovery move from its ledge_from frame on.
static func try_grab(sim: MatchSim, f: SimFighter) -> void:
	var r := sim.rules
	if f.ledge_wait > 0 or f.ledge_count >= r.ledge_max_grabs or f.inp.stick.y <= -0.5: return
	match f.state:
		"jump", "double_jump", "fall", "tumble", "special_fall":
			if f.vel.y + f.kb_vel.y > 0.0: return
		"attack":
			if f.move.ledge_from <= 0 or f.move_frame < f.move.ledge_from: return
		_: return
	for side in 2:
		if _reachable(sim, f, side): _catch(sim, f, side); return

static func _catch(sim: MatchSim, f: SimFighter, side: int) -> void:
	var r := sim.rules
	for o: SimFighter in sim.fighters:             # no hogging: whoever hangs there is pushed off
		if o != f and o.ledge == side and o.state == "ledge_hang":
			leave(sim, o); o.set_state("ledge_trump", r.ledge_trump_frames); o.vel = Vector2(float(r.ledge_trump_push[0]) * (-1 if side == 0 else 1), float(r.ledge_trump_push[1])); o.invuln = 0
	if f.move_open: f.kit.move_end(sim, f); f.move_open = false
	var air := mini(f.airtime, 300)
	f.set_state("ledge_hang"); f.ledge = side; f.facing = 1 if side == 0 else -1; f.ledge_count += 1
	var c: Array = r.ledge_invuln_clamp
	f.state_data = {"invuln_len": int(clampf(r.ledge_invuln_air * air / 300.0 + r.ledge_invuln_base - r.ledge_invuln_percent * minf(f.percent, 120.0) / 120.0, c[0], c[1]) * regrab(f, r))}
	f.vel = Vector2.ZERO; f.kb_vel = Vector2.ZERO; f.virt = 0.0; f.rise_frames = 0; f.fast_falling = false; f.short_hop = false; f.tumble = false; f.refresh_air(); f.airtime = 0
	f.pos = hang_pos(sim, f)
	sim.emit("ledge_grab", {"fighter": f.index, "at": sim.stage.ledge(side)})

## Protection gets shorter with every grab without landing.
static func regrab(f: SimFighter, r: SimRules) -> float: return r.ledge_regrab[clampi(f.ledge_count - 1, 0, r.ledge_regrab.size() - 1)]
static func hang_pos(sim: MatchSim, f: SimFighter) -> Vector2:
	var l := sim.stage.ledge(f.ledge); return l + Vector2(-f.facing * f.data.hang_offset.x, -f.data.hang_offset.y)
static func leave(sim: MatchSim, f: SimFighter) -> void:
	f.ledge = -1; f.ledge_wait = sim.rules.ledge_cooldown; f.surface = SimFighter.NOWHERE; f.grounded = false

static func actions(sim: MatchSim, f: SimFighter) -> void:
	var i := f.inp; var r := sim.rules; var n := f.state_frame
	if n < r.ledge_hang_min: return
	var b := i.newest([SimInput.ATTACK, SimInput.JUMP, SimInput.SHIELD, SimInput.CSTICK, SimInput.SPECIAL])
	if b >= 0 and i.age[b] < n:
		i.use(b)
		match b:
			SimInput.JUMP: _go(f, "ledge_jump", r.ledge_jump, r)
			SimInput.SHIELD: _go(f, "ledge_roll", r.ledge_roll, r)
			SimInput.SPECIAL: _go(f, "ledge_climb", r.ledge_climb, r)
			_:
				SimMoves.start(sim, f, "ledge_attack")
		return
	var window := mini(n, r.buffer); var x := i.stick.x * f.facing; var side := 0; var up := 0
	if i.flick_x_age < window: side = i.flick_x * f.facing
	if i.flick_y_age < window: up = i.flick_y
	if n > 24 and side == 0 and up == 0: side = 1 if x > 0.7 else (-1 if x < -0.7 else 0); up = 1 if i.stick.y > 0.7 else (-1 if i.stick.y < -0.7 else 0)
	if up == 1 or (side == 1 and up == 0): _go(f, "ledge_climb", r.ledge_climb, r)
	elif up == -1 or side == -1 or n >= r.ledge_hang_max: i.flick_y_age = SimInput.NONE; leave(sim, f); f.invuln = 0; f.set_state("fall")

static func _go(f: SimFighter, s: String, d: Dictionary, r: SimRules) -> void:
	var k := regrab(f, r); var x := d.duplicate(); var inv: Array = d.invuln; x.invuln = [int(inv[0]), int(int(inv[1]) * k)]
	f.set_state(s, int(d.total), x); f.ledge_from = f.pos; f.invuln = maxi(f.invuln if k > 0.0 else 0, int(x.invuln[1]))

## Position along the way up. Runs after the state logic, instead of SimMotion.
static func tick(sim: MatchSim, f: SimFighter) -> void:
	if f.ledge < 0: return
	var r := sim.rules; var n := f.state_frame
	match f.state:
		"ledge_hang":
			if n == r.ledge_vulnerable + 1: f.invuln = maxi(f.invuln, f.state_data.invuln_len)
			f.pos = hang_pos(sim, f)
		"ledge_climb": _path(sim, f, n, 8, 18, 13, 26, r.ledge_climb.dist)
		"ledge_roll": _path(sim, f, n, 4, 11, 9, 31, r.ledge_roll.dist)
		"ledge_jump": _path(sim, f, n, 2, 10, 7, 10, 0.0)
		"attack":
			if f.move_frame == 1: f.ledge_from = f.pos
			_path(sim, f, f.move_frame, 6, 14, 10, 18, r.ledge_attack_dist)
			if f.move_frame > 18: arrive(f)
		_: f.ledge = -1

static func _path(sim: MatchSim, f: SimFighter, n: int, u0: int, u1: int, i0: int, i1: int, dist: float) -> void:
	var l := sim.stage.ledge(f.ledge); var up := smoothstep(float(u0), float(u1), float(n)); var into := smoothstep(float(i0), float(i1), float(n))
	f.pos = Vector2(lerpf(f.ledge_from.x, l.x + f.facing * dist, into), lerpf(f.ledge_from.y, l.y, up))

## Up from the ledge. landed = both feet on the stage. A ledge jump is no landing: the catches go on counting.
static func arrive(f: SimFighter, landed := true) -> void:
	if f.ledge < 0: return
	SimMotion.stand_on(f, -1, f.pos.y); f.surface = -1 if f.ledge == 0 else f.ledge_surface; f.ledge = -1; f.vel = Vector2.ZERO; f.refresh_air()
	if landed: f.ledge_count = 0
