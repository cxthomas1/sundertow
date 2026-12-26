extends Kit
## PROTOTYPE (scratch folder only). Qualm: one light left behind that repeats her next attack, a short hover, a falling press, a lane that pushes or pulls.

var light: SimArticle = null
var rest := 0
var hover := 0
var line := 0                           # frames the plumb line was pushed out
var pull := false
var held := {}                          # shots already stopped by this lane
var top := 0                            # frames the jump button has stayed down since the top of the jump
var own_press := false                  # pressed while falling with no jump left: hovers at once
var shots := {}                         # article id -> frame it last hit the light
var ult := {}
var _echo := {}

func setup(f: SimFighter) -> void:
	for id: String in f.data.moves:
		var m: Dictionary = f.data.moves[id]
		if m.has("echo"): var e: Dictionary = m.echo.duplicate(); e.at = int(e.get("at", m.first_hit)); e.offset = FighterData.vec(e.offset); FighterData._clean_hit(e); e.group = 0; e.id_move = "echo"; _echo[id] = e

func reset(sim: MatchSim, f: SimFighter) -> void:
	_drop(sim, "reset", 0); ult = {}; hover = int(f.data.kit_data.hover.frames); f.vars.erase("aim"); f.vars.erase("line"); _show(f, false)
func fx(sim: MatchSim, f: SimFighter, n: String, at: Vector2, d := {}) -> void: d.merge({"fighter": f.index, "name": "qualm_" + n, "at": at}); sim.emit("fx", d)
func _drop(sim: MatchSim, why: String, wait: int) -> void:
	if light != null: sim.remove_article(light, why)
	light = null; rest = wait
func _show(f: SimFighter, on: bool) -> void:
	f.vars.hovering = on; f.vars.hover = hover; f.vars.rest = rest
	f.vars.echo = ("rest" if rest > 0 else "ready") if light == null else str(light.vars.state)

func stat(f: SimFighter, n: String, v: float) -> float:
	if not f.vars.get("hovering", false): return v
	match n:
		"gravity", "fall": return 0.0
		"air_speed": return v * f.data.kit_data.hover.speed
	return v

func tick(sim: MatchSim, f: SimFighter) -> void:
	var h: Dictionary = f.data.kit_data.hover; var was: bool = f.vars.get("hovering", false); var on := false
	if rest > 0: rest -= 1
	if light != null and not light.alive: _drop(sim, "gone", int(f.data.kit_data.echo.rest_broken))      # another kit has removed it
	if f.grounded or f.ledge >= 0: hover = int(h.frames)
	var free := f.state in ["jump", "double_jump", "fall"]
	if f.grounded or f.ledge >= 0 or not f.inp.held[SimInput.JUMP]: top = 0; own_press = false
	if f.inp.pressed[SimInput.JUMP] and free and f.jumps_left <= 0 and not (f.state == "double_jump" and f.state_frame <= 1): own_press = true
	if hover > 0 and not f.grounded and f.ledge < 0 and f.inp.held[SimInput.JUMP] and not f.fast_falling and f.rise_frames == 0 and f.vel.y <= h.start_below:
		if free and f.vel.y <= 0.0: top += 1
		on = (free and (own_press or top > int(h.hold))) or (was and f.state == "attack" and (f.move.air or f.move.id in h.moves))
	if on: f.vel.y = minf(f.vel.y, 0.0); f.inp.age[SimInput.JUMP] = -1; hover -= 1
	if on != was: fx(sim, f, "hover" if on else "hover_end", f.pos)
	_show(f, on)
	if not ult.is_empty(): _clap(sim, f)

func can_start(_sim: MatchSim, _f: SimFighter, slot: String) -> String:
	return "d_special_off" if slot == "d_special" and (light != null or rest > 0) else slot

func move_start(_sim: MatchSim, f: SimFighter) -> void: line = 0; pull = false; held.clear(); f.vars.erase("line")
func move_end(_sim: MatchSim, f: SimFighter) -> void: f.vars.erase("line"); f.vars.erase("lane")

func move_frame(sim: MatchSim, f: SimFighter) -> void:
	var m := f.move; var n := f.move_frame; var T: Dictionary = f.data.kit_data.echo
	match m.id:
		"n_special": _line(sim, f, m, n)
		"s_special": _lane(sim, f, m, n)
		"u_special":
			if n == m.motion[0].frames[0]: fx(sim, f, "rise", f.pos)
		"d_special":
			var q: Dictionary = m.send
			if n == int(q.frame):
				if light == null and line == 0:
					light = sim.spawn_article(f, "echo", f.pos, Vector2.ZERO); shots.clear(); light.life = 0; light.radius = T.radius; light.hit_offset = FighterData.vec(T.center); light.hurt = true
					light.hit_by[f.index] = 1 << 40; light.vars = {"state": "idle", "t": 0, "move": "", "hp": float(T.hp)}; fx(sim, f, "leave", f.pos)
				if light != null and f.inp.held[SimInput.SPECIAL] and line < int(q.max): line += 1; light.pos.x += f.facing * q.speed; light.age = 0; f.move_frame -= 1
		"d_special_off":
			if n == int(m.call.frame):
				fx(sim, f, "dark", f.center())
				if light != null: _drop(sim, "called", int(T.rest_called))
	if _echo.has(m.id) and n == _echo[m.id].at and light != null and light.vars.state == "idle":
		light.vars.merge({"state": "loaded", "t": 0, "move": m.id}, true); fx(sim, f, "load", light.pos, {"move": m.id, "radius": _echo[m.id].radius})

