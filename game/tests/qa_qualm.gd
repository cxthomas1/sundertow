extends SceneTree
## Numbers of Qualm, measured in the real simulation. godot --headless --path game -s res://tests/qa_qualm.gd -- <part> [more]
##   ko                 from which percent every blow and every ring puts out: herself, Skip, weight 100. Middle / 5 u inside the edge
##   ring [ids]         at which percents the ring of a move meets somebody who was hit by the move and does nothing. Light sent all the way / left on her spot
##   price [id] [foe]   frames: on a shield, and how late an opponent may answer a miss
##   lane               push and pull: how far, who is free first, when the ring comes, what gets out
##   loops [tries]      the search of t_loops.gd with her moves: same move by force, longest string, with and without a light waiting
##   combos             the three of KIT.md section 11: at which percents the third blow lands before the victim may act
##   home               from how far outside and below she still reaches the ledge, with everything used the best way
##   soak <seed> <min>  matches with CPU hands that also hold specials, checked every frame, each match twice
const R := Vector2(1, 0); const L := Vector2(-1, 0); const U := Vector2(0, 1); const D := Vector2(0, -1)
const FAR := {"f_tilt": [12, 0], "dash_attack": [22, 0], "f_heavy": [14, 0], "d_heavy": [9, 0], "d_tilt": [11, 0], "u_tilt": [7, 0], "u_heavy": [3, 0], "n_air": [8, 5], "f_air": [12, 3], "b_air": [-14, 3], "u_air": [4, -22], "u_special": [4, 0], "s_special": [28, 0], "n_special": [19, 0]}

func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); Dummy.data()
	match a[0] if a.size() > 0 else "":
		"ko": _ko()
		"ring": _ring(a.slice(1))
		"price": _price(a[1] if a.size() > 1 else "qualm", a[2] if a.size() > 2 else "skip")
		"lane": _lane()
		"loops": _loops(int(a[1]) if a.size() > 1 else 300)
		"combos": _combos()
		"home": _home()
		"soak": _soak(int(a[1]) if a.size() > 1 else 1, float(a[2]) if a.size() > 2 else 3.0)
		_: print("ko, ring, price, lane or soak")
	quit()

func _ko() -> void:
	var st := SimStage.load_id("open_palm"); var r := SimRules.get_rules(); var foes := [FighterData.get_for("qualm"), FighterData.get_for("skip"), Dummy.data()]; print("%-20s %-22s %-14s %-14s %-14s" % ["", "damage/angle/bkb/kbg", "herself", "Skip", "weight 100"])
	var d: FighterData = foes[0]
	for id: String in d.moves:
		var m: Dictionary = d.moves[id]; var list := []
		for h: Dictionary in m.hitboxes: if not list.any(func(q: Array) -> bool: return q[1].damage == h.damage): list.append([id, h, 1.0])
		if m.has("throw"): list.append([id, m["throw"], 1.0])
		if m.has("stomp"): list.append([id, m.stomp, 1.0])
		if m.has("charge"): list.append([id + " full", m.hitboxes[0], m.charge.mult])
		if m.has("echo"): var e: Dictionary = m.echo.duplicate(); FighterData._clean_hit(e); list.append(["  ring", e, 1.0])
		for q: Array in list:
			if q[1].set_kb > 0.0 or q[1].bkb + q[1].kbg < 70: continue
			var h: Dictionary = q[1].duplicate(); h.damage *= q[2]; var s := "%-20s %-22s" % [q[0], "%.1f/%.0f/%.0f/%.0f" % [h.damage, h.angle, h.bkb, h.kbg]]
			for v: FighterData in foes: s += " %-14s" % ("%d / %d" % [SimPredict.ko_percent(st, v, r, h, 0.0), SimPredict.ko_percent(st, v, r, h, 75.0)])
			print(s)

