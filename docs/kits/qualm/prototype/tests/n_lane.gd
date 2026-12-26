extends SceneTree
const R := Vector2(1, 0); const L := Vector2(-1, 0); const U := Vector2(0, 1); const D := Vector2(0, -1)
## lane into a waiting thought: ways out, for the value in moves.json (or -- <at>)
func _initialize() -> void:
	var a0 := OS.get_cmdline_user_args(); var ats := [int(FighterData.get_for("qualm").moves.s_special.echo.at)]
	if a0.size() > 0: ats = Array(a0).map(func(s): return int(s))
	for at in ats:
		FighterData.get_for("qualm").moves.s_special.echo.at = at
		for pull in [false, true]:
			for foe in ["skip", "humph", "high_five", "qualm"]:
				for pct in [0, 50, 100]:
					var res := {}
					for way in ["nothing", "shield", "jump", "roll away", "roll in", "spot dodge"]:
						var t := TestRig.new(); t.start(["qualm", foe], {"stage": "open_palm"}); var x0 := -30.0 if not pull else 10.0
						t.put(0, x0, 0, 1); t.put(1, 75, 0, -1); t.tap(0, {"special": true, "stick": D}); t.run(28); var a: SimArticle = t.sim.articles[0]; a.pos.x = x0 + (54.0 if not pull else -14.0); a.prev_pos = a.pos; t.put(0, x0, 0, 1); t.put(1, x0 + 26, 0, -1); t.f(1).percent = pct; t.log.clear()
						t.hold(0, {"special": true, "stick": R}); t.run(2); t.hold(0, {"stick": L if pull else Vector2.ZERO}); t.run(14); t.hold(0, {}); var free := -1; var ring := -1; var me := -1
						for k in 90:
							var v := t.f(1); var ok: bool = v.hitstun <= 1 and v.hitlag <= 1 and not t.events("hit").is_empty()
							if ok and free < 0: free = t.sim.frame
							if me < 0 and k > 10 and t.f().state == "idle": me = t.sim.frame
							var i := {}; var out := R if not pull else L
							if not t.events("hit").is_empty():
								match way:
									"shield": i = {"shield": true}
									"jump": i = {"jump": k % 2 == 0, "stick": -out}
									"roll away": i = {"shield": true, "stick": out if k % 2 == 0 and v.is_shielding() else Vector2.ZERO}
									"roll in": i = {"shield": true, "stick": -out if k % 2 == 0 and v.is_shielding() else Vector2.ZERO}
									"spot dodge": i = {"shield": true, "stick": D if k % 2 == 0 and v.is_shielding() else Vector2.ZERO}
							t.hold(1, i); t.run()
						for e in t.events("fx"): if e.name == "qualm_strike": ring = e.frame
						res[way] = "HIT" if t.events("hit").any(func(e): return e.id == "echo") else ("parry" if not t.events("parry").is_empty() else ("block" if not t.events("block").is_empty() else "out"))
						if way == "nothing": res.free = free; res.ring = ring; res.she = me
					print("at %d %s %s %d%%: " % [at, "pull" if pull else "push", foe, pct], res)
	quit()
