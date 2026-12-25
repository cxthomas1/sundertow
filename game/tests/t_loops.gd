extends RefCounted
## Search for things no player should have to sit through: the same move over and over, endless strings, a knock-out from nothing. Skip against Skip, a perfect attacker
## (looper.gd) against somebody who pushes the stick sensibly and gets away on the first free frame. A chain only counts if NO way out of twelve works.
const MOVES := ["jab1", "f_tilt", "u_tilt", "d_tilt", "f_heavy", "u_heavy", "d_heavy", "dash_attack", "n_air", "f_air", "b_air", "u_air", "d_air", "s_special", "u_special", "d_special"]
const WAYS := ["jump", "dodge", "hit"]
const STILL := 14                          # a gap so short that nobody gets anything done in it

## Hits by different uses of a move in a row, with damage. strict: only while she cannot act at all.
static func chain(t: TestRig, l: Looper, pct: float, x: float, push: int, way: String, strict := false, limit := 420) -> Dictionary:
	t.start(["skip", "skip"], {"stage": "open_palm"}); t.put(0, x - (9.0 if l.pool != ["dash_attack"] else 40.0), 0, 1); t.put(1, x, 0, -1); t.f(1).percent = pct; l.uses = 0
	var n := 0; var seen := 0; var free := 0; var ids := []; var hits := 0; var v := t.f(1); var from := pct; var got := pct
	for k in limit:
		t.hold(0, l.controls(t.sim, 0, 1)); t.hold(1, Looper.escape(t.sim, 1, 0, push, way) if n > 0 else {}); t.run()
		for e: Dictionary in t.sim.events:
			if e.type == "hit" and e.victim == 1:
				hits += 1; free = 0; got = v.percent
				if l.uses != seen: seen = l.uses; n += 1; ids.append(l.last)
			elif e.type == "hit" or (e.type in ["block", "parry"] and e.victim == 1): return {"n": n, "hits": hits, "damage": got - from, "ids": ids, "ko": false}      # hit back, or behind the shield: over
		if v.dead: return {"n": n, "hits": hits, "damage": got - from, "ids": ids, "ko": n > 0}
		if n > 0 and v.hitstun <= 0 and v.hitlag <= 0 and not v.launch_pending and not (v.state in ["held", "thrown"]): free += 1
		if free > (0 if strict else STILL) or (n == 0 and k > 90): break
	return {"n": n, "hits": hits, "damage": got - from, "ids": ids, "ko": false}

## Nobody is hit more than three times in a row by the same move, whatever the percent.
func test_no_move_repeats_by_force(t: TestRig) -> String:
	var top := {}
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
						var l := Looper.new(); l.pool = [id]; l.lead = style[0]; l.full = style[1]; l.dive = style[2]; best = maxi(best, chain(t, l, pct, 55.0 if pct == 30 or pct == 80 else -10.0, push, way).n)
					least = mini(least, best)
			if least < 99 and least > most[0]: most = [least, pct]
		top[id] = most; t.check(most[0] <= 3, "%s hits %d times in a row from %d%%, no way out" % [id, most[0], most[1]])
	var out := []; for id: String in top: out.append("%s %d" % [id, top[id][0]])
	return "longest without a way out: " + ", ".join(out)

## Strings of all moves mixed, no gap at all: about eight hits, about 45%. And from 0% nobody is out.
func test_strings_end(t: TestRig) -> String:
	var g := RandomNumberGenerator.new(); g.seed = 11; var most := {"hits": 0}; var hard := {"damage": 0.0}; var worst := ""; var tries := 900; var sum := 0
	for k in tries:
		var l := Looper.new(); l.rng = g; l.pool = MOVES.duplicate(); l.pool.append_array(["jab2", "jab3", "grab"]); l.lead = [6, 10, 16][g.randi() % 3]; l.full = g.randf() < 0.4; l.dive = g.randf() < 0.7
		var pct: float = 0.0 if k % 2 == 0 else [20.0, 40.0, 70.0, 100.0][g.randi() % 4]; var c := chain(t, l, pct, [-10.0, 66.0][k / 2 % 2], g.randi() % 4, WAYS[g.randi() % 3], true); sum += c.n; c.from = pct
		if c.hits > most.hits: most = c
		if c.damage > hard.damage: hard = c
		if c.ko and pct == 0.0: worst = str(c.ids)
	t.check(most.hits <= 9, "%d hits without a gap: %s from %.0f%%" % [most.hits, most.ids, most.from]); t.check(hard.damage <= 50.0, "%.0f%% without a gap: %s from %.0f%%" % [hard.damage, hard.ids, hard.from]); t.check(worst == "", "out from 0%% by %s" % worst)
	return "%d tries, %.1f moves on average; most hits %d (%s from %.0f%%), most damage %.0f%% (%s from %.0f%%)" % [tries, float(sum) / tries, most.hits, "-".join(most.ids), most.from, hard.damage, "-".join(hard.ids), hard.from]

## One hit on somebody who has taken nothing yet: out only by a heavy held to the full at the very edge, if at all.
func test_no_ko_from_zero(t: TestRig) -> String:
	var out := []; var st := SimStage.load_id("open_palm"); t.start(["skip"]); var d := t.f().data; var r := SimRules.get_rules()
	for id: String in d.moves:
		var m: Dictionary = d.moves[id]; var all: Array = m.hitboxes.duplicate()
		if m.has("throw"): all.append(m["throw"])
		if m.has("ultimate"): all.append(m.stomp)
		for h: Dictionary in all:
			if float(h.get("set_kb", 0.0)) > 0.0: continue
			for big in ([false, true] if m.has("charge") else [false]):
				var q := h.duplicate()
				if big: q.damage = float(h.damage) * float(m.charge.mult)
				var p := SimPredict.ko_percent(st, d, r, q, 76.0)
				if p < 45: out.append("%s%s %d%%" % [id, " at full charge" if big else "", p])
				t.check(p > 0 or big, "%s puts out from 0%% at the edge" % id)
	return "earliest from the edge, no push of the stick: " + (", ".join(out) if not out.is_empty() else "nothing under 45%")