# ---------- N: a plumb line, pushed out while the button is held, then the press comes down along it
func _line(sim: MatchSim, f: SimFighter, m: Dictionary, n: int) -> void:
	var l: Dictionary = m.line; var at := int(l.hold_frame)
	if n == at and f.inp.held[SimInput.SPECIAL] and line < int(l.max): line += 1; f.move_frame -= 1
	if n >= at - 1 and n < m.spawn.frame: f.vars.line = f.pos.x + f.facing * minf(l.far, l.near + l.speed * line)
	if n == m.spawn.frame:
		var h: Dictionary = m.spawn.duplicate(); h.group = 0; h.id_move = "n_special"
		var a := sim.spawn_article(f, "comet", Vector2(f.vars.line, f.pos.y + m.spawn.offset.y), Vector2(0, m.spawn.vy), h); a.radius = m.spawn.radius; a.life = 40
		var g := sim.stage.block(0); var over: bool = a.pos.x > g.x and a.pos.x < sim.stage.block(sim.stage.ground.size() - 1).y; a.vars = {"floor": g.z if over and f.pos.y > g.z - 1.0 else f.pos.y - l.below, "down": 0}; f.vars.erase("line")

# ---------- S: the lane. Forward pushes, back pulls. Shots in it hang still, loose things are moved.
func _lane(sim: MatchSim, f: SimFighter, m: Dictionary, n: int) -> void:
	if n == int(m.lane.turn_until): pull = f.inp.stick.x * f.facing < -0.5; f.vars.lane = -1 if pull else 1; fx(sim, f, "lane_pull" if pull else "lane_push", f.world(m.hitboxes[0].offset))
	var h: Dictionary = m.hitboxes[0]
	if n < h.frames[0] or n > h.frames[1]: return
	var a := f.world(h.offset); var b := f.world(h.offset2); var near := [Vector2.ZERO, Vector2.ZERO]
	for s: SimArticle in sim.articles:
		if s.team == f.team or held.has(s.id) or not s.alive: continue
		var c := s.pos + s.hit_offset
		if CombatMath.seg_near(a, b, c, c, near) > (h.radius + s.radius) * (h.radius + s.radius): continue
		held[s.id] = true
		if s.shot and not s.hit.is_empty(): s.hitlag = int(m.lane.hold_shots); fx(sim, f, "held", c)
		elif s.hurt and not s.shot and s.hit.is_empty() and pull:
			s.hit_by[f.index] = sim.frame; var hit := SimHits.make_hit(h, m.id); hit.dir = float(-f.facing); hit.at = c; sim.fighters[s.owner].kit.article_hurt(sim, s, f, hit)

func modify_hit(_sim: MatchSim, f: SimFighter, hit: Dictionary, _v: SimFighter) -> void:
	if pull and hit.article < 0 and hit.id == "s_special": hit.dir = float(-f.facing)
func on_hit(_sim: MatchSim, f: SimFighter, hit: Dictionary, v: SimFighter) -> void:
	if pull and hit.id == "s_special" and v.state == "hurt": v.facing = -f.facing

# ---------- the light
func on_hurt(sim: MatchSim, f: SimFighter, _hit: Dictionary, _a: SimFighter) -> void:
	if light != null and f.tumble: fx(sim, f, "lost", light.pos); _drop(sim, "lost", int(f.data.kit_data.echo.rest_used)); _show(f, false)

