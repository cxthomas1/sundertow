class_name CombatMath
extends RefCounted
## The formulas of note 03, sections 1 to 6 and 11. No state, no fighters: numbers in, numbers out.

const LAUNCH_SPEED := 0.03      # u per frame for each point of knockback
const LAUNCH_DECAY := 0.051     # u per frame lost every frame
const AUTO_ANGLE := 361.0          # "default" angle: flat for weak hits, 38 degrees for strong ones

## Knockback. p = percent after the hit, d = damage, w = weight, r = product of all other multipliers.
static func knockback(p: float, d: float, w: float, bkb: float, kbg: float, r := 1.0) -> float:
	return (((p / 10.0 + p * d / 20.0) * 200.0 / (w + 100.0) * 1.4 + 18.0) * kbg / 100.0 + bkb) * r
## Set knockback ignores percent and damage, not weight.
static func set_knockback(set_kb: float, w: float, bkb: float, kbg: float, r := 1.0) -> float:
	return knockback(10.0, set_kb, w, bkb, kbg, r)

static func launch_speed(kb: float) -> float: return kb * LAUNCH_SPEED

## Length of the launch in "virtual" frames. Strong launches play several of them in one real frame.
static func virtual_frames(kb: float) -> int: return maxi(0, int(floor(0.4 * kb)) - 1)
static func launch_top(kb: float, tumble_kb := 80.0) -> float:
	return 1.0 + 5.0 * clampf((virtual_frames(kb) - 30) / 50.0, 0.0, 1.0) if kb >= tumble_kb else 1.0
## Virtual frames used by the next real frame.
static func launch_step(frame: float, last: float, top: float) -> float:
	return maxf(1.0, top * clampf((frame - 0.3 * last) / maxf(0.7 * last, 0.001), 0.0, 1.0))
## Hitstun in real frames.
static func hitstun(kb: float, tumble_kb := 80.0) -> int:
	var last := float(virtual_frames(kb))
	if kb < tumble_kb: return int(last)
	var top := launch_top(kb, tumble_kb); var frame := last; var real := 0
	while frame > 0.0:
		frame -= launch_step(frame, last, top); real += 1
	return real

## Angle in degrees, away from the attacker. 361 depends on knockback, and on whether the target stands.
static func resolve_angle(angle: float, kb: float, grounded: bool) -> float:
	if angle != AUTO_ANGLE: return angle
	if not grounded: return 38.0
	return 38.0 * clampf((kb - 60.0) / 28.0, 0.0, 1.0)

static func vertical_gravity(w: float) -> float: return 0.000336 * w + 0.042

## Freeze frames. h = multiplier of the hit, e = electric, s = shield, c = crouch, factor = more than two players.
static func hitlag(d: float, h := 1.0, e := 1.0, s := 1.0, c := 1.0, factor := 1.0) -> int:
	var n := minf(floorf((d * 0.65 + 6.0) * h * e * s), 30.0)
	if factor < 1.0 and n > 10.0: n = floorf(n * (1.0 - (n - 10.0) / 20.0 * (1.0 - factor)))
	return int(floorf(n * c))

static func shieldstun(d: float, t := 1.0, r: SimRules = null) -> int:
	if r == null: r = SimRules.get_rules()
	return int(floorf(r.shield_stun_mult * d * t + r.shield_stun_add))

## Damage multiplier from the last nine moves that hit, newest first.
static func stale_mult(queue: Array, id: String, r: SimRules) -> float:
	var s := 0.0
	for i in mini(queue.size(), r.stale.size()):
		if queue[i] == id: s += r.stale[i]
	return r.fresh_bonus if s == 0.0 else 1.0 - s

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
