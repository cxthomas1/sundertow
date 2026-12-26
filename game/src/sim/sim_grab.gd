class_name SimGrab
extends RefCounted
## Grabs, holding, pummel and throws. The victim follows the grabber: by hold_offset, or along the throw's path.

## After all hits: every grab that is active looks for the nearest victim.
static func run(sim: MatchSim) -> void:
	var got := {}
	for f: SimFighter in sim.fighters:
		if f.state != "attack" or f.hitlag > 0 or not f.move.has("grab") or f.move_frame < f.move.grab.frames[0] or f.move_frame > f.move.grab.frames[1]: continue
		var g: Dictionary = f.move.grab; var c := f.world(g.offset); var best := -1; var bd := 1e9
		for v: SimFighter in sim.fighters:
			if v == f or v.team == f.team or not _grabbable(v): continue
			var d := absf(v.pos.x - f.pos.x)
			if d < bd and _reach(sim, v, c, g.radius): bd = d; best = v.index
		if best >= 0: got[f.index] = best
	for i: int in got:
		var f: SimFighter = sim.fighters[i]; var v: SimFighter = sim.fighters[got[i]]
		if got.get(v.index, -1) == i:                 # both at once: both slip
			if i < v.index: _slip(sim, f, v); _slip(sim, v, f)
			continue
		if f.grabbed_by < 0 and v.grabbed_by < 0: _catch(sim, f, v)

static func _grabbable(v: SimFighter) -> bool:
	return not v.untouchable() and v.grabbed_by < 0 and v.grab_immune <= 0 and v.ledge < 0 and v.state != "down" and not (v.state == "hurt" and v.tumble)

static func _reach(sim: MatchSim, v: SimFighter, c: Vector2, rad: float) -> bool:
	if v.is_shielding():
		var s := v.shield_ball(sim.rules)
		if c.distance_to(Vector2(s.x, s.y)) <= rad + s.z * 0.8: return true
	var near := [Vector2.ZERO, Vector2.ZERO]
	for h: Dictionary in v.hurtboxes():
		if CombatMath.seg_near(c, c, v.world(h.a), v.world(h.b), near) <= (rad + h.r) * (rad + h.r): return true
	return false

static func _catch(sim: MatchSim, f: SimFighter, v: SimFighter) -> void:
	var r := sim.rules
	if v.is_shielding(): sim.emit("shield_off", {"fighter": v.index, "at": v.center()})
	let_go(sim, v)
	if v.state == "shield_break": v.shield = r.shield_after_break
	if f.move_open: f.kit.move_end(sim, f); f.move_open = false
	f.set_state("grab_hold"); f.grab_target = v.index; f.vel = Vector2.ZERO
	f.grab_time = r.grab_hold_base + r.grab_hold_percent * v.percent
	v.set_state("held"); v.grabbed_by = f.index; v.facing = -f.facing; v.vel = Vector2.ZERO; v.kb_vel = Vector2.ZERO; v.hitstun = 0; v.tumble = false; v.rot = 0.0; v.launch_pending = false
	v.boxes.clear(); SimMotion.leave_ground(v); place(sim, f)
	sim.emit("grab", {"fighter": f.index, "victim": v.index, "at": v.center()})

static func _slip(sim: MatchSim, f: SimFighter, other: SimFighter) -> void:
	var r := sim.rules; var away := signf(f.pos.x - other.pos.x) if f.pos.x != other.pos.x else float(-f.facing)
	f.set_state("grab_release", r.grab_release_frames); f.vel.x = away * r.grab_release_push

## Break every hold that f is part of (it was hit, died, or time is up).
static func let_go(sim: MatchSim, f: SimFighter) -> void:
	if f.grab_target >= 0:
		var v: SimFighter = sim.fighters[f.grab_target]; f.grab_target = -1
		if v.grabbed_by == f.index: v.grabbed_by = -1; v.grab_immune = sim.rules.grab_immunity; v.rot = 0.0; _drop_victim(v)
	if f.grabbed_by >= 0:
		var g: SimFighter = sim.fighters[f.grabbed_by]; f.grabbed_by = -1; f.grab_immune = sim.rules.grab_immunity; f.rot = 0.0
		if g.grab_target == f.index: g.grab_target = -1; g.go_free()

static func _drop_victim(v: SimFighter) -> void:
	if v.state == "held" or v.state == "thrown": v.set_state("fall"); v.vel = Vector2.ZERO

## Keep the victim in place. Called after both have moved.
static func place(sim: MatchSim, f: SimFighter) -> void:
	if f.grab_target < 0: return
	var v: SimFighter = sim.fighters[f.grab_target]
	if v.state == "thrown": return
	var h := v.data.hold_offset; v.pos = f.world(h); v.facing = -f.facing

