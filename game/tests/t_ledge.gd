extends RefCounted
## Ledge: catching, protection, every option, trump, limits.

const U := Vector2(0, 1); const D := Vector2(0, -1)

func hang(t: TestRig, side := 0, o := {}) -> void:
	t.start(["skip", "skip"], o); t.put(1, 0, 0, 1); t.put(0, -86 if side == 0 else 86, -6, 1 if side == 0 else -1); t.f().vel.y = -1.0; t.run_until(func() -> bool: return t.f().state == "ledge_hang", 20)
	t.same(t.f().state, "ledge_hang", "catches the ledge")

func test_catch_and_protection(t: TestRig) -> void:
	for side in 2:
		hang(t, side); t.same([t.f().ledge, t.f().facing], [side, 1 if side == 0 else -1], "looks at the stage"); t.same(t.f().invuln, 0, "open on the first frame"); t.run(t.rule().ledge_vulnerable - 1); t.same(t.f().invuln, 0, "and until the third"); t.run(1); t.check(t.f().invuln >= 34, "then protected: %d" % t.f().invuln); t.same(t.f().jumps_left, 1, "double jump is back")

func test_options(t: TestRig) -> void:
	for side in 2:
		var s := 1.0 if side == 0 else -1.0
		for c: Array in [["ledge_climb", {"stick": U}, 7.0], ["ledge_climb", {"stick": Vector2(s, 0)}, 7.0], ["ledge_roll", {"shield": true}, 34.0]]:
			hang(t, side); t.run(10); t.tap(0, c[1], 1); t.same(t.f().state, c[0], "starts"); t.check(t.f().invuln > 10, "protected"); t.run(51); t.same([t.f().state, t.f().grounded, t.f().ledge], ["idle", true, -1], c[0] + " ends on the stage"); t.near(absf(t.f().pos.x), 80.0 - c[2], 0.1, "distance"); t.near(t.f().pos.y, 0.0, 0.001, "height")
		hang(t, side); t.run(10); t.tap(0, {"jump": true}); t.run(12); t.same(t.f().state, "jump", "ledge jump"); t.run(14); t.check(t.f().pos.y > 25.0 and absf(t.f().pos.x) < 80.0, "comes in high: %.0f, %.0f" % [t.f().pos.x, t.f().pos.y])
		hang(t, side); t.run(10); t.put(1, (80.0 - 16.0) * -s, 0); t.tap(0, {"attack": true}); t.same(t.f().move.get("id"), "ledge_attack", "ledge attack"); t.run(30); t.check(not t.events("hit").is_empty(), "hits"); t.run(40); t.check(t.f().grounded, "stands on the stage")
		hang(t, side); t.run(10); t.tap(0, {"stick": D}); t.same([t.f().state, t.f().ledge], ["fall", -1], "drops"); t.run(5); t.same(t.f().state, "fall", "does not catch it again at once")

func test_trump(t: TestRig) -> void:
	hang(t); t.run(6); t.put(1, -87, -5, 1); t.f(1).vel.y = -1.0; t.run(3); t.same([t.f(1).state, t.f().state], ["ledge_hang", "ledge_trump"], "the second one takes the ledge"); t.run(4); t.check(t.f().pos.x < -84.0, "the first is pushed off"); t.run(20); t.same(t.f().state, "fall", "and can act")

func test_regrab_limits(t: TestRig) -> void:
	hang(t); var inv := []; var n := 0
	for k in 7:
		if t.f().state != "ledge_hang": break
		n += 1; t.run(t.rule().ledge_vulnerable); inv.append(t.f().invuln); t.run(8); t.tap(0, {"stick": D}); t.run(3); t.f().vel.y = 0.5; t.f().pos = Vector2(-86, -6); t.run(20); t.f().pos = Vector2(-86, -6); t.f().vel.y = -0.5; t.run(6)
	t.same(n, t.rule().ledge_max_grabs, "catches without landing"); t.check(inv[0] > inv[1] and inv[1] > inv[2] and inv[3] == 0, "less protection each time: %s" % [inv])

func test_recovery_moves_catch(t: TestRig) -> void:
	t.start(["skip"]); t.put(0, -100, -50, 1); t.f().jumps_left = 0; t.tap(0, {"special": true, "stick": Vector2(0.5, 0.8)}, 1); t.hold(0, {"stick": Vector2(1, 0)}); t.run(70); t.check(t.f().state == "ledge_hang" or t.f().grounded, "Rocket Heel comes back from 50 u below (%s at %.0f, %.0f)" % [t.f().state, t.f().pos.x, t.f().pos.y])

## Knocked off the stage by a dash attack, a person who jumps and uses up special gets back. Tumble must never lock anybody out.
func test_recovery_from_tumble(t: TestRig) -> String:
	var out := []
	for pct: float in [30.0, 55.0, 75.0]:          # a dash attack from here is a KO at about 80%
		t.start(["skip", "skip"]); t.put(0, -52, 0, -1); t.put(1, -62, 0, 1); t.f(1).percent = pct; t.f(0).set_state("run"); t.hold(0, {"stick": Vector2(-1, 0), "attack": true}); t.run(1); t.hold(0, {}); var far := 0.0; var tumbled := false
		for k in 320:
			var v := t.f(1); var n := {}
			if v.state == "tumble": tumbled = true
			if t.events("hit").size() > 0 and v.hitstun == 0 and not v.grounded and v.ledge < 0:
				n = {"stick": Vector2(1, 0)}
				if v.state == "tumble" and v.jumps_left > 0 and v.pos.y < 0.0 and k % 2 == 0: n["jump"] = true
				elif v.jumps_left == 0 and v.vel.y < 0.0 and v.pos.y < -20.0 and v.move.is_empty() and v.state != "special_fall" and k % 2 == 0: n = {"stick": Vector2(0.4, 0.9), "special": true}
			t.hold(1, n); t.run(1); far = minf(far, v.pos.x)
			if v.dead or (k > 60 and (v.grounded or v.ledge >= 0)): break
		t.check(tumbled, "%.0f%%: the hit tumbles" % pct); t.check(far < -84.0, "%.0f%%: goes off the stage, x %.0f" % [pct, far]); t.check(not t.f(1).dead and (t.f(1).grounded or t.f(1).ledge >= 0), "%.0f%%: gets back, %s at %s" % [pct, t.f(1).state, t.f(1).pos]); out.append("%.0f%% from x %.0f" % [pct, far])
	return ", ".join(out)
