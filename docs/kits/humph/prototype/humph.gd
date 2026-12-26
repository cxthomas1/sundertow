extends Kit
var clean := false; var links := 0
## Working draft of the kit for the programmer: proves that docs/kits/humph runs with the shared `shot` field and otherwise with the hooks of kit.gd. Not product code.
var rest := 0; var held := 0; var over := 0; var turns := 0; var flown := 0; var V := Vector2.ZERO
var jet: SimArticle = null; var hatch: SimArticle = null; var flare: SimArticle = null; var ult := {}
func kd(f: SimFighter) -> Dictionary: return f.data.kit_data
func fx(sim: MatchSim, f: SimFighter, n: String, at: Vector2) -> void: sim.emit("fx", {"fighter": f.index, "name": n, "at": at})
func gone(sim: MatchSim, a: SimArticle, why: String) -> void:
	if a != null and a.alive: sim.remove_article(a, why)
func reset(sim: MatchSim, f: SimFighter) -> void:
	for a: SimArticle in sim.articles:
		if a.owner == f.index: gone(sim, a, "reset")
	jet = null; hatch = null; flare = null; ult = {}; rest = 0; held = 0; over = 0; turns = 0; flown = 0; f.vars.tank = float(kd(f).tank_respawn); f.vars.red = 0; f.vars.dish = "pack"; f.vars.lane = 0; f.vars.erase("aim")
func pay(f: SimFighter, n: float) -> void: f.vars.tank = maxf(0.0, f.vars.tank - n); rest = 0
func can_start(_sim: MatchSim, f: SimFighter, slot: String) -> String:
	var m: Dictionary = f.data.moves.get(slot, {}); var t: float = f.vars.tank
	if slot == "n_special" and t < m.fuel: return "n_special_dry"
	if slot == "u_special" and t < m.flight.min_tank: return "u_special_dry"
	if kd(f).air_dry.has(slot) and t < m.fuel: return kd(f).air_dry[slot]
	return slot
func on_hit(_sim: MatchSim, f: SimFighter, h: Dictionary, _v: SimFighter) -> void:
	if h.article < 0 and str(h.id) == str(f.move.get("id", "")): clean = true
func move_start(_sim: MatchSim, f: SimFighter) -> void:
	clean = false
	held = 0; over = 0; turns = 0; flown = 0; f.vars.lane = 0; f.vars.dish = "hand" if f.move.heavy else "pack"
	if f.move.has("burst"): f.percent += f.move.burst.damage; f.vars.tank = float(f.move.burst.tank_left); f.vel = Vector2.ZERO; fx(_sim, f, "humph_burst", f.center())
func move_end(sim: MatchSim, f: SimFighter) -> void:
	gone(sim, jet, "off"); jet = null; f.vars.red = 0; f.vars.dish = "pack"
func special_held(f: SimFighter) -> bool: return f.inp.held[SimInput.SPECIAL] == 1
func move_frame(sim: MatchSim, f: SimFighter) -> void:
	var m := f.move; var n := f.move_frame; var id: String = m.id; var fo: Dictionary = kd(f).afterburn
	if clean and id in fo.moves and links < int(fo.max) and not f.grounded and f.vars.tank >= f.data.moves.u_special.flight.min_tank and f.inp.fresh(SimInput.SPECIAL, sim.rules) and f.inp.dir[SimInput.SPECIAL].y >= 0.5:
		f.inp.use(SimInput.SPECIAL)
		if SimMoves.start(sim, f, "u_special"): links += 1; fx(sim, f, "humph_afterburn", f.center()); return
	if id in ["n_special", "n_special_up", "n_special_dn"]: _tap(sim, f, n); m = f.move; id = m.id
	if id == "u_special": _fly(sim, f, m.flight, n)
	elif id == "d_special": _pump(sim, f, m.pump, n)
	elif id == "s_special": _hatch(sim, f, m, n)
	if m.has("recoil") and n == int(m.recoil.frame) and f.move == m:
		if m.has("fuel"): pay(f, m.fuel)
		if m.has("spawn"): _shoot(sim, f, m)
		if f.grounded: f.vel.x += float(m.recoil.get("ground", 0.0)) * f.facing
		else:
			f.vel.x += float(m.recoil.vx) * f.facing; var up := float(m.recoil.vy); f.fast_falling = false
			f.vel.y = maxf(f.vel.y, 0.0) + up if up > 0.0 else f.vel.y + up
func _tap(sim: MatchSim, f: SimFighter, n: int) -> void:
	var base: Dictionary = f.data.moves.n_special
	if n < int(base.aim.frame) or n >= base.spawn.frame: return
	var y := f.inp.stick.y; f.vars.lane = 1 if y > 0.4 else (-1 if y < -0.4 and not f.grounded else 0)
	f.move = f.data.moves[base.aim.up if f.vars.lane == 1 else (base.aim.down if f.vars.lane == -1 else "n_special")]
	var h: Dictionary = base.hold; var full: bool = f.vars.tank >= f.data.moves[h.into].fuel and (flare == null or not flare.alive)
	if n != int(h.at) or not full: return
	if special_held(f) and held < int(h.max): held += 1; f.move_frame -= 1; f.vars.red = 1 if held >= int(h.full) else 0
	elif held >= int(h.full): SimMoves.start(sim, f, h.into)
	if held == int(h.full): fx(sim, f, "humph_flare_ready", f.center())
