extends SceneTree
const R := Vector2(1, 0); const D := Vector2(0, -1)
## Lane push into the thought. What gets the victim out? 'hold' = early hold; n = first press n frames after getting free
func _initialize() -> void:
	Dummy.data()
	for foe in ["test_c", "skip"]:
		for how in ["none", "shield held", "shield +0", "shield +1", "jump held", "jump +0", "roll away"]:
			var t := TestRig.new(); t.start(["qualm", foe]); t.put(1, 78, 0); t.put(0, -45, 0, 1); t.tap(0, {"special": true, "stick": D}); t.run(30)
			var th: SimArticle = t.sim.articles[0]; th.pos.x = 9; th.prev_pos = th.pos; t.put(0, -45, 0, 1); t.put(1, -19, 0, -1); t.f(1).percent = 40; t.log.clear(); t.tap(0, {"special": true, "stick": R}, 2)
			t.run_until(func() -> bool: return not t.events("hit").is_empty(), 60); t.run(4)
			if how.ends_with("held"): t.hold(1, {("shield" if how[0] == "s" else "jump"): true})
			var free := -1; var s := ""
			for k in 60:
				t.run()
				if free < 0 and t.f(1).hitstun == 0 and t.f(1).hitlag == 0 and t.f(1).state not in ["hurt", "tumble"]: free = t.sim.frame; s += " free f%d %s" % [free, t.f(1).state]
				if free > 0 and how.ends_with("+0") and t.sim.frame == free: t.hold(1, {how.get_slice(" ", 0): true})
				if free > 0 and how.ends_with("+1") and t.sim.frame == free + 1: t.hold(1, {"shield": true})
				if free > 0 and how == "roll away" and t.sim.frame == free: t.hold(1, {"shield": true, "stick": R})
				for e in t.sim.events:
					if e.type in ["hit", "block", "parry", "shield_hit", "perfect_shield", "dodge"] : s += " | %s %s f%d" % [e.type, e.get("id", ""), t.sim.frame]
					if e.type == "fx" and e.name in ["qualm_strike", "qualm_load"]: s += " | %s f%d victim %s x %.0f" % [e.name, t.sim.frame, t.f(1).state, t.f(1).pos.x + 45]
			print(foe, " ", how, ": ", s)
	quit()
