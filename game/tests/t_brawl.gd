extends RefCounted
## Brawlers (tests/brawler.gd) fight whole matches: every frame is checked, and everything the game has must happen at least once.

const CHECK := preload("res://tests/qa_soak.gd")
func test_matches(t: TestRig) -> String:
	var ev := {}; var mv := {}; var ticks := 0; var us := 0; var ended := 0
	for c: Array in [[4, 5, "open_palm"], [4, 3, "test_trio"], [2, 101, "open_palm"], [2, 202, "test_flat"], [4, 7, "test_trio"]]:
		var n: int = c[0]; var ids := []; ids.resize(n); ids.fill("skip"); t.start(ids, {"seed": c[1], "stage": c[2], "stocks": 2, "time_sec": 60}); var ps: Array[Brawler] = []; for i in n: ps.append(Brawler.new(1000 * int(c[1]) + i, 0.2 if c[1] == 3 else 0.0))
		var seen := {}; CHECK.fly.clear()
		for i in n: t.f(i).percent = 60.0; t.f(i).meter = 80.0
		for k in 4200:
			var ins := []; var ice := []
			for i in n: ins.append(ps[i].decide(t.sim, i)); ice.append(t.f(i).hitlag)
			var a := Time.get_ticks_usec(); t.sim.tick(ins); us += Time.get_ticks_usec() - a; ticks += 1
			for e in t.sim.events: ev[e.type] = ev.get(e.type, 0) + 1
			for f in t.sim.fighters: if not f.move.is_empty(): mv[f.move.id] = true
			var p := Soak.problem(t.sim, seen)
			if p == "": p = CHECK.extra(t.sim)
			if p == "": p = CHECK.hits(t.sim, ice)
			if p != "": t.fails.append("seed %d, %s" % [c[1], p]); return ""
			if t.sim.phase == "done": ended += 1; break
	for k in ["hit", "block", "parry", "ko", "respawn", "grab", "throw", "launch", "tech", "knockdown", "ledge_grab", "big", "ult_start", "ult_hit", "ult_end", "double_jump", "dodge", "spawn", "despawn", "meter_full"]: t.check(ev.has(k), "never happened: " + k)
	var miss := []; for k: String in FighterData.get_for("skip").moves: if not mv.has(k): miss.append(k)
	t.check(miss.size() <= 3, "moves never used: %s" % [miss]); t.check(ended >= 4, "only %d of 5 matches ended" % ended)
	return "%d ticks, %d of 5 matches ended, %.0f us a tick, %d hits, %d KOs" % [ticks, ended, us / float(ticks), ev.get("hit", 0), ev.get("ko", 0)]