static func tick(sim: MatchSim, f: SimFighter) -> void:
	if f.grab_target < 0 or not (f.state == "grab_hold" or f.move.has("pummel")): return      # a pummel does not stop the clock
	var r := sim.rules; var v: SimFighter = sim.fighters[f.grab_target]
	f.grab_time -= 1.0 + v.inp.mash * r.grab_mash
	if f.grab_time > 0.0 or f.state != "grab_hold": return
	let_go(sim, f); _slip(sim, f, v); _slip(sim, v, f); v.vel.y = 0.8
	sim.emit("grab_break", {"fighter": f.index, "victim": v.index, "at": v.center()})

static func actions(sim: MatchSim, f: SimFighter) -> void:
	var i := f.inp
	if f.grab_target < 0: f.go_free(); return
	if f.state_frame < 3: return
	var d := Vector2.ZERO
	if i.pending(SimInput.CSTICK): d = i.dir[SimInput.CSTICK]; i.use(SimInput.CSTICK)
	elif i.stick.length() >= 0.6 and (mini(i.flick_x_age, i.flick_y_age) < f.state_frame or f.state_frame > 12): d = i.stick
	if d != Vector2.ZERO:
		var slot := "u_throw" if d.y > 0.0 else "d_throw"
		if absf(d.x) >= absf(d.y): slot = "f_throw" if d.x * f.facing > 0.0 else "b_throw"
		if SimMoves.start(sim, f, slot): sim.fighters[f.grab_target].set_state("thrown")
		return
	if i.cur.finger == 1 and i.attack_since < sim.rules.finger_wait: return       # touch screen: it may become a swipe, and that is a throw
	if i.newest([SimInput.ATTACK, SimInput.GRAB]) >= 0: i.use(i.newest([SimInput.ATTACK, SimInput.GRAB])); SimMoves.start(sim, f, "pummel")

static func pummel(sim: MatchSim, f: SimFighter) -> void:
	if f.grab_target < 0: return
	var v: SimFighter = sim.fighters[f.grab_target]; var d: float = f.move.pummel.damage; v.percent += d; f.stats.dealt += d; v.stats.taken += d
	SimHits._gain(sim, f, d * sim.rules.meter_dealt); SimHits._gain(sim, v, d * sim.rules.meter_taken)
	SimHits.freeze(f, 6, false); SimHits.freeze(v, 6, true)
	sim.emit("hit", {"attacker": f.index, "victim": v.index, "at": v.center(), "angle": 0.0, "kb": 0.0, "damage": d, "hitlag": 6, "effect": "blunt", "sfx": "hit_light", "level": 0, "article": -1, "big": false, "part": false, "id": "pummel"})

## One frame of a throw: the victim follows the path [[frame, forward, up, rotation], ...], and flies off on the release frame.
static func throw_frame(sim: MatchSim, f: SimFighter) -> void:
	if f.grab_target < 0: return
	var t: Dictionary = f.move["throw"]; var v: SimFighter = sim.fighters[f.grab_target]; var n := f.move_frame; var q: Array = t.path[0]
	for k: Array in t.path:
		if n >= k[0]: q = k; continue
		var s := (n - float(q[0])) / (float(k[0]) - float(q[0])); q = [n, lerpf(q[1], k[1], s), lerpf(q[2], k[2], s), lerpf(q[3], k[3], s)]; break
	v.pos = f.world(Vector2(q[1], q[2])); v.rot = q[3]; v.facing = -f.facing
	if n < t.release: return
	f.grab_target = -1; v.grabbed_by = -1; v.grab_immune = sim.rules.grab_immunity; v.rot = 0.0
	v.pos.y = maxf(v.pos.y, f.pos.y + 0.5); v.pos.x = _inside(sim, f, v.pos.x); v.prev_pos = v.pos
	var hit := SimHits.make_hit(t, f.move.id); hit.dir = float(-f.facing if t.get("back", false) else f.facing); hit.at = v.center(); hit.lag = sim.rules.throw_hitlag
	f.landed_hit = true; f.kit.modify_hit(sim, f, hit, v); SimHits.strike(sim, f, v, hit); SimHits._stale(sim.rules, f, hit.id, null)
	sim.emit("throw", {"fighter": f.index, "victim": v.index, "at": hit.at, "id": f.move.id})
## A victim held out over the edge is not put inside the stage block.
static func _inside(sim: MatchSim, f: SimFighter, x: float) -> float:
	var s := sim.stage.span(f.surface) if f.grounded else Vector3(-1e9, 1e9, 0); return clampf(x, s.x - 12.0, s.y + 12.0)