func pair(foe: String, stage := "open_palm") -> TestRig: var t := TestRig.new(); t.start(["qualm", foe], {"stage": stage}); return t
## Qualm at -45, light sent all the way or left there, then the move. Returns [hit by the move, hit by the ring, x of the victim on the strike frame, frames it had been free].
static func one(t: TestRig, id: String, sent: bool, pct: float) -> Array:
	var x := -45.0; var back := id == "b_air"; t.put(1, 70, 0); t.put(0, x, 0, -1 if back and not sent else 1)
	if back: t.f().facing = 1
	t.hold(0, {"special": true, "stick": D}); t.run(26 if sent else 3); t.hold(0, {}); t.run(40)
	var g: Array = FAR[id]; var dir := -1.0 if back else 1.0
	if back and sent: t.sim.articles[0].pos.x = x - 54.0; x = 0.0; t.sim.articles[0].pos.x = -54.0
	t.put(0, x, maxf(0.0, g[1]), 1); t.put(1, x + g[0], maxf(0.0, -g[1]), -1); t.f(1).percent = pct; t.log.clear()
	if g[1] > 0: t.toss(0, Vector2(x, g[1])); t.f().facing = 1; t.f().vel.y = float(t.f().data.moves[id].first_hit) * t.f().data.gravity * 0.5
	if g[1] < 0: t.toss(1, Vector2(x + g[0], -g[1])); t.f(1).facing = -1
	SimMoves.start(t.sim, t.f(), id); var free := 0; var at := 0.0; var struck := false
	for k in 110:
		t.run()
		if not t.events("hit").is_empty() and SimPractice.is_free(t.f(1)): free += 1
		if t.sim.events.any(func(e: Dictionary) -> bool: return e.type == "fx" and e.name == "qualm_strike"): struck = true; at = t.f(1).pos.x - x; break
	t.run(12); var h := t.events("hit"); return [h.any(func(e: Dictionary) -> bool: return e.id == id), h.any(func(e: Dictionary) -> bool: return e.id == "echo"), at, free if struck else -1]
func _ring(only: Array) -> void:
	for sent: bool in [true, false]:
		print("light %s: percents at which the ring meets somebody who does nothing (x at the strike, * = was free before it)" % ["sent 54 u ahead" if sent else "left on her spot"])
		for id: String in FAR:
			if not only.is_empty() and not (id in only): continue
			for foe: String in ["skip", "test_c", "qualm"]:
				var out := []
				for p in range(0, 121, 15):
					var r := one(pair(foe), id, sent, p); out.append("%3d:%s%s%-4.0f" % [p, "-" if not r[0] else ("X" if r[1] else "."), "*" if r[3] > 0 else " ", r[2]])
				print("  %-12s %-7s %s" % [id, foe, " ".join(out)])

## Reach forward of a move's boxes.
static func reach(m: Dictionary) -> float:
	var x := 0.0
	for h: Dictionary in m.hitboxes: x = maxf(x, maxf(absf(h.offset.x), absf(h.offset2.x)) + h.radius)
	if m.has("grab"): x = m.grab.offset.x + m.grab.radius
	return x
func _price(id: String, foe: String) -> void:
	var fo := FighterData.get_for(foe); var r := SimRules.get_rules(); print("%s against %s. block: frames the attacker is free first (minus = later). from shield: answers that hit her after a spaced hit on the shield. miss: %s stands just out of reach and answers n frames after her first hit frame; the last n that still hits, and with what" % [id, foe, foe])
	print("%-12s %5s %5s %5s %6s %6s  %-28s %s" % ["", "first", "total", "free", "reach", "block", "from shield", "miss"])
	for mid: String in ["jab1", "jab2", "jab3", "f_tilt", "u_tilt", "d_tilt", "dash_attack", "f_heavy", "u_heavy", "d_heavy", "n_air", "f_air", "b_air", "u_air", "d_air", "grab", "s_special", "u_special"]:
		var d := FighterData.get_for(id); if not d.moves.has(mid): continue
		var m: Dictionary = d.moves[mid]; var x := reach(m); var gone := int(m.landing_lag) if m.air else 0
		var line := "%-12s %5d %5d %5s %6.1f" % [mid, m.first_hit if m.first_hit > 0 else m.grab.frames[0], m.total, "land %d" % gone if m.air else str(mini(m.cancel_frame, m.total + 1)), x]
		if mid != "grab": var b := _block(id, foe, mid, x, m); line += " %6s  %-28s" % [b[0], ", ".join(b[1])]
		else: line += " %6s  %-28s" % ["", ""]
		print(line, " ", _miss(id, foe, mid, x, m, r, fo))
