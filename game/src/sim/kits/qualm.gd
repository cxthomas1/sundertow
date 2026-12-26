extends Kit
## Qualm. One late light: an image of herself, left where she stands (tap) or sent ahead (hold), that repeats her next blow once, "delay" frames later.
## Besides: she hovers, a comet falls down a line she has chosen, a lane pushes or pulls everybody in it, and an eclipse closes twice.
## All numbers: fighter.json "kit" and moves.json. "echo" in a move is the ring of its repeat; a move without it is never repeated.
## Public, f.vars: echo (ready, idle, loaded, strike, rest), rest and rest_of (frames until the light is home, and out of how many), hover (frames left), hovering,
## line and line_y (where the comet will fall, and end) while she aims, lane (1 push, -1 pull), aim (x of the ultimate).
## Things: "echo", "comet", "eclipse". What their vars mean: docs/kits/qualm/KIT.md, section 15.

const LOOSE := ["jump", "double_jump", "fall"]      # in the air and free: here a hover may begin
const NEVER := 1 << 40

var light: SimArticle = null
var comet: SimArticle = null
var rest := 0; var rest_of := 0
var rings := {}                         # move id -> the hit of its repeat
var shots := {}                         # article id -> frame on which it last hit the light
var hover := 0
var top := 0                            # frames jump has stayed down since the top of the jump
var own_press := false                  # jump pressed in the air with no jump left: hovers at once
var hold := 0                           # frames a special has been held: the light flies on, the line moves away
var line_x := 0.0
var pull := false
var moved := {}                         # things this lane has already dealt with
var first := {}                         # hit of the first closing
var ult := {}                           # {t, x, u, thing}

func setup(f: SimFighter) -> void:
	for id: String in f.data.moves:
		var m: Dictionary = f.data.moves[id]
		if not m.has("echo"): continue
		var e: Dictionary = m.echo.duplicate(); e.at = int(e.get("at", m.first_hit)); e.offset = FighterData.vec(e.offset); FighterData._clean_hit(e); e.group = 0; e.id_move = "echo"; rings[id] = e
	if f.data.moves.has("ultimate"): first = f.data.moves.ultimate.first.duplicate(); FighterData._clean_hit(first)

func reset(sim: MatchSim, f: SimFighter) -> void:
	for a: SimArticle in [light, comet, ult.get("thing")]:
		if a != null: sim.remove_article(a, "reset")
	light = null; comet = null; ult = {}; rest = 0; rest_of = 0; hold = 0; pull = false; moved.clear(); shots.clear(); top = 0; own_press = false; hover = int(f.data.kit_data.hover.frames)
	for k: String in ["line", "line_y", "lane", "aim"]: f.vars.erase(k)
	if f.vars.get("hovering", false): fx(sim, f, "hover_end", f.pos)                      # every hover that begins also ends: a sound may hang on it
	f.vars.hovering = false; _show(f)

func fx(sim: MatchSim, f: SimFighter, name: String, at: Vector2, d := {}) -> void: d.merge({"fighter": f.index, "name": "qualm_" + name, "at": at}); sim.emit("fx", d)
func _lit() -> bool: return light != null and light.alive
func _show(f: SimFighter) -> void:
	f.vars.hover = hover; f.vars.rest = rest; f.vars.rest_of = rest_of
	f.vars.echo = str(light.vars.state) if _lit() else ("rest" if rest > 0 else "ready")
## The light is gone, and its shard needs `wait` frames to come home.
func _drop(sim: MatchSim, f: SimFighter, why: String, wait: int) -> void:
	if light != null: sim.remove_article(light, why)
	light = null; rest = wait; rest_of = wait; _show(f)

# ---------- every frame
func tick(sim: MatchSim, f: SimFighter) -> void:
	if light != null and not light.alive: fx(sim, f, "break", light.pos + light.hit_offset); _drop(sim, f, "gone", int(f.data.kit_data.echo.rest_broken))      # taken away by somebody else's rules
	elif rest > 0: rest -= 1
	if comet != null and not comet.alive: comet = null
	_hover(sim, f); _show(f)
	if not ult.is_empty(): _eclipse(sim, f)

