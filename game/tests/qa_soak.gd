extends SceneTree
## godot --headless --path game -s res://tests/qa_soak.gd -- <first seed> <matches> <players> [stage]
## Brawlers fight whole matches. Checks every frame, prints numbers. Exit code 1 on a problem.

func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var s0 := int(a[0]) if a.size() > 0 else 1; var games := int(a[1]) if a.size() > 1 else 6; var n := int(a[2]) if a.size() > 2 else 4; var stage := a[3] if a.size() > 3 else "open_palm"
	var ev := {}; var st := {}; var mv := {}; var bad := []; var ticks := 0; var us := 0; var worst := 0; var over := 0; var kp := []; var lens := []; var t0 := Time.get_ticks_msec(); var slow := []; var by := {}; var moved := {}
	var watch: Logger = (load("res://tests/run_tests.gd") as GDScript).Watch.new(); OS.add_logger(watch)
	for m in games:
		var sim := MatchSim.new(); var fs := []; for i in n: fs.append({"id": "skip", "palette": i, "team": i})
		sim.setup({"seed": s0 + m, "stage": stage, "stocks": 3, "time_sec": 180, "ready": 0, "fighters": fs}); var ps: Array[Brawler] = []; for i in n: ps.append(Brawler.new(1000 * (s0 + m) + i, 0.25 if (s0 + m) % 3 == 0 else 0.0))
		fly.clear(); var seen := {}; var pct := []; pct.resize(n); pct.fill(0.0); var lastmove := {}; var start := sim.frame
		for k in 12000:
			var ins := []; for i in n: ins.append(ps[i].decide(sim, i))
			var ice := []
			for i in n: pct[i] = sim.fighters[i].percent; ice.append(sim.fighters[i].hitlag)
			var t := Time.get_ticks_usec(); sim.tick(ins); var d := Time.get_ticks_usec() - t; ticks += 1; us += d; worst = maxi(worst, d); slow.append(d)
			for e in sim.events:
				ev[e.type] = ev.get(e.type, 0) + 1
				if e.type == "hit": lastmove[e.victim] = e.id; by[e.id] = by.get(e.id, 0.0) + e.damage
				if e.type == "ko": kp.append([snappedf(pct[e.victim], 1), e.side, lastmove.get(e.victim, "self") if e.attacker >= 0 else "self"]); lastmove.erase(e.victim)
				if e.type == "move": moved[e.id] = moved.get(e.id, 0) + 1
			for f in sim.fighters:
				st[f.state] = st.get(f.state, 0) + 1; if not f.move.is_empty(): mv[f.move.id] = true
			var p := Soak.problem(sim, seen)
			if p == "": p = extra(sim)
			if p == "": p = hits(sim, ice)
			if p != "": bad.append("seed %d: %s" % [s0 + m, p]); break
			if sim.phase == "done": over += 1; lens.append(sim.frame - start); break
	slow.sort()
	bad.append_array(watch.found)
	for b in bad: print("BAD  ", b)
	var miss := []; for k: String in FighterData.get_for("skip").moves: if not mv.has(k): miss.append(k)
	print("%d matches of %d, %d ended, %d ticks, %.0f us a tick (99%%: %d, worst %d), %.1f s" % [games, n, over, ticks, us / float(ticks), slow[int(slow.size() * 0.99)], worst, (Time.get_ticks_msec() - t0) / 1000.0])
	print("events ", ev); print("states ", st.size(), "  moves never used ", miss)
	var ps2 := kp.filter(func(x: Array) -> bool: return x[2] != "self").map(func(x: Array) -> float: return x[0]); ps2.sort(); var ko := {}
	for x: Array in kp: ko[x[2]] = ko.get(x[2], 0) + 1
	if not ps2.is_empty(): print("KO percent: 10%% %.0f, median %.0f, 90%% %.0f of %d; by last move %s" % [ps2[int(ps2.size() * 0.1)], ps2[ps2.size() / 2], ps2[int(ps2.size() * 0.9)], ps2.size(), ko])
	kp.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0]); print("earliest KOs ", kp.filter(func(x: Array) -> bool: return x[2] != "self").slice(0, 14))
	if not lens.is_empty(): lens.sort(); print("match length: median %.0f s, longest %.0f s; hits per KO %.1f" % [lens[lens.size() / 2] / 60.0, lens[-1] / 60.0, ev.get("hit", 0) / maxf(1.0, kp.size())])
	var dm := {}; for k: String in by: dm[k] = "%.0f/%d" % [by[k], moved.get(k, 0)]
	print("damage/uses ", dm)
	quit(1 if not bad.is_empty() else 0)

