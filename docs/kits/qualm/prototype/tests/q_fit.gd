extends SceneTree
const R := Vector2(1, 0); const U := Vector2(0, 1); const D := Vector2(0, -1)
## Thought at full send distance. Every forward move of hers, victim without input: does the echo catch them?
var A := {"f_tilt": [{"attack": true, "stick": R * 0.5}, 12, 0], "d_tilt": [{"attack": true, "stick": D * 0.5}, 11, 0], "dash_attack": [{"attack": true}, 24, 0], "f_heavy": [{"cstick": R}, 13, 0], "d_heavy": [{"cstick": D}, 9, 0], "s_special": [{"special": true, "stick": R}, 26, 0], "n_air": [{"attack": true}, 8, 9], "f_air": [{"attack": true, "stick": R * 0.6}, 12, 14], "u_tilt": [{"attack": true, "stick": U * 0.5}, 7, 0], "u_heavy": [{"cstick": U}, 3, 0], "u_air": [{"attack": true, "stick": U * 0.6}, 4, 6], "u_special": [{"special": true, "stick": U}, 3, 0]}
func _initialize() -> void:
	Dummy.data()
	for foe in ["test_c", "skip"]:
		for tx in [0.0, 54.0]:
			print("== ", foe, " thought at ", tx)
			for id: String in A:
				var row := []
				for p in [0, 15, 30, 45, 60, 80]:
					var t := TestRig.new(); t.start(["qualm", foe]); t.put(1, 78, 0); t.put(0, -40, 0, 1); t.tap(0, {"special": true, "stick": D}); t.run(30)
					if t.sim.articles.is_empty(): print("no thought"); quit(); return
					var th: SimArticle = t.sim.articles[0]; th.pos.x = -40 + tx; th.prev_pos = th.pos; t.put(0, -40, 0, 1); t.put(1, -40 + A[id][1], 0, -1); t.f(1).percent = p; t.log.clear()
					if A[id][2] > 0: t.toss(0, Vector2(-40, A[id][2])); t.f().facing = 1; t.put(1, -40 + A[id][1], A[id][2] - 4 if id == "u_air" else 0.0, -1)
					if id == "dash_attack": t.f().set_state("run"); t.f().vel.x = 1.6; t.tap(0, A[id][0], 1)
					else: t.tap(0, A[id][0], 2)
					t.run(100); var h := t.events("hit"); var own := h.filter(func(e: Dictionary) -> bool: return e.id == id); var ec := h.filter(func(e: Dictionary) -> bool: return e.id == "echo")
					row.append("%d:%s" % [p, "miss" if own.is_empty() else ("ECHO" if not ec.is_empty() else "-")])
				print("  %-12s" % id, "  ".join(row))
	quit()