func stat(f: SimFighter, name: String, v: float) -> float:
	if not f.vars.get("hovering", false): return v
	match name:
		"gravity", "fall": return 0.0
		"air_speed": return v * float(f.data.kit_data.hover.speed)
	return v

## Jump held past the top of a jump, or pressed again when no jump is left: she stands on the air. An attack never starts it, it only keeps one that runs.
func _hover(sim: MatchSim, f: SimFighter) -> void:
	var h: Dictionary = f.data.kit_data.hover; var was: bool = f.vars.hovering; var home := f.grounded or f.ledge >= 0; var down: bool = f.inp.held[SimInput.JUMP] == 1; var free := f.state in LOOSE; var on := false
	if home: hover = int(h.frames)
	if home or not down: top = 0; own_press = false
	elif f.inp.pressed[SimInput.JUMP] and free and f.jumps_left <= 0 and not (f.state == "double_jump" and f.state_frame <= 1): own_press = true
	if hover > 0 and down and not home and not f.fast_falling and f.rise_frames == 0 and f.vel.y <= float(h.start_below):
		if free and f.vel.y <= 0.0: top += 1
		on = own_press or top > int(h.hold) if free else was and f.state == "attack" and (f.move.air or f.move.id in h.moves)
	if on:
		var top_speed: float = f.data.air_speed * float(h.speed)                              # the speed of the jump goes quickly, not within half the hover
		if absf(f.vel.x) > top_speed: f.vel.x = move_toward(f.vel.x, signf(f.vel.x) * top_speed, float(h.brake))
		f.vel.y = minf(f.vel.y, 0.0); f.inp.age[SimInput.JUMP] = -1; hover -= 1      # the press is used up, else she jumps when she lands
	if on != was: f.vars.hovering = on; fx(sim, f, "hover" if on else "hover_end", f.pos)

# ---------- moves
## Answers only, changes nothing: the CPU asks too.
func can_start(_sim: MatchSim, _f: SimFighter, slot: String) -> String: return "d_special_off" if slot == "d_special" and (_lit() or rest > 0) else slot

func move_start(_sim: MatchSim, f: SimFighter) -> void: hold = 0; pull = false; moved.clear(); _stop(f)
func move_end(_sim: MatchSim, f: SimFighter) -> void: _stop(f)
func _stop(f: SimFighter) -> void:
	for k: String in ["line", "line_y", "lane"]: f.vars.erase(k)
	if light != null: light.vel = Vector2.ZERO

func move_frame(sim: MatchSim, f: SimFighter) -> void:
	var m := f.move; var n := f.move_frame
	match m.id:
		"n_special": _aim_comet(sim, f, m, n)
		"s_special": _lane(sim, f, m, n)
		"u_special":
			if n == m.motion[0].frames[0]: fx(sim, f, "rise", f.pos)
		"d_special":
			if n == int(m.send.frame): _send(sim, f, m.send)
		"d_special_off":
			if n == int(m.call.frame): _go_dark(sim, f)
	if f.move == m and rings.has(m.id) and n == rings[m.id].at and not f.go_big and _lit() and light.vars.state == "idle": _load(sim, f, m.id)

# ---------- down: LATE LIGHT, and GO DARK
func _send(sim: MatchSim, f: SimFighter, q: Dictionary) -> void:
	if hold == 0 and light == null: _leave(sim, f)
	if not _lit(): return
	if f.inp.held[SimInput.SPECIAL] and hold < int(q.max):
		var b := sim.stage.blast; hold += 1; f.move_frame -= 1; light.vel = Vector2(f.facing * float(q.speed), 0.0); light.pos.x = clampf(light.pos.x + light.vel.x, b.l + 5.0, b.r - 5.0); light.age = 0
	else:
		light.vel = Vector2.ZERO; fx(sim, f, "sent", light.pos, {"far": hold > 0})

func _leave(sim: MatchSim, f: SimFighter) -> void:
	var t: Dictionary = f.data.kit_data.echo
	light = sim.spawn_article(f, "echo", f.pos, Vector2.ZERO); light.life = 0; light.radius = float(t.radius); light.hit_offset = FighterData.vec(t.center); light.hurt = true; light.hit_by[f.index] = NEVER; shots.clear()
	light.vars = {"state": "idle", "t": 0, "left": int(t.life), "hp": float(t.hp), "hp_max": float(t.hp), "move": "", "ring_at": Vector2.ZERO, "ring_r": 0.0, "ring_in": 0}
	fx(sim, f, "leave", f.pos)

