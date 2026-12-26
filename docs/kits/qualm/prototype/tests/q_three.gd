extends SceneTree
const R := Vector2(1, 0); const L := Vector2(-1, 0); const U := Vector2(0, 1); const D := Vector2(0, -1)
## first: [inputs, gap, height], tx, then: list of finishers [name, [[input, frames] ...]]
func go(foe: String, first: Array, tx: float, p: float, fin: Array, wait: int, walk: float) -> Array:
	var t := TestRig.new(); t.start(["qualm", foe], {"stage": "open_palm"}); t.put(1, 78, 0); t.put(0, -45, 0, 1); t.tap(0, {"special": true, "stick": D}); t.run(30); var th: SimArticle = t.sim.articles[0]; th.pos.x = -45 + tx; th.prev_pos = th.pos
	t.put(0, -45, 0, 1); if first[2] > 0: t.toss(0, Vector2(-45, first[2])); t.f().facing = 1
	t.put(1, -45 + first[1], 0, -1); t.f(1).percent = p; t.log.clear(); t.tap(0, first[0], 2)
	if t.run_until(func() -> bool: return t.events("hit").any(func(e: Dictionary) -> bool: return e.id == "echo") and t.f().state in ["idle", "walk", "land", "fall"], 90) < 0: return []
	t.hold(0, {"stick": R * walk}); t.run(wait); t.hold(0, {})
	for q in fin: t.hold(0, q[0]); t.run(q[1])
	t.hold(0, {}); var stun := 0; var n := t.events("hit").size()
	for k in 40:
		stun = t.f(1).hitstun; t.run()
		if t.events("hit").size() > n: var d := 0.0; for e in t.events("hit"): d += e.damage
		if t.events("hit").size() > n: return [stun, snappedf(t.f(1).percent - p, 0.1), t.events("hit").map(func(e: Dictionary) -> String: return e.id)] + (["KO"] if ko(t) else [])
	return []
func ko(t: TestRig) -> bool: t.run(120); return not t.events("ko").is_empty()
func _initialize() -> void:
	Dummy.data(); var F := {"f_tilt": [[{"attack": true, "stick": R * 0.5}, 2]], "u_tilt": [[{"attack": true, "stick": U * 0.5}, 2]], "jump f_air": [[{"jump": true}, 4], [{"attack": true, "stick": R * 0.6}, 2]], "jump u_air": [[{"jump": true}, 4], [{"attack": true, "stick": U * 0.6}, 2]], "jump b_air": [[{"jump": true}, 4], [{"attack": true, "stick": L * 0.6}, 2]], "jump n_air": [[{"jump": true}, 4], [{"attack": true}, 2]], "u_heavy": [[{"cstick": U}, 2]], "f_heavy": [[{"cstick": R}, 2]], "grab": [[{"grab": true}, 2]]}
	var first := {"f_tilt ahead": [[{"attack": true, "stick": R * 0.5}, 12, 0], 54.0], "n_air ahead": [[{"attack": true}, 8, 9], 54.0], "d_heavy ahead": [[{"cstick": D}, 9, 0], 54.0], "u_tilt here": [[{"attack": true, "stick": U * 0.5}, 7, 0], 0.0], "d_tilt here": [[{"attack": true, "stick": D * 0.5}, 11, 0], 0.0], "u_heavy here": [[{"cstick": U}, 3, 0], 0.0], "lane ahead": [[{"special": true, "stick": R}, 26, 0], 54.0]}
	for a: String in first:
		for foe in ["test_c", "skip"]:
			for p in [0, 20, 40, 60, 80, 95]:
				var best := {}
				for n: String in F:
					for w in [0, 4, 8, 12, 16]:
						for s in [0.0, 0.5]:
							var r := go(foe, first[a][0], first[a][1], p, F[n], w, s)
							if not r.is_empty() and r[0] > 0 and (not best.has(n) or r[1] > best[n][1]): best[n] = r
				if not best.is_empty(): print(a, " ", foe, " ", p, "%: ", ", ".join(best.keys().map(func(n: String) -> String: return "%s %.0f%%%s" % [n, best[n][1], " KO" if best[n].size() > 3 else ""])))
	quit()
