extends SceneTree
const R := Vector2(1, 0); const L := Vector2(-1, 0); const U := Vector2(0, 1); const D := Vector2(0, -1)
## throw -> jump (-> hover) -> air attack. The victim tries to get out in 7 ways as soon as he may act. best = attack connects before he can act (true); else how many of the ways out fail.
func go(foe: String, thr: Vector2, pct: float, atk: Dictionary, wait: int, jh: int, dj: bool, push: float) -> int:
	var t := TestRig.new(); t.start(["qualm", foe], {"stage": "open_palm"}); t.put(0, 0, 0, 1); t.put(1, 10, 0, -1); t.f(1).percent = pct; t.tap(0, {"grab": true}); t.run_until(func() -> bool: return t.f().state == "grab_hold", 40)
	t.tap(0, {"stick": thr}, 3)
	if t.run_until(func() -> bool: return t.f().state == "idle" and t.f(1).state != "held" and t.f(1).state != "thrown", 90) < 0: return -9
	var v := t.f(1); t.hold(0, {"jump": true, "stick": R * push}); t.run(2 if jh == 0 else 3 + jh)
	if jh == 0: t.hold(0, {"stick": R * push}); t.run(2)
	if dj: t.hold(0, {"stick": R * push}); t.run(1); t.hold(0, {"jump": true, "stick": R * push}); t.run(4)
	for k in wait:
		if absf(v.pos.x - t.f().pos.x) < 1.0 or (v.pos.x - t.f().pos.x) * push < 0.0: t.hold(0, {"jump": jh > 0})
		t.run()
	var a := {"jump": jh > 0}; a.merge(atk); t.hold(0, a); t.run(1); t.hold(0, {"jump": jh > 0, "stick": R * push}); var n := t.events("hit").size()
	for k in 24:
		var free := v.hitstun <= 1 and v.hitlag <= 1; t.run()
		if t.events("hit").size() > n: return 1 if not free else 0
	return -1
func _initialize() -> void:
	Dummy.data(); var ats := {"u_air": {"attack": true, "stick": U * 0.6}, "n_air": {"attack": true}, "f_air": {"attack": true, "stick": R * 0.6}, "b_air": {"attack": true, "stick": L * 0.6}}
	for nm in [["d_throw", D]]:
		for foe in ["skip", "humph", "high_five"]:
			var row := []
			for p in [0, 20, 40, 60, 80]:
				var got := []
				for a: String in ats:
					var ok := 0; var late := 0
					for w in range(0, 26, 3):
						for dj in ([false, true] if nm[0] == "u_throw" else [false]):
							for q in ([[0.0, 4], [0.6, 4]] if nm[0] == "u_throw" else [[0.6, 4], [1.0, 4], [0.6, 0], [1.0, 0]]):
								var r := go(foe, nm[1], p, ats[a], w, q[1], dj, q[0]); ok += 1 if r == 1 else 0; late += 1 if r == 0 else 0
					if ok > 0: got.append(a + "!")
					elif late > 0: got.append(a)
				row.append("%d%%: %s" % [p, " ".join(got) if not got.is_empty() else "-"])
			print(nm[0], " ", foe, "  ", "   ".join(row))
	print("(! = before the victim can act)"); quit()
