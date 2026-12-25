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
	_ring.push_back({"frame": frame, "who": t.index, "pos": t.pos, "vel": t.vel, "kb": t.kb_vel, "grounded": t.grounded, "surface": t.surface, "facing": t.facing, "state": t.state, "sf": t.state_frame, "len": t.state_len, "move": t.move, "mf": t.move_frame, "lag": t.hitlag,
		"pending": t.launch_pending, "angle": t.launch_angle, "power": t.launch_kb, "stun": t.hitstun, "pct": t.percent, "inv": t.invuln, "shield": t.is_shielding(), "guard": t.shield, "ledge": t.ledge, "holding": t.holding, "tumble": t.tumble, "dead": t.dead})
	while _ring.size() > late + 1: _ring.pop_front()
	var s := _ring[0]
	if s.who != t.index: _ring = [_ring[-1]]; s = _ring[0]
	s.age = frame - s.frame; return s

## Frames from now in which the opponent of picture s can do nothing: stunned, in the rest of a move, broken shield. Negative = free for that long.
static func opening(s: Dictionary) -> int:
	var n := 0
	if s.stun > 0 or s.pending: n = s.lag + s.stun
	elif s.state == "attack" and not s.move.is_empty() and not s.holding: n = s.lag + mini(int(s.move.cancel_frame) - 1, int(s.move.total)) - s.mf if s.grounded or not s.move.air else s.lag + int(s.move.landing_lag)
	elif s.state == "shield_break" or (s.len > 0 and s.state in ["land", "roll_f", "roll_b", "spot_dodge", "clash", "grab_release", "getup", "tech"]): n = s.len - s.sf
	return n - s.age

## Feet positions of the opponent for the next n frames, going on from the old picture with the physics everybody knows.
static func path(sim: MatchSim, t: SimFighter, s: Dictionary, n: int) -> PackedVector2Array:
	var out := PackedVector2Array(); var p: Vector2 = s.pos; var v: Vector2 = s.vel; var kb: Vector2 = s.kb; var lag: int = s.lag; var ground: bool = s.grounded; var floor_y := p.y; var d := t.data; var runs: bool = s.state in ["run", "dash", "walk"]
	if s.pending: var a := deg_to_rad(s.angle); kb = Vector2(cos(a), sin(a)) * CombatMath.launch_speed(s.power); v = Vector2.ZERO
	if s.ledge >= 0 or s.state in ["held", "thrown", "respawn"]: v = Vector2.ZERO; kb = Vector2.ZERO; lag = 9999
	if ground and kb.y > 0.25: ground = false
	for k in int(s.age) + n:
		if lag > 0: lag -= 1
		else:
			var way := v + kb; kb = kb.normalized() * maxf(0.0, kb.length() - CombatMath.LAUNCH_DECAY)
			if ground: p.x += way.x; v.x *= 0.985 if runs else 0.86
			else:
				var under := sim.stage.below(p.x, p.y).y; p += way; v.y = maxf(v.y - d.gravity, -d.fall); v.x *= 0.99
				if p.y <= under and way.y <= 0.0: p.y = under; ground = true; v = Vector2(v.x * 0.4, 0.0); kb = Vector2.ZERO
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
static func kills(sim: MatchSim, best: Dictionary, damage: float, pct: float, weight: float, at: Vector2, side: float) -> bool:
	if best.is_empty() or float(best.get("set_kb", 0.0)) > 0.0: return false
	var kb := CombatMath.knockback(pct + damage, damage, weight, best.bkb, best.kbg); var a := deg_to_rad(CombatMath.resolve_angle(best.angle, kb, true)); var v := CombatMath.launch_speed(kb); var way := v * v / (2.0 * CombatMath.LAUNCH_DECAY); var b := sim.stage.blast
	var out: float = (b.r - at.x) if side > 0.0 else (at.x - b.l); var x := way * absf(cos(a)); var y := way * sin(a) - 0.02 * way
	return x > out * 0.95 or y > (b.t - at.y) * 1.05
