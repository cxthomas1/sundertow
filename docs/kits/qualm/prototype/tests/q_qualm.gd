extends SceneTree
const R := Vector2(1, 0); const L := Vector2(-1, 0); const U := Vector2(0, 1); const D := Vector2(0, -1)
func pair(gap := 30.0, stage := "test_flat", foe := "skip") -> TestRig: var t := TestRig.new(); t.start(["qualm", foe], {"stage": stage}); t.put(0, 0, 0, 1); t.put(1, gap, 0, -1); return t
func _initialize() -> void:
	# 1. repo files through FighterData.make
	var base := "/home/user/sundertow/docs/kits/qualm/"; var fj: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(base + "fighter.json")); var mj: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(base + "moves.json"))
	var d := FighterData.make("qualm", fj, mj); print("loads: ", d.moves.size(), " moves, first hits ", d.moves.keys().map(func(k: String) -> String: return "%s:%d" % [k, d.moves[k].first_hit]))
	var skip := FighterData.get_for("skip"); var miss := ("jab1 jab2 jab3 dash_attack f_tilt u_tilt d_tilt f_heavy u_heavy d_heavy n_air f_air b_air u_air d_air grab dash_grab pummel f_throw b_throw u_throw d_throw getup_attack ledge_attack n_special s_special u_special d_special ultimate").split(" "); print("missing slots: ", Array(miss).filter(func(s: String) -> bool: return not d.moves.has(s)))
	print("fighter keys not in mine: ", skip.raw.keys().filter(func(k: String) -> bool: return not fj.has(k)))
	# 2. jump and hover
	var t := pair(); t.hold(0, {"jump": true}); var top := 0.0; var n := 0; var x0 := 0.0
	for k in 140:
		t.run(); top = maxf(top, t.f().pos.y); n += 1 if t.f().vars.hovering else 0
		if t.f().grounded and k > 10: print("full jump ", top, " hover frames ", n, " lands at frame ", k, " state ", t.f().state); break
	t = pair(); t.hold(0, {"jump": true}); t.run(4); t.hold(0, {}); for k in 100:
		t.run()
		if t.f().grounded and k > 5: print("full jump without hover: airtime ", k); break
	t = pair(80); t.put(0, -70, 0, 1); t.hold(0, {"jump": true, "stick": R}); var seen := false
	for k in 160:
		t.run()
		if t.f().vars.hovering and not seen: seen = true; x0 = t.f().pos.x
		if seen and not t.f().vars.hovering: print("hover distance ", t.f().pos.x - x0); break
	# 3. up special
	t = pair(); t.tap(0, {"special": true, "stick": U}); top = 0.0
	for k in 60: t.run(); top = maxf(top, t.f().pos.y)
	print("rise ", top, " then ", t.f().state)
	for far in [40, 60, 80, 100, 120, 140]:
		for low in [0, -40, -80, -110]:
			var ok := recover(far, low); if not ok: print("cannot come back from %d out, %d high" % [far, low]); break
	# 4. thought and echo
	for q in [[0, 34, "tilt"], [40, 34, "tilt"], [80, 40, "tilt"], [60, 40, "heavy"]]:
		t = pair(12.0); t.put(0, q[1], 0, -1); t.f().facing = -1; t.tap(0, {"special": true, "stick": D}); t.run(30); var th: SimArticle = t.sim.articles[0]; t.put(1, 12, 0, 1); t.put(0, 24, 0, -1); th.pos.x = 24 - q[1]; t.f(1).percent = q[0]; t.log.clear()
		if q[2] == "tilt": t.tap(0, {"attack": true, "stick": Vector2(-0.5, 0)})
		else: t.hold(0, {"cstick": L}); t.run(2); t.hold(0, {})
		var free := -1
		for k in 90:
			t.run()
			if free < 0 and not t.events("hit").is_empty() and t.f(1).hitstun == 0 and t.f(1).hitlag == 0: free = t.sim.frame
		var h := t.events("hit"); var st := t.log.filter(func(e: Dictionary) -> bool: return e.type == "fx" and e.name == "qualm_strike"); print("echo of %s at %d%%, thought %d behind: hits " % [q[2], q[0], q[1]], h.map(func(e: Dictionary) -> String: return "%s@%d %.1f kb%.0f a%.0f" % [e.id, e.frame, e.damage, e.kb, e.angle]), " strike@", st.map(func(e: Dictionary) -> int: return e.frame), " victim free@", free, " mind ", t.f().vars.echo)
	# 5. breaking it
	t = pair(60.0); t.tap(0, {"special": true, "stick": D}); t.run(30); t.put(0, -40, 0, 1); t.put(1, 12, 0, -1); t.tap(1, {"attack": true}); t.run(6); print("one jab breaks it: ", t.sim.articles.is_empty(), "  cracks ", t.log.filter(func(e: Dictionary) -> bool: return e.type == "fx" and e.name == "qualm_crack").size()); t.run(20); t.put(1, 11, 0, -1); t.tap(1, {"attack": true, "stick": L * 0.5}); t.run(12); print("a tilt breaks it: ", t.sim.articles.is_empty(), " rest ", t.f().vars.rest)
	t = pair(60.0); t.tap(0, {"special": true, "stick": D}); t.run(30); t.put(0, -40, 0, 1); t.put(1, 30, 0, -1); t.tap(1, {"special": true}); t.run(20); print("a shot breaks it: ", t.sim.articles.filter(func(a: SimArticle) -> bool: return a.kind == "echo").is_empty(), " rest ", t.f().vars.rest)
	t = pair(60.0); t.tap(0, {"special": true, "stick": D}); t.run(30); t.put(0, -40, 0, 1); t.put(1, -30, 0, -1); t.tap(1, {"attack": true}); t.run(6); print("a jab on her leaves it: ", t.sim.articles.size() == 1); t.run(20); t.put(0, -40, 0, 1); t.put(1, -28, 0, -1); t.f().percent = 40; t.tap(1, {"cstick": L}); t.run(20); print("a tumble hit on her loses it: ", t.sim.articles.is_empty(), " rest ", t.f().vars.rest)
	t = pair(60.0); t.tap(0, {"special": true, "stick": D}); t.run(30); t.put(0, 6, 0, -1); t.tap(0, {"attack": true}); t.run(12); print("own jab leaves it: ", t.sim.articles.size() == 1); t.run(20); t.tap(0, {"special": true, "stick": D}); t.run(10); print("never mind: ", t.sim.articles.is_empty(), " ", t.f().vars.echo)
	# 6. press
	for hold in [1, 12, 40]:
		for gap in [16.0, 30.0, 64.0]:
			t = pair(gap); t.tap(0, {"special": true}, hold); t.run(70); var h := t.events("hit"); if not h.is_empty(): print("press held %d hits at %d u on frame %d, kb %.0f angle %.0f" % [hold, gap, h[0].frame, h[0].kb, h[0].angle])
	t = pair(16.0); t.toss(1, Vector2(16, 30)); t.f(1).vel = Vector2(0, 1.4); t.f(1).percent = 80; t.tap(0, {"special": true}); t.run(50); print("press on somebody in the air: ", t.events("hit").map(func(e: Dictionary) -> String: return "kb %.0f a %.0f" % [e.kb, e.angle]))
	# 7. lane
	for pull in [false, true]:
		t = pair(34.0); t.hold(0, {"special": true, "stick": R}); t.run(2); t.hold(0, {"stick": L if pull else Vector2.ZERO}); t.run(20); t.hold(0, {}); var f0 := -1; var f1 := -1
		for k in 60:
			t.run()
			if f0 < 0 and t.f().state == "idle": f0 = k
			if f1 < 0 and not t.events("hit").is_empty() and t.f(1).state == "idle": f1 = k
		print("lane pull=%s: victim 34 -> %.1f, attacker free %d, victim free %d" % [pull, t.f(1).pos.x, f0, f1], " ", t.events("hit").map(func(e: Dictionary) -> String: return "kb %.0f" % e.kb))
	t = pair(66.0); t.tap(1, {"special": true}); t.run(4); t.tap(0, {"special": true, "stick": R}); t.run(16); var log := []
	for k in 80:
		t.run(); if k % 10 == 0 and not t.sim.articles.is_empty(): log.append("%.0f/%d" % [t.sim.articles[0].pos.x, t.sim.articles[0].hitlag])
	print("boot in the lane (x/still): ", log, " hits ", t.events("hit").size())
	# 8. ultimate
	for p in [0, 40, 60, 80, 100]:
		t = pair(34.0, "open_palm"); t.f().meter = 100; t.f(1).percent = p; t.tap(0, {"attack": true, "special": true}); t.run(300); print("ultimate at %d: " % p, t.events("hit").map(func(e: Dictionary) -> String: return "%.0f kb%.0f lag%d" % [e.damage, e.kb, e.hitlag]), " KO " if not t.events("ko").is_empty() else " lives", " state ", t.f().state)
	# 9. KO percents in the real simulation, weight 80 and heavier: echo of f_heavy, own f_heavy, Go Big
	for w in [["f_heavy", 0], ["echo", 0], ["big", 0]]: print(w[0], " KOs Skip from the middle at ", ko(w[0], 0.0), ", 10 u inside the ledge at ", ko(w[0], 70.0))
	# 10. same inputs, same state
	var a := walk(7); var b := walk(7); print("same hash twice: ", a == b)
	quit()

