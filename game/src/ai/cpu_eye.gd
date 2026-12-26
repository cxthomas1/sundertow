class_name CpuEye
extends RefCounted
## What a CPU player sees: the opponent as it was `late` frames ago, and where that picture leads if nothing changes. Never the present state, never the controls.

const TALL := 14.5
const HALF := 3.0
var late := 24
var _ring: Array[Dictionary] = []

func clear() -> void: _ring.clear()

## Once per frame: look at the opponent, get back the old picture.
func look(t: SimFighter, frame: int) -> Dictionary:
	_ring.push_back(picture(t, frame))
	while _ring.size() > late + 1: _ring.pop_front()
	var s := _ring[0]
	if s.who != t.index: _ring = [_ring[-1]]; s = _ring[0]
	s.age = frame - s.frame; return s

## Everything that can be seen of a fighter in one moment.
static func picture(t: SimFighter, frame: int) -> Dictionary:
	return {"frame": frame, "age": 0, "who": t.index, "pos": t.pos, "vel": t.vel, "kb": t.kb_vel, "grounded": t.grounded, "surface": t.surface, "facing": t.facing, "state": t.state, "sf": t.state_frame, "len": t.state_len, "move": t.move, "mf": t.move_frame, "lag": t.hitlag,
		"pending": t.launch_pending, "angle": t.launch_angle, "power": t.launch_kb, "stun": t.hitstun, "virt": t.virt, "virt_last": t.virt_last, "virt_top": t.virt_top, "vertical": t.launch_vertical, "pct": t.percent, "inv": t.invuln, "shield": t.is_shielding(), "guard": t.shield, "ledge": t.ledge, "holding": t.holding, "tumble": t.tumble, "dead": t.dead}

## Frames from now in which the opponent of picture s can do nothing: stunned, in the rest of a move, broken shield. Negative = free for that long.
static func opening(s: Dictionary) -> int:
	var n := 0
	if s.stun > 0 or s.pending: n = s.lag + s.stun
	elif s.state == "attack" and not s.move.is_empty() and not s.holding: n = s.lag + mini(int(s.move.cancel_frame) - 1, int(s.move.total)) - s.mf if s.grounded or not s.move.air else s.lag + int(s.move.landing_lag)
	elif s.state == "shield_break" or (s.len > 0 and s.state in ["land", "roll_f", "roll_b", "spot_dodge", "clash", "grab_release", "getup", "tech", "tech_roll", "getup_roll", "ledge_climb", "ledge_roll"]): n = s.len - s.sf
	return n - s.age

