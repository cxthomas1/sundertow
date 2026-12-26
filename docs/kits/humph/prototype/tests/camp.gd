extends SceneTree
## -- camper foe matches level [patch] : camper keeps away and shoots, nothing else
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var n := int(a[2]); var lv := int(a[3]); var w := [0, 0]; var k := [0, 0]; var fr := 0; var dl := [0.0, 0.0]; var ds := {}; var pct := []
	if a.size() > 4: load("res://tests/rv_patch.gd").apply(a[4])
	var t0 := Time.get_ticks_msec(); var done := 0; var idle := 0
	for m in n:
		if Time.get_ticks_msec() - t0 > 40000: break
		done += 1
		var sim := MatchSim.new(); sim.setup({"seed": 40 + m, "stage": "open_palm", "stocks": 3, "time_sec": 420, "ready": 0, "fighters": [{"id": a[0]}, {"id": a[1], "palette": 1, "team": 1}]}); var b := RvBrain.new(a[1], lv, 1, m); var home := RvBrain.new(a[0], 9, 0, m)
		while sim.phase != "over" and sim.phase != "done" and sim.frame < 26000:
			sim.tick([_camp(sim, home), b.decide(sim, 1)])
			for e in sim.events:
				if e.type == "hit": dl[e.attacker] += e.damage; if e.attacker == 0: ds[e.id] = ds.get(e.id, 0.0) + e.damage
		k[0] += sim.fighters[0].stats.kos; k[1] += sim.fighters[1].stats.kos; fr += sim.frame
		if sim.winner >= 0: w[sim.winner] += 1
	print("%s camper vs %s L%d: wins %s KOs %s dealt %.0f:%.0f %.0f s each  %s" % [a[0], a[1], lv, w, k, dl[0], dl[1], fr / 60.0 / done, ds]); quit()
func _camp(sim: MatchSim, home: RvBrain) -> InputFrame:
	var f: SimFighter = sim.fighters[0]; var v: SimFighter = sim.fighters[1]; var o := InputFrame.new(); var dx := v.pos.x - f.pos.x; var s := signf(dx); var d := absf(dx); var t := sim.frame % 6 < 2
	if absf(f.pos.x) > 80.0 or f.ledge >= 0 or f.state in ["hurt", "tumble", "down", "special_fall", "respawn"]: return home.decide(sim, 0)
	if f.grab_target >= 0 or f.grabbed_by >= 0 or f.hitlag > 0: return home.decide(sim, 0)
	match f.id:
		"humph":
			if f.move.get("id") == "d_special": o.special = f.vars.tank < 96 and d > 30; o.stick = Vector2(0, -1); return o
			if f.move.get("id") == "u_special": return o
			if f.state == "attack": return o
			if v.dead or (d > 60 and f.vars.tank < 50): o.special = t; o.stick = Vector2(0, -1); return o
			if d > 32 and d < 90 and f.vars.tank >= 12 and f.facing == int(s) and absf(v.pos.y - f.pos.y) < 14: o.special = t; return o
			if d < 18 and f.grounded and v.percent > 100.0 and absf(v.pos.y - f.pos.y) < 12: o.cstick = Vector2(s, 0) if t else Vector2.ZERO; return o
			if d < 18 and f.grounded: o.special = t; o.stick = Vector2(s, 0); return o
		"high_five":
			if f.state == "attack": o.special = f.move.id == "n_special" and d > 55; return o
			if v.dead: o.special = t; o.stick = Vector2(0, -1); return o
			if d > 26 and f.facing == int(s) and absf(v.pos.y - f.pos.y) < 14: o.special = t; return o
			if d < 24 and f.grounded: o.attack = t; o.stick = Vector2(s * 0.5, 0); return o
		"qualm":
			if f.move.get("id") == "n_special": o.special = 16.0 + 1.6 * f.kit.line < d; return o
			if f.move.get("id") == "d_special": o.special = true; o.stick = Vector2(0, -1); return o
			if f.state == "attack": return o
			if f.vars.mind == "ready" and d > 50 or v.dead: o.special = t; o.stick = Vector2(0, -1); return o
			if d > 18 and d < 40 and f.facing == int(s) and v.grounded: o.special = t; o.stick = Vector2(s, 0); return o
			if d > 30 and f.facing == int(s): o.special = t; return o
			if d < 18 and f.grounded: o.attack = t; o.stick = Vector2(s * 0.5, 0); return o
	if d < 32: o.stick = Vector2(-s if absf(f.pos.x - s * 8.0) < 76.0 else s, 0); o.jump = sim.frame % 30 < 4 and absf(f.pos.x) > 55.0; return o
	if f.facing != int(s): o.stick = Vector2(s * 0.5, 0)
	return o
