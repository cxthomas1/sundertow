extends SceneTree
func _initialize() -> void:
	Dummy.data()
	var kinds := {"press bkb22 kbg55": {"damage": 10.5, "angle": 278, "bkb": 22, "kbg": 55}}
	for name in kinds:
		var line := []
		for pct in [0, 20, 40, 60, 80, 100]:
			var dead := 0; var n := 0
			for V in ["skip", "humph", "high_five", "qualm"]:
				for y in [-30.0, -20.0, -10.0, 0.0]:
					for jump in [0, 1]:
						var t := TestRig.new(); t.start(["qualm", V], {"stage": "open_palm"}); t.put(0, 10, 0, 1); t.toss(1, Vector2(88, y)); var v := t.f(1); v.jumps_left = jump; v.percent = pct; v.air_dodged = true
						if V == "humph": v.vars.tank = 70.0
						var h: Dictionary = kinds[name].duplicate(); FighterData._clean_hit(h); var hit := SimHits.make_hit(h, "x"); hit.dir = 1.0; hit.at = v.center(); SimHits.strike(t.sim, t.f(), v, hit); t.f().hitlag = 0
						var b := RvBrain.new(V, 9, 1, 3); n += 1
						for k in 300:
							t.inputs[1] = b.decide(t.sim, 1); t.run()
							if v.dead or v.grounded or v.ledge >= 0: break
						dead += 1 if v.dead or not (v.grounded or v.ledge >= 0) else 0
			line.append("%d%%: %d%%" % [pct, 100 * dead / n])
		# on the floor
		var g := []
		for pct in [0, 40, 80, 120]:
			var t := TestRig.new(); t.start(["qualm", "test_c"]); t.put(0, -30, 0, 1); var v := t.put(1, 0, 0, -1); v.percent = pct; var h: Dictionary = kinds[name].duplicate(); FighterData._clean_hit(h); var hit := SimHits.make_hit(h, "x"); hit.dir = 1.0; hit.at = v.center(); SimHits.strike(t.sim, t.f(), v, hit); var top := 0.0; var fr := 0
			for k in 100:
				t.run(); top = maxf(top, v.pos.y)
				if v.hitstun <= 0 and v.hitlag <= 0: fr = k; break
			g.append("%d%% up %.0f free after %d" % [pct, top, fr])
		print(name, " off stage dies: ", line, "   on the floor: ", g)
	quit()
