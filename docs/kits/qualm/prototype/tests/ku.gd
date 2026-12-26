extends SceneTree
func ko(V: String, h0: Dictionary, x: float, y: float) -> int:
	for pct in range(0, 200, 5):
		var t := TestRig.new(); t.start(["skip", V], {"stage": "open_palm"}); t.put(0, 10, 0, 1); var v := t.f(1)
		if y > 0.0: t.toss(1, Vector2(x, y))
		else: t.put(1, x)
		v.percent = pct; var h: Dictionary = h0.duplicate(); FighterData._clean_hit(h); var hit := SimHits.make_hit(h, "x"); hit.dir = 1.0; hit.at = v.center(); SimHits.strike(t.sim, t.f(), v, hit); t.f().hitlag = 0
		for k in 90:
			t.run()
			if v.dead: return pct
			if v.hitlag <= 0 and v.hitstun <= 0: break
	return 999
func _initialize() -> void:
	for y in [0.0, 40.0, 70.0, 90.0, 110.0]:
		print("humph u_air at height ", y, ": skip ", ko("skip", FighterData.get_for("humph").moves.u_air.hitboxes[0], 0, y), " high_five ", ko("high_five", FighterData.get_for("humph").moves.u_air.hitboxes[0], 0, y), "   skip's own u_air: ", ko("skip", FighterData.get_for("skip").moves.u_air.hitboxes[0], 0, y))
	for A in ["skip", "humph", "high_five", "qualm"]:
		var m: Dictionary = FighterData.get_for(A).moves.ultimate; var h: Dictionary = m.get("stomp", m.get("cut")); var pre: float = 0.0 if A in ["skip", "high_five"] else (20.0 if A == "humph" else 12.6)
		print("ultimate ", A, " total ", h.damage + pre, " KO before the first hit: ", ["skip", "humph", "high_five", "qualm"].map(func(V): return "%s %d/%d" % [V, ko(V, h, 0, 0) - int(pre), ko(V, h, 65, 0) - int(pre)]))
	quit()
