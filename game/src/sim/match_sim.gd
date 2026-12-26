class_name MatchSim
extends RefCounted
## One match. tick() with one InputFrame per fighter moves it 1/60 s. No nodes, no pictures, no sound, no Input.
## Frame order: README.md in this folder.

var frame := 0
var phase := "ready"                    # ready, fight, over, done
var winner := -1
var winner_team := -1
var time_left := 0                      # frames, 0 with no time limit
var fighters: Array[SimFighter] = []
var articles: Array[SimArticle] = []
var stage: SimStage
var events: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()
var cinema := {}                        # {owner, name, frame, length} while an ultimate has frozen the others
var rules: SimRules
var launch_rate := 1.0
var team_attack := false
var sudden_death := false
var endless := false                    # stocks 0: practice, nobody is ever out
var timed := false
var practice: SimPractice = null          # training, null in a normal match
var phase_left := 0
var _next_id := 1
var _neutral := InputFrame.new()

func setup(cfg: Dictionary) -> void:
	rules = SimRules.get_rules(); rng.seed = int(cfg.get("seed", 1)); launch_rate = float(cfg.get("launch_rate", 1.0)); team_attack = bool(cfg.get("team_attack", false))
	stage = SimStage.load_id(cfg.get("stage", "test_flat")) if not (cfg.get("stage") is Dictionary) else SimStage.from_dict("custom", cfg.stage)
	time_left = int(cfg.get("time_sec", 0)) * 60; timed = time_left > 0; endless = int(cfg.get("stocks", 3)) <= 0
	frame = 0; winner = -1; winner_team = -1; cinema = {}; events.clear(); articles.clear(); fighters.clear(); sudden_death = false; _next_id = 1
	var list: Array = cfg.fighters
	for i in list.size():
		var c: Dictionary = list[i]; var f := SimFighter.new()
		f.index = i; f.id = c.id; f.data = FighterData.get_for(c.id); f.palette = int(c.get("palette", i)); f.team = int(c.get("team", i)); f.cpu_level = int(c.get("cpu_level", 0))
		f.stocks = int(cfg.get("stocks", 3)); f.kit = Kit.make(c.id); f.vars = f.data.raw.get("vars", {}).duplicate(true); f.kit.setup(f)
		fighters.append(f)
	for f in fighters: place(f, stage.spawns[f.index % stage.spawns.size()])
	practice = null
	if cfg.has("practice"): practice = SimPractice.new(); practice.fill_meter = bool(cfg.practice.get("fill_meter", false)); practice.setup(self, list)
	_ready_phase(int(cfg.get("ready", rules.ready_frames)))

## Stand f at a start place, fresh.
func place(f: SimFighter, at: Vector2) -> void:
	var s := stage.below(at.x, at.y + 1.0)
	f.percent = f.percent if not sudden_death else rules.sudden_death_percent
	f.pos = Vector2(at.x, s.y); f.prev_pos = f.pos; f.vel = Vector2.ZERO; f.kb_vel = Vector2.ZERO; f.dead = false; f.respawn = 0; f.shield = rules.shield_max
	f.hitlag = 0; f.hitstun = 0; f.launch_pending = false; f.tumble = false; f.invuln = 0; f.big = 1.0; f.ledge = -1; f.grab_target = -1; f.grabbed_by = -1; f.rot = 0.0
	SimMotion.stand_on(f, int(s.x), s.y); f.facing = 1 if at.x < 0.0 or (at.x == 0.0 and f.index % 2 == 0) else -1
	f.kit.reset(self, f); f.refresh_air(); f.set_state("entrance"); SimAnim.update(self, f)

func _ready_phase(n: int) -> void:
	phase = "ready"; phase_left = n
	if n <= 0: _begin()
func _begin() -> void:
	phase = "fight"
	for f in fighters:
		if f.state == "entrance": f.set_state("idle")
	emit("match_start", {})

func emit(type: String, d: Dictionary) -> void: d["type"] = type; events.append(d)

func tick(inputs: Array) -> void:
	events.clear()
	if phase == "done": return
	frame += 1
	if phase == "ready":
		for f in fighters:
			f.inp.update(_input(inputs, f), rules); f.inp.clear()
			if f.state == "entrance": f.state_frame += 1; SimAnim.update(self, f)
		phase_left -= 1
		if phase_left <= 0: _begin()
		return
	if phase == "over":
		phase_left -= 1
		if phase_left <= 0: phase = "done"; return
		if phase_left % maxi(1, rules.over_slow) != 0: return          # the last seconds run slower
		_step([]); return
	_step(inputs)
	if practice != null: practice.tick(self)
	if cinema.is_empty(): _end_check()