func article_tick(sim: MatchSim, a: SimArticle) -> void:
	var f: SimFighter = sim.fighters[a.owner]; var T: Dictionary = f.data.kit_data.echo
	if a.kind == "comet":
		if a.vars.down > 0: a.vars.down += 1; a.hit = {}; a.life = mini(a.life, a.age + 6); return
		a.pos.y = maxf(a.pos.y + a.vel.y, a.vars.floor)
		if a.pos.y <= a.vars.floor: a.vars.down = 1; fx(sim, f, "comet", a.pos)
		return
	if a != light: return
	if a.vars.state == "idle":
		a.facing = (1 if f.pos.x > a.pos.x else -1) if absf(f.pos.x - a.pos.x) > 6.0 else f.facing
		if a.age > int(T.life): fx(sim, f, "home", a.pos); _drop(sim, "old", int(T.rest_called)); return
		_shot_through(sim, f, a); return
	if a.vars.state == "loaded" and a.vars.t < int(T.delay): _shot_through(sim, f, a)
	if a != light: return
	a.vars.t += 1; var t: int = a.vars.t; var e: Dictionary = _echo[a.vars.move]
	if t == int(T.delay): a.vars.state = "strike"; a.hurt = false; a.hit = e; a.radius = e.radius; a.hit_offset = Vector2(e.offset.x * a.facing, e.offset.y); fx(sim, f, "strike", a.pos + a.hit_offset, {"move": a.vars.move, "radius": a.radius})
	elif t >= int(T.delay) + int(T.active): _drop(sim, "used", int(T.rest_used))

## Shots of others break it too.
func _shot_through(sim: MatchSim, f: SimFighter, a: SimArticle) -> void:
	for s: SimArticle in sim.articles:
		if s.team != a.team and s.alive and s.hitlag == 0 and not s.hit.is_empty() and sim.frame - int(shots.get(s.id, -99)) > 12 and (s.pos + s.hit_offset).distance_to(a.pos + a.hit_offset) <= s.radius + a.radius:
			shots[s.id] = sim.frame; _damage(sim, f, a, s.hit.damage)
			if not a.alive: return
func _broken(sim: MatchSim, f: SimFighter, a: SimArticle) -> void: fx(sim, f, "break", a.pos + a.hit_offset); _drop(sim, "broken", int(f.data.kit_data.echo.rest_broken))
func article_hurt(sim: MatchSim, a: SimArticle, by: SimFighter, hit: Dictionary) -> void:
	if a != light or by.team == a.team: return
	_damage(sim, sim.fighters[a.owner], a, hit.damage)
func _damage(sim: MatchSim, f: SimFighter, a: SimArticle, d: float) -> void:
	a.vars.hp -= d
	if a.vars.hp <= 0.0: _broken(sim, f, a)
	else: fx(sim, f, "crack", a.pos + a.hit_offset)

# ---------- ultimate: two brackets close, hold, and close again
func ultimate_frame(sim: MatchSim, f: SimFighter) -> void:
	var u: Dictionary = f.move.ultimate; var n := f.move_frame
	f.vel = Vector2.ZERO
	if n == 1: f.invuln = 0
	if n == u.startup and not sim.cinema.is_empty(): f.move_frame -= 1; return
	if n == u.startup:
		ult = {"t": n, "x": clampf(f.pos.x + f.facing * 34.0, -66.0, 66.0), "u": u}; f.vars.aim = ult.x; f.invuln = int(u.safe_until) - u.startup + 1; FighterData._clean_hit(f.move.first)
		sim.emit("ult_start", {"fighter": f.index, "at": f.center(), "name": u.name}); sim.start_cinema(f, u.name, u.freeze)
	elif n > u.startup + u.freeze and n < u.lock and not ult.is_empty():
		var g := sim.stage.block(0); ult.x = clampf(ult.x + f.inp.stick.x * u.aim_speed, g.x + 14.0, sim.stage.block(sim.stage.ground.size() - 1).y - 14.0); f.vars.aim = ult.x

func _clap(sim: MatchSim, f: SimFighter) -> void:
	var u: Dictionary = ult.u; ult.t += 1; var t: int = ult.t; var y := sim.stage.block(0).z
	if t == u.lock: fx(sim, f, "ult_rise", Vector2(ult.x, y), {"radius": u.radius})
	if t == u.impact or t == int(u.again):
		var first: bool = t == u.impact; var any := false; fx(sim, f, "ult_clap", Vector2(ult.x, y), {"second": not first, "radius": u.radius})
		for v: SimFighter in sim.fighters:
			if v == f or v.untouchable() or (v.team == f.team and not sim.team_attack) or absf(v.pos.x - ult.x) > u.radius or v.pos.y > y + u.height or v.pos.y < y - 10.0: continue
			var hit := SimHits.make_hit(f.data.moves.ultimate.first if first else f.data.moves.ultimate.stomp, "ultimate"); hit.dir = signf(v.pos.x - ult.x) if absf(v.pos.x - ult.x) > 0.5 else float(f.facing); hit.at = v.center(); any = true
			if first: hit.lag = int(u.again) - int(u.impact) + 1
			SimHits.strike(sim, f, v, hit); f.hitlag = 0
		if any: sim.emit("ult_hit", {"fighter": f.index, "at": Vector2(ult.x, y)})
	if t >= u.length: ult = {}; f.vars.erase("aim"); sim.emit("ult_end", {"fighter": f.index, "at": f.center()})