func _stand(t: TestRig, mid: String, gap: float, m: Dictionary) -> void:
	var s := -1.0 if mid == "b_air" else 1.0; var extra := 0.0
	for q: Dictionary in m.motion: extra += float(q.get("vx", 0.0)) * (mini(q.frames[1], int(m.first_hit)) - q.frames[0] + 1) if q.frames[0] <= m.first_hit else 0.0
	t.put(0, -20, 0, 1); t.put(1, -20 + s * (gap + extra), 0, int(-s))
	if m.air: t.toss(0, Vector2(-20, 3.0 if mid != "d_air" else 8.0)); t.f().facing = 1; t.f().vel.y = float(m.first_hit) * t.f().data.gravity * 0.5
func _block(id: String, foe: String, mid: String, x: float, m: Dictionary) -> Array:
	var adv := "-"; var got := []; var near: bool = mid in ["u_tilt", "u_heavy", "u_air", "d_air", "u_special", "d_heavy", "n_air"]; var gap := minf(x + FighterData.get_for(foe).shield_radius - 3.0, 6.0 if near else 99.0)
	for ans: String in ["", "grab", "u_heavy", "u_special", "dash_attack", "f_air"]:
		var t := TestRig.new(); t.start([id, foe], {}); _stand(t, mid, gap, m); t.f(1).set_state("shield"); t.f(1).parry_left = 0; t.hold(1, {"shield": true}); SimMoves.start(t.sim, t.f(), mid); var hit := -1; var fa := -1; var fv := -1; var plan := 0
		for k in 100:
			if hit >= 0 and ans != "" and fv >= 0:
				plan += 1
				match ans:
					"grab": t.hold(1, {"shield": true, "grab": plan < 3})
					"u_heavy": t.hold(1, {"cstick": U} if plan < 3 else {})
					"u_special": t.hold(1, {"special": plan < 3, "stick": U} if plan < 4 else {})
					"dash_attack": t.hold(1, {"stick": R * t.f(1).facing} if plan < 16 else {"attack": plan < 19, "stick": R * t.f(1).facing})
					"f_air": t.hold(1, {"jump": plan < 3, "attack": plan == 5, "stick": R * t.f(1).facing})
			t.run()
			if hit < 0 and not t.events("block").is_empty(): hit = k
			if hit >= 0 and fa < 0 and SimPractice.is_free(t.f()): fa = k
			if hit >= 0 and fv < 0 and t.f(1).state == "shield" and t.f(1).hitlag == 0: fv = k
			if hit >= 0 and ans != "" and fa < 0 and (t.f().grabbed_by >= 0 or t.events("hit").any(func(e: Dictionary) -> bool: return e.victim == 0)): got.append(ans); break
			if fa >= 0 and fv >= 0: break
		if ans == "" and hit >= 0 and fa >= 0: adv = "%+d" % (fv - fa)
	return [adv, got if not got.is_empty() else ["nothing"]]
func _miss(id: String, foe: String, mid: String, x: float, m: Dictionary, _r: SimRules, fo: FighterData) -> String:
	var best := -1; var how := ""; var first: int = m.first_hit if m.first_hit > 0 else m.grab.frames[0]
	for ans: String in ["dash attack", "f_tilt", "grab", "f_heavy"]:
		for wait in range(0, 40):
			var t := TestRig.new(); t.start([id, foe], {}); _stand(t, mid, x + fo.width * 0.5 + 3.0, m); SimMoves.start(t.sim, t.f(), mid); var hit := false; var dir := R * float(t.f(1).facing); var free := false; var n := 0
			for k in 90:
				if k >= first + wait:
					n += 1
					match ans:
						"dash attack": t.hold(1, {"stick": dir} if n < 6 else {"attack": n < 9, "stick": dir})
						"f_tilt": t.hold(1, {"attack": n < 3, "stick": dir * 0.5})
						"grab": t.hold(1, {"grab": n < 3})
						"f_heavy": t.hold(1, {"cstick": dir} if n < 3 else {})
				t.run(); hit = t.f().grabbed_by >= 0 or t.events("hit").any(func(e: Dictionary) -> bool: return e.victim == 0); free = free or SimPractice.is_free(t.f())
				if hit or free: break
			if hit and not free and wait > best: best = wait; how = ans
	return "never" if best < 0 else "%d %s" % [best, how]