func _input(inputs: Array, f: SimFighter) -> InputFrame:
	var i: InputFrame = inputs[f.index] if f.index < inputs.size() and inputs[f.index] != null else _neutral
	return i if practice == null else practice.input(f, i)

func _step(inputs: Array) -> void:
	if not cinema.is_empty():
		cinema.frame += 1; var o: SimFighter = fighters[cinema.owner]
		for f in fighters: f.inp.update(_input(inputs, f), rules, true)
		o.prev_pos = o.pos; _fighter(o); SimAnim.update(self, o)
		if not cinema.is_empty() and cinema.frame >= cinema.length: cinema = {}
		return
	stage.tick(frame)
	for f in fighters:
		f.prev_pos = f.pos; f.inp.update(_input(inputs, f), rules, f.hitlag > 0)
	for f in fighters: _fighter(f)
	for f in fighters: SimGrab.tick(self, f)
	SimMotion.push_bodies(self)
	for f in fighters: SimGrab.place(self, f)
	_articles()
	SimHits.run(self); SimGrab.run(self)
	for f in fighters:
		if f.move_open and f.move.is_empty(): f.move_open = false; f.kit.move_end(self, f)
		if not f.dead: SimAnim.update(self, f)
	for f in fighters: _blast(f)
	_sweep_articles()

func _fighter(f: SimFighter) -> void:
	if f.dead:
		if f.stocks > 0 or endless:
			f.respawn -= 1
			if f.respawn <= 0: _return(f)
		return
	if f.invuln > 0: f.invuln -= 1
	if f.grab_immune > 0: f.grab_immune -= 1
	if f.ledge_wait > 0: f.ledge_wait -= 1
	f.repeat_free += 1
	if f.dodge_timer > 0:
		f.dodge_timer -= 1
		if f.dodge_timer == 0: f.dodge_count = 0
	SimStates.tech_press(f, rules)
	if f.hitlag > 0:
		f.hitlag -= 1
		if f.hitlag > 0: SimHits.in_freeze(self, f); return
		SimHits.end_freeze(self, f)
	SimStates.advance(self, f)
	SimActions.run(self, f)
	SimStates.drive(self, f)
	SimLedge.tick(self, f)
	SimMotion.tick(self, f)
	f.kit.tick(self, f)
	SimMoves.tick_big(f, rules)

# ---------- things
func spawn_article(owner: SimFighter, kind: String, at: Vector2, v: Vector2, hit := {}) -> SimArticle:
	var a := SimArticle.new(); a.id = _next_id; _next_id += 1; a.kind = kind; a.owner = owner.index; a.team = owner.team; a.pos = at; a.prev_pos = at; a.vel = v
	a.facing = owner.facing; a.hit = hit; articles.append(a)
	emit("spawn", {"article": a.id, "kind": kind, "at": at, "fighter": owner.index, "reason": ""})
	return a
func remove_article(a: SimArticle, reason: String) -> void:
	if not a.alive: return
	a.alive = false; stage.extra.erase(a.id); emit("despawn", {"article": a.id, "kind": a.kind, "at": a.pos, "fighter": a.owner, "reason": reason})
func _articles() -> void:
	for a: SimArticle in articles.duplicate():
		if not a.alive: continue
		if a.hitlag > 0: a.hitlag -= 1; a.prev_pos = a.pos; continue
		a.age += 1; a.prev_pos = a.pos; fighters[a.owner].kit.article_tick(self, a)
		if a.life > 0 and a.age > a.life: remove_article(a, "old")
func _sweep_articles() -> void:
	for i in range(articles.size() - 1, -1, -1):
		if not articles[i].alive: articles.remove_at(i)

func start_cinema(f: SimFighter, name: String, length: int) -> void: cinema = {"owner": f.index, "name": name, "frame": 0, "length": length}