func _go_dark(sim: MatchSim, f: SimFighter) -> void:
	if not _lit(): fx(sim, f, "empty", f.center()); return
	if light.vars.state == "strike": return                          # too late: this blow is already spent
	fx(sim, f, "dark", light.pos + light.hit_offset); _drop(sim, f, "called", int(f.data.kit_data.echo.rest_called))

## Her blow is stamped on the light. From here on everybody can see what will hit, where and when.
func _load(sim: MatchSim, f: SimFighter, id: String) -> void:
	var e: Dictionary = rings[id]; var v := light.vars
	v.state = "loaded"; v.t = -1; v.move = id; v.ring_at = Vector2(e.offset.x * light.facing, e.offset.y); v.ring_r = e.radius; v.ring_in = int(f.data.kit_data.echo.delay)
	fx(sim, f, "load", light.pos + v.ring_at, {"move": id, "radius": e.radius}); _show(f)

func article_tick(sim: MatchSim, a: SimArticle) -> void:
	var f: SimFighter = sim.fighters[a.owner]
	if a == comet: _comet_falls(sim, f, a)
	if a != light: return
	var t: Dictionary = f.data.kit_data.echo; var v := a.vars
	if v.state == "idle":
		a.facing = (1 if f.pos.x > a.pos.x else -1) if absf(f.pos.x - a.pos.x) > float(t.stand_in) else f.facing
		v.left = int(t.life) - a.age
		if v.left <= 0: fx(sim, f, "home", a.pos + a.hit_offset); _drop(sim, f, "old", int(t.rest_called)); return
	if v.state != "strike": _shot_through(sim, f, a)
	if not a.alive or v.state == "idle": return
	v.t += 1; v.ring_in = maxi(0, int(t.delay) - v.t)
	if v.t == int(t.delay):
		var e: Dictionary = rings[v.move]; v.state = "strike"; a.hurt = false; a.hit = e; a.radius = e.radius; a.hit_offset = v.ring_at      # only now: before this it is the body that can be broken
		fx(sim, f, "strike", a.pos + a.hit_offset, {"move": v.move, "radius": a.radius}); _show(f)
	elif v.t >= int(t.delay) + int(t.active): _drop(sim, f, "used", int(t.rest_used))

## Shots and rings of others break it too, each with its own damage, once per pass.
func _shot_through(sim: MatchSim, f: SimFighter, a: SimArticle) -> void:
	var c := a.pos + a.hit_offset; var near := [Vector2.ZERO, Vector2.ZERO]
	for s: SimArticle in sim.articles:
		if s.team == a.team or not s.alive or s.hitlag > 0 or s.hit.is_empty() or sim.frame - int(shots.get(s.id, -NEVER)) <= int(f.data.kit_data.echo.shot_again): continue
		if CombatMath.seg_near(s.prev_pos + s.hit_offset, s.pos + s.hit_offset, c, c, near) > (s.radius + a.radius) * (s.radius + a.radius): continue
		shots[s.id] = sim.frame; _hurt_light(sim, f, s.hit.damage)
		if not a.alive: return
func article_hurt(sim: MatchSim, a: SimArticle, by: SimFighter, hit: Dictionary) -> void:
	if a == light and by.team != a.team: _hurt_light(sim, sim.fighters[a.owner], hit.damage)
func _hurt_light(sim: MatchSim, f: SimFighter, damage: float) -> void:
	var at := light.pos + light.hit_offset; light.vars.hp -= damage
	if light.vars.hp > 0.001: fx(sim, f, "crack", at, {"left": light.vars.hp / light.vars.hp_max}); return
	fx(sim, f, "break", at); _drop(sim, f, "broken", int(f.data.kit_data.echo.rest_broken))