func _lane() -> void:
	for pull: bool in [false, true]:
		for foe: String in ["skip", "test_c", "qualm"]:
			for p: int in [0, 50, 100]:
				var out := []; var line := ""
				for way: String in ["", "shield", "jump", "roll_f", "roll_b", "spot"]:
					var most := -1
					for wait in (range(0, 20) if way != "" else [0]):
						var t := pair(foe, "test_flat"); t.put(1, 70, 0); t.put(0, 0, 0, 1); t.hold(0, {"special": true, "stick": D}); t.run(26); t.hold(0, {}); t.run(30); var light: SimArticle = t.sim.articles[0]; light.pos.x = -18.0 if pull else 54.0; t.put(0, 0, 0, 1); t.put(1, 26, 0, -1); t.f(1).percent = p; t.log.clear()
						t.hold(0, {"special": true, "stick": R}); t.run(2); t.hold(0, {"stick": L} if pull else {}); t.run(16); t.hold(0, {}); var free := -1; var mine := -1; var strike := -1; var from := 26.0; var to := 0.0; var done := 0
						for k in 100:
							if free >= 0 and way != "" and k > free + wait and done < 3:
								done += 1; var away := R * float(t.f(1).facing)
								match way:
									"shield": done = 0; t.hold(1, {"shield": true})
									"jump": done = 0; t.hold(1, {"jump": true})
									"roll_f": t.hold(1, {"shield": true, "stick": away} if done > 1 else {"shield": true})
									"roll_b": t.hold(1, {"shield": true, "stick": -away} if done > 1 else {"shield": true})
									"spot": t.hold(1, {"shield": true, "stick": D} if done > 1 else {"shield": true})
							elif way in ["roll_f", "roll_b", "spot"]: t.hold(1, {})
							t.run()
							if free < 0 and not t.events("hit").is_empty() and SimPractice.is_free(t.f(1)): free = k
							if mine < 0 and not t.events("hit").is_empty() and SimPractice.is_free(t.f(0)): mine = k
							if strike < 0 and t.sim.events.any(func(e: Dictionary) -> bool: return e.type == "fx" and e.name == "qualm_strike"): strike = k; to = t.f(1).pos.x
							if strike >= 0 and k > strike + 6: break
						var rung := t.events("hit").any(func(e: Dictionary) -> bool: return e.id == "echo")
						if way == "": line = "%s %-7s %3d%%: 26 -> %.1f, victim free %d frames before her, ring %d after that, nothing done: %s." % ["pull" if pull else "push", foe, p, to, mine - free, strike - free, "hit" if rung else "MISSED"]
						elif not rung: most = wait
						elif most >= 0: break
					if way != "": out.append("%s %s" % [way, "NO" if most < 0 else "+%d" % most])
				print(line, " gets out, and may wait: ", ", ".join(out))

const MOVES := ["jab1", "f_tilt", "u_tilt", "d_tilt", "f_heavy", "u_heavy", "d_heavy", "dash_attack", "n_air", "f_air", "b_air", "u_air", "d_air", "s_special", "u_special"]
const WAYS := ["jump", "dodge", "hit"]
## As in t_loops.gd, but she attacks and a light may wait `behind` the victim.
static func chain(t: TestRig, l: Looper, foe: String, pct: float, x: float, push: int, way: String, strict: bool, behind := 0.0) -> Dictionary:
	t.start(["qualm", foe], {"stage": "open_palm"}); var v := t.f(1)
	if behind != 0.0: t.put(1, -x, 0); t.put(0, x - 9.0, 0, 1); t.hold(0, {"special": true, "stick": D}); t.run(26 if behind > 10.0 else 3); t.hold(0, {}); t.run(30); t.log.clear()
	t.put(0, x - (9.0 if l.pool != ["dash_attack"] else 40.0), 0, 1); t.put(1, x, 0, -1); v.percent = pct; l.uses = 0
	var n := 0; var seen := 0; var free := 0; var ids := []; var hits := 0; var got := pct
	for k in 420:
		t.hold(0, l.controls(t.sim, 0, 1)); t.hold(1, Looper.escape(t.sim, 1, 0, push, way) if n > 0 else {}); t.run()
		for e: Dictionary in t.sim.events:
			if e.type == "hit" and e.victim == 1:
				hits += 1; free = 0; got = v.percent
				if e.id == "echo": ids.append("RING")
				if l.uses != seen: seen = l.uses; n += 1; ids.append(l.last)
			elif e.type == "hit" or (e.type in ["block", "parry"] and e.victim == 1): return {"n": n, "hits": hits, "damage": got - pct, "ids": ids, "ko": false}
		if v.dead: return {"n": n, "hits": hits, "damage": got - pct, "ids": ids, "ko": n > 0}
		if n > 0 and v.hitstun <= 0 and v.hitlag <= 0 and not v.launch_pending and not (v.state in ["held", "thrown"]): free += 1
		if free > (0 if strict else 14) or (n == 0 and k > 90): break
	return {"n": n, "hits": hits, "damage": got - pct, "ids": ids, "ko": false}
