extends SceneTree
const R := Vector2(1, 0); const L := Vector2(-1, 0); const U := Vector2(0, 1); const D := Vector2(0, -1)
func st(ids: Array, o := {}) -> TestRig: var t := TestRig.new(); var q := {"stage": "open_palm"}; q.merge(o, true); t.start(ids, q); return t
func arts(t: TestRig) -> String: return ", ".join(t.sim.articles.map(func(a: SimArticle) -> String: return "%s o%d %s lag%d hit%s" % [a.kind, a.owner, a.pos.round(), a.hitlag, not a.hit.is_empty()]))
func hits(t: TestRig) -> String: return ", ".join(t.events("hit").map(func(e: Dictionary) -> String: return "f%d %s %d>%d %.1f" % [e.frame, e.id, e.attacker, e.victim, e.damage]))
func _initialize() -> void:
	for shift in range(24, 46, 3):
		var t := st(["qualm", "humph"]); t.put(0, -30, 0, 1); t.put(1, 8, 0, 1); t.tap(0, {"special": true, "stick": D}); t.run(28); var a: SimArticle = t.sim.articles[0]; a.pos.x = 32; a.prev_pos = a.pos; t.tap(0, {"attack": true, "stick": R * 0.5}, 2); t.run(shift - 10); t.tap(1, {"special": true, "stick": R}); t.run(60)
		var m: String = t.f().vars.echo; t.run(400); print("door vs ring shift ", shift, ": ", hits(t), " fx ", t.events("fx").filter(func(e): return e.name in ["humph_return", "qualm_strike"]).map(func(e): return "%d %s" % [e.frame, e.name]), " mind ", m, " after 400 more: ", t.f().vars.echo)
	# recall while hanging
	var t := st(["qualm", "skip"]); t.put(0, -40, 0, 1); t.put(1, 40, 0, -1); t.tap(1, {"special": true}); t.run(20); t.tap(0, {"special": true, "stick": R}); t.run(21); print("boot in lane ", arts(t)); t.tap(1, {"special": true}); t.run(12); print("  recalled: ", arts(t), " ret ", t.sim.articles[0].vars.returning); t.run(60); print("  boot on ", t.f(1).vars.boot)
	# pull of a lying boot, distance
	for gap in [15, 30, 42]:
		t = st(["qualm", "skip"]); t.put(0, -40, 0, 1); t.put(1, 60, 0, -1); t.tap(1, {"special": true}); t.run(100); var b: SimArticle = t.sim.articles[0]; b.pos.x = -40 + gap; b.prev_pos = b.pos; t.sim.stage.extra.clear(); t.hold(0, {"special": true, "stick": R}); t.run(2); t.hold(0, {"stick": L}); t.run(20); t.hold(0, {}); t.run(80); print("pull a lying boot from ", gap, " to ", roundf(b.pos.x + 40), " events ", t.events("fx").filter(func(e): return e.frame > 100).map(func(e): return e.name))
	# lane into ring: ways out, frame gap and what gets away
	for at in [20, 24, 26, 28]:
		var d := FighterData.get_for("qualm"); d.moves.s_special.echo.at = at
		for foe in ["skip", "humph", "high_five"]:
			var res := {}
			for way in ["nothing", "shield", "jump", "roll away", "roll in", "spot dodge", "air dodge"]:
				t = st(["qualm", foe]); t.put(0, -30, 0, 1); t.put(1, -30 + 26, 0, -1); t.f(1).percent = 50; t.tap(0, {"special": true, "stick": D}); t.run(28); var a: SimArticle = t.sim.articles[0]; a.pos.x = 24; a.prev_pos = a.pos; t.tap(0, {"special": true, "stick": R}); var free := -1; var ring := -1
				for k in 90:
					var v := t.f(1); var ok: bool = v.hitstun <= 1 and v.hitlag <= 1 and not t.events("hit").is_empty()
					if ok and free < 0: free = t.sim.frame
					var i := {}
					if not t.events("hit").is_empty():
						match way:
							"shield": i = {"shield": true}
							"jump": i = {"jump": k % 2 == 0, "stick": Vector2(-1, 0)}
							"roll away": i = {"shield": true, "stick": R if k % 2 == 0 and v.is_shielding() else Vector2.ZERO}
							"roll in": i = {"shield": true, "stick": L if k % 2 == 0 and v.is_shielding() else Vector2.ZERO}
							"spot dodge": i = {"shield": true, "stick": D if k % 2 == 0 and v.is_shielding() else Vector2.ZERO}
					t.hold(1, i); t.run()
				for e in t.events("fx"): if e.name == "qualm_strike": ring = e.frame
				var s := "hit" if t.events("hit").any(func(e): return e.id == "echo") else ("parry" if not t.events("parry").is_empty() else ("block" if not t.events("block").is_empty() else "out"))
				res[way] = s; res.free = free; res.ring = ring
			print("lane echo at ", at, " ", foe, " ", res)
	quit()
