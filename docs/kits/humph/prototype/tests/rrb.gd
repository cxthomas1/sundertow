class_name RvBrain
extends RefCounted
## CPU player of today plus a small helper per kit (review only)
var c: CpuPlayer; var me := 0; var plan := []; var hold := 0; var held := {}; var g := RandomNumberGenerator.new(); var wait := 0; var kit_on := true; static var bo_on := true; var bo_said := -1; var bo_yes := false
func _init(id: String, lv: int, i: int, sd: int, on := true) -> void:
	c = CpuPlayer.new(lv); me = i; g.seed = sd * 7 + i; kit_on = on
	match id:
		"humph": c.persona = c.persona.duplicate(true); c.persona.specials = {"n_special": {"as": "shot", "near": 30, "far": 78, "rate": 0.8}, "s_special": {"as": "rush", "near": 6, "far": 16, "way": 0, "rate": 0.6}}; c.persona.weights = {"f_heavy": 0.6, "f_tilt": 1.4, "n_air": 1.3, "u_air": 1.3, "d_air": 0.3, "b_air": 1.1, "d_tilt": 1.2}
		"high_five": c.persona = c.persona.duplicate(true); c.persona.merge({"grab": 0.3, "specials": {"n_special": {"as": "shot", "near": 30, "far": 85, "rate": 0.5}, "s_special": {"as": "rush", "near": 18, "far": 55, "way": 40, "rate": 0.5}, "u_special": {"as": "rise", "near": 40, "high": 75, "far": 9, "rate": 0.06}}}, true)
		"qualm": c.persona = c.persona.duplicate(true); c.persona.merge({"zone": 0.6, "grab": 0.25, "weights": {"jab1": 0.4, "n_air": 1.5, "f_tilt": 1.4, "f_heavy": 0.6}, "specials": {}}, true)
func decide(sim: MatchSim, i: int) -> InputFrame:
	if sim.frame == 0 and sim.fighters[i].data.raw.has("_plain"): c.persona = {"zone": 0.25, "grab": 0.25, "jumpy": 0.5, "weights": {}, "specials": {}}
	var o := c.decide(sim, i); var f: SimFighter = sim.fighters[i]
	if f.dead or not kit_on: return o
	var v: SimFighter = null
	for q in sim.fighters:
		if q != f and q.team != f.team and not q.dead and (v == null or absf(q.pos.x - f.pos.x) < absf(v.pos.x - f.pos.x)): v = q
	if f.state == "special_fall": var n := InputFrame.new(); n.stick = Vector2(-signf(f.pos.x), 0); return n
	match f.id:
		"humph": return _humph(sim, f, v, o)
		"high_five": return _five(sim, f, v, o)
		"qualm": return _qualm(sim, f, v, o)
	return o
func _far(f: SimFighter, v: SimFighter) -> float: return 999.0 if v == null else absf(v.pos.x - f.pos.x)
func _humph(sim: MatchSim, f: SimFighter, v: SimFighter, o: InputFrame) -> InputFrame:
	var off := absf(f.pos.x) > 80.0 or f.pos.y < -1.0; var n := InputFrame.new()
	if bo_on and v != null and not off:
		var id: String = f.move.get("id", ""); var gap := v.center() + v.vel * 5.0 + v.kb_vel * 3.0 - f.center()
		if id in ["n_air", "f_air", "u_air"] and f.landed_hit and f.vars.tank >= 35.0 and f.kit.links == 0 and v.state == "hurt" and v.percent < 75.0 and gap.length() < 60.0:
			if bo_said != f.stats.kos * 100000 + sim.frame / 40: bo_said = f.stats.kos * 100000 + sim.frame / 40; bo_yes = g.randf() < 0.75
			if bo_yes: n.special = sim.frame % 4 < 2; n.stick = Vector2(signf(gap.x) * 0.3, 1).normalized() if n.special else Vector2.ZERO; return n
		if id == "u_special":
			if f.move_frame < 8 or (gap.length() > 13.0 and f.vars.tank > 16.0 and v.hitstun > 0): n.special = true; n.stick = gap.normalized(); return n
			n.attack = sim.frame % 4 < 2; n.stick = Vector2(0, 1) if gap.y > absf(gap.x) * 0.8 else Vector2(float(f.facing), 0) if gap.x * f.facing > 0.0 else Vector2.ZERO; return n
	if f.move.get("id") == "u_special":
		if not off: return o
		n.special = true; n.stick = (Vector2(signf(f.pos.x) * 74.0, 10.0) - f.pos).normalized(); return n
	if off and not f.grounded and f.ledge < 0 and f.state in ["fall", "jump", "double_jump"] and (f.jumps_left <= 0 or f.pos.y < -10.0) and f.vel.y < 0.3:
		n.special = sim.frame % 6 < 4; n.stick = Vector2(-signf(f.pos.x) * 0.4, 1); return n
	if f.move.get("id") == "d_special" and f.vars.tank < 96.0 and _far(f, v) > 26.0: n.special = true; n.stick = Vector2(0, -1); return n
	if f.grounded and f.state in ["idle", "walk", "run", "dash"] and f.vars.tank < 60.0 and _far(f, v) > 65.0: n.special = sim.frame % 4 < 2; n.stick = Vector2(0, -1); return n
	return o
