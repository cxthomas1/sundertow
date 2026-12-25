class_name SimPredict
extends RefCounted
## Flies a launch forward without touching the match: for the final-hit check, and to compute KO percents.

## Flight from pos. angle in world degrees. Returns {out: "" or side, frame, pos}. Counts while the victim cannot act; limp = it never acts at all.
static func launch(st: SimStage, d: FighterData, r: SimRules, pos: Vector2, angle: float, kb: float, weight := -1.0, limp := false) -> Dictionary:
	var a := deg_to_rad(angle); var l := {"v": Vector2(cos(a), sin(a)) * CombatMath.launch_speed(kb), "virt": float(CombatMath.virtual_frames(kb))}
	var last: float = l.virt; var top := CombatMath.launch_top(kb, r.tumble_kb); var up := fposmod(angle, 360.0)
	var vert := up >= r.vertical_from and up <= r.vertical_to; var g := CombatMath.vertical_gravity(weight if weight > 0.0 else d.weight) if vert else d.gravity; var fall := r.vertical_fall if vert else d.fall
	var vy := 0.0; var p := pos
	for n in (400 if limp else CombatMath.hitstun(kb, r.tumble_kb)):
		var way := SimMotion.fly(l, last, top) + Vector2(0, vy); vy = maxf(vy - g, -fall)
		var q := p + way
		if way.y < 0.0:                                             # comes back down on something: it lands, bounces or techs
			var s := st.below(q.x, p.y)
			if s.y > q.y and s.y <= p.y: return {"out": "", "frame": n + 1, "pos": q}
		p = q
		var side := st.out_side(p)
		if limp and p.y < 0.0 and p.y < q.y - way.y: return {"out": "", "frame": n + 1, "pos": p}       # below the stage: it could have come back
		if side != "": return {"out": side, "frame": n + 1, "pos": p}
	return {"out": "", "frame": 0, "pos": p}

## True if the launch that v is about to take leaves the stage whatever v does with the stick.
static func is_final(sim: MatchSim, v: SimFighter) -> bool:
	if not v.tumble: return false
	var m := sim.rules.di_max_deg; var last := ""; var before := 0.0
	for i in 9:
		var a := v.launch_angle + lerpf(-m, m, i / 8.0); var side := _side(sim, v, a)
		if side == "": return false
		if last != "" and side != last:                             # between these two lies a corner of the blast zone, the longest way out: look closely there
			var lo := before; var hi := a
			for k in 5:
				var mid := (lo + hi) * 0.5; var s := _side(sim, v, mid)
				if s == "": return false
				if s == last: lo = mid
				else: hi = mid
		last = side; before = a
	return true

## Side by which v leaves at this angle, after the worst push it can make during the freeze: the full way on each axis, against the launch.
static func _side(sim: MatchSim, v: SimFighter, angle: float) -> String:
	var way := Vector2.from_angle(deg_to_rad(angle)); var push := sim.rules.sdi_dist * sim.rules.sdi_max * v.sdi_mult + 0.1
	var back := Vector2(signf(way.x), 0.0 if v.grounded else signf(way.y)) * push
	return launch(sim.stage, v.data, sim.rules, v.pos - back, angle, v.launch_kb, v.stat("weight", v.data.weight)).out

## Lowest percent (before the hit) at which a hit sends a standing d out from x, launched to the right and doing nothing. 999 = never.
static func ko_percent(st: SimStage, d: FighterData, r: SimRules, h: Dictionary, x: float, di := 0.0) -> int:
	for p in range(0, 400):
		var kb := CombatMath.knockback(p + float(h.damage), h.damage, d.weight, h.bkb, h.kbg); var a := CombatMath.resolve_angle(h.angle, kb, true)
		if kb >= r.tumble_kb and launch(st, d, r, Vector2(x, 0.02), a + di, kb, -1.0, true).out != "": return p
	return 999
