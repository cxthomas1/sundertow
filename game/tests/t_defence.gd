extends RefCounted
## Shield, parry, dodges.

const R := Vector2(1, 0); const L := Vector2(-1, 0); const D := Vector2(0, -1)

func pair(t: TestRig, gap := 11.0) -> void: Dummy.data(); t.start(["skip", "skip"]); t.put(0, 0, 0, 1); t.put(1, gap, 0, -1)

func test_shield_blocks(t: TestRig) -> void:
	pair(t); t.hold(1, {"shield": true}); t.run(10); var r := t.rule(); t.near(t.f(1).shield, r.shield_max - r.shield_drain * 10, 0.001, "drains while held"); t.tap(0, {"attack": true, "stick": Vector2(0.5, 0)}); var before := t.f(1).shield
	t.run_until(func() -> bool: return not t.events("block").is_empty(), 20); var b := t.last("block"); t.same(b.get("victim"), 1, "blocked"); t.near(t.f(1).percent, 0.0, 0.001, "no damage"); t.near(before - t.f(1).shield, b.damage * r.shield_damage_mult + r.shield_drain * 5, 0.25, "shield damage")
	var lag := t.f(1).hitlag; t.same(lag, CombatMath.hitlag(b.damage, 1.0, 1.0, r.shield_hitlag), "a shorter freeze"); var stun := CombatMath.shieldstun(b.damage); var adv := -99; var free := -1; var atk := -1
	t.hold(1, {"shield": true})
	for k in 60:
		t.run(1)
		if free < 0 and t.f(1).state == "shield": free = k + 1
		if atk < 0 and t.f().state == "idle": atk = k + 1
	adv = free - atk; t.same(-adv, -(stun - (int(t.f().data.moves.f_tilt.cancel_frame) - 1 - 6)), "advantage on shield %d" % (atk - free)); t.check(t.f(1).pos.x > 11.1, "pushed back")

func test_parry(t: TestRig) -> void:
	for c: Array in [[1, true], [SimRules.get_rules().parry_window, true], [SimRules.get_rules().parry_window + 1, false]]:           # the hit lands on this frame of the shield
		pair(t); t.tap(0, {"cstick": R}); t.run(int(t.f().data.moves.f_heavy.first_hit) - 1 - c[0]); t.hold(1, {"shield": true}); t.run(c[0])
		t.same(not t.events("parry").is_empty(), c[1], "hit on shield frame %d" % c[0])
		if c[1]: t.near(t.f(1).shield, t.rule().shield_max, 1.1, "no shield damage"); t.check(t.f().hitlag > 20, "attacker freezes long: %d" % t.f().hitlag); t.hold(1, {}); t.run(6); t.same(t.f(1).state, "idle", "defender is free at once")
	pair(t); t.tap(1, {"shield": true}, 1); t.run(17); t.tap(0, {"attack": true, "stick": Vector2(0.5, 0)}); t.run(2); t.hold(1, {"shield": true}); t.run(5); t.check(t.events("parry").is_empty() and not t.events("block").is_empty(), "no parry by mashing shield")

func test_shield_break(t: TestRig) -> void:
	pair(t); t.f(1).shield = 9.0; t.hold(1, {"shield": true}); t.run(6); t.tap(0, {"cstick": R}); t.run(30); t.same(t.events("shield_break").size(), 1, "breaks"); t.hold(1, {}); t.run(60); t.same(t.f(1).state, "shield_break", "dizzy")
	var n := 60 + t.run_until(func() -> bool: return t.f(1).state != "shield_break", 400); t.near(n, t.rule().shield_break_stun, 30, "for five seconds at 0%"); t.near(t.f(1).shield, t.rule().shield_after_break, 0.2, "half a shield is back")
	pair(t); t.hold(1, {"shield": true}); t.run(340); t.same(t.events("shield_break").size(), 1, "holding it for ever breaks it too")

func test_out_of_shield(t: TestRig) -> void:
	for c: Array in [[{"shield": true, "jump": true}, "jumpsquat", ""], [{"shield": true, "special": true, "stick": Vector2(0, 1)}, "attack", "u_special"], [{"shield": true, "cstick": Vector2(0, 1)}, "attack", "u_heavy"], [{"shield": true, "attack": true}, "attack", "grab"], [{"shield": true, "stick": D}, "spot_dodge", ""], [{"shield": true, "stick": R}, "roll_b", ""], [{"shield": true, "stick": L}, "roll_f", ""]]:
		pair(t); t.hold(1, {"shield": true}); t.run(12); t.hold(1, c[0]); t.run(1); t.same([t.f(1).state, t.f(1).move.get("id", "")], [c[1], c[2]], "out of shield")
	pair(t); t.hold(1, {"shield": true}); t.run(12); t.hold(1, {"shield": true, "attack": true}); t.run(1); var n := 1 + t.run_until(func() -> bool: return t.f(1).state == "grab_hold", 40); t.same(n, int(t.f(1).data.moves.grab.grab.frames[0]) + t.rule().shield_grab_delay, "grab from shield is slower"); t.same(t.f().state, "held", "and catches")
	pair(t); t.tap(1, {"shield": true}); t.run(t.rule().shield_min_hold - 1); t.same(t.f(1).state, "shield", "stays up for a moment"); t.run(1); t.same(t.f(1).state, "shield_drop", "then drops"); t.run(t.rule().shield_drop); t.same(t.f(1).state, "idle", "and is gone")

func test_dodges(t: TestRig) -> void:
	pair(t, 40.0); t.hold(1, {"shield": true}); t.run(5); t.hold(1, {"shield": true, "stick": D}); t.run(1); t.hold(1, {}); var inv := [1]
	for k in range(2, 30): t.run(1); if t.f(1).invuln > 0: inv.append(k)
	t.same([inv[1], inv[-1]], [3, 16], "spot dodge protects on 3 to 16"); t.same(t.f(1).state, "idle", "and ends")
	pair(t, 40.0); t.f().facing = 1; t.put(0, -30, 0, 1); t.hold(0, {"shield": true}); t.run(5); t.hold(0, {"shield": true, "stick": R}); t.run(1); t.hold(0, {}); t.run(31); t.near(t.f().pos.x, 2.0, 0.6, "roll distance"); t.same(t.f().facing, -1, "a forward roll ends facing back")
	t.start(["skip"]); t.put(0, 0, 60, 1); t.tap(0, {"shield": true, "stick": R}); t.same(t.f().state, "air_dodge", "air dodge"); var x := t.f().pos.x; t.run(22); t.near(t.f().pos.x - x, 23.0, 3.0, "directional distance"); t.tap(0, {"shield": true}); t.check(t.events("dodge").size() == 1, "one per airtime")
	t.start(["skip"]); t.put(0, 0, 0, 1); var len := []
	for k in 4:
		t.hold(0, {"shield": true}); t.run(4); t.hold(0, {"shield": true, "stick": D}); t.run(1); len.append(t.f().state_len); t.hold(0, {}); t.run(t.f().state_len + 1)
	t.check(len[0] == 24 and len[3] > 24, "dodging all the time gets slower: %s" % [len])
