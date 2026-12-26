extends RefCounted
## Somebody who plays for the first evening: walks or runs up, presses attack and special, jumps now and then, sees everything late (28 frames),
## hardly ever shields, holds the stick home when it flies. Only a measuring stick for the low CPU levels: qa_cpu.gd -- b,2 10

var g := RandomNumberGenerator.new(); var seen := []; var plan := []; var late := 28
func _init(seed_: int) -> void: g.seed = seed_
func decide(sim: MatchSim, i: int) -> InputFrame:
	var f: SimFighter = sim.fighters[i]; var t: SimFighter = sim.fighters[1 - i]; var o := InputFrame.new(); seen.push_back(t.pos); if seen.size() > late: seen.pop_front()
	if sim.phase != "fight" or f.dead: plan.clear(); return o
	if not f.grounded and (absf(f.pos.x) > 79.0 or f.pos.y < -3.0) and f.ledge < 0:
		o.stick = Vector2(-signf(f.pos.x), 0); if f.pos.y < -8.0 and f.vel.y < 0.0: o.jump = f.jumps_left > 0 and sim.frame % 8 < 3; if f.jumps_left == 0: o.stick = Vector2(-signf(f.pos.x) * 0.5, 0.85); o.special = sim.frame % 8 < 3
		return o
	if plan.is_empty(): plan = _next(f, seen[0])
	var s: Array = plan[0]; s[0] -= 1; if s[0] <= 0: plan.pop_front()
	for k: String in s[1]: o.set(k, s[1][k])
	return o
func _next(f: SimFighter, at: Vector2) -> Array:
	var d := at - f.pos; var to := Vector2(signf(d.x) if d.x != 0.0 else 1.0, 0); var r := g.randf(); var rest := [6 + g.randi() % 16, {}]
	if f.ledge >= 0 or f.state in ["down", "respawn", "held", "grab_hold"]: return [[10 + g.randi() % 20, {}], [2, {"attack": true} if r < 0.3 else {"stick": Vector2(0, 1)}], rest]
	if absf(d.x) > 20.0: return [[8 + g.randi() % 14, {"stick": to * (1.0 if r < 0.7 else 0.5)}]] if r < 0.85 else [[2, {"special": true, "stick": to * float(g.randi() % 2)}], rest]
	if d.y > 14.0 and r < 0.6: return [[6, {"jump": true, "stick": to * 0.5}], [6, {}], [2, {"attack": true, "stick": Vector2(0, 1)}], rest]
	if r < 0.06: return [[20 + g.randi() % 20, {"shield": true}], rest]
	if r < 0.14: return [[5, {"jump": true, "stick": to}], [8, {"stick": to}], [2, {"attack": true}], rest]
	if r < 0.24: return [[2, {"special": true, "stick": [Vector2.ZERO, to, Vector2(0, 1), Vector2(0, -1)][g.randi() % 4]}], rest]
	if r < 0.30: return [[2, {"grab": true}], [14, {}], [2, {"stick": to}], rest]
	if r < 0.45: return [[2, {"cstick": to if r < 0.4 else Vector2(0, 1)}], rest]
	return [[2, {"attack": true, "stick": to * (0.5 * (g.randi() % 2))}], [4, {}], [2, {"attack": true}], rest]
