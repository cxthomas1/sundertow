extends Kit
## PROTOTYPE to prove that the paper kit can be built with the hooks of kit.gd. Not the final code.
## Public: vars.lamps [thumb, index, middle, ring, little], vars.blade 0..1, vars.missing (finger that is still down at four, else -1), vars.beam 0..1.
var up: Array[int] = []                 # fingers that are up, oldest first
var kos := 0
var falls := 0
var waited := 0
var pose_ok := false
var counted := false                    # this move has had its call: without it a KO during the move raises the finger again
var fly := Vector2.ZERO
var ult := {}

func setup(f: SimFighter) -> void: up.clear(); _show(f)
func reset(_sim: MatchSim, f: SimFighter) -> void:
	kos = f.stats.kos; waited = 0; ult = {}
	if f.stats.falls > falls: falls = f.stats.falls; _easy(f, int(f.data.kit_data.back_with))
	_show(f)
func _easy(f: SimFighter, n: int) -> void:
	for i: float in f.data.kit_data.easy_first:
		if up.size() < n and not up.has(int(i)): up.append(int(i))
func _show(f: SimFighter) -> void:
	var l := [false, false, false, false, false]
	for i in up: l[i] = true
	f.vars.lamps = l; f.vars.missing = l.find(false) if up.size() == 4 else -1
	if not f.vars.has("blade"): f.vars.blade = 0.0
func fx(sim: MatchSim, f: SimFighter, name: String, at: Vector2, more := {}) -> void: var d := {"fighter": f.index, "name": name, "at": at}; d.merge(more); sim.emit("fx", d)
func finger(f: SimFighter, id: String) -> int:
	var c: Dictionary = f.data.kit_data.calls; var o: Array = f.data.kit_data.kinds
	for i in 5:
		if id in c[o[i]]: return i
	return -1
func raise(sim: MatchSim, f: SimFighter, i: int) -> void:
	if i < 0 or up.has(i) or up.size() >= 5: return
	up.append(i); _show(f); fx(sim, f, "five_lamp_on", f.pos + Vector2(0, f.data.height), {"lamp": i, "count": up.size()})
	if up.size() == 5: fx(sim, f, "five_ready", f.center())

## A blocked hit counts too, but the last finger wants a clean hit.
func touch(sim: MatchSim, f: SimFighter, id: String) -> void:
	if up.size() < int(f.data.kit_data.easy_cap): raise(sim, f, finger(f, id))

func can_start(_sim: MatchSim, f: SimFighter, slot: String) -> String: return slot + "_five" if up.size() == 5 and slot in f.data.kit_data.five_slots else slot
func move_start(_sim: MatchSim, _f: SimFighter) -> void: waited = 0; pose_ok = true; counted = false
func on_hit(sim: MatchSim, f: SimFighter, hit: Dictionary, _v: SimFighter) -> void: raise(sim, f, finger(f, hit.id))
func on_hurt(sim: MatchSim, f: SimFighter, hit: Dictionary, _a: SimFighter) -> void:
	pose_ok = false
	if hit.big and f.launch_pending and not up.is_empty(): up.clear(); _show(f); fx(sim, f, "five_lamps_out", f.pos + Vector2(0, f.data.height))
func modify_hit(_sim: MatchSim, _f: SimFighter, _hit: Dictionary, _v: SimFighter) -> void: pass
func tick(sim: MatchSim, f: SimFighter) -> void:
	if f.landed_hit and f.state == "attack" and not counted: counted = true; touch(sim, f, f.move.id)
	if f.stats.kos > kos: kos = f.stats.kos; up.clear(); _show(f); fx(sim, f, "five_stand_down", f.center())
	var k: Dictionary = f.data.kit_data; var five: bool = f.move.get("id", "").ends_with("_five")
	var id: String = f.move.get("id", "") if f.state == "attack" else ""
	f.vars.blade = k.blade_full if five else (k.blade_short if id in k.sword_moves else (k.blade_rest if id == "" else 0.0))
	f.vars.hilt = not (id in k.open_hand or f.grab_target >= 0)
	if not f.vars.hilt: f.vars.blade = 0.0
	f.vars.beam = waited / 40.0 if f.move.get("id") == "n_special" else 0.0
	if not ult.is_empty(): _cut(sim, f)