func _shoot(sim: MatchSim, f: SimFighter, m: Dictionary) -> void:
	var s: Dictionary = m.spawn; var h := s.duplicate(); h.id_move = "n_special"; h.group = 0
	var a := sim.spawn_article(f, s.kind, f.world(s.offset), Vector2(s.vx * f.facing, s.vy), h); a.shot = true; a.life = int(s.life); a.radius = s.radius
	if s.kind == "flare": a.hurt = true; a.hit_by[f.index] = 1 << 30; flare = a
	fx(sim, f, "humph_shot" if s.kind == "ray_shot" else "humph_flare", a.pos)
func _fly(sim: MatchSim, f: SimFighter, q: Dictionary, n: int) -> void:
	var a := int(q.start); var b := int(q.loop[1])
	if n < a: f.vel *= 0.8; return
	if n == a and flown == 0:
		SimMotion.leave_ground(f); pay(f, q.cost_start); var go := f.inp.stick if f.inp.stick.length() >= sim.rules.stick_dead else Vector2(0, 1); V = Vector2(f.vel.x * 0.5, 0.0) + go * float(q.kick); var s: Dictionary = f.move.spawn; var h := s.duplicate(); h.id_move = "u_special"; h.group = 0
		jet = sim.spawn_article(f, "jet", f.center(), Vector2.ZERO, h); jet.life = 0; jet.radius = s.radius; fx(sim, f, "humph_ignite", f.pos)
	if n > b: V.y = minf(V.y, q.carry_up) - 0.06; f.vel = V; return
	flown += 1; pay(f, q.cost); var st := f.inp.stick; var want := st * float(q.speed) if st.length() >= sim.rules.stick_dead else Vector2(0, -0.1)
	V = V.move_toward(want, q.accel)
	if f.pos.y > float(q.ceiling): V.y = minf(V.y, 0.0)
	f.vel = V
	if f.vars.tank <= 0.0: fx(sim, f, "humph_dry", f.pos); f.set_state("special_fall"); f.fall_lag = int(q.dry_lag); f.vel.y = minf(f.vel.y, q.carry_up); return
	if flown < int(q.min_frames): return
	var b2 := f.inp.newest([SimInput.ATTACK, SimInput.CSTICK, SimInput.JUMP, SimInput.SHIELD])
	if b2 >= 0 and f.inp.age[b2] <= 3: f.set_state("fall"); f.vel.y = minf(f.vel.y, q.carry_up); return
	if not special_held(f): f.move_frame = b; gone(sim, jet, "off"); fx(sim, f, "humph_cut", f.pos); return
	if n == b: f.move_frame = int(q.loop[0]) - 1
func land(_sim: MatchSim, f: SimFighter) -> void:
	if f.move.get("id") == "u_special" and flown > 3: f.set_state("land", f.data.moves.u_special.landing_lag)
func _pump(sim: MatchSim, f: SimFighter, c: Dictionary, n: int) -> void:
	var a := int(c.loop[0]); var b := int(c.loop[1])
	if n < a or n > b: return
	f.vars.tank = minf(float(kd(f).tank_max), f.vars.tank + float(c.ground if f.grounded else c.air)); f.vars.red = 1 if f.vars.tank >= c.red else 0; rest = 0
	if f.vars.tank >= float(kd(f).tank_max): over += 1
	if over > int(c.grace): SimMoves.start(sim, f, c.burst); return
	if not special_held(f) and (turns >= 1 or over > 0): f.move_frame = int(c.neat) - 1 if over > 0 else b; return
	if n == b: turns += 1; if special_held(f): f.move_frame = a - 1
func _hatch(sim: MatchSim, f: SimFighter, m: Dictionary, n: int) -> void:
	var d: Dictionary = m.hatch
	if n == int(d.frame): hatch = sim.spawn_article(f, "hatch", f.world(FighterData.vec(d.offset)), Vector2.ZERO); hatch.life = int(d.life)
	if n < int(d.reflect[0]) or n > int(d.reflect[1]): return
	for a: SimArticle in sim.articles.duplicate():
		if not (a.shot and not a.hurt and a.owner != f.index and a.team != f.team and a.alive): continue
		for p: Vector2 in [a.pos + a.hit_offset, a.pos + a.hit_offset + a.vel * 0.5, a.pos + a.hit_offset + a.vel]:
			var l := Vector2((p.x - f.pos.x) * f.facing, p.y - f.pos.y)
			if l.x < d.reach[0] - a.radius or l.x > d.reach[1] + a.radius or l.y < d.height[0] or l.y > d.height[1]: continue
			var h := a.hit.duplicate(); h.damage *= d.mult; h.id_move = "s_special"; var v := Vector2(absf(a.vel.x) * f.facing, -a.vel.y) * 1.2; var kind := a.kind; gone(sim, a, "hatch")
			var r := sim.spawn_article(f, "returned", p, v, h); r.shot = true; r.radius = a.radius; r.life = maxi(40, a.life - a.age); r.gravity = a.gravity; r.drag = a.drag; r.vars.look = kind; fx(sim, f, "humph_return", p); break
