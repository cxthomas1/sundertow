extends SceneTree
const MOVES := ["jab1", "f_tilt", "u_tilt", "d_tilt", "f_heavy", "u_heavy", "d_heavy", "dash_attack", "n_air", "f_air", "b_air", "u_air", "d_air", "s_special", "u_special"]
const WAYS := ["jump", "dodge", "hit"]
func chain(t: TestRig, A: String, V: String, l: Looper, pct: float, x: float, push: int, way: String, strict := false, limit := 420) -> Dictionary:
	t.start([A, V], {"stage": "open_palm"}); t.put(0, x - (9.0 if l.pool != ["dash_attack"] else 40.0), 0, 1); t.put(1, x, 0, -1); t.f(1).percent = pct; l.uses = 0
	var n := 0; var seen := 0; var free := 0; var ids := []; var hits := 0; var v := t.f(1); var from := pct; var got := pct
	for k in limit:
		t.hold(0, l.controls(t.sim, 0, 1)); t.hold(1, Looper.escape(t.sim, 1, 0, push, way) if n > 0 else {}); t.run()
		for e: Dictionary in t.sim.events:
			if e.type == "hit" and e.victim == 1:
				hits += 1; free = 0; got = v.percent
				if l.uses != seen: seen = l.uses; n += 1; ids.append(l.last)
			elif e.type == "hit" or (e.type in ["block", "parry"] and e.victim == 1): return {"n": n, "hits": hits, "damage": got - from, "ids": ids, "ko": false}
		if v.dead: return {"n": n, "hits": hits, "damage": got - from, "ids": ids, "ko": n > 0}
		if n > 0 and v.hitstun <= 0 and v.hitlag <= 0 and not v.launch_pending and not (v.state in ["held", "thrown"]): free += 1
		if free > (0 if strict else 14) or (n == 0 and k > 90): break
	return {"n": n, "hits": hits, "damage": got - from, "ids": ids, "ko": false}
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var A := a[0]; var V := a[1]; var t := TestRig.new(); var out := []
	for id: String in MOVES:
		var most := [0, 0]
		for pct in [0, 15, 30, 45, 60, 80, 100, 130]:
			var least := 99
			for push in 4:
				for way: String in WAYS:
					if least <= maxi(most[0], 1): break
					var best := 0
					for style: Array in [[10, false, true], [16, true, true], [6, false, false]]:
						if best >= 6 or (style[1] and not id.ends_with("_air")): continue
						var l := Looper.new(); l.pool = [id]; l.lead = style[0]; l.full = style[1]; l.dive = style[2]; best = maxi(best, chain(t, A, V, l, pct, 55.0 if pct == 30 or pct == 80 else -10.0, push, way).n)
					least = mini(least, best)
			if least < 99 and least > most[0]: most = [least, pct]
		if most[0] > 1: out.append("%s %d@%d" % [id, most[0], most[1]])
	var g := RandomNumberGenerator.new(); g.seed = 11; var m2 := {"hits": 0}; var hard := {"damage": 0.0}; var worst := []; var tries := 1200
	for k in tries:
		var l := Looper.new(); l.rng = g; l.pool = MOVES.duplicate(); l.pool.append_array(["jab2", "jab3", "grab"]); l.lead = [6, 10, 16][g.randi() % 3]; l.full = g.randf() < 0.4; l.dive = g.randf() < 0.7
		var pct: float = 0.0 if k % 2 == 0 else [20.0, 40.0, 70.0, 100.0][g.randi() % 4]; var c := chain(t, A, V, l, pct, [-10.0, 66.0][k / 2 % 2], g.randi() % 4, WAYS[g.randi() % 3], true); c.from = pct
		if c.hits > m2.hits: m2 = c
		if c.damage > hard.damage: hard = c
		if c.ko and pct < 30.0: worst.append([c.ids, int(pct), int(c.damage)])
	print("%s on %s: repeats %s | most hits %d %s from %d | most damage %.0f %s from %d | KO under 30%%: %s" % [A, V, out, m2.hits, m2.ids, m2.from, hard.damage, hard.ids, hard.from, worst.slice(0, 3)]); quit()