## Feet positions of the opponent for the next n frames, going on from the old picture with the physics everybody knows. A launch flies as it always does.
static func path(sim: MatchSim, t: SimFighter, s: Dictionary, n: int) -> PackedVector2Array:
	var out := PackedVector2Array(); var p: Vector2 = s.pos; var v: Vector2 = s.vel; var lag: int = s.lag; var ground: bool = s.grounded; var d := t.data; var runs: bool = s.state in ["run", "dash", "walk"]; var r := sim.rules
	var fly := {"v": s.kb, "virt": s.virt}; var last: float = s.virt_last; var top: float = s.virt_top; var stun: int = s.stun; var vert: bool = s.vertical
	if s.pending: var a := deg_to_rad(s.angle); fly.v = Vector2(cos(a), sin(a)) * CombatMath.launch_speed(s.power); v = Vector2.ZERO; last = float(CombatMath.virtual_frames(s.power)); fly.virt = last; top = CombatMath.launch_top(s.power, r.tumble_kb)
	if s.state in ["ledge_climb", "ledge_roll"]:                   # on the way up: it will stand there
		p = Vector2(sim.stage.ledge(s.ledge).x + s.facing * float(r.get(s.state).dist), sim.stage.ledge(s.ledge).y); lag = 9999
	elif s.ledge >= 0 or s.state in ["held", "thrown", "respawn"]: lag = 9999
	if ground and fly.v.y > 0.25: ground = false
	var g_up := CombatMath.vertical_gravity(d.weight); var lip := absf(sim.stage.ledge(1 if p.x > 0.0 else 0).x); var home := -signf(p.x)
	var motion: Array = s.move.motion if s.state == "attack" and not s.move.is_empty() else []; var mf: int = s.mf
	for k in int(s.age) + n:
		if lag > 0: lag -= 1
		else:
			for q: Dictionary in motion:                               # a move that carries its owner goes where it always goes
				if mf < q.frames[0] or mf > q.frames[1]: continue
				if q.has("vx"): v.x = float(q.vx) * s.facing
				if q.has("vy"): v.y = float(q.vy); ground = ground and v.y <= 0.0
			mf += 1
			var way := v; if fly.v != Vector2.ZERO or fly.virt > 0.0: way += SimMotion.fly(fly, last, top)
			if ground: p.x += way.x; v.x *= 0.985 if runs else 0.86
			else:
				var under := sim.stage.below(p.x, p.y).y; p += way; var hung := stun > 0 and vert; v.y = maxf(v.y - (g_up if hung else d.gravity), -(r.vertical_fall if hung else d.fall)); v.x *= 0.99
				if stun <= 0 and absf(p.x) > lip and motion.is_empty(): v.x = move_toward(v.x, home * d.air_speed * 0.9, d.air_accel)      # everybody outside wants to come home
				if p.y <= under and way.y <= 0.0: p.y = under; ground = true; v = Vector2(v.x * 0.4, 0.0); fly = {"v": Vector2.ZERO, "virt": 0.0}; stun = 0
			if stun > 0: stun -= 1
		if k >= s.age: out.append(p)
	return out

## The same for the CPU's own body, if it presses the button of this move now. drift: stick in the air. wait: frames before the press.
static func own_path(f: SimFighter, r: Dictionary, side: float, drift: float, n: int, wait := 0) -> PackedVector2Array:
	var out := PackedVector2Array(); var p := f.pos; var v := f.vel + f.kb_vel; var g := f.stat("gravity", f.data.gravity); var fall := f.data.fast_fall if f.fast_falling else f.data.fall; var top := f.data.air_speed; var ground := f.grounded; var rise := f.rise_frames
	for k in range(1 - wait, n + 1):
		if k > 0:
			for q: Dictionary in r.motion:
				if k < q.frames[0] or k > q.frames[1]: continue
				if q.has("vx"): v.x = float(q.vx) * side
				if q.has("vy"): v.y = float(q.vy); ground = false
		p += v
		if ground: v.x = move_toward(v.x, 0.0, f.data.traction)
		else:
			v.x = move_toward(v.x, drift * top, f.data.air_accel)
			if rise > 0: rise -= 1; v.y -= f.rise_g
			else: v.y = maxf(v.y - g, -fall)
		if k > 0: out.append(p)
	return out

## Would this hit put somebody out? Distance of the launch against the way to the blast zone.
static func kills(sim: MatchSim, best: Dictionary, damage: float, pct: float, weight: float, at: Vector2, side: float, grounded := true) -> bool:
	if best.is_empty() or float(best.get("set_kb", 0.0)) > 0.0: return false
	var kb := CombatMath.knockback(pct + damage, damage, weight, best.bkb, best.kbg); var a := deg_to_rad(CombatMath.resolve_angle(best.angle, kb, grounded)); var v := CombatMath.launch_speed(kb); var way := v * v / (2.0 * sim.rules.launch_decay); var b := sim.stage.blast
	var out: float = (b.r - at.x) if side > 0.0 else (at.x - b.l); var x := way * absf(cos(a)); var y := way * sin(a) - 0.02 * way
	if sin(a) < -0.5: return not grounded and absf(at.x) > absf(sim.stage.ledge(1 if at.x > 0.0 else 0).x) and way + CombatMath.hitstun(kb) * 1.3 > (at.y - b.b) * 0.8      # down, with nothing below
	return x > out * 0.95 or y > (b.t - at.y) * 1.05
