class_name CombatMath
extends RefCounted
## The formulas of the fight. No state, no fighters: numbers in, numbers out. The constants are in data/rules.json, the reasons in docs/contracts/TUNING.md.

const AUTO_ANGLE := -1.0           # "auto" in the move data: along the floor when weak, SimRules.auto_angle when strong

## Launch power. p = percent after the hit, d = damage, w = weight, r = product of all other multipliers. base and growth belong to the hit ("bkb", "kbg").
static func knockback(p: float, d: float, w: float, base: float, growth: float, r := 1.0) -> float:
	var s := SimRules.get_rules()
	return (base + growth / 100.0 * (s.launch_start + p * (s.launch_percent + s.launch_damage * d) * weight_factor(w, s))) * r
## 1 for weight 100. Lighter fighters fly further.
static func weight_factor(w: float, s: SimRules) -> float: return 1.0 + s.launch_weight * (100.0 - w) / 100.0
## Hits with a fixed power ("set_kb"): the same at every percent. Only weight counts.
static func set_knockback(power: float, w: float, r := 1.0) -> float: return power * weight_factor(w, SimRules.get_rules()) * r

static func launch_speed(kb: float) -> float: return kb * SimRules.get_rules().launch_speed

## Length of the launch in "virtual" frames. Strong launches play several of them in one real frame: the body shoots off, then hangs.
static func virtual_frames(kb: float) -> int: return maxi(0, int(floor(SimRules.get_rules().hitstun_per * kb)))
static func launch_top(kb: float, tumble_kb: float) -> float:
	var q: Dictionary = SimRules.get_rules().launch_fast
	return 1.0 + (float(q.top) - 1.0) * clampf((virtual_frames(kb) - float(q.from)) / (float(q.full) - float(q.from)), 0.0, 1.0) if kb >= tumble_kb else 1.0
## Virtual frames used by the next real frame.
static func launch_step(frame: float, last: float, top: float) -> float:
	var slow: float = SimRules.get_rules().launch_fast.slow_from
	return maxf(1.0, top * clampf((frame - slow * last) / maxf((1.0 - slow) * last, 0.001), 0.0, 1.0))
## Hitstun in real frames.
static func hitstun(kb: float, tumble_kb := -1.0) -> int:
	if tumble_kb < 0.0: tumble_kb = SimRules.get_rules().tumble_kb
	var last := float(virtual_frames(kb))
	if kb < tumble_kb: return int(last)
	var top := launch_top(kb, tumble_kb); var frame := last; var real := 0
	while frame > 0.0:
		frame -= launch_step(frame, last, top); real += 1
	return real

## Angle in degrees, away from the attacker. "auto" depends on the power, and on whether the target stands.
static func resolve_angle(angle: float, kb: float, grounded: bool) -> float:
	if angle != AUTO_ANGLE: return angle
	var q: Dictionary = SimRules.get_rules().auto_angle
	return float(q.angle) * (clampf((kb - float(q.from)) / (float(q.full) - float(q.from)), 0.0, 1.0) if grounded else 1.0)

static func vertical_gravity(w: float) -> float: var g: Array = SimRules.get_rules().vertical_gravity; return float(g[0]) + float(g[1]) * w

## Freeze frames. h = multiplier of the hit, e = electric, s = shield, c = crouch, factor = more than two players (freezes up to freeze_full stay as they are).
static func hitlag(d: float, h := 1.0, e := 1.0, s := 1.0, c := 1.0, factor := 1.0) -> int:
	var r := SimRules.get_rules(); var n := minf(floorf((d * r.freeze_damage + r.freeze_base) * h * e * s), r.freeze_max)
	if factor < 1.0 and n > r.freeze_full: n = floorf(r.freeze_full + (n - r.freeze_full) * factor)
	return int(floorf(n * c))

static func shieldstun(d: float, t := 1.0, r: SimRules = null) -> int:
	if r == null: r = SimRules.get_rules()
	return int(floorf(r.shield_stun_mult * d * t + r.shield_stun_add))

## Damage multiplier from the last moves that hit, newest first: 1 for a move that is not among them.
static func stale_mult(queue: Array, id: String, r: SimRules) -> float:
	var s := 0.0
	for i in mini(queue.size(), r.stale.size()):
		if queue[i] == id: s += r.stale[i]
	return 1.0 - s

## Launch direction after directional influence: only the part of the stick across the launch counts.
static func di(angle_deg: float, stick: Vector2, max_deg: float) -> float:
	var a := deg_to_rad(angle_deg)
	return angle_deg + max_deg * clampf(cos(a) * stick.y - sin(a) * stick.x, -1.0, 1.0)

## Squared distance between segments a-b and c-d, with the nearest points left in `near` as [on ab, on cd].
static func seg_near(a: Vector2, b: Vector2, c: Vector2, d: Vector2, near: Array) -> float:
	var u := b - a; var v := d - c; var w := a - c
	var uu := u.dot(u); var vv := v.dot(v); var uv := u.dot(v); var uw := u.dot(w); var vw := v.dot(w)
	var den := uu * vv - uv * uv; var s := 0.0; var t := 0.0
	if uu <= 1e-6 and vv <= 1e-6: pass
	elif uu <= 1e-6: t = clampf(vw / vv, 0.0, 1.0)
	elif vv <= 1e-6: s = clampf(-uw / uu, 0.0, 1.0)
	else:
		s = clampf((uv * vw - vv * uw) / den, 0.0, 1.0) if den > 1e-6 else 0.0
		t = (uv * s + vw) / vv
		if t < 0.0: t = 0.0; s = clampf(-uw / uu, 0.0, 1.0)
		elif t > 1.0: t = 1.0; s = clampf((uv - uw) / uu, 0.0, 1.0)
	var p := a + u * s; var q := c + v * t
	near[0] = p; near[1] = q
	return p.distance_squared_to(q)