## A hit that topples her takes the light with it. Any hit ends the hover.
func on_hurt(sim: MatchSim, f: SimFighter, _hit: Dictionary, _a: SimFighter) -> void:
	if f.vars.hovering and f.launch_pending: f.vars.hovering = false; fx(sim, f, "hover_end", f.pos)
	if f.tumble and _lit(): fx(sim, f, "lost", light.pos + light.hit_offset); _drop(sim, f, "lost", int(f.data.kit_data.echo.rest_used))

# ---------- neutral: COLD COMET. A line, moved away while the button is held. After letting go it stays, and the comet falls down along it.
func _aim_comet(sim: MatchSim, f: SimFighter, m: Dictionary, n: int) -> void:
	var l: Dictionary = m.line; var at := int(l.hold_frame)
	if n < at or n > m.spawn.frame: return
	if n == at:
		if f.inp.held[SimInput.SPECIAL] and hold < int(l.max): hold += 1; f.move_frame -= 1
		line_x = clampf(f.pos.x + f.facing * minf(float(l.far), float(l.near) + float(l.speed) * hold), sim.stage.blast.l + 5.0, sim.stage.blast.r - 5.0)
	var from: float = f.pos.y + m.spawn.offset.y; var to := _end_of_line(sim, from, f.pos.y - float(l.below))
	if n < m.spawn.frame: f.vars.line = line_x; f.vars.line_y = to; return
	f.vars.erase("line"); f.vars.erase("line_y")
	var h: Dictionary = m.spawn.duplicate(); h.group = 0; h.id_move = "n_special"
	comet = sim.spawn_article(f, "comet", Vector2(line_x, from), Vector2(0, m.spawn.vy), h); comet.radius = m.spawn.radius; comet.life = int(m.spawn.life); comet.vars = {"floor": to, "down": 0}
	fx(sim, f, "comet_falls", comet.pos)
## The main floor under the start of the line, else `low`. Platforms do not count.
func _end_of_line(sim: MatchSim, from: float, low: float) -> float:
	for i in sim.stage.ground.size():
		var b := sim.stage.block(i)
		if line_x >= b.x and line_x <= b.y and from >= b.z: return b.z
	return low
func _comet_falls(sim: MatchSim, f: SimFighter, a: SimArticle) -> void:
	if a.vars.down > 0: a.vars.down += 1; a.hit = {}; return
	a.pos.y = maxf(a.pos.y + a.vel.y, a.vars.floor)
	if a.pos.y <= a.vars.floor: a.vars.down = 1; a.vel = Vector2.ZERO; a.life = a.age + int(f.data.moves.n_special.spawn.stay); fx(sim, f, "comet", a.pos)

# ---------- side: TIDE. Forward pushes, back pulls. Shots in the lane hang still and then go on, loose things come along with a pull.
func _lane(sim: MatchSim, f: SimFighter, m: Dictionary, n: int) -> void:
	var h: Dictionary = m.hitboxes[0]; var l: Dictionary = m.lane
	if n == int(l.turn_until): pull = f.inp.stick.x * f.facing < -float(l.back); f.vars.lane = -1 if pull else 1; fx(sim, f, "lane_pull" if pull else "lane_push", f.world(h.offset), {"to": f.world(h.offset2), "radius": h.radius})
	if n < h.frames[0] or n > h.frames[1]: return
	var a := f.world(h.offset); var b := f.world(h.offset2); var near := [Vector2.ZERO, Vector2.ZERO]
	for s: SimArticle in sim.articles.duplicate():
		if s.team == f.team or moved.has(s.id) or not s.alive: continue
		var c := s.pos + s.hit_offset
		if CombatMath.seg_near(a, b, c, c, near) > (h.radius + s.radius) * (h.radius + s.radius): continue
		if s.shot and not s.hit.is_empty(): moved[s.id] = true; s.hitlag = maxi(s.hitlag, int(l.hold_shots)); fx(sim, f, "held", c, {"article": s.id})
		elif pull and s.hurt and s.hit.is_empty():
			moved[s.id] = true; s.hit_by[f.index] = sim.frame; var hit := SimHits.make_hit(h, m.id); hit.dir = float(-f.facing); hit.at = c; sim.fighters[s.owner].kit.article_hurt(sim, s, f, hit)

func modify_hit(_sim: MatchSim, f: SimFighter, hit: Dictionary, _v: SimFighter) -> void:
	if pull and hit.article < 0 and hit.id == "s_special": hit.dir = float(-f.facing)
