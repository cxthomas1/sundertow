extends SceneTree
## Many CPU matches without pictures: how long, who wins, what kills, what is used.
## godot --headless --path game -s res://src/tools/cpu_stats.gd -- <levels a,b> <matches> [fighters a,b] [seed]
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var lv := a[0].split(","); var n := int(a[1]); var ids := (a[2] if a.size() > 2 else "skip,skip").split(","); var sd := int(a[3]) if a.size() > 3 else 1
	var ev := {}; var ko := {}; var pcts: Array[float] = []; var secs: Array[float] = []; var wins := {}; var moves := {}; var hits := {}; var last := {}; var self_ko := 0
	for m in n:
		var sim := MatchSim.new(); var fs := []; var cp := []
		for i in ids.size(): fs.append({"id": ids[i], "palette": i, "team": i, "cpu_level": int(lv[i % lv.size()])}); cp.append(CpuPlayer.new(int(lv[i % lv.size()])))
		sim.setup({"seed": sd * 1000 + m, "stage": "open_palm", "stocks": 3, "time_sec": 420, "launch_rate": 1.0, "fighters": fs}); last.clear()
		while sim.phase != "done" and sim.frame < 27000:
			var ins := []; var pc := sim.fighters.map(func(f): return f.percent); var mv := sim.fighters.map(func(f): return f.move.get("id", ""))
			for i in ids.size(): ins.append(cp[i].decide(sim, i))
			sim.tick(ins)
			for i in ids.size(): var id: String = sim.fighters[i].move.get("id", ""); if id != "" and id != mv[i]: moves[id] = moves.get(id, 0) + 1
			for e in sim.events:
				ev[e.type] = ev.get(e.type, 0) + 1
				if e.type == "hit": last[e.victim] = [str(e.get("id", "?")), sim.frame]; hits[str(e.get("id", "?"))] = hits.get(str(e.get("id", "?")), 0) + 1
				if e.type == "ko":
					var v: int = e.get("fighter", e.get("victim", 0)); pcts.append(pc[v]); var l: Array = last.get(v, ["nobody", -999]); var k: String = l[0] if sim.frame - l[1] < 240 else "fell"
					ko[k] = ko.get(k, 0) + 1; if k == "fell": self_ko += 1
					last.erase(v)
		secs.append(sim.frame / 60.0); var w := str(sim.winner); wins[w] = wins.get(w, 0) + 1
	pcts.sort(); secs.sort()
	print("matches %d, seconds %.0f / %.0f / %.0f, wins %s" % [n, secs[0], secs[n / 2], secs[-1], wins])
	if pcts.size() > 0: print("KOs %d at %.0f / %.0f / %.0f %% (10, 50, 90), %d fell by themselves" % [pcts.size(), pcts[pcts.size() / 10], pcts[pcts.size() / 2], pcts[pcts.size() * 9 / 10], self_ko])
	print("KO by ", _top(ko)); print("hits ", _top(hits)); print("moves used ", _top(moves)); print("events ", _top(ev)); quit()
func _top(d: Dictionary) -> String:
	var k := d.keys(); k.sort_custom(func(x, y): return d[x] > d[y]); return ", ".join(k.map(func(x): return "%s %d" % [x, d[x]]))
