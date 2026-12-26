class_name Brawler
extends RefCounted
## A test player that really fights: goes to the nearest opponent, uses every move, shields, techs, recovers. Not the game's CPU player: that is src/ai.
## Same seed and same match = same controls. One Brawler per fighter.

const R := Vector2(1, 0); const L := Vector2(-1, 0); const U := Vector2(0, 1); const D := Vector2(0, -1)
var g := RandomNumberGenerator.new()
var plan: Array = []                    # [[frames, {control: value}], ...]
var left := 0
var wild := 0.0                         # share of senseless controls, 0..1
var shieldy := 0.15                     # share of the time close by that is spent on defence

func _init(seed_: int, wild_ := 0.0) -> void: g.seed = seed_; wild = wild_

func decide(sim: MatchSim, i: int) -> InputFrame:
	var me: SimFighter = sim.fighters[i]; var o := InputFrame.new()
	if left <= 0 and not plan.is_empty(): plan.pop_front(); left = plan[0][0] if not plan.is_empty() else 0
	if _urgent(me): plan.clear()
	if plan.is_empty(): plan = _think(sim, me); left = plan[0][0]
	left -= 1; var c: Dictionary = plan[0][1]
	for k: String in c: o.set(k, c[k])
	return o

var _last := ""
func _urgent(me: SimFighter) -> bool:
	var s := me.state; var new := s != _last and s in ["tumble", "hurt", "down", "ledge_hang", "held", "grab_hold", "respawn", "dead", "shield_break"]; _last = s; return new
func _pick(a: Array) -> Variant: return a[g.randi() % a.size()]
func _wait(n := 1) -> Array: return [[n, {}]]
func _tap(c: Dictionary, after := 2) -> Array: return [[2, c], [after, {}]]