func _loops(tries: int) -> void:
	var t := TestRig.new(); var out := []
	for id: String in MOVES:
		var most := [0, 0]
		for pct in [0, 30, 60, 100]:
			var least := 99
			for push in 4:
				for way: String in WAYS:
					if least <= maxi(most[0], 1): break
					var best := 0
					for style: Array in [[10, false, true], [16, true, true], [6, false, false], [14, false, true], [20, true, false]]:
						if best >= 6 or (style[1] and not id.ends_with("_air")): continue
						var l := Looper.new(); l.pool = [id]; l.lead = style[0]; l.full = style[1]; l.dive = style[2]; best = maxi(best, chain(t, l, "skip", pct, -10.0, push, way, false).n)
					least = mini(least, best)
			if least < 99 and least > most[0]: most = [least, pct]
		out.append("%s %d" % [id, most[0]])
	print("same move, no way out: ", ", ".join(out))
	for behind: float in [0.0, 54.0, 1.0]:
		var g := RandomNumberGenerator.new(); g.seed = 11; var most := {"hits": 0}; var hard := {"damage": 0.0}; var ko := 999.0; var kos := []; var sum := 0; var rung := 0
		for k in tries:
			var l := Looper.new(); l.rng = g; l.pool = MOVES.duplicate(); l.pool.append_array(["jab2", "jab3", "grab"]); l.lead = [6, 10, 16][g.randi() % 3]; l.full = g.randf() < 0.4; l.dive = g.randf() < 0.7
			var pct: float = 0.0 if k % 2 == 0 else [20.0, 40.0, 70.0][g.randi() % 3]; var c := chain(t, l, ["skip", "test_c"][k / 4 % 2], pct, [-10.0, 60.0][k / 2 % 2] if behind == 0.0 else -10.0, g.randi() % 4, WAYS[g.randi() % 3], true, behind); sum += c.hits; c.from = pct
			if c.ids.has("RING"): rung += 1
			if c.hits > most.hits: most = c
			if c.damage > hard.damage: hard = c
			if c.ko and pct < ko: ko = pct; kos = c.ids
		print("light %s, %d strings: %.1f hits on average, ring in %d; most hits %d (%s from %.0f%%), most damage %.0f%% (%s from %.0f%%), earliest KO from %.0f%% %s" % ["with her" if behind == 0.0 else ("far" if behind > 10.0 else "on her spot"), tries, float(sum) / tries, rung, most.hits, "-".join(most.ids), most.get("from", 0.0), hard.damage, "-".join(hard.ids), hard.get("from", 0.0), ko, kos])

