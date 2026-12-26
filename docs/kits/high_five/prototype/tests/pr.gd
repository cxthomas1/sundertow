extends SceneTree
const R := Vector2(1, 0); const L := Vector2(-1, 0); const U := Vector2(0, 1); const D := Vector2(0, -1)
func _initialize() -> void:
	# press on somebody coming home: survives? (victim: CPU level 9 plus the helpers; jump already used = 0 or still there = 1)
	for V in ["skip", "humph", "high_five", "qualm"]:
		for jump in [0, 1]:
			var line := []
			for pct in [0, 20, 40, 60, 80, 100]:
				var dead := 0; var hit := 0; var low := 0.0
				for y in [-30.0, -20.0, -10.0, 0.0]:
					var t := TestRig.new(); t.start(["qualm", V], {"stage": "open_palm"}); t.put(0, 40, 0, 1); t.toss(1, Vector2(88, y)); var v := t.f(1); v.jumps_left = jump; v.percent = pct; v.air_dodged = true
					if V == "humph": v.vars.tank = 70.0
					var f := t.f(); var h: Dictionary = f.data.moves.n_special.spawn.duplicate(); h.group = 0; h.id_move = "n_special"; var a := t.sim.spawn_article(f, "press", Vector2(88, y + 20), Vector2(0, -15), h); a.radius = 5.6; a.life = 40; a.vars = {"floor": -30.0, "down": 0}
					var b := RvBrain.new(V, 9, 1, 3)
					for k in 260:
						t.inputs[1] = b.decide(t.sim, 1); t.run()
						if v.dead or v.grounded or v.ledge >= 0: break
					hit += 1 if not t.events("hit").is_empty() else 0; dead += 1 if v.dead or not (v.grounded or v.ledge >= 0) else 0
				line.append("%d%%: %d of %d" % [pct, dead, hit])
			print("press on ", V, " coming home, jumps ", jump, ": dies ", line)
	# KO percent of all named kill moves on each body, centre and edge
	var st := SimStage.load_id("open_palm"); var r := SimRules.get_rules(); Dummy.data()
	for A in ["skip", "humph", "high_five", "qualm"]:
		var d := FighterData.get_for(A)
		for id in ["f_heavy", "u_heavy", "d_heavy", "b_air", "u_air", "f_air", "f_heavy_five", "u_heavy_five", "d_heavy_five", "s_special_five", "s_special", "b_throw"]:
			if not d.moves.has(id): continue
			var m: Dictionary = d.moves[id]; var h: Dictionary = m["throw"] if m.has("throw") else {}
			for q in m.hitboxes: if h.is_empty() or float(q.damage) * (float(q.kbg) / 100.0 + 0.2) > float(h.damage) * (float(h.kbg) / 100.0 + 0.2): h = q
			var o := []
			for V in ["skip", "humph", "high_five", "qualm"]: var vd := FighterData.get_for(V); o.append("%s %d/%d" % [V, SimPredict.ko_percent(st, vd, r, h, 0.0), SimPredict.ko_percent(st, vd, r, h, 70.0)])
			print(A, " ", id, " f", m.first_hit, " ", o)
		if d.moves.has("f_heavy") and d.moves.f_heavy.has("echo"): var e: Dictionary = d.moves.f_heavy.echo.duplicate(); FighterData._clean_hit(e); print("  echo f_heavy ", ["skip", "humph", "high_five", "qualm"].map(func(V): return SimPredict.ko_percent(st, FighterData.get_for(V), r, e, 70.0)))
	quit()
