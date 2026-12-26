class_name Looper
extends RefCounted
## A player with perfect eyes and hands, for the search in t_loops.gd: after a hit it goes after the victim the shortest way and presses as soon as a move of its
## pool would land. Not a CPU opponent: it knows the present and never waits. How it goes about it can be varied: lead (frames it looks ahead), full (jump height), dive (falls fast).
var pool: Array = []
var lead := 12
var full := false
var dive := true
var rng: RandomNumberGenerator = null      # set: draws between all moves that would land. null: takes the one that lands first
var uses := 0                              # moves pressed so far
var last := ""
var _tab: MoveTable
var _hold := 0; var _press := {}

func controls(sim: MatchSim, me: int, foe: int) -> Dictionary:
	var f: SimFighter = sim.fighters[me]; var v: SimFighter = sim.fighters[foe]
	if _tab == null: _tab = MoveTable.get_for(f.id, f.data.moves)
	if f.state == "jumpsquat": return {"jump": full, "stick": Vector2(signf(v.pos.x - f.pos.x), 0)}
	if f.state == "grab_hold": return {"stick": [Vector2(f.facing, 0), Vector2(0, 1), Vector2(-f.facing, 0), Vector2(0, -1)][(rng.randi() if rng else v.stats.taken as int) % 4]} if f.state_frame % 3 == 1 else {}
	if _hold > 0: _hold -= 1; return _press
	if f.hitlag > 0 or f.hitstun > 0 or f.dead: return {}
	if f.state == "attack" and (f.move_frame < int(f.move.cancel_frame) - 1 or f.grab_target >= 0):
		if f.move.has("cancel") and f.landed_hit and f.move_frame >= int(f.move.cancel.from) and f.move.cancel.into[0] in pool: last = f.move.cancel.into[0]; uses += 1; return {"attack": f.move_frame % 2 == 0}
		if not f.grounded: return {"stick": Vector2(clampf((v.pos.x - f.pos.x) * 0.15, -1, 1), -1.0 if dive and f.vel.y < 0.0 and f.move_frame > int(f.move.last_hit) and f.move_frame % 2 == 0 else 0.0)}
		return {}
	var s := {"pos": v.pos, "vel": v.vel, "kb": v.kb_vel, "grounded": v.grounded, "state": v.state, "lag": v.hitlag, "pending": v.launch_pending, "angle": v.launch_angle, "power": v.launch_kb, "ledge": v.ledge, "age": 0}
	var way := CpuEye.path(sim, v, s, 45); var can := []; var dir := signf(way[4].x - f.pos.x) if absf(way[4].x - f.pos.x) > 0.5 else float(f.facing); var run := f.state in ["run", "dash"]
	for id: String in pool:
		if not _tab.rows.has(id): continue
		var r: Dictionary = _tab.rows[id]
		if r.air == f.grounded or (run and not (id in MoveTable.RUNNING)) or (id in ["dash_attack", "dash_grab"] and not run): continue
		if r.grab and (v.hitstun > 0 or not v.grounded): continue
		var side := dir if f.grounded else float(f.facing); var turn := 2 if f.grounded and side != f.facing and not run else 0
		var k := _tab.meets(id, CpuEye.own_path(f, r, side, dir * 0.8, r.end, turn), way.slice(turn), side, CpuEye.HALF - 0.6, CpuEye.TALL - 1.0)
		if k > 0: can.append([k + turn, id, side, turn])
	if not can.is_empty():
		can.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		var c: Array = can[rng.randi() % can.size()] if rng else can[0]
		if c[3] > 0: return {"stick": Vector2(c[2] * 0.5, 0)}                   # turn first, press on the next look
		uses += 1; last = c[1]; _press = keys(c[1], c[2], dir); _hold = 1; return _press
	var to := way[mini(lead, 44)] - f.pos; var x := signf(to.x) if absf(to.x) > 3.0 else 0.0; var flies: bool = pool.any(func(q: String) -> bool: return _tab.rows.has(q) and _tab.rows[q].air)
	if f.grounded:
		var only_back: bool = pool.size() == 1 and pool[0] == "b_air"
		if flies and absf(to.x) < 34.0 and (to.y > 4.0 or not pool.any(func(q: String) -> bool: return _tab.rows.has(q) and not _tab.rows[q].air)):
			if only_back and f.facing == int(signf(to.x)): return {"stick": Vector2(-signf(to.x) * 0.5, 0)}
			_press = {"jump": true, "stick": Vector2(x, 0) if not only_back else Vector2.ZERO}; _hold = 1; return _press
		return {"stick": Vector2(x * (1.0 if absf(to.x) > 12.0 or pool == ["dash_attack"] else 0.6), 0)}
	if to.y > 12.0 and f.jumps_left > 0 and f.vel.y < 0.6 and flies and absf(to.x) < 30.0: _press = {"jump": true, "stick": Vector2(x, 0)}; _hold = 1; return _press
	return {"stick": Vector2(clampf(to.x * 0.15, -1, 1), -1.0 if dive and to.y < -6.0 and f.vel.y < 0.0 and sim.frame % 2 == 0 else 0.0)}