func tick(sim: MatchSim, f: SimFighter) -> void:
	var q := kd(f)
	if jet != null and not jet.alive: jet = null
	if hatch != null and not hatch.alive: hatch = null
	if flare != null and not flare.alive: flare = null
	if f.grounded or f.ledge >= 0 or f.state == "hurt": links = 0
	if not f.grounded or f.state == "hurt": rest = 0
	else:
		rest += 1
		if rest > int(q.rest_frames) and f.vars.tank < q.rest_cap: f.vars.tank = minf(q.rest_cap, f.vars.tank + q.rest_gain)
	if not ult.is_empty(): _ult(sim, f)
func on_hurt(sim: MatchSim, f: SimFighter, _h: Dictionary, _a: SimFighter) -> void:
	if f.tumble and f.vars.tank > kd(f).leak_floor: f.vars.tank = maxf(kd(f).leak_floor, f.vars.tank - kd(f).leak); fx(sim, f, "humph_leak", f.center())
func article_tick(sim: MatchSim, a: SimArticle) -> void:
	var f: SimFighter = sim.fighters[a.owner]
	match a.kind:
		"jet":
			var d := V.normalized() if V.length() > 0.3 else Vector2.UP * -1.0
			var s: Dictionary = f.data.moves.u_special.spawn; a.pos = f.world(s.offset) - d * float(s.dist); a.vel = -d
			if a.age % int(s.rehit) == 0: a.hits.clear()
		"ray_shot", "flare", "returned":
			a.vel.y -= a.gravity; a.vel.x *= a.drag; var y := a.pos.y; a.pos += a.vel; var g := sim.stage.below(a.pos.x, y)
			if a.vel.y < 0.0 and g.x > SimFighter.NOWHERE and a.pos.y <= g.y + 0.5: gone(sim, a, "floor")
func article_hit(sim: MatchSim, a: SimArticle, _v: SimFighter, _b: bool) -> void:
	if a.kind == "jet": a.hitlag = 0
	elif a.kind != "hatch": gone(sim, a, "hit")
func article_hurt(sim: MatchSim, a: SimArticle, by: SimFighter, hit: Dictionary) -> void:
	if a.kind == "flare" and by.index != a.owner and by.team != a.team and hit.damage >= kd(sim.fighters[a.owner]).pop_damage: fx(sim, by, "humph_pop", a.pos); gone(sim, a, "popped")
func ultimate_frame(sim: MatchSim, f: SimFighter) -> void:
	var u: Dictionary = f.move.ultimate; var n := f.move_frame; f.vel = Vector2.ZERO
	if n == u.startup and not sim.cinema.is_empty(): f.move_frame -= 1; return
	if n == u.startup:
		ult = {"t": n, "x": clampf(f.pos.x + f.facing * u.start_ahead, -70.0, 70.0), "u": u, "fall": []}; f.vars.aim = ult.x; f.invuln = u.impact - u.startup + 1
		sim.emit("ult_start", {"fighter": f.index, "at": f.center(), "name": u.name}); sim.start_cinema(f, u.name, u.freeze)
	elif n > u.startup + u.freeze and n < u.lock and not ult.is_empty(): ult.x = clampf(ult.x + f.inp.stick.x * u.aim_speed, -80.0, 80.0); f.vars.aim = ult.x
func _ult(sim: MatchSim, f: SimFighter) -> void:
	var u: Dictionary = ult.u; ult.t += 1; var t: int = ult.t; var mv: Dictionary = f.data.moves.ultimate
	if not sim.cinema.is_empty(): return
	for i in u.marks.size():
		if t == int(u.marks[i]): ult.fall.append({"x": ult.x, "at": t + int(u.mark_frames), "r": u.mark_radius, "hit": mv.mark, "h": u.mark_height})
	if t == u.lock: ult.fall.append({"x": ult.x, "at": u.impact, "r": u.radius, "hit": mv.stomp, "h": u.height})
	for d: Dictionary in ult.fall:
		if d.at != t: continue
		for v: SimFighter in sim.fighters:
			if v == f or v.untouchable() or absf(v.pos.x - d.x) > d.r or v.pos.y > d.h or v.pos.y < -10.0: continue
			var hit := SimHits.make_hit(d.hit, "ultimate"); hit.dir = signf(v.pos.x - d.x) if absf(v.pos.x - d.x) > 0.5 else float(f.facing); hit.at = v.center(); SimHits.strike(sim, f, v, hit, null); f.hitlag = 0
	if t >= u.length: ult = {}; f.vars.erase("aim"); sim.emit("ult_end", {"fighter": f.index, "at": f.center()})