func _five(sim: MatchSim, f: SimFighter, v: SimFighter, o: InputFrame) -> InputFrame:
	if sim.frame % 20 == 0:
		var l: Array = f.vars.lamps; var w := {}
		for k in 5:
			for id: String in f.data.kit_data.calls[f.data.kit_data.kinds[k]]: w[id] = (0.8 if l[k] else 1.7) * {"f_air": 0.6, "n_air": 1.2, "u_heavy": 0.8}.get(id, 1.0)
		c.persona.weights = w; c.persona.grab = 0.25 if l[0] else 0.6
	if f.grounded and f.state == "idle" and _far(f, v) > 70.0 and f.vars.lamps.count(true) < 4: var n := InputFrame.new(); n.special = sim.frame % 4 < 2; n.stick = Vector2(0, -1); return n
	return o
func _qualm(sim: MatchSim, f: SimFighter, v: SimFighter, o: InputFrame) -> InputFrame:
	var n := InputFrame.new()
	if hold > 0:
		hold -= 1
		for k in held: n.set(k, held[k])
		return n
	if wait > 0: wait -= 1
	if v == null or not f.grounded or not (f.state in ["idle", "walk", "run", "dash", "crouch"]): return o
	var dx := absf(v.pos.x - f.pos.x); var side := signf(v.pos.x - f.pos.x); var th: SimArticle = f.kit.light; var level := absf(v.pos.y - f.pos.y) < 8.0; var mind: String = f.vars.echo
	if wait == 0:
		wait = 5
		if mind == "ready" and dx > 32.0 and dx < 70.0 and v.vel.x * side > -1.2 and g.randf() < 0.5: return _go({"special": true, "stick": Vector2(0, -1)}, 25, side, f)
		if mind == "idle" and th != null:
			var between := (th.pos.x - f.pos.x) * side > dx + 4.0
			if between and level and dx < 17.0 and g.randf() < 0.7: return _go({"attack": true, "stick": Vector2(side * 0.5, 0)}, 2, side, f)
			if between and level and dx < 42.0 and dx > 14.0 and g.randf() < 0.6: return _go({"special": true, "stick": Vector2(side, 0)}, 2, side, f)
		if level and dx > 20.0 and dx < 64.0 and absf(v.vel.x) < 0.6 and g.randf() < 0.15: return _go({"special": true, "stick": Vector2.ZERO}, maxi(1, int((dx - 16.0) / 1.6) + 9), side, f)
	return o
func _go(d: Dictionary, n: int, side: float, f: SimFighter) -> InputFrame:
	held = d; hold = n; var i := InputFrame.new()
	if f.facing != int(side): i.stick = Vector2(side * 0.5, 0); return i
	hold -= 1
	for k in d: i.set(k, d[k])
	return i
