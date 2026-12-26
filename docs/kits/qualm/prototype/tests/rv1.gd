extends SceneTree
const R := Vector2(1, 0); const L := Vector2(-1, 0); const U := Vector2(0, 1); const D := Vector2(0, -1)
func st(ids: Array, o := {}) -> TestRig: var t := TestRig.new(); var q := {"stage": "open_palm"}; q.merge(o, true); t.start(ids, q); return t
func arts(t: TestRig) -> String: return ", ".join(t.sim.articles.map(func(a: SimArticle) -> String: return "%s o%d %s lag%d hit%s" % [a.kind, a.owner, a.pos.round(), a.hitlag, not a.hit.is_empty()]))
func hits(t: TestRig) -> String: return ", ".join(t.events("hit").map(func(e: Dictionary) -> String: return "f%d %s %d>%d %.1f" % [e.frame, e.id, e.attacker, e.victim, e.damage]))
func _initialize() -> void:
	# loads
	for id in ["skip", "humph", "high_five", "qualm"]: var d := FighterData.get_for(id); print(id, " moves ", d.moves.size())
	# 1 Humph door against Humph's jet
	var t := st(["humph", "humph"]); t.put(0, 0, 0, 1); t.put(1, 16, 4, 1); t.tap(0, {"special": true, "stick": R}); t.run(1); t.hold(1, {"special": true, "stick": U}); t.run(4); t.hold(1, {"special": true, "stick": R}); 
	for k in 14: t.run(); if k % 3 == 0: print("  1 door vs jet ", t.sim.frame, " ", arts(t))
	print("1 hits ", hits(t), " fx ", t.events("fx").map(func(e): return e.name))
	# 2 door against a striking ring
	t = st(["qualm", "humph"]); t.put(0, -30, 0, 1); t.put(1, 20, 0, 1); t.tap(0, {"special": true, "stick": D}); t.run(28); var a: SimArticle = t.sim.articles[0]; a.pos.x = 30; a.prev_pos = a.pos; t.tap(0, {"attack": true, "stick": R * 0.5}, 2); t.run(21); t.tap(1, {"special": true, "stick": L}); t.run(1)
	# he must face the ring: at x 17 from the thought at 30 looking left. put him at 5 facing right
	t = st(["qualm", "humph"]); t.put(0, -30, 0, 1); t.put(1, 10, 0, 1); t.tap(0, {"special": true, "stick": D}); t.run(28); a = t.sim.articles[0]; a.pos.x = 34; a.prev_pos = a.pos; t.tap(0, {"attack": true, "stick": R * 0.5}, 2); t.run(20); t.tap(1, {"special": true, "stick": R}); t.run(60)
	print("2 door vs ring: hits ", hits(t), " fx ", t.events("fx").map(func(e): return e.name), " mind ", t.f().vars.echo, " rest ", t.f().vars.rest, " arts ", arts(t)); t.run(300); print("   300 later mind ", t.f().vars.echo)
	# 3 door against press
	t = st(["qualm", "humph"]); t.put(0, -20, 0, 1); t.put(1, 5, 0, -1); t.tap(0, {"special": true}, 6); t.run(9); t.tap(1, {"special": true, "stick": L}); 
	t.run(50); print("3 door vs press: hits ", hits(t), " fx ", t.events("fx").map(func(e): return "%s@%s" % [e.name, e.at.round()]))
	# 4 lane against jet, drop, beam, ring
	t = st(["qualm", "humph"]); t.put(0, -40, 0, 1); t.put(1, -5, 0, 1); t.tap(0, {"special": true, "stick": R}); t.run(10); t.hold(1, {"special": true, "stick": U}); t.run(5); t.hold(1, {"special": true, "stick": R}); t.run(8); print("4a lane vs jet ", arts(t), " fx ", t.events("fx").map(func(e): return e.name)); t.run(20); print("   ", arts(t), " he ", t.f(1).pos.round())
	t = st(["qualm", "humph"]); t.put(0, -40, 0, 1); t.put(1, 30, 0, -1); t.hold(1, {"special": true}); t.run(30); t.hold(1, {}); t.run(4); t.tap(0, {"special": true, "stick": R}); t.run(110); print("4b lane vs big drop: hits ", hits(t), " fx ", t.events("fx").map(func(e): return "%d %s@%s" % [e.frame, e.name, e.at.round()]))
	t = st(["qualm", "qualm"]); t.put(0, -40, 0, 1); t.put(1, 30, 0, -1); t.tap(1, {"special": true, "stick": D}); t.run(28); a = t.sim.articles[0]; a.pos.x = -20; a.prev_pos = a.pos; t.tap(1, {"attack": true, "stick": L * 0.5}, 2); t.run(17); t.tap(0, {"special": true, "stick": R}); t.run(20); print("4c lane vs loaded/strike ring: ", arts(t), " mind ", t.f(1).vars.echo, " fx ", t.events("fx").map(func(e): return "%d %s" % [e.frame, e.name])); 
	for shift in range(14, 24):
		t = st(["qualm", "qualm"]); t.put(0, -40, 0, 1); t.put(1, 30, 0, -1); t.tap(1, {"special": true, "stick": D}); t.run(28); a = t.sim.articles[0]; a.pos.x = -20; a.prev_pos = a.pos; t.tap(1, {"attack": true, "stick": L * 0.5}, 2); t.run(shift); t.tap(0, {"special": true, "stick": R}); t.run(26); var q := t.events("fx").filter(func(e): return e.name in ["qualm_strike", "qualm_held", "qualm_break"]); print("   shift ", shift, " ", q.map(func(e): return "%d %s" % [e.frame, e.name]), " ", arts(t), " ", t.f(1).vars.echo)
	# 5 High Five ultimate on last bolt
	for stocks in [3, 1]:
		t = st(["high_five", "skip"], {"stocks": stocks}); t.put(0, -20, 0, 1); t.put(1, 20, 0, -1); t.f().meter = 100; t.f(1).percent = 90; t.tap(0, {"attack": true, "special": true}); t.run(220); print("5 stocks ", stocks, " hits ", hits(t), " boom ", t.events("fx").filter(func(e): return e.name == "five_boom").map(func(e): return e.frame), " launch ", t.events("launch").map(func(e): return e.frame), " ko ", t.events("ko").map(func(e): return e.frame), " final ", t.events("final_hit").size())
	# 6 Qualm ultimate last bolt
	for stocks in [3, 1]:
		t = st(["qualm", "skip"], {"stocks": stocks}); t.put(0, -20, 0, 1); t.put(1, 14, 0, -1); t.f().meter = 100; t.f(1).percent = 120; t.tap(0, {"attack": true, "special": true}); t.run(290); print("6 stocks ", stocks, " hits ", hits(t), " launch ", t.events("launch").map(func(e): return e.frame), " ko ", t.events("ko").map(func(e): return e.frame), " final ", t.events("final_hit").map(func(e): return e.frame))
	# 7 Qualm lane and the boot in flight; pull the lying boot
	t = st(["qualm", "skip"]); t.put(0, -40, 0, 1); t.put(1, 40, 0, -1); t.tap(1, {"special": true}); t.run(6); t.tap(0, {"special": true, "stick": R}); t.run(22); print("7 boot in lane ", arts(t)); t.run(70); print("  later ", arts(t), " hits ", hits(t))
	t = st(["qualm", "skip"]); t.put(0, -40, 0, 1); t.put(1, 40, 0, -1); t.tap(1, {"special": true}); t.run(6); t.tap(0, {"special": true, "stick": R}); t.run(22); t.tap(1, {"special": true}); t.run(30); print("  recalled while hanging: ", arts(t), " boot ", t.f(1).vars.boot); t.run(40); print("  boot ", t.f(1).vars.boot, " ", arts(t))
	quit()