## [name, light sent, first blow, x and y of her start (0 = floor), last blows with their longest wait after she is free]
const COMBOS := [["Caught Between", true, "f_tilt", 0.0, ["f_heavy", "f_tilt", "dash_attack"]], ["Twice Up", false, "u_tilt", 0.0, ["f_air", "u_air", "u_tilt"]], ["Last Arrival", true, "n_air", 5.0, ["u_heavy", "u_tilt", "f_tilt"]]]
## True if the last blow lands while the victim, who does nothing, still can not act. She walks or runs to him first, `wait` frames, then attacks (aerials: jump first).
static func third(foe: String, c: Array, last: String, pct: float, wait: int) -> bool:
	var t := TestRig.new(); t.start(["qualm", foe], {"stage": "open_palm"}); var x := -45.0; t.put(1, 70, 0); t.put(0, x, 0, 1); t.hold(0, {"special": true, "stick": D}); t.run(26 if c[1] else 3); t.hold(0, {}); t.run(40)
	t.put(0, x, 0, 1); t.put(1, x + FAR[c[2]][0], 0, -1); t.f(1).percent = pct; t.log.clear()
	if c[3] > 0.0: t.toss(0, Vector2(x, c[3])); t.f().facing = 1; t.f().vel.y = float(t.f().data.moves[c[2]].first_hit) * t.f().data.gravity * 0.5
	SimMoves.start(t.sim, t.f(), c[2]); var ring := false; var n := -1; var air := last.ends_with("_air")
	for k in 140:
		t.run()
		if t.events("hit").any(func(e: Dictionary) -> bool: return e.id == "echo"): ring = true
		if ring and t.events("hit").any(func(e: Dictionary) -> bool: return e.id == last and e.frame > t.events("hit").filter(func(q: Dictionary) -> bool: return q.id == "echo")[0].frame): return true
		if ring and SimPractice.is_free(t.f(1)): return false
		var f := t.f(); var to := signf(t.f(1).pos.x - f.pos.x)
		if not ring or not SimPractice.is_free(f) and f.state != "jumpsquat": continue
		n += 1
		if n < wait: t.hold(0, {"stick": Vector2(to, 0)}); continue
		if air: t.hold(0, {"jump": n < wait + 4, "stick": Vector2(to, 0)}); if not f.grounded and f.state_frame >= 2: f.facing = int(to) if to != 0.0 else f.facing; SimMoves.start(t.sim, f, last)
		else: f.facing = int(to) if to != 0.0 else f.facing; SimMoves.start(t.sim, f, last); t.hold(0, {})
	return false
func _combos() -> void:
	for c: Array in COMBOS:
		for last: String in c[4]:
			for foe: String in ["skip", "test_c"]:
				var out := []
				for p in range(0, 91, 10):
					if range(0, 24, 2).any(func(w: int) -> bool: return third(foe, c, last, p, w)): out.append(p)
				print("%-15s %s, ring, %-12s %-7s lands at %s" % [c[0], c[2], last, foe, out])

## Way home, double jump and hover first, then the moon.
static func comes_home(out: float, low: float, jumps := 1) -> bool:
	var t := TestRig.new(); t.start(["qualm"], {"stage": "open_palm"}); t.toss(0, Vector2(80.0 + out, low)); var f := t.f(); f.facing = -1; f.jumps_left = jumps; var up := false
	for k in 320:
		var o := {"stick": L}
		if f.jumps_left > 0: o.jump = true
		elif f.vars.hover > 0 and not up and f.pos.x > 80.0 + 12.0 and f.state != "attack" and (f.state != "double_jump" or f.vars.hovering or f.vel.y <= 0.3) and f.pos.y > -60.0: o.jump = k % 60 > 0
		elif f.vel.y <= 0.0 and not up: o.special = true; o.stick = Vector2(-0.4, 0.9); up = true
		t.hold(0, o); t.run()
		if f.ledge >= 0 or f.grounded: return true
		if f.dead: return false
	return false
func _home() -> void:
	for jumps in [1, 0]:
		for out: float in [10.0, 30.0, 50.0, 70.0, 90.0, 110.0, 130.0]:
			var low := 999.0
			for y in range(60, -139, -5):
				if comes_home(out, y, jumps): low = y
				elif low < 900.0: break
			print("%d jumps left, %3.0f u outside: home from %s" % [jumps, out, "nowhere" if low > 900.0 else "%.0f u" % low])

## Today's CPU can not hold a special and has no job for hers. So her CPU gets a hand here: it sends, calls back, aims the comet and pulls or pushes, roughly as KIT.md section 10 asks.
class Hand extends RefCounted:
	var cpu: CpuPlayer; var g := RandomNumberGenerator.new(); var left := 0; var way := Vector2.ZERO; var turn := false; var back := 0.0; var jump := 0
	func _init(level: int, s: int) -> void: cpu = CpuPlayer.new(level); g.seed = s
	func decide(sim: MatchSim, me: int) -> InputFrame:
		var q := cpu.decide(sim, me); var f := sim.fighters[me]; var o := sim.fighters[1 - me] if sim.fighters.size() == 2 else sim.fighters[(me + 1) % sim.fighters.size()]; var n := InputFrame.new(); var gap := o.pos - f.pos; var dx := absf(gap.x); var to := signf(gap.x)
		if left > 0 and (f.state == "attack" or left > 30): left -= 1; n.special = true; n.stick = way if f.move_frame < 2 else (Vector2(back, 0) if turn else Vector2.ZERO); return n
		left = 0
		if jump > 0: jump -= 1; q.jump = true; return q
		if f.vars.hover > 0 and not f.grounded and f.ledge < 0 and f.state in ["jump", "double_jump", "fall"] and f.pos.y > 4.0 and g.randf() < 0.02: jump = g.randi_range(10, 60)
		if not f.grounded or not SimPractice.is_free(f) or g.randf() > 0.05: return q
		if f.vars.echo == "ready" and dx > 26.0 and dx < 70.0 and signf(f.facing) == to: left = 27; way = D; turn = false
		elif f.vars.echo == "idle" and dx > 14.0 and dx < 42.0 and signf(f.facing) == to: left = 20; way = Vector2(to, 0); turn = g.randf() < 0.4; back = -to
		elif f.vars.echo == "idle" and dx > 80.0: left = 1; way = D
		elif dx > 19.0 and dx < 64.0 and signf(f.facing) == to: left = 9 + int((dx - 19.0) / 1.6); way = Vector2.ZERO; turn = false
		else: return q
		n.special = true; n.stick = way; return n