func recover(far: float, low: float) -> bool:
	var t := pair(-60.0); t.toss(0, Vector2(80 + far, low)); t.f().facing = -1; t.f().jumps_left = 1; var up := false
	for k in 260:
		var f := t.f(); var o := {"stick": L}
		if f.jumps_left > 0: o.jump = true
		elif f.vars.hover > 0 and not up and f.pos.x > 80 + 24: o.jump = true
		elif f.vel.y <= 0.0 and not up and (f.pos.y < -20 or f.pos.x < 80 + 34): o.special = true; o.stick = Vector2(-0.4, 0.9); up = true
		t.hold(0, o); t.run()
		if f.ledge >= 0 or (f.grounded and f.pos.y > -1): return true
		if f.dead: return false
	return false
func ko(kind: String, x: float) -> int:
	for p in range(20, 220, 4):
		var t := pair(12.0); t.put(1, x, 0, -1); t.put(0, x - 13.0, 0, 1); t.f(1).percent = p
		if kind == "f_heavy": t.tap(0, {"cstick": R}, 2)
		elif kind == "big": t.hold(0, {"cstick": R}); t.put(0, x - 20.0, 0, 1); t.run(100); t.hold(0, {})
		else:
			t.put(0, x - 15.0, 0, 1); t.put(1, -70, 0); t.tap(0, {"special": true, "stick": D}); t.run(30); t.put(0, x + 34.0, 0 if x < 40 else 60, 1); t.tap(0, {"cstick": R} , 2); t.run(20); t.put(1, x, 0, -1)
		t.run(150)
		if not t.events("ko").is_empty() and t.events("ko")[0].victim == 1: return p
	return -1
func walk(s: int) -> int:
	var t := TestRig.new(); t.start(["qualm", "skip", "qualm", "skip"], {"seed": s, "stage": "open_palm"}); var g := RandomNumberGenerator.new(); g.seed = s; var h := 0
	for k in 2500:
		for i in 4:
			if g.randf() < 0.12:
				t.hold(i, {"stick": Vector2(g.randf_range(-1, 1), g.randf_range(-1, 1)), "attack": g.randf() < 0.3, "special": g.randf() < 0.3, "jump": g.randf() < 0.25, "shield": g.randf() < 0.1, "grab": g.randf() < 0.05, "cstick": Vector2(g.randf_range(-1, 1), g.randf_range(-1, 1)) if g.randf() < 0.15 else Vector2.ZERO})
		t.run(); h = hash([h, t.sim.state_hash()])
	print("4 players, random buttons: %d hits, moves of Qualm seen %d, echoes %d, KOs %d" % [t.events("hit").size(), t.events("move").filter(func(e: Dictionary) -> bool: return e.fighter % 2 == 0).size(), t.events("hit").filter(func(e: Dictionary) -> bool: return e.id == "echo").size(), t.events("ko").size()]); return h