func move_frame(sim: MatchSim, f: SimFighter) -> void:
	var m := f.move; var n := f.move_frame
	if m.has("grow"):
		if n == int(m.grow.frame) and waited < int(m.grow.frames): waited += 1; f.move_frame -= 1; return
		if n == m.first_hit: up.clear(); _show(f)
	if m.has("early") and n >= int(m.early.from) and n < m.first_hit - 1:          # somebody is within a sword's length: cut now
		for v: SimFighter in sim.fighters:
			var d := v.pos - f.pos
			if v != f and not v.dead and v.team != f.team and d.x * f.facing > 0.0 and d.x * f.facing <= m.early.range and absf(d.y) <= m.early.height: f.move_frame = m.first_hit - 1; break
	match m.id:
		"n_special":
			if n == int(m.hold.frame) and f.inp.held[SimInput.SPECIAL] == 1 and waited < int(m.hold.max): waited += 1; f.move_frame -= 1; return
			if n == m.spawn.frame:
				var t := waited / float(m.hold.max); var h: Dictionary = m.spawn.duplicate(); h.id_move = "n_special"; h.group = 0; h.damage = m.spawn.damage + m.hold.damage * t + m.per_lamp * up.size()
				var a := sim.spawn_article(f, m.spawn.kind, f.world(m.spawn.offset), Vector2(lerpf(m.spawn.vx, m.hold.vx, t) * f.facing, 0), h)
				a.shot = true; a.life = int(m.spawn.life); a.radius = lerpf(m.spawn.radius, m.hold.radius, t); a.vars = {"lines": f.vars.lamps.duplicate(), "power": t}
		"u_special":
			if n == int(m.aim.frame):
				var d := f.inp.stick; var deg := 0.0 if d.length() < 0.3 else clampf(rad_to_deg(atan2(d.x, maxf(d.y, 0.0))), -m.aim.max_deg, m.aim.max_deg)
				fly = Vector2(sin(deg_to_rad(deg)), cos(deg_to_rad(deg))) * m.aim.speed
			if n >= m.motion[0].frames[0] and n <= m.motion[0].frames[1]: f.vel = fly
			elif n == m.motion[1].frames[0]: f.vel = fly * 0.33
		"d_special":
			if n == int(m.pose.frame) and pose_ok and f.grounded and up.size() < int(f.data.kit_data.easy_cap): _pose(sim, f)
func _pose(sim: MatchSim, f: SimFighter) -> void:
	for i: float in f.data.kit_data.easy_first:
		if not up.has(int(i)): raise(sim, f, int(i)); return
func article_tick(_sim: MatchSim, a: SimArticle) -> void:
	if a.kind == "palm_beam": a.pos += a.vel
func article_hit(sim: MatchSim, a: SimArticle, _v: SimFighter, blocked: bool) -> void:
	if blocked: touch(sim, sim.fighters[a.owner], str(a.hit.get("id_move", "")))
	if a.kind == "palm_beam": sim.remove_article(a, "hit")

func ultimate_frame(sim: MatchSim, f: SimFighter) -> void:
	var u: Dictionary = f.move.ultimate; var n := f.move_frame; f.vel = Vector2.ZERO
	if n == 1: f.invuln = 0
	if n == u.startup and not sim.cinema.is_empty(): f.move_frame -= 1; return
	if n == u.startup:
		ult = {"t": n, "u": u, "cut": f.move.cut}; f.vars.aim = f.pos.x; f.invuln = u.impact - u.startup + 1
		sim.emit("ult_start", {"fighter": f.index, "at": f.center(), "name": u.name}); sim.start_cinema(f, u.name, u.freeze)
	elif n > u.startup + u.freeze and n < u.lock and absf(f.inp.stick.x) > 0.5: f.facing = int(signf(f.inp.stick.x))
func _cut(sim: MatchSim, f: SimFighter) -> void:
	var u: Dictionary = ult.u; ult.t += 1; var t: int = ult.t
	if t == u.lock: ult.blade = sim.spawn_article(f, "great_blade", f.pos, Vector2.ZERO); ult.blade.life = 0
	if t == u.impact:
		var any := false; ult.face = f.facing
		for v: SimFighter in sim.fighters:
			var x := (v.pos.x - f.pos.x) * f.facing
			if v == f or v.untouchable() or (v.team == f.team and not sim.team_attack) or x < -u.back or x > u.reach or v.pos.y > f.pos.y + u.height or v.pos.y < f.pos.y - 12.0: continue
			var hit := SimHits.make_hit(ult.cut, "ultimate"); hit.dir = float(f.facing); hit.at = v.center(); hit.lag = u.boom - u.impact; any = true
			SimHits.strike(sim, f, v, hit, ult.blade)
			v.hitlag = int(u.boom) - int(u.impact); v.hitlag_total = v.hitlag      # the launch waits for the blast, also on the last core
		if any: sim.emit("ult_hit", {"fighter": f.index, "at": f.center()})
	if t == u.boom: fx(sim, f, "five_boom", f.pos)
	if t >= u.length: sim.remove_article(ult.blade, "done"); ult = {}; f.vars.erase("aim"); sim.emit("ult_end", {"fighter": f.index, "at": f.center()})