static func play(ids: Array, seed_: int, kind: String, frames: int, count: Dictionary) -> Array:
	var t := TestRig.new(); t.start(ids, {"seed": seed_, "stage": "open_palm", "stocks": 3, "time_sec": 180, "ready": 60}); var hands := []; var ins := []; var g := RandomNumberGenerator.new(); g.seed = seed_; var seen := {}; var x := 0; var n := 0
	for i in ids.size(): hands.append(Hand.new(7, seed_ * 7 + i) if ids[i] == "qualm" else CpuPlayer.new(7)); ins.append(InputFrame.new())
	while n < frames:
		n += 1
		if kind == "cpu": ins = []; for i in ids.size(): ins.append(hands[i].decide(t.sim, i))
		else: Soak.shuffle(g, ins, t.sim)
		if n % 1500 == 0: t.sim.fighters[n / 1500 % ids.size()].meter = 100.0
		t.sim.tick(ins); x = hash([x, t.sim.state_hash()])
		for e in t.sim.events:
			if e.type == "fx" and str(e.name).begins_with("qualm_"): count[str(e.name).substr(6)] = count.get(str(e.name).substr(6), 0) + 1
			elif e.type == "hit" and ids[e.attacker] == "qualm": var id := "hit " + str(e.id); count[id] = count.get(id, 0) + 1; count["damage " + ("ring" if e.id == "echo" else "rest")] = count.get("damage " + ("ring" if e.id == "echo" else "rest"), 0.0) + e.damage
			elif e.type == "ko": count["out " + ids[e.victim]] = count.get("out " + ids[e.victim], 0) + 1
		var p := Soak.problem(t.sim, seen)
		if p != "": return [x, n, p, t.sim]
		if t.sim.articles.size() > 2 * ids.size() + 1: return [x, n, "too many things: %d" % t.sim.articles.size(), t.sim]
		if t.sim.phase == "done": break
	return [x, n, "", t.sim]
func _soak(seed_: int, minutes: float) -> void:
	var total := 0; var bad := 0; var count := {}; var k := 0; var over := 0
	while total < minutes * 3600.0:
		var ids: Array = [["qualm", "skip"], ["skip", "qualm"], ["qualm", "skip"], ["qualm", "qualm"], ["qualm", "skip", "qualm", "skip"]][k % 5]; var kind := "cpu" if k % 5 < 3 else "random"
		var a := play(ids, seed_ + k, kind, 7200, count); var b := play(ids, seed_ + k, kind, 7200, {}); total += a[1]; k += 1; over += 1 if a[3].phase == "done" else 0
		if a[2] != "": bad += 1; print("PROBLEM seed %d %s %s: %s" % [seed_ + k - 1, ids, kind, a[2]])
		if a[0] != b[0]: bad += 1; print("DIFFERENT HASH seed %d %s %s" % [seed_ + k - 1, ids, kind])
		print("seed %d %-6s %s: %d frames, cores left %s, hash %d %s" % [seed_ + k - 1, kind, ids, a[1], a[3].fighters.map(func(f: SimFighter) -> int: return f.stocks), a[0], "twice" if a[0] == b[0] else "DIFFERENT"])
	print("%d matches (%d played to the end), %.1f minutes of play, each twice: %d problems" % [k, over, total / 3600.0, bad]); print(count)