# ---------- out, back, and the end
func _blast(f: SimFighter) -> void:
	if f.dead or f.state == "respawn" or f.state == "entrance": return
	var side := stage.out_side(f.pos)
	if side == "" or (side == "top" and not f.tumble and f.hitstun <= 0): return       # nobody jumps out of the top
	var by := f.last_attacker if frame - f.last_attacked < 600 else -1; var at := Vector2(clampf(f.pos.x, stage.blast.l, stage.blast.r), clampf(f.pos.y, stage.blast.b, stage.blast.t))
	SimGrab.let_go(self, f)
	if f.move_open: f.move_open = false; f.kit.move_end(self, f)
	if phase == "over": f.dead = true; f.set_state("dead"); f.respawn = rules.over_frames; f.boxes.clear(); return      # it is decided: this one counts for nothing
	f.stats.falls += 1
	if by >= 0: fighters[by].stats.kos += 1
	if not endless: f.stocks -= 1
	f.ko_frame = frame
	f.dead = true; f.set_state("dead"); f.respawn = rules.respawn_wait; f.vel = Vector2.ZERO; f.kb_vel = Vector2.ZERO; f.hitlag = 0; f.hitstun = 0; f.launch_pending = false; f.tumble = false; f.ledge = -1; f.boxes.clear(); f.big = 1.0; f.go_big = false
	f.kit.reset(self, f)
	emit("ko", {"victim": f.index, "attacker": by, "at": at, "side": side, "stocks": f.stocks})

func _return(f: SimFighter) -> void:
	f.dead = false; f.percent = 0.0; f.shield = rules.shield_max; f.last_attacker = -1; f.stale.clear(); f.repeat_id = ""; f.dodge_count = 0; f.ledge_count = 0; f.air_dodged = false; f.short_hop = false; f.fast_falling = false; f.virt = 0.0; f.rise_frames = 0
	f.pos = Vector2((f.index - (fighters.size() - 1) * 0.5) * 24.0, rules.respawn_y); f.prev_pos = f.pos; f.facing = 1 if f.pos.x <= 0.0 else -1; SimMotion.leave_ground(f)
	f.kit.reset(self, f); f.refresh_air(); f.inp.clear(); f.set_state("respawn"); f.respawn = rules.respawn_platform
	if practice != null: practice.returned(f)
	emit("respawn", {"fighter": f.index, "at": f.pos})

## Would the match be over if v lost a stock now?
func would_end(v: SimFighter) -> bool:
	if phase != "fight" or endless or v.stocks > 1: return false
	var teams := {}
	for f in fighters:
		if f != v and f.stocks > 0: teams[f.team] = true
	return teams.size() <= 1 and not teams.has(v.team) and teams.size() > 0

func _end_check() -> void:
	if timed and time_left > 0: time_left -= 1
	if endless and not timed: return
	var teams := {}
	for f in fighters:
		if f.stocks > 0 or endless: teams[f.team] = true
	if fighters.size() > 1 and teams.size() == 1: _finish(teams.keys()[0]); return
	if teams.is_empty(): _tie(fighters.filter(func(f: SimFighter) -> bool: return f.ko_frame == frame)); return      # the last ones went out in the same frame
	if not timed or time_left > 0: return
	# time is up: stocks (or KOs minus falls), then percent
	var best := {}; var top := -1e9
	for f in fighters:
		if not teams.has(f.team): continue
		var s: float = (f.stats.kos - f.stats.falls) * 1000.0 if endless else f.stocks * 1000.0 - f.percent
		best[f.team] = best.get(f.team, 0.0) + s
	for t: int in best: top = maxf(top, best[t])
	var tied := best.keys().filter(func(t: int) -> bool: return absf(best[t] - top) < 0.001)
	if tied.size() == 1: _finish(tied[0])
	else: _tie(fighters.filter(func(f: SimFighter) -> bool: return tied.has(f.team) and (f.stocks > 0 or endless)))

func _finish(team: int) -> void:
	phase = "over"; phase_left = rules.over_frames; winner_team = team; cinema = {}
	for f in fighters:
		if f.team == team and (winner < 0 or f.stocks > fighters[winner].stocks): winner = f.index
	emit("match_end", {"winner": winner, "team": team})

## Tie: the tied fighters start again with one stock at 300%.
func _tie(tied: Array) -> void:
	sudden_death = true; endless = false; timed = false; time_left = 0; cinema = {}
	for a in articles: remove_article(a, "reset")
	articles.clear()
	for f in fighters:
		if tied.has(f): f.stocks = 1; place(f, stage.spawns[f.index % stage.spawns.size()])
		else: f.stocks = 0; f.dead = true; f.set_state("dead")
	emit("sudden_death", {}); _ready_phase(rules.sudden_death_ready)

func state_hash() -> int:
	var v: Array = [frame, phase, winner, time_left, rng.state, cinema.hash()]
	for f in fighters: v.append(f.hash_values())
	for a in articles: v.append([a.id, a.kind, a.pos.x, a.pos.y, a.vel.x, a.vel.y, a.age, a.vars.hash()])
	return hash(v)