## Every hit of this tick: nobody hits while frozen, on a wrong frame, or somebody who is protected. ice = freeze of each fighter before the tick.
static func hits(sim: MatchSim, ice: Array) -> String:
	for e in sim.events:
		if e.type != "hit" or e.id == "pummel": continue
		var a := sim.fighters[e.attacker]; var v := sim.fighters[e.victim]; var who := "frame %d, %s of %d on %d: " % [sim.frame, e.id, e.attacker, e.victim]; var m: Dictionary = a.data.moves.get(e.id, {})
		if v.invuln > 0 and not v.dead: return who + "hit through protection (%d)" % v.invuln
		if m.is_empty(): return who + "hit without a move"
		if e.article >= 0 or m.has("throw") or e.id == "ultimate": continue
		if ice[e.attacker] > 1: return who + "hits while frozen (%d)" % ice[e.attacker]
		if a.state == "attack" and a.move.id == e.id and not a.move.hitboxes.any(func(h: Dictionary) -> bool: return a.move_frame >= h.frames[0] and a.move_frame <= h.frames[1]): return who + "hits on frame %d" % a.move_frame
	return ""

## More rules than Soak.problem.
static var fly := {}
static func extra(sim: MatchSim) -> String:
	for f in sim.fighters:
		var who := "frame %d, fighter %d (%s %s): " % [sim.frame, f.index, f.state, f.move.get("id", "")]
		if (f.state == "held" or f.state == "thrown") and f.dead: return who + "dead and held"
		if f.grab_target >= 0 and not (f.state == "grab_hold" or f.move.has("throw") or f.move.has("pummel")): return who + "holds somebody in the wrong state"
		if f.state == "attack" and f.move.is_empty(): return who + "attack without a move"
		if f.state == "attack" and f.move_frame > f.move.total: return who + "move runs past its end"
		if f.state != "attack" and not f.boxes.is_empty() and f.state != "hurt" and f.state != "clash" and f.state != "shield_stun": return who + "hitbox without a move"
		for b: Dictionary in f.boxes:
			if f.state == "attack" and f.hitlag == 0 and (f.move_frame < b.h.frames[0] or f.move_frame > b.h.frames[1]): return who + "hitbox on a wrong frame"
		if f.grounded and not f.dead and f.surface > SimFighter.NOWHERE:
			var s := sim.stage.span(f.surface)
			if s.x <= s.y and absf(f.pos.y - s.z) > 0.01: return who + "stands beside its floor: y %.2f, floor %.2f" % [f.pos.y, s.z]
			if s.x <= s.y and (f.pos.x < s.x - 0.6 or f.pos.x > s.y + 0.6): return who + "stands past the edge at x %.1f" % f.pos.x
		if f.grounded and f.ledge >= 0: return who + "on the ledge and on the floor"
		if f.shield < -40.0 or f.shield > sim.rules.shield_max: return who + "shield %.1f" % f.shield
		if f.meter < 0.0 or f.meter > 100.0: return who + "meter %.1f" % f.meter
		if f.stocks < 0: return who + "stocks %d" % f.stocks
		if f.invuln > 160: return who + "protected for %d" % f.invuln
		if f.state == "hurt" and not f.launch_pending and f.hitlag == 0 and f.hitstun > CombatMath.hitstun(f.launch_kb, sim.rules.tumble_kb): return who + "hitstun %d, knockback %.0f allows %d" % [f.hitstun, f.launch_kb, CombatMath.hitstun(f.launch_kb, sim.rules.tumble_kb)]
		if f.id == "skip":
			var b: SimArticle = f.kit.boot
			if f.vars.boot and b != null: return who + "boot on and boot on the stage"
			if not f.vars.boot and b == null and f.kit.wait <= 0 and not f.dead: return who + "boot is nowhere and does not come back"
			if b != null and not b.alive: return who + "boot is dead but still held"
	for a in sim.articles:
		var q: int = 0 if a.kind != "boot" or a.vars.resting else int(fly.get(a.id, 0)) + 1; fly[a.id] = q
		if q > 400: return "boot flies for %d frames at %s, %s" % [q, a.pos, a.vars]
		if not (is_finite(a.pos.x) and is_finite(a.pos.y)): return "article is nowhere"
	if sim.stage.extra.size() > sim.articles.size(): return "platform of an article that is gone"
	return ""