static func keys(id: String, side: float, drift: float) -> Dictionary:
	match id:
		"jab1": return {"attack": true}
		"f_tilt": return {"attack": true, "stick": Vector2(side * 0.5, 0)}
		"u_tilt": return {"attack": true, "stick": Vector2(0, 0.5)}
		"d_tilt": return {"attack": true, "stick": Vector2(0, -0.6)}
		"dash_attack": return {"attack": true, "stick": Vector2(side, 0)}
		"grab", "dash_grab": return {"grab": true, "stick": Vector2(side if id == "dash_grab" else 0.0, 0)}
		"f_heavy", "f_air": return {"cstick": Vector2(side, 0), "stick": Vector2(drift * 0.8 if id == "f_air" else 0.0, 0)}
		"b_air": return {"cstick": Vector2(-side, 0), "stick": Vector2(drift * 0.8, 0)}
		"u_heavy", "u_air": return {"cstick": Vector2(0, 1), "stick": Vector2(drift * 0.8 if id == "u_air" else 0.0, 0)}
		"d_heavy", "d_air": return {"cstick": Vector2(0, -1), "stick": Vector2(drift * 0.6 if id == "d_air" else 0.0, 0)}
		"n_air": return {"attack": true}
		"n_special", "n_special_off": return {"special": true}
		"s_special", "s_special_off": return {"special": true, "stick": Vector2(side, 0)}
		"u_special", "u_special_off": return {"special": true, "stick": Vector2(0, 1)}
		"d_special", "d_special_off": return {"special": true, "stick": Vector2(0, -1)}
	return {}

## The victim: pushes the stick in one direction during the freeze and the flight (0 away, 1 none, 2 behind the attacker, 3 up), taps it for the small shifts,
## and gets away on the first free frame: "jump" away (else dodge), "dodge" / shield, or "hit" back.
static func escape(sim: MatchSim, me: int, foe: int, push: int, way: String) -> Dictionary:
	var v: SimFighter = sim.fighters[me]; var a: SimFighter = sim.fighters[foe]; var away := signf(v.pos.x - a.pos.x) if v.pos.x != a.pos.x else 1.0
	if v.state == "held": return {"attack": sim.frame % 4 < 2, "stick": Vector2(1 if sim.frame % 8 < 4 else -1, 0)}
	if v.hitlag > 0 or v.hitstun > 0:
		if v.hitlag > 0 and v.hitlag % 4 == 0: return {}                      # let go now and then: each new push shifts a little
		return {"stick": [Vector2(away, 0), Vector2.ZERO, Vector2(-away, 0), Vector2(0, 1)][push]}
	var tap := sim.frame % 2 == 0; var near := v.pos.distance_to(a.pos) < 34.0
	match way:
		"jump":
			if v.grounded or v.jumps_left > 0: return {"jump": tap, "stick": Vector2(away, 0)}
			return {"shield": tap and near and not v.air_dodged, "stick": Vector2(away, 0)}
		"dodge": return {"shield": true if v.grounded else tap and near, "stick": Vector2.ZERO if v.grounded or tap else Vector2(away, 0)}
		_: return {"attack": tap and near, "stick": Vector2.ZERO if v.grounded else Vector2(away * 0.6, 0)}
