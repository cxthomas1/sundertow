extends RefCounted
## Extended legs, the head in a lean, and fingers that are not exact.
const R := Vector2.RIGHT
const U := Vector2.UP * -1.0

func pair(t: TestRig, x := 11.0) -> void: t.start(["skip", "skip"]); t.put(0, 0, 0, 1); t.put(1, x, 0, -1)

## Does a jab of the other one, thrown so that it lands on frame `at` of the forward heavy, hit from distance x?
func _answered(t: TestRig, x: float, at: int, legs: bool) -> bool:
	pair(t, x); var m: Dictionary = t.f().data.moves.f_heavy; var kept: Dictionary = m.hurt
	if not legs: m.hurt = {}
	var first: int = t.f(1).data.moves.jab1.first_hit
	SimMoves.start(t.sim, t.f(), "f_heavy"); t.f(1).invuln = at; t.run(at - first); SimMoves.start(t.sim, t.f(1), "jab1"); t.f(1).landed_hit = false; t.run(first + 1); m.hurt = kept
	return t.events("hit").any(func(e: Dictionary) -> bool: return e.attacker == 1)

func test_a_stretched_leg_can_be_hit(t: TestRig) -> String:
	var only_leg := []; var m: Dictionary = FighterData.get_for("skip").moves.f_heavy; var late: int = m.last_hit + 4
	for x in range(8, 30):
		var a := _answered(t, x, late, true); var b := _answered(t, x, late, false); t.check(a or not b, "legs never take a hit away, at %d" % x)
		if a and not b: only_leg.append(x)
	t.check(only_leg.size() >= 2, "places from which a jab reaches the leg and not the body: %s" % [only_leg]); return "at %s u only the leg is hit" % [only_leg]

## From the first active frame on there is a box along the leg, it ends before the shoe, and it is gone at the end of the move.
func test_the_shoe_stays_free(t: TestRig) -> String:
	var d := FighterData.get_for("skip"); var out := []
	for id: String in ["f_heavy", "f_tilt", "b_air", "u_air", "u_heavy"]:
		var m: Dictionary = d.moves[id]; var h: Dictionary = m.hitboxes[0]; var tip: Vector2 = h.offset2 if h.offset2.length() > h.offset.length() else h.offset; var n: int = m.first_hit
		t.check(m.hurt.has(n), id + ": own boxes on the first active frame"); if not m.hurt.has(n): continue
		var far := 0.0; var dir := (tip - Vector2(0, 8)).normalized()
		for c: Dictionary in m.hurt[n]: far = maxf(far, maxf((c.a - Vector2(0, 8)).dot(dir), (c.b - Vector2(0, 8)).dot(dir)) + c.r)
		var reach: float = (tip - Vector2(0, 8)).dot(dir) + h.radius
		t.check(m.hurt[n].size() > d.hurtboxes.size(), id + ": a box for the leg"); t.check(reach - far > 1.0, "%s: the shoe reaches %.1f u, she can be hit up to %.1f" % [id, reach, far]); t.check(not m.hurt.has(m.total), id + ": the leg is back at the end"); out.append("%s %.1f/%.1f" % [id, far, reach])
	return "can be hit / hits up to: " + ", ".join(out)

func test_head_follows_the_lean(t: TestRig) -> void:
	var d := FighterData.get_for("skip"); var m: Dictionary = d.moves.f_heavy; var normal: Vector2 = d.hurtboxes[1].a; var moved := 0
	for n: int in m.hurt:
		if (m.hurt[n][1].a as Vector2).distance_to(normal) > 0.8: moved += 1
	t.check(moved >= 10, "frames with the head somewhere else: %d" % moved)
	t.start(["skip"]); t.put(0, 0, 0, 1); t.same(t.f().hurtboxes(), d.hurtboxes, "standing: the normal boxes")

## The direction comes with the button, one or two frames later, or too late.
func test_late_direction(t: TestRig) -> void:
	var late: int = SimRules.get_rules().late_direction
	for q: Array in [[Vector2(0.5, 0), "f_tilt"], [R, "f_heavy"], [Vector2(0, 0.5), "u_tilt"], [Vector2(0, -0.6), "d_tilt"]]:
		for wait in range(0, late + 2):
			t.start(["skip"]); t.put(0, 0, 0, 1)
			if wait == 0: t.hold(0, {"attack": true, "stick": q[0]}); t.run(1)
			else: t.hold(0, {"attack": true}); t.run(wait); t.hold(0, {"attack": true, "stick": q[0]}); t.run(1)
			t.hold(0, {"stick": q[0]}); t.run(1); t.same(t.f().move.get("id", ""), q[1] if wait <= late else "jab1", "%s, %d frames after the button" % [q[0], wait])
	t.start(["skip"]); t.put(0, 0, 40, 1); t.hold(0, {"attack": true}); t.run(1); t.hold(0, {"stick": R}); t.run(1); t.same(t.f().move.get("id", ""), "f_air", "in the air too")
	pair(t, 8.0); t.tap(0, {"attack": true}); t.run_until(func() -> bool: return not t.events("hit").is_empty(), 10); t.hold(0, {"stick": Vector2(0.5, 0)}); t.run(2); t.same(t.last("hit").get("id", ""), "jab1", "a jab that has hit stays a jab")
