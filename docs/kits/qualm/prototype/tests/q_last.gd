extends SceneTree
## Punish check: u_heavy into a shield, frames she stays busy after the victim is free. Heavy shield number for "The Last Word".
func _initialize() -> void:
	Dummy.data()
	for id in ["u_heavy", "f_heavy"]:
		var t := TestRig.new(); t.start(["qualm", "test_c"]); t.put(0, 0, 0, 1); t.put(1, 8 if id == "u_heavy" else 13, 0, -1); t.hold(1, {"shield": true}); t.run(20); t.log.clear(); t.tap(0, {"cstick": Vector2(0, 1) if id == "u_heavy" else Vector2(1, 0)}); t.hold(1, {"shield": true})
		var vf := -1; var me := -1; var types := {}
		for k in 110:
			t.run()
			for e in t.sim.events: types[e.type] = types.get(e.type, 0) + 1
			if types.has("block") and vf < 0 and t.f(1).state == "shield" and t.f(1).hitlag == 0: vf = t.sim.frame
			if types.has("block") and me < 0 and t.f(0).state == "idle": me = t.sim.frame
		print(id, " victim back in shield f", vf, " she is free f", me, " diff ", me - vf, " ", types)
	quit()
