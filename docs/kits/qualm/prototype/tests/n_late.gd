extends SceneTree
const R := Vector2(1, 0); const D := Vector2(0, -1)
## lane push into the light: how many frames after getting free may the victim wait and still get out
func _initialize() -> void:
	for foe in ["skip", "high_five"]:
		var o := {}
		for way in ["shield", "jump", "roll", "spot dodge"]:
			var latest := -1
			for d in range(0, 15):
				var t := TestRig.new(); t.start(["qualm", foe], {"stage": "open_palm"}); t.put(0, -30, 0, 1); t.put(1, 75, 0, -1); t.tap(0, {"special": true, "stick": D}); t.run(28); var a: SimArticle = t.f().kit.light; a.pos.x = 24; a.prev_pos = a.pos; t.put(0, -30, 0, 1); t.put(1, -4, 0, -1); t.f(1).percent = 50; t.log.clear(); t.tap(0, {"special": true, "stick": R}, 2)
				var free := -1
				for k in 90:
					var v := t.f(1)
					if free < 0 and not t.events("hit").is_empty() and v.hitstun == 0 and v.hitlag == 0 and v.state == "idle": free = t.sim.frame
					var i := {}
					if free >= 0 and t.sim.frame >= free + d:
						match way:
							"shield": i = {"shield": true}
							"jump": i = {"jump": true, "stick": Vector2(-1, 0)}
							"roll": i = {"shield": true, "stick": R if v.is_shielding() else Vector2.ZERO}
							"spot dodge": i = {"shield": true, "stick": D if v.is_shielding() else Vector2.ZERO}
					t.hold(1, i); t.run()
				if not t.events("hit").any(func(e): return e.id == "echo"): latest = d
			o[way] = latest
		print(foe, " latest press after getting free that still gets out: ", o)
	# ultimate: a third player hits her after her protection ended
	for hitter in [false, true]:
		var t := TestRig.new(); t.start(["qualm", "skip", "humph"], {"stage": "open_palm"}); t.put(0, -40, 0, 1); t.put(1, -6, 0, -1); t.put(2, 70, 0, -1); t.f().meter = 100; t.f(1).percent = 60; t.tap(0, {"attack": true, "special": true})
		for k in 260:
			if hitter and t.f().state == "attack" and t.f().move_frame == 160: t.put(2, -54, 0, 1); t.tap(2, {"attack": true, "stick": R * 0.5})
			else: t.run()
		print("ultimate, third player hits her: ", hitter, " ", t.events("hit").map(func(e): return "f%d %s %d>%d" % [e.frame, e.id, e.attacker, e.victim]), " ult_end ", t.events("ult_end").size(), " she ", t.f().state)
	quit()
