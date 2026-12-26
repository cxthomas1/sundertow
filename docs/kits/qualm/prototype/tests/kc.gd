extends "res://tests/lp.gd"
## true strings into a KO: for each opener, the share of the 12 ways out in which the pair connects without a gap, and whether it puts out
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var t := TestRig.new(); var A := a[0]
	for V in (a[1].split("+") as Array):
		for pair in [["d_tilt", "u_heavy"], ["d_tilt", "u_air"], ["d_tilt", "f_heavy"], ["grab", "u_air"], ["grab", "b_air"], ["n_air", "f_heavy"], ["n_air", "u_heavy"], ["n_air", "f_tilt"], ["f_tilt", "f_heavy"], ["u_tilt", "u_heavy"], ["u_tilt", "u_air"], ["u_air", "u_heavy"]]:
			var o := []
			for pct in [20, 40, 60, 80, 90, 100, 110, 120]:
				var c := 0; var kos := 0; var n := 0
				for push in 4:
					for way in WAYS:
						n += 1; var ok := false; var ko := false
						for style: Array in [[10, false, true], [16, true, true], [6, false, false]]:
							if ok: break
							var l := Looper.new(); l.pool = [pair[0]]; l.lead = style[0]; l.full = style[1]; l.dive = style[2]
							var r := two(t, A, V, l, pair, pct, push, way); ok = r[0]; ko = r[1]
						c += 1 if ok else 0; kos += 1 if ko else 0
				if c >= 9: o.append("%d%%:%d/12%s" % [pct, c, " KO%d" % kos if kos > 0 else ""])
			if not o.is_empty(): print("%s>%s %s %s" % [A, V, "-".join(pair), "  ".join(o)])
	quit()
func two(t: TestRig, A: String, V: String, l: Looper, pair: Array, pct: float, push: int, way: String) -> Array:
	t.start([A, V], {"stage": "open_palm"}); t.put(0, -10, 0, 1); t.put(1, -1, 0, -1); t.f(1).percent = pct; var n := 0; var v := t.f(1); var done := false
	if pair[0] in ["n_air"]: t.put(0, -14, 9, 1)
	for k in 330:
		t.hold(0, l.controls(t.sim, 0, 1) if not done else {}); t.hold(1, Looper.escape(t.sim, 1, 0, push, way) if n > 0 else {}); t.run()
		for e: Dictionary in t.sim.events:
			if e.type == "hit" and e.victim == 1:
				if n == 0 and e.id != "pummel": n = 1; l.pool = [pair[1]]; l.last = ""
				elif n == 1 and e.id == pair[1]: done = true; n = 2
			elif e.type in ["block", "parry"] or (e.type == "hit" and e.victim == 0): return [done, false]
		if v.dead: return [done, done]
		if not done and n > 0 and v.hitstun <= 0 and v.hitlag <= 0 and not v.launch_pending and not (v.state in ["held", "thrown"]): return [false, false]
		if done and v.hitstun <= 0 and v.hitlag <= 0 and not v.launch_pending: return [true, false]
		if n == 0 and k > 80: return [false, false]
	return [done, false]