## Pulled people still look at her.
func on_hit(_sim: MatchSim, f: SimFighter, hit: Dictionary, v: SimFighter) -> void:
	if pull and hit.id == "s_special" and v.state == "hurt": v.facing = -f.facing

# ---------- ultimate: SECOND ECLIPSE. Two halves of a moon close, hold everybody between them, open, and close again, harder.
func ultimate_frame(sim: MatchSim, f: SimFighter) -> void:
	var u: Dictionary = f.move.ultimate; var n := f.move_frame; var g := sim.stage.block(0); var lo := g.x + float(u.aim_edge); var hi := sim.stage.block(sim.stage.ground.size() - 1).y - float(u.aim_edge)
	f.vel = Vector2.ZERO
	if n == 1: f.invuln = 0
	if n == u.startup and not sim.cinema.is_empty(): f.move_frame -= 1; return      # another ultimate has just started: this one waits
	if n == u.startup:
		ult = {"t": n - 1, "x": clampf(f.pos.x + f.facing * float(u.aim_from), lo, hi), "u": u, "thing": null}; f.vars.aim = ult.x; f.invuln = int(u.safe_until) - u.startup + 1
		sim.emit("ult_start", {"fighter": f.index, "at": f.center(), "name": u.name}); sim.start_cinema(f, u.name, u.freeze)
	elif n > u.startup + u.freeze and n < u.lock and not ult.is_empty(): ult.x = clampf(ult.x + f.inp.stick.x * float(u.aim_speed), lo, hi); f.vars.aim = ult.x

func _eclipse(sim: MatchSim, f: SimFighter) -> void:
	var u: Dictionary = ult.u; ult.t += 1; var t: int = ult.t; var y := sim.stage.block(0).z; var at := Vector2(ult.x, y); var again := int(u.again)
	if t == u.lock:
		ult.thing = sim.spawn_article(f, "eclipse", at, Vector2.ZERO); ult.thing.life = 0; ult.thing.vars = {"gap": float(u.rise), "part": 0, "radius": float(u.radius), "height": float(u.height)}; fx(sim, f, "ult_rise", at, {"radius": u.radius})
	var a: SimArticle = ult.thing
	if a != null: a.vars.gap = _gap(u, t); a.vars.part = 0 if t < u.impact else (1 if t < again else 2)
	if t == u.impact or t == again:
		var any := false; fx(sim, f, "ult_clap", at, {"second": t == again, "radius": u.radius})
		for v: SimFighter in sim.fighters:
			if v == f or v.untouchable() or (v.team == f.team and not sim.team_attack) or absf(v.pos.x - at.x) > float(u.radius) or v.pos.y > y + float(u.height) or v.pos.y < y - float(u.under): continue
			var hit := SimHits.make_hit(first if t == u.impact else f.data.moves.ultimate.stomp, "ultimate"); hit.dir = signf(v.pos.x - at.x) if absf(v.pos.x - at.x) > 0.5 else float(f.facing); hit.at = v.center(); hit.article = a.id; any = true
			if t == u.impact: hit.lag = again - u.impact + 1                 # held until the second closing
			SimHits.strike(sim, f, v, hit, a)
		a.hitlag = 0
		if any: sim.emit("ult_hit", {"fighter": f.index, "at": at, "second": t == again})
	if t >= u.length: sim.remove_article(a, "done"); ult = {}; f.vars.erase("aim"); sim.emit("ult_end", {"fighter": f.index, "at": f.center()})
## How far each half stands from the middle: rises far out, closes, opens half, closes, opens.
static func _gap(u: Dictionary, t: int) -> float:
	var far := float(u.rise); var again := int(u.again)
	if t <= u.impact: return far * (1.0 - pow(clampf((t - u.lock) / float(u.impact - u.lock), 0.0, 1.0), 3.0))
	var k: float = (t - u.impact) / float(again - u.impact)
	if t <= again: return far * 0.5 * (smoothstep(0.1, 0.5, k) - pow(clampf((k - 0.7) / 0.3, 0.0, 1.0), 3.0))
	return far * smoothstep(0.3, 1.0, (t - again) / float(u.length - again))