func _think(sim: MatchSim, me: SimFighter) -> Array:
	var home := -signf(me.pos.x) if me.pos.x != 0.0 else 1.0
	if g.randf() < wild: return [[1 + g.randi() % 12, {"stick": _pick([R, L, U, D, R * 0.5, L * 0.5, U * 0.5, D * 0.6, Vector2(0.7, 0.7), Vector2(-0.7, 0.7), Vector2.ZERO]), "attack": g.randf() < 0.2, "special": g.randf() < 0.15, "jump": g.randf() < 0.15, "shield": g.randf() < 0.12, "grab": g.randf() < 0.05, "cstick": _pick([R, L, U, D]) if g.randf() < 0.1 else Vector2.ZERO}]]
	match me.state:
		"dead", "entrance": return _wait(5)
		"respawn": return [[20 + g.randi() % 40, {}], [2, {"stick": D}]]
		"held": return [[1, {"jump": true}], [1, {"attack": true}]]
		"grab_hold": return [[4, {}]] + _tap({"attack": true} if g.randf() < 0.45 else {"stick": _pick([R, L, U, D])}, 8)
		"down": return [[24 + g.randi() % 20, {}]] + _tap(_pick([{"attack": true}, {"stick": R}, {"stick": L}, {"stick": U}, {"jump": true}]))
		"ledge_hang": return [[9 + g.randi() % 30, {}]] + _tap(_pick([{"attack": true}, {"jump": true}, {"shield": true}, {"stick": U}, {"stick": D}, {"stick": Vector2(home, 0)}]))
		"hurt", "tumble":
			if me.tumble and me.vel.y + me.kb_vel.y < 0.0 and sim.stage.below(me.pos.x, me.pos.y).y > me.pos.y - 14.0 and g.randf() < 0.7: return _tap({"shield": true, "stick": _pick([R, L, Vector2.ZERO])}, 10)
			if me.state == "hurt": return [[3, {"stick": _pick([Vector2(home, 0.3), U, Vector2(home, 0)])}]]
	if not me.grounded and (absf(me.pos.x) > 79.0 or me.pos.y < -2.0): return _recover(me, home)
	if me.state in ["attack", "land", "shield_stun", "shield_break", "roll_f", "roll_b", "spot_dodge", "air_dodge", "getup", "tech", "special_fall"] and g.randf() < 0.8: return _wait(2)
	var t: SimFighter = null
	for f in sim.fighters:
		if f != me and f.team != me.team and not f.dead and f.state != "respawn" and (t == null or f.pos.distance_to(me.pos) < t.pos.distance_to(me.pos)): t = f
	if t == null: return _wait(10)
	var dx := t.pos.x - me.pos.x; var dy := t.pos.y - me.pos.y; var to := Vector2(signf(dx) if dx != 0.0 else 1.0, 0)
	if me.meter >= 100.0 and me.grounded and absf(dx) < 60.0: return _tap({"attack": true, "special": true}, 60)
	if absf(t.pos.x) > 90.0: return [[6, {"stick": Vector2(to.x * 0.5, 0) if absf(me.pos.x) < 66.0 else Vector2.ZERO}]] if g.randf() < 0.8 else _tap({"special": true, "stick": to * 0.4})
	if not me.grounded:
		if absf(dx) < 16.0 and absf(dy) < 20.0: return [[1, {"cstick": to if absf(dx) > absf(dy) else (U if dy > 0.0 else D), "stick": Vector2(to.x * 0.6, 0)}], [6, {"stick": Vector2(to.x * 0.6, 0)}]]
		return [[3, {"stick": Vector2(clampf(dx * 0.1, -1.0, 1.0), -1.0 if me.vel.y < 0.0 and g.randf() < 0.3 else 0.0)}]]
	if dy > 14.0 and g.randf() < 0.6: return [[8, {"jump": true, "stick": Vector2(clampf(dx * 0.05, -1.0, 1.0), 0)}], [2, {}]]
	if dy < -14.0 and me.platform >= 0: return [[3, {"stick": D}], [6, {"stick": to * 0.6}]]
	if absf(dx) > 22.0:
		match g.randi() % 12:
			0: return _tap({"special": true, "stick": to * 0.3}, 10)
			1: return _tap({"special": true, "stick": to}, 6)
			2: return [[1, {"stick": to}], [5, {"stick": to, "jump": true}], [8, {"stick": to}]]
			3: return [[14 + g.randi() % 60, {"cstick": to}], [6, {}]]
		return [[4 + g.randi() % 10, {"stick": to}]]
	if g.randf() < shieldy:
		match g.randi() % 6:
			0: return [[3, {"shield": true}], [2, {"shield": true, "stick": D}], [6, {}]]
			1: return [[3, {"shield": true}], [2, {"shield": true, "stick": _pick([R, L])}], [6, {}]]
			2: return [[8 + g.randi() % 20, {"shield": true}], [2, {"shield": true, "attack": true}], [6, {}]]
			3: return [[8 + g.randi() % 20, {"shield": true}], [3, {"shield": true, "jump": true}], [4, {}]]
		return [[6 + g.randi() % 30, {"shield": true}], [3, {}]]
	match g.randi() % 16:
		0, 1: return _tap({"attack": true}, 3) + _tap({"attack": true}, 3) + _tap({"attack": true}, 6)
		2, 3: return _tap({"attack": true, "stick": to * 0.5}, 8)
		4, 5: return _tap({"attack": true, "stick": U * 0.5}, 8)
		6: return _tap({"attack": true, "stick": D * 0.5}, 8)
		7: return [[2 + (g.randi() % 90 if g.randf() < 0.25 else 0), {"cstick": to}], [8, {}]]
		8: return [[2 + (g.randi() % 90 if g.randf() < 0.25 else 0), {"cstick": U}], [8, {}]]
		9: return [[2 + (g.randi() % 90 if g.randf() < 0.2 else 0), {"cstick": D}], [8, {}]]
		10, 11: return _tap({"grab": true}, 6)
		12: return _tap({"special": true, "stick": _pick([U, D])}, 6)
		13: return [[5, {"stick": to}], [2, {"stick": to, "attack": true}], [6, {}]]
	return [[2 if g.randf() < 0.6 else 6, {"jump": true, "stick": to * 0.5}], [6, {"stick": to * 0.5}], [1, {"cstick": to if g.randf() < 0.7 else D}], [6, {"stick": to * 0.4}]]

func _recover(me: SimFighter, home: float) -> Array:
	if me.state == "special_fall" or me.state == "attack": return [[3, {"stick": Vector2(home, 0)}]]
	if me.vel.y <= 0.0 and me.pos.y < 6.0:
		if me.jumps_left > 0: return [[2, {"jump": true, "stick": Vector2(home, 0)}], [8, {"stick": Vector2(home, 0)}]]
		if me.pos.y < -12.0: return [[2, {"special": true, "stick": Vector2(home * 0.45, 0.88)}], [6, {"stick": Vector2(home, 0)}]]
	return [[3, {"stick": Vector2(home, 0)}]]
