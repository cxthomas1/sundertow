extends SceneTree
## four players and mirrors with everything on the screen: errors, stuck states, article counts, determinism
func one(ids: Array, sd: int, lim: int) -> Array:
	var fs := []; for i in ids.size(): fs.append({"id": ids[i], "palette": i, "team": i})
	var sim := MatchSim.new(); sim.setup({"seed": sd, "stage": "open_palm", "stocks": 3, "time_sec": 480, "ready": 0, "fighters": fs}); var b := []; var most := 0; var kinds := {}; var stuck := {}; var bad := []; var strike := {}; var ult := 0; var ticks := Time.get_ticks_usec(); var returned := {}; var fr := {}
	for i in ids.size(): b.append(RvBrain.new(ids[i], 7, i, sd))
	while sim.phase != "done" and sim.frame < lim:
		var ins := []; for i in ids.size():
			var q: InputFrame = b[i].decide(sim, i)
			if sim.fighters[i].meter >= 100.0 and sim.fighters[i].state in ["idle", "walk", "fall"]: q.attack = true; q.special = true
			ins.append(q)
		sim.tick(ins); most = maxi(most, sim.articles.size())
		for a in sim.articles: kinds[a.kind] = maxi(kinds.get(a.kind, 0), sim.articles.filter(func(z): return z.kind == a.kind).size())
		for e in sim.events:
			if e.type == "ult_start": ult += 1
			if e.type == "fx" and e.name == "humph_return": returned[str(e.at)] = 1
			if e.type == "fx" and e.name in ["qualm_strike", "qualm_break", "qualm_lost", "qualm_held", "qualm_leave", "qualm_load", "humph_pop", "humph_return", "five_ready", "five_hand_shut"]: fr[e.name] = fr.get(e.name, 0) + 1
		for f in sim.fighters:
			var k := "%d %s %s" % [f.index, f.state, f.move.get("id", "")]
			var p: Array = stuck.get(f.index, ["", 0]); stuck[f.index] = [k, p[1] + 1 if p[0] == k else 0]
			if stuck[f.index][1] == 420 and not (f.state in ["dead", "respawn"]): bad.append("%s stuck %s at %d" % [f.id, k, sim.frame])
			if f.id == "qualm" and not f.dead:
				strike[f.index] = strike.get(f.index, 0) + 1 if f.vars.echo == "strike" else 0
				if strike[f.index] == 120: bad.append("qualm mind strike for 2 s at %d" % sim.frame)
	return [sim.state_hash(), "%s seed %d: %.0f s, most articles %d %s, ultimates %d, %s, %.0f us a tick, bad %s" % [ids, sd, sim.frame / 60.0, most, kinds, ult, fr, (Time.get_ticks_usec() - ticks) / float(sim.frame), bad]]
func _initialize() -> void:
	for ids in [["skip", "humph", "high_five", "qualm"], ["qualm", "qualm", "qualm", "qualm"], ["humph", "humph", "humph", "humph"], ["high_five", "high_five", "high_five", "high_five"], ["qualm", "humph", "qualm", "humph"], ["qualm", "qualm"], ["humph", "humph"], ["high_five", "high_five"]]:
		for sd in [3, 4]:
			var r := one(ids, sd, 12000); print(r[1].left(620)) 
			if sd == 3: var q := one(ids, sd, 12000); print("   same again: ", q[0] == r[0])
	quit()
