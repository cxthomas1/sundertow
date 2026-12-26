extends SceneTree
## -- idA idB matches level seed [patch]
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var ids := [a[0], a[1]]; var n := int(a[2]); var lv := int(a[3]); var sd := int(a[4]); var wins := [0, 0]; var kos := [0, 0]; var fr := 0; var falls := [0, 0]; var kop := [[], []]; var by := [{}, {}]; var last := {}; var dm := [{}, {}]; var us := [{}, {}]; var ends := {"bottom": [0, 0]}; var hc := [0, 0]; var full := [0, 0]; var lampn := [0, 0, 0, 0, 0]
	if a.size() > 5: load("res://tests/rv_patch.gd").apply(a[5])
	for m in n:
		var sw := m % 2; var sim := MatchSim.new(); var br := []
		sim.setup({"seed": sd + m, "stage": "open_palm", "stocks": 3, "time_sec": 420, "ready": 0, "fighters": [{"id": ids[sw]}, {"id": ids[1 - sw], "palette": 1, "team": 1}]})
		for i in 2: br.append(RvBrain.new(sim.fighters[i].id, lv, i, sd + m))
		while sim.phase != "over" and sim.phase != "done" and sim.frame < 30000:
			var pc := [sim.fighters[0].percent, sim.fighters[1].percent]
			sim.tick([br[0].decide(sim, 0), br[1].decide(sim, 1)])
			for e in sim.events:
				var w := func(i: int) -> int: return i if sw == 0 else 1 - i
				if e.type == "ko": var q: int = w.call(e.victim); kos[1 - q] += 1; kop[q].append(int(pc[e.victim])); var k: String = str(last.get(e.victim, "")) if e.attacker >= 0 else "self"; by[1 - q][k] = by[1 - q].get(k, 0) + 1; if e.side == "bottom": ends.bottom[q] += 1
				if e.type == "hit": hc[w.call(e.attacker)] += 1
				if e.type == "fx" and e.name == "five_lamp_on": lampn[e.lamp] += 1
				if e.type == "fx" and e.name == "five_ready": var me: SimFighter = sim.fighters[e.fighter]; var he: SimFighter = sim.fighters[1 - e.fighter]; full[1 if me.stocks < he.stocks or (me.stocks == he.stocks and me.percent > he.percent) else 0] += 1
				if e.type == "hit": last[e.victim] = e.id; var q: int = w.call(e.attacker); dm[q][e.id] = dm[q].get(e.id, 0.0) + e.damage
				if e.type == "move": var q: int = w.call(e.fighter); us[q][e.id] = us[q].get(e.id, 0) + 1
		if sim.winner >= 0: wins[sim.winner if sw == 0 else 1 - sim.winner] += 1
		fr += sim.frame
	print("%s %d : %d %s   KOs %d:%d  %.0f s a match, bottom deaths %s" % [ids[0], wins[0], wins[1], ids[1], kos[0], kos[1], fr / 60.0 / n, ends.bottom])
	print("  hits %s, five lit ahead/behind %s, lamps thumb to little %s" % [hc, full, lampn])
	for i in 2:
		var tot := 0.0; for k in dm[i]: tot += dm[i][k]
		var ks: Array = dm[i].keys(); ks.sort_custom(func(x, y): return dm[i][x] > dm[i][y]); kop[i].sort()
		print("  %s: dealt %.0f; out at median %d%%; " % [ids[i], tot, kop[i][kop[i].size() / 2] if not kop[i].is_empty() else -1], ", ".join(ks.slice(0, 12).map(func(k): return "%s %.0f%%/%d" % [k, 100.0 * dm[i][k] / tot, us[i].get(k, 0)])), "  KO by ", by[i])
	quit()
