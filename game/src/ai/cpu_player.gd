class_name CpuPlayer
extends RefCounted
## A CPU opponent. Reads the match, returns an InputFrame like a person would. It sees the opponent as it was some frames ago (cpu_eye.gd), never
## its controls, its fingers are late and miss, and it never touches the simulation. Levels 1 to 9. Design: docs/research/03-mechanics.md section 13.
## A fighter's habits and special moves: data/fighters/<id>/ai.json. What it reaches with each move comes from the move data (move_table.gd).
##
## Each tick one of these happens: hurt, held, at the ledge, off stage, inside a move, or free. Free on the ground it follows one intention (`_mode`)
## for a while, looks every third frame whether something is in reach, and thinks of a new intention when the old one is over.

static var _levels := {}                  # data/cpu_levels.json: name -> nine values, see the note there
const FREE := ["idle", "walk", "dash", "run", "skid", "turn", "crouch", "jump", "double_jump", "fall", "fast_fall", "air", "shield", "tumble", "shield_drop"]
const LOOK := 3

var level := 5
var rng := RandomNumberGenerator.new()   # own generator, seeded from the match, never the simulation's
var eye := CpuEye.new()
var persona := {"zone": 0.25, "grab": 0.25, "jumpy": 0.5, "weights": {}, "specials": {}}
var debug := ""                          # last decision, for tools

var _q: Array = []                       # planned input: [{n: frames, stick, cstick, b: [buttons]}]
var _mode := ""                          # wait walk rush back shield air hunt trap track
var _left := 0                           # frames the intention still lasts
var _then := ""                          # what an approach ends in
var _dir := 0.0                          # direction of walk, rush, back and of the drift in the air
var _full := false                       # a full jump: the button stays down
var _think := 0
var _at := Vector2.ZERO                  # where the opponent should be now
var _recent: Array = []                  # last moves used
var _last_card := ""
var _hold := 0; var _hold_dir := Vector2.ZERO
var _was_hurt := false; var _di := Vector2.ZERO; var _scared := 0
var _seen_move := ["", -99]; var _will_block := false; var _guess_at := -99; var _shield_time := 0
var _chain_on := false
var _know := {}                          # the opponent at the moment my own move hit it (or it hit my shield): that is felt at once, not seen late
var _ahead := 0                          # frames until my own move lets me go: a follow-up is planned before that
var _tried := -1                         # match frame of the move that was asked about already
var _calm := 0                           # frames in which a kind opponent does not go on attacking
var _seeded := false
var _tab: MoveTable

func _init(lv := 5) -> void: level = clampi(lv, 1, 9)
func _l(k: String) -> Variant:
	if _levels.is_empty(): _levels = JSON.parse_string(FileAccess.get_file_as_string("res://data/cpu_levels.json"))
	return _levels[k][level - 1]
func _chance(p: float) -> bool: return rng.randf() < p
func _pick(a: Array) -> Variant: return a[rng.randi() % a.size()]

func _begin(sim: MatchSim, f: SimFighter) -> void:
	_seeded = true; rng.seed = hash([sim.rng.seed, f.index, level, "cpu"]); eye.late = int(_l("react")); _tab = MoveTable.get_for(f.id, f.data.moves)
	var p := "res://data/fighters/%s/ai.json" % f.id
	if FileAccess.file_exists(p): persona.merge(JSON.parse_string(FileAccess.get_file_as_string(p)), true)

## What a touch tells: after my own hit I know how the opponent flies, after a block I know what was swung at me. Only the way on from there is a guess.
func _feel(sim: MatchSim, f: SimFighter, t: SimFighter, s: Dictionary) -> Dictionary:
	for e: Dictionary in sim.events:
		if e.type == "hit" and e.attacker == f.index and e.victim == t.index:
			_calm = int(_l("mercy")); _know = CpuEye.picture(t, sim.frame) if _chance(minf(1.0, 1.3 * _l("follow"))) else {}
		elif (e.type == "block" or e.type == "parry") and e.victim == f.index and e.attacker == t.index and e.article < 0: _know = CpuEye.picture(t, sim.frame) if _chance(_l("block")) else {}
	_calm = maxi(0, _calm - 1)
	if _know.is_empty(): return s
	if int(_know.frame) <= int(s.frame) or _know.who != t.index: _know = {}; return s
	_know.age = sim.frame - int(_know.frame); return _know

func decide(sim: MatchSim, me: int) -> InputFrame:
	var f: SimFighter = sim.fighters[me]; var out := InputFrame.new()
	if not _seeded: _begin(sim, f)
	if sim.phase != "fight" or f.dead: _stop(); eye.clear(); return out
	var t := _target(sim, f)
	if t == null: eye.clear(); return _alone(sim, f, out)
	var s := _feel(sim, f, t, eye.look(t, sim.frame)); MoveTable.get_for(t.id, t.data.moves)
	if f.hitstun > 0 or f.launch_pending or (f.hitlag > 0 and f.hitlag_victim and f.state == "hurt"): return _hurt(sim, f, out)
	if _was_hurt: _was_hurt = false; _scared = 40
	_scared = maxi(0, _scared - 1)
	if (sim.frame + me) % LOOK == 0: _at = CpuEye.path(sim, t, s, 1)[0]
	else: _at += s.vel * 0.5 if s.lag <= 0 else Vector2.ZERO
	if f.state == "respawn":
		if _q.is_empty(): _plan([[rng.randi_range(20, 70), Vector2.ZERO], [3, Vector2(0, -1)]], false)
		return _play(out)
	if f.grabbed_by >= 0: _stop(); return _mash(sim, out)
	if f.ledge >= 0:
		if f.state == "ledge_hang" and _q.is_empty(): _ledge(f)
		return _play(out)
	if f.state == "attack" and not f.move.has("throw") and not f.move.has("pummel") and _q.is_empty(): return _in_move(sim, f, t, s, out)
	if _off_stage(sim, f) and not _busy(f) and not (_mode == "hunt" and _left > 0): _stop(); return _recover(sim, f, out)
	if not _q.is_empty(): return _play(out)
	if f.grab_target >= 0:
		if f.state == "grab_hold": _throw(sim, f, t)
		return _play(out)
	if f.state == "down": _get_up(f); return _play(out)
	if f.state == "jumpsquat": out.jump = _full; out.stick = Vector2(_dir, 0); return out
	if f.state == "shield_stun": out.shield = _mode == "shield" or _chance(0.9); return out
	if f.state == "land" and f.grounded and not _know.is_empty() and _go_on(sim, f, t, s, f.state_len - f.state_frame + 1): return _play(out)
	if _busy(f): return out
	_think -= 1; _left -= 1
	return _on_ground(sim, f, t, s, out) if f.grounded else _in_air(sim, f, t, s, out)

# ---------------------------------------------------------------- hands
func _stop() -> void: _q.clear(); _mode = ""; _left = 0; _then = ""
func _go(mode: String, frames: int, dir := 0.0, then := "") -> void: _mode = mode; _left = frames; _dir = dir; _then = then; debug = mode + ("" if then == "" else ">" + then)
func _busy(f: SimFighter) -> bool: return not f.move.is_empty() or not (f.state in FREE)
## Steps: [frames, stick, buttons, cstick]. Sloppy: now and then the fingers do something else, and nothing comes of it.
func _plan(steps: Array, sloppy := true) -> void:
	_q.clear()
	if sloppy and _chance(_l("drop")): _q.append({"n": rng.randi_range(4, 14), "stick": Vector2.ZERO, "cstick": Vector2.ZERO, "b": []}); return
	for s: Array in steps: _q.append({"n": int(s[0]), "stick": s[1], "b": s[2] if s.size() > 2 else [], "cstick": s[3] if s.size() > 3 else Vector2.ZERO})
func _play(o: InputFrame) -> InputFrame:
	if _q.is_empty(): return o
	var s: Dictionary = _q[0]; o.stick = s.stick; o.cstick = s.cstick
	for k: String in s.b: o.set(k, true)
	s.n -= 1
	if s.n <= 0: _q.pop_front()
	return o
func _late() -> int: return rng.randi_range(0, int(_l("jitter")))

# ---------------------------------------------------------------- where things are
func _target(sim: MatchSim, f: SimFighter) -> SimFighter:
	var best: SimFighter = null; var bd := 1e9
	for o in sim.fighters:
		if o == f or o.dead or o.team == f.team: continue
		var d := o.pos.distance_to(f.pos) + (60.0 if o.invuln > 40 else 0.0)
		if d < bd: bd = d; best = o
	return best
func _edge(sim: MatchSim, side: float) -> float: return absf(sim.stage.ledge(1 if side > 0.0 else 0).x)
func _off_stage(sim: MatchSim, f: SimFighter) -> bool: return not f.grounded and (absf(f.pos.x) > _edge(sim, f.pos.x) - 1.0 or f.pos.y < -2.0)
## Direction home for somebody in the air outside. Low down it stays clear of the wall and of the underside of the stage.
func _home(sim: MatchSim, f: SimFighter) -> float:
	var side := signf(f.pos.x); var out := absf(f.pos.x) - _edge(sim, side)
	if f.pos.y > 1.0: return -side
	return -side if out > (8.0 if f.facing == -int(side) else 5.4) else (side if out < 3.4 else 0.0)      # with the back to the ledge the arms reach less far
## Room behind its back up to the end of the floor.
func _room(sim: MatchSim, f: SimFighter, dir: float) -> float:
	var s := sim.stage.span(f.surface) if f.grounded else sim.stage.block(0); return (s.y - f.pos.x) if dir > 0.0 else (f.pos.x - s.x)

# ---------------------------------------------------------------- choosing a move
func _fresh(id: String) -> float: return pow(0.66, _recent.count(id))
func _note(id: String) -> void:
	_recent.push_back(id)
	if _recent.size() > 9: _recent.pop_front()

## Look through the moves of the pool: which would meet the opponent, how likely, what is it worth, what does it cost to miss. nerve: how good it has to be.
func _attack(sim: MatchSim, f: SimFighter, t: SimFighter, s: Dictionary, pool: Array, nerve: float) -> bool:
	var inv: int = int(s.inv) - int(s.age); if inv > 24 or s.state in ["respawn", "held", "thrown", "ledge_hang", "ledge_jump"]: return false
	var way := CpuEye.path(sim, t, s, 40); var open := CpuEye.opening(s); var late := _ahead + (_late() if f.grounded and _ahead == 0 else _late() / 2); var list := []; var drift := signf(way[0].x - f.pos.x) * 0.8; var sloppy := (9 - level) * 0.35
	for id: String in pool:
		if not _tab.rows.has(id): continue
		var r: Dictionary = _tab.rows[id]; var to := signf(way[mini(late + r.start, way.size()) - 1].x - f.pos.x); var side := float(f.facing)
		var wait := maxi(late, inv - int(r.start) + 1)          # protected for a moment: the hit comes right after that
		if f.grounded and to != 0.0 and to != side and not (id in ["u_tilt", "u_heavy", "d_heavy"]): side = to; wait += 3
		if id == "b_air" and to == side: continue
		var mine := CpuEye.own_path(f, r, side, drift, r.end, wait); var k := _tab.meets(id, mine, way.slice(wait), side, CpuEye.HALF + sloppy, CpuEye.TALL)
		if k < 0: continue
		if _mode != "hunt" and not f.grounded and absf(mine[-1].x + (mine[-1].x - mine[0].x) * 0.6) > _edge(sim, mine[-1].x) - 3.0: continue      # it would carry it off the stage
		var at := k + wait; var hope := 0.0; var sure := 1.0 if at <= open else 0.62 * exp(-(at - maxi(open, 0)) / _l("sight")); var worth: float = r.damage * (float(_l("heavy")) if r.heavy else 1.0); var there := way[mini(at, way.size()) - 1]
		if r.grab:
			if s.stun > 0 or not s.grounded or s.state == "down": continue
			if s.shield: sure = maxf(sure, 0.8)
			worth = 26.0 * float(persona.grab)
		elif s.shield: sure *= 0.25
		if not r.grab and CpuEye.kills(sim, r.best, r.damage, s.pct, t.data.weight, there, side * (-1.0 if id == "b_air" else 1.0), s.grounded): worth += 3.0 + 2.2 * level; hope = 0.12
		var rest: float = float(r.lag) + 6.0 if r.air else float(r.free - k)
		if not r.best.is_empty() and s.pct < 110.0 and level > 1:      # a hit that leaves time for the next one
			var gain := CombatMath.hitstun(CombatMath.knockback(s.pct + r.damage, r.damage, t.data.weight, r.best.bkb, r.best.kbg)) - rest; var up: bool = r.best.angle > 65.0 and r.best.angle < 115.0
			worth += clampf((gain + (4.0 if up else -4.0)) * (0.9 if up else 0.45), 0.0, 10.0 if up else 5.0) * float(_l("follow"))      # straight up stays near: the best start of a string
		var score: float = (sure * worth - (1.0 - sure) * rest * (_l("care") - hope * 0.5)) * _fresh(id) * (float(persona.weights.get(id, 1.0)) if at > open else maxf(1.0, persona.weights.get(id, 1.0)))
		if score > nerve: list.append([score * rng.randf_range(0.65, 1.35), id, side, wait, open - at])
	if list.is_empty(): return false
	list.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	var c: Array = list[0] if list.size() == 1 or _chance(0.7) else list[1]
	_press(f, c[1], c[2], c[3], c[4]); return true

func _press(f: SimFighter, id: String, side: float, wait: int, spare := 0) -> void:
	_note(id); debug = id; var st := Vector2.ZERO; var cs := Vector2.ZERO; var b := []; var pre := []; var run := f.state in ["run", "dash"]
	if f.grounded and side != float(f.facing) and not run: pre.append([2, Vector2(side * 0.5, 0)]); wait -= 3
	if wait > 0: pre.push_front([wait, Vector2(_dir, 0) if run or not f.grounded else Vector2.ZERO])
	match id:
		"jab1": b = ["attack"]; _chain_on = _chance(0.35 + 0.06 * level)
		"grab": b = ["grab"]
		"dash_grab": b = ["grab"]; st = Vector2(side, 0)
		"dash_attack": b = ["attack"]; st = Vector2(side, 0)
		"f_tilt": st = Vector2(side * 0.5, 0); b = ["attack"]
		"u_tilt": st = Vector2(0, 0.5); b = ["attack"]
		"d_tilt": st = Vector2(0, -0.6); b = ["attack"]
		"f_heavy": cs = Vector2(side, 0)
		"u_heavy": cs = Vector2(0, 1)
		"d_heavy": cs = Vector2(0, -1)
		"n_air": b = ["attack"]                               # three frames: a direction right after the button would make another aerial of it
		"f_air": cs = Vector2(f.facing, 0); st = Vector2(_dir * 0.8, 0)
		"b_air": cs = Vector2(-f.facing, 0); st = Vector2(_dir * 0.8, 0)
		"u_air": cs = Vector2(0, 1); st = Vector2(_dir * 0.6, 0)
		"d_air": cs = Vector2(0, -1); st = Vector2(_dir * 0.4, 0)
		_: b = ["special"]; st = {"n_special": Vector2.ZERO, "s_special": Vector2(side, 0), "u_special": Vector2(0, 1), "d_special": Vector2(0, -1)}.get(id, Vector2.ZERO)
	_hold = 0
	if id.ends_with("_heavy"): _hold = clampi(spare - 2, 0, 70); _hold_dir = cs
	_plan(pre + [[3 if id in ["n_air", "jab1"] else 2, st, b, cs]])

## My move has hit and is nearly over: decide now what comes next, so that the fingers are not late. Once for each move.
func _go_on(sim: MatchSim, f: SimFighter, t: SimFighter, s: Dictionary, rest: int) -> bool:
	if rest > sim.rules.buffer or rest < 0 or _calm > 0: return false
	var id := sim.frame + rest
	if absi(id - _tried) <= 3: return false
	_tried = id
	var open := CpuEye.opening(s)
	if open <= rest + 4 or s.inv > 0 or not _chance(_l("follow")): return false
	_ahead = rest; _mode = ""; _left = 0
	var ok := _attack(sim, f, t, s, MoveTable.GROUND, 1.0) or _jump_plan(sim, f, t, s, {"n": clampi(open + 6, 16, 46), "open": open, "kinds": ["short", "full"], "ids": MoveTable.AIR, "out": 6.0, "late": _late() / 2, "turn": true, "fade": 9.0}, 3.0)
	_ahead = 0; return ok

## Inside a move: hold a charge while there is time, go on with a jab, steer in the air, fall fast afterwards.
func _in_move(sim: MatchSim, f: SimFighter, t: SimFighter, s: Dictionary, o: InputFrame) -> InputFrame:
	var m := f.move; var id: String = m.id; var gap := _at.x - f.pos.x
	if m.has("charge"):
		if _hold > 0: _hold -= 1; o.cstick = _hold_dir
		return o
	if id == "ultimate":                                    # steer the thing that comes down
		if f.vars.has("aim"): var want: float = _at.x + float(s.vel.x) * 14.0 - float(f.vars.aim); o.stick = Vector2(clampf(want * 0.12, -1.0, 1.0), 0)
		return o
	if m.has("cancel"):
		if f.move_frame >= int(m.cancel.from) and (f.landed_hit or _chain_on): o.attack = f.move_frame % 3 == 0
		return o
	if f.grounded:
		if f.landed_hit and f.hitlag == 0 and _go_on(sim, f, t, s, int(m.cancel_frame) - f.move_frame): return _play(o)
		return o
	if m.special_fall:
		var side := signf(f.pos.x); var clear := f.pos.y < -14.0 and absf(f.pos.x) - _edge(sim, side) < 9.0      # below the lip: along the wall, not under the stage
		o.stick = Vector2((side if clear else -side) if _off_stage(sim, f) else signf(gap) * 0.6, 0.0); return o
	if not m.air: return o
	var x := _dir * 0.8 if f.move_frame <= m.last_hit else (-signf(gap) * 0.7 if absf(gap) < 14.0 and not f.landed_hit else signf(gap) * 0.5)
	if _off_stage(sim, f): x = _home(sim, f)
	elif _room(sim, f, x) < 8.0: x = -signf(f.pos.x)
	var down: bool = f.vel.y <= 0.0 and f.move_frame > m.last_hit and not f.fast_falling and not _off_stage(sim, f) and level > 2 and f.pos.y < 30.0
	o.stick = Vector2(0, -1) if down else Vector2(x, 0); return o

# ---------------------------------------------------------------- free on the ground
func _on_ground(sim: MatchSim, f: SimFighter, t: SimFighter, s: Dictionary, o: InputFrame) -> InputFrame:
	var gap := _at - f.pos; var dx := absf(gap.x); var to := signf(gap.x) if dx > 0.5 else float(f.facing); var run := f.state in ["run", "dash"]; var look := (sim.frame + f.index) % LOOK == 0
	if _mode == "air" or _mode == "hunt": _go("wait", rng.randi_range(0, 2 + int(_l("think")) / 4)); _think = _left      # just landed
	if _mode == "shield": return _shielding(sim, f, t, s, dx, to, o)
	if look and _defend(sim, f, t, s, dx, to): return _play(o) if not _q.is_empty() else o
	if _calm > 0: _go("wait", 4); return o
	if look or not _know.is_empty():
		var open := CpuEye.opening(s); var pool: Array = MoveTable.RUNNING if run else MoveTable.GROUND
		if open > 3 and _chance(_l("follow")):
			if _attack(sim, f, t, s, pool, 0.5): return _play(o)
			if s.pct < 400.0 and _follow(sim, f, t, s, open): return _play(o) if not _q.is_empty() else o
		elif (_mode in ["wait", "walk", "track", "trap"] or (_mode == "rush" and _then == "any")) and _chance((0.2 + 0.8 * _l("aggro")) if level > 3 else 0.7 * _l("aggro")):
			if _attack(sim, f, t, s, pool, _l("nerve")): return _play(o)
	if _left <= 0 or (_mode == "wait" and _think <= 0):
		_think = int(_l("think")) + rng.randi_range(-3, 5)
		if _mode in ["wait", "walk", "back", ""] and _chance(0.3 + 0.6 * _l("aggro")) and _attack(sim, f, t, s, MoveTable.RUNNING if run else MoveTable.GROUND, _l("nerve")): return _play(o)
		_choose(sim, f, t, s, gap, dx, to)
		if not _q.is_empty(): return _play(o)
	return _steer(sim, f, t, s, gap, dx, to, look, o)

## Carry out the intention.
func _steer(sim: MatchSim, f: SimFighter, t: SimFighter, s: Dictionary, gap: Vector2, dx: float, to: float, look: bool, o: InputFrame) -> InputFrame:
	match _mode:
		"walk":
			if dx < 9.0 and _dir == to: _left = mini(_left, 2)
			else: o.stick = Vector2(_dir * 0.6, 0)
		"track":                                             # get under (or beside) somebody who is coming down
			var want: float = CpuEye.path(sim, t, s, 16)[-1].x - f.pos.x if look else gap.x
			if look: _dir = signf(want) if absf(want) > 7.0 else 0.0
			o.stick = Vector2(_dir * (1.0 if absf(want) > 22.0 or f.state in ["run", "dash"] else 0.6), 0)
		"rush":
			if to != _dir: _left = 0; return o                # ran past
			o.stick = Vector2(_dir, 0)
			if look:
				match _then:
					"shield":
						if dx < 17.0: _go("shield", rng.randi_range(6, 16)); _shield_time = 0; o.stick = Vector2.ZERO; o.shield = true
					"hop":
						if dx < 44.0: _hop(_dir, _chance(0.2), "in")
					"stop":
						if dx < 24.0: _go("wait", rng.randi_range(5, 12)); o.stick = Vector2.ZERO
					"any", "none": pass
					_:
						if f.state == "run" or f.state_frame > 5:
							var r: Dictionary = _tab.rows[_then]; var w := CpuEye.path(sim, t, s, 30); var late := _late() / 2
							if _tab.meets(_then, CpuEye.own_path(f, r, _dir, 0.0, r.end, late), w.slice(late), _dir, CpuEye.HALF + 1.0, CpuEye.TALL) > 0: _press(f, _then, _dir, late); _left = 0; return _play(o)
		"back": o.stick = Vector2(_dir, 0)
		"trap": var x := signf(_at.x) * (_edge(sim, _at.x) - 19.0) - f.pos.x; o.stick = Vector2(signf(x) * (1.0 if absf(x) > 24.0 else 0.6), 0) if absf(x) > 4.0 else Vector2.ZERO
		"wait":
			if f.facing != int(to) and dx > 4.0 and look: o.stick = Vector2(to * 0.4, 0)
	if absf(o.stick.x) > 0.1 and _room(sim, f, o.stick.x) < (16.0 if f.state in ["run", "dash"] else 6.0) and (f.platform < 0 or _mode == "back"): o.stick = Vector2.ZERO; _left = mini(_left, 3)
	return o

## A new intention: cards with weights for this distance, one is drawn. The card of last time counts half.
func _choose(sim: MatchSim, f: SimFighter, t: SimFighter, s: Dictionary, gap: Vector2, dx: float, to: float) -> void:
	var ag := float(_l("aggro")); var jumpy := float(persona.jumpy); var edge := _edge(sim, _at.x); var home := _room(sim, f, -to)
	if f.meter >= 100.0 and _chance(0.25 + 0.03 * level) and s.state != "respawn" and s.inv < 20: _plan([[2, Vector2.ZERO, ["special", "attack"]]]); debug = "ultimate"; return
	if s.state == "respawn" or s.inv > int(s.age) + 25:      # nothing to win: make room
		if dx < 44.0 and home > 24.0: _go("back", 9, -to)
		else: _go("wait", 14)
		return
	if s.ledge >= 0: _go("trap", 14); return
	if not s.grounded and (absf(_at.x) > edge + 2.0 or _at.y < -4.0): _edge_guard(sim, f, t, s, edge); return
	var c := {}
	if gap.y > 15.0:                                         # above it: on a platform or in the air
		if not s.grounded: c = {"track": 2.0, "leap": 1.1 * ag * jumpy + (0.3 if dx < 26.0 else 0.0), "wait": 0.5, "back": 0.3}
		else: c = {"climb": 1.6 * ag, "leap": 1.0 * ag if dx < 30.0 and gap.y < 36.0 else 0.1, "under": 0.8, "wait": 1.4 * (1.0 - ag) + 0.25}
	elif gap.y < -15.0 and f.platform >= 0: c = {"drop": 1.4, "wait": 1.0 * (1.0 - ag) + 0.2, "walk": 0.5, "leap": 0.3 * jumpy}
	elif dx > 60.0: c = {"rush": 2.4 * ag, "walk": 0.9, "wait": 1.3 * (1.0 - ag) + 0.05, "hop": 0.4 * jumpy * ag}
	elif dx > 25.0: c = {"rush": 2.4 * ag, "hop": 2.4 * jumpy * ag, "walk": 0.8, "wait": 1.2 * (1.0 - ag) + 0.1, "back": 0.2 if home > 30.0 else 0.0}
	else: c = {"walk": 1.0 * ag + 0.2, "hop": 0.9 * jumpy * ag, "hop back": 0.5 * jumpy, "back": 0.6 if home > 26.0 else 0.05, "shield": 0.7 * _l("block"), "wait": 0.8 * (1.0 - ag) + 0.1, "roll": 0.12 if home > 30.0 else 0.4}
	for slot: String in ["n_special", "s_special", "d_special", "u_special"]: _special_card(sim, f, s, slot, gap, dx, to, c)
	if c.has(_last_card): c[_last_card] *= 0.5
	var sum := 0.0; for k: String in c: sum += c[k]
	var x := rng.randf() * sum; var card := "wait"
	for k: String in c:
		x -= c[k]
		if x <= 0.0: card = k; break
	_last_card = card; var beat := int(_l("think"))
	match card:
		"rush": _go("rush", 46, to, _draw({"dash_attack": 1.2 * _fresh("dash_attack"), "dash_grab": 2.4 * float(persona.grab) * _fresh("dash_grab"), "shield": 0.9 * _l("block"), "hop": 0.8 * jumpy, "stop": 0.35, "any": 0.8}))
		"walk": _go("walk", clampi(int((dx - 8.0) / 0.8), 6, 26), to)
		"back": _go("back", rng.randi_range(8, 14), -to)
		"wait":                                              # nobody stands like a post: half of the time a step to and fro
			if _chance(0.65) and home > 20.0: _go("walk", rng.randi_range(8, 14), to if dx > 26.0 or _chance(0.4) else -to)
			else: _go("wait", rng.randi_range(5, 9) + beat / (4 if level > 3 else 1))      # beginners look first, then act
		"shield": _go("shield", rng.randi_range(8, 18)); _shield_time = 0
		"track": _go("track", 22, to)
		"under": _go("walk", clampi(int(dx / 0.8), 6, 24), to)
		"hop": _hop(to, _chance(0.22), "in")
		"hop back": _hop(-to if home > 20.0 else to, false, "away")
		"leap": _hop(to if dx > 6.0 else 0.0, true, "in")
		"climb": _climb(sim, f, gap, to)
		"drop": _plan([[2, Vector2.ZERO], [2, Vector2(0, -1)], [5, Vector2(to * 0.6, 0)]], false); _mode = "air"; _then = "in"; _dir = to
		"roll": _plan([[2, Vector2.ZERO, ["shield"]], [2, Vector2(to if home < 30.0 else -to, 0), ["shield"]]]); debug = "roll"
		_: _note(card); _press(f, card, to, 1); debug = card
func _draw(w: Dictionary) -> String:
	var sum := 0.0; for k: String in w: sum += w[k]
	var x := rng.randf() * sum
	for k: String in w:
		x -= w[k]
		if x <= 0.0: return k
	return w.keys()[0]

## Special moves have jobs, written in ai.json: "shot" from far, "rush" along the floor, "rise" against somebody above, "drop" on somebody below, "call" and "fetch" for a thing that lies about.
func _special_card(sim: MatchSim, f: SimFighter, s: Dictionary, slot: String, gap: Vector2, dx: float, to: float, c: Dictionary) -> void:
	var id := f.kit.can_start(sim, f, slot); var u: Dictionary = persona.specials.get(id, persona.specials.get(slot, {})); var w := float(u.get("rate", 0.0))
	if w <= 0.0 or id == "": return
	var near := float(u.get("near", 0.0)); var far := float(u.get("far", 999.0)); var fine := false
	match str(u.get("as", "")):
		"shot": fine = dx > near and dx < far and absf(gap.y) < 14.0
		"rush": fine = dx > near and dx < far and absf(gap.y) < 10.0 and _room(sim, f, to) > float(u.get("way", 40.0)) and not s.shield
		"rise": fine = dx < far and gap.y > near and gap.y < float(u.get("high", 40.0)) and not s.grounded
		"drop": fine = not f.grounded and dx < far and gap.y < -near and _off_stage(sim, f) == false
		"call": fine = f.vars.get(u.get("without", ""), true) == false
		"zip": fine = sim.articles.any(func(a: SimArticle) -> bool: return a.owner == f.index and a.vars.get("resting", false) and a.pos.distance_to(f.pos) < far and absf(a.pos.x) < _edge(sim, a.pos.x))
		"fetch": fine = f.vars.get(u.get("without", ""), true) == false and sim.articles.any(func(a: SimArticle) -> bool: return a.owner == f.index and a.pos.distance_to(f.pos) < far)
	if fine: c[slot] = w * _fresh(slot)

func _hop(dir: float, full: bool, then: String) -> void: _full = full; _go("air", 70, dir, then); _plan([[2, Vector2(dir, 0), ["jump"]]], false); debug = "hop " + then
## Up to the platform the opponent stands on, or next to it.
func _climb(sim: MatchSim, f: SimFighter, gap: Vector2, to: float) -> void:
	var way := absf(gap.x)
	if way > 34.0: _go("rush", 16, to, "none"); return
	_hop(to if way > 10.0 else 0.0, true, "up"); debug = "climb"

## The opponent flies: jump after it with the aerial that gets there in time, or be where it comes down.
func _follow(sim: MatchSim, f: SimFighter, t: SimFighter, s: Dictionary, open: int) -> bool:
	if s.inv <= 0 and _jump_plan(sim, f, t, s, {"n": clampi(open + 6, 14, 44), "open": open, "kinds": ["short", "full"], "ids": MoveTable.AIR, "out": 6.0, "late": _late() / 2, "turn": true, "fade": 9.0}, 3.0): return true
	if _mode == "track" or _mode == "rush": return false
	var n := clampi(open, 8, 26); var w := CpuEye.path(sim, t, s, n); var p := w[mini(14, n) - 1] - f.pos; var dir := signf(p.x)
	if absf(p.x) > 90.0 or absf(f.pos.x + p.x) > _edge(sim, p.x) + 10.0: return false
	if w[-1].y - f.pos.y < 6.0 and absf(p.x) > 14.0: _go("rush", n, dir, "any")
	else: _go("track", n, dir)
	return true

## Look for a jump with an aerial, and put it into the fingers. nerve: how good it has to be.
func _jump_plan(sim: MatchSim, f: SimFighter, t: SimFighter, s: Dictionary, o: Dictionary, nerve: float) -> bool:
	o.wait = _ahead; var b := CpuPlan.find(sim, f, t, s, _tab, o)
	if b.is_empty() or b.score < nerve: return false
	var st := Vector2(b.dir, 0); var steps := []; var used := 0; var js := f.data.jumpsquat
	if _ahead > 0: steps.append([_ahead, Vector2.ZERO]); used = _ahead
	if b.face != f.facing: steps.append([2, Vector2(b.face * 0.5, 0)]); used += 2
	match b.kind:
		"short": steps.append([2, st, ["jump"]]); used += 2
		"full": steps.append([js + 1, st, ["jump"]]); used += js + 1
		"double": steps.append([1, st, ["jump"]]); used += 1
	if b.press - 1 > used: steps.append([b.press - 1 - used, st])
	var cs: Vector2 = {"f_air": Vector2(b.face, 0), "b_air": Vector2(-b.face, 0), "u_air": Vector2(0, 1), "d_air": Vector2(0, -1)}.get(b.id, Vector2.ZERO)
	steps.append([2, st, [], cs] if cs != Vector2.ZERO else [3, Vector2.ZERO, ["attack"]])
	_go("air" if o.get("out", 0.0) < 8.0 else "hunt", 70, b.dir, "in"); _full = b.kind == "full"; _hold = 0; _note(b.id); _plan(steps); debug = "%s>%s" % [b.kind, b.id]; return true

# ---------------------------------------------------------------- defence
## Attacks that can be seen coming (slow ones: the picture is late), and people who come close with something in mind. One decision for each.
func _defend(sim: MatchSim, f: SimFighter, t: SimFighter, s: Dictionary, dx: float, to: float) -> bool:
	if s.stun > 0 or f.state in ["dash", "skid"]: return false
	var block := float(_l("block")); var dy := absf(_at.y - f.pos.y)
	if s.state == "attack" and not s.move.is_empty() and s.move.last_hit > 0:
		var begun: int = s.frame - s.mf
		if s.move.id != _seen_move[0] or absi(begun - _seen_move[1]) > 30: _seen_move = [s.move.id, begun]; _will_block = _chance(block)
		var now: int = s.mf + s.age; var r: Dictionary = MoveTable.get_for(t.id, {}).rows[s.move.id]; var reach := 0.0
		for b: Array in r.boxes: reach = maxf(reach, maxf(b[3], -b[2]))
		if _will_block and dy < 22.0 and (now <= int(s.move.last_hit) or s.holding) and dx < reach + 9.0 + (20.0 if not r.motion.is_empty() else 0.0) + (12.0 if s.holding else 0.0):
			_will_block = false; _answer(sim, f, t, s, dx, to, maxi(8, int(s.move.last_hit) - now + 5)); return true
	var coming: float = -to * float(s.vel.x)
	var sure := 0.0                                          # most attacks are faster than anybody's reaction: people guess, from the distance and from who is coming
	if dy < 26.0 and CpuEye.opening(s) < 4 and s.inv < 40:
		if dx < 44.0 and coming > 1.2: sure = 1.0
		elif dx < 28.0 and not s.grounded and coming > 0.3: sure = 1.0
		elif dx < 21.0: sure = 0.75 if _scared == 0 else 1.0
		elif dx < 36.0: sure = 0.55
	if sure > 0.0 and sim.frame - _guess_at > (34 if sure < 0.9 else 22):
		_guess_at = sim.frame
		if _chance(block * sure): _scared = 0; _answer(sim, f, t, s, dx, to, rng.randi_range(12, 26)); return true
	return false

func _answer(sim: MatchSim, f: SimFighter, t: SimFighter, s: Dictionary, dx: float, to: float, frames: int) -> void:
	var weak := f.shield < 20.0; var home := _room(sim, f, -to)
	match _draw({"shield": 1.0 if weak else 6.0, "spot": 0.9, "roll": 0.9, "back": 1.1 if home > 26.0 else 0.0, "hop": 0.6, "hit": 1.4 if dx < 20.0 else 0.0}):
		"shield": _go("shield", frames); _shield_time = 0
		"spot": _plan([[2, Vector2.ZERO, ["shield"]], [2, Vector2(0, -1), ["shield"]], [4, Vector2.ZERO]], false); debug = "spot dodge"
		"roll": _plan([[2, Vector2.ZERO, ["shield"]], [2, Vector2(to if home < 34.0 or _chance(0.4) else -to, 0), ["shield"]], [4, Vector2.ZERO]], false); debug = "roll"
		"back": _go("back", 11, -to)
		"hop": _hop(-to if home > 20.0 else to, false, "away")
		"hit":
			if not _attack(sim, f, t, s, MoveTable.GROUND, -3.0): _go("shield", frames); _shield_time = 0

## Shield up until the danger is over, then the way out of it.
func _shielding(sim: MatchSim, f: SimFighter, t: SimFighter, s: Dictionary, dx: float, to: float, o: InputFrame) -> InputFrame:
	o.shield = true; _shield_time += 1; var near := dx < 17.0 and absf(_at.y - f.pos.y) < 20.0
	var danger: bool = near and s.state == "attack" and not s.move.is_empty() and s.mf + s.age <= int(s.move.last_hit) + 2
	if not _know.is_empty() and _know.age > 1 and level > 3 and near and _punish(sim, f, t, s): return _play(o)
	if f.shield > 9.0 and _shield_time < 70 and (_left > 0 or (danger and _shield_time < 48)): return o
	if near and f.shield > 16.0 and _shield_time < 42 and CpuEye.opening(s) <= 0 and _chance(0.9 * _l("block")): _left = 9; return o      # still somebody there who can strike
	var home := _room(sim, f, -to); _mode = ""; _left = 0; _think = rng.randi_range(0, 4)
	match _draw({"grab": (3.6 if near and _at.y - f.pos.y < 8.0 else 0.0), "up": 0.7 if near else 0.0, "hop": 0.8 if near else 0.4, "roll": 0.5 if near else 0.05, "drop": 1.2 if near else 3.0} if level > 2 else {"drop": 3.0, "grab": 0.8 if near else 0.0}):
		"grab": _note("grab"); _plan([[2, Vector2.ZERO, ["shield", "attack"]], [2, Vector2.ZERO]]); debug = "shield grab"
		"up": _note("u_heavy"); _plan([[2, Vector2.ZERO, ["shield"], Vector2(0, 1)]]); debug = "u_heavy out of shield"
		"hop": _hop(to if _chance(0.6) else -to, false, "in")
		"roll": _plan([[2, Vector2(to if home < 34.0 else -to, 0), ["shield"]], [4, Vector2.ZERO]], false); debug = "roll"
		_: o.shield = false
	return _play(o) if not _q.is_empty() else o

## Something was blocked: what comes out of the shield fast enough to hit before the attacker is free again?
func _punish(sim: MatchSim, f: SimFighter, t: SimFighter, s: Dictionary) -> bool:
	var open := CpuEye.opening(s); if open < 6: return false
	var way := CpuEye.path(sim, t, s, 40); var still := PackedVector2Array(); still.resize(40); still.fill(f.pos); var late := _late() / 2; var c := {}
	for q: Array in [["grab", sim.rules.shield_grab_delay, 14.0], ["u_heavy", 0, 13.0], ["f_tilt", sim.rules.shield_drop, 9.0], ["f_heavy", sim.rules.shield_drop, 15.0], ["d_tilt", sim.rules.shield_drop, 7.0], ["u_tilt", sim.rules.shield_drop, 7.0]]:
		var k := _tab.meets(q[0], still, way, float(f.facing), CpuEye.HALF, CpuEye.TALL, q[1] + late) if _tab.rows.has(q[0]) else -1
		if k > 0 and k + int(q[1]) + late <= open: c[q[0]] = float(q[2]) * _fresh(q[0]) + (12.0 if not _tab.rows[q[0]].best.is_empty() and CpuEye.kills(sim, _tab.rows[q[0]].best, _tab.rows[q[0]].damage, s.pct, t.data.weight, way[0], f.facing) else 0.0)
	if c.is_empty(): return _jump_plan(sim, f, t, s, {"n": clampi(open + 2, 12, 36), "open": open, "kinds": ["short"], "ids": MoveTable.AIR, "late": late, "fade": 4.0}, 5.0)
	var id := _draw(c); _know = {}; _mode = ""; _left = 0; debug = id + " out of shield"
	match id:
		"grab": _note(id); _plan([[late + 1, Vector2.ZERO, ["shield"]], [2, Vector2.ZERO, ["shield", "attack"]], [2, Vector2.ZERO]])
		"u_heavy": _note(id); _plan([[late + 1, Vector2.ZERO, ["shield"]], [2, Vector2.ZERO, ["shield"], Vector2(0, 1)]])
		_: _press(f, id, f.facing, 0); _q.push_front({"n": sim.rules.shield_drop + late, "stick": Vector2.ZERO, "cstick": Vector2.ZERO, "b": []})
	return true

# ---------------------------------------------------------------- free in the air
func _in_air(sim: MatchSim, f: SimFighter, t: SimFighter, s: Dictionary, o: InputFrame) -> InputFrame:
	var gap := _at - f.pos; var dx := absf(gap.x); var to := signf(gap.x) if dx > 0.5 else float(f.facing); var look := (sim.frame + f.index) % LOOK == 0; var over := sim.stage.below(f.pos.x, f.pos.y); var high := f.pos.y - over.y
	if f.state == "special_fall": o.stick = Vector2(_home(sim, f) if _off_stage(sim, f) else -signf(f.pos.x), 0); return o
	if _mode == "hunt" and (f.pos.y < 6.0 and f.vel.y < 0.0 or absf(f.pos.x) > _edge(sim, f.pos.x) + float(_l("far_out")) + 6.0): _stop(); return _recover(sim, f, o)      # far enough
	if _mode != "air" and _mode != "hunt": _go("air", 60, _drift_home(f, gap, to), "safe" if _scared > 0 or f.state == "tumble" else "in")
	if f.state == "tumble" and f.state_frame > 8 and look: o.stick = Vector2(_dir if _dir != 0.0 else to, 0); return o      # a push of the stick ends the tumble
	if look and f.state_frame > 1 and s.inv < 20 and _chance(0.45 + 0.5 * _l("aggro")):
		var pool: Array = MoveTable.AIR
		if _attack(sim, f, t, s, pool, float(_l("nerve")) * (0.7 if _then != "safe" else 1.0)): return _play(o)
		if f.jumps_left > 0 and _mode == "air" and CpuEye.opening(s) > 6 and _chance(_l("follow")) and _jump_plan(sim, f, t, s, {"n": 34, "open": CpuEye.opening(s), "kinds": ["double"], "ids": MoveTable.AIR, "fade": 8.0}, 4.5): return _play(o)
	if _think <= 0:
		_think = maxi(6, int(_l("think")) / 2)
		if _then == "safe" and dx < 26.0 and gap.y < 0.0:       # somebody waits below
			match _draw({"stay": 1.6, "dodge": 2.0 * _l("block") if not f.air_dodged and high < 26.0 else 0.0, "jump": 0.7 if f.jumps_left > 0 else 0.0, "special": 0.4}):
				"dodge": _plan([[2, Vector2.ZERO, ["shield"]]]); debug = "air dodge"; return _play(o)
				"jump": _full = true; _dir = -to if absf(f.pos.x) < 55.0 else -signf(f.pos.x); _plan([[2, Vector2(_dir, 0), ["jump"]]]); return _play(o)
				"special": if _air_special(sim, f, s, gap, dx, to): return _play(o)
		elif _then == "in" and _mode == "air" and _chance(0.25) and _air_special(sim, f, s, gap, dx, to): return _play(o)
		elif _then in ["in", "up"] and gap.y > 20.0 and dx < 30.0 and f.vel.y < 0.4 and f.jumps_left > 0 and _chance(_l("aggro")): _dir = to if dx > 6.0 else 0.0; _plan([[2, Vector2(_dir, 0), ["jump"]]]); return _play(o)
	if look and _then == "in" and high < 16.0 and high > 5.0 and f.vel.y < 0.0 and dx < 28.0 and absf(gap.y) < 18.0 and s.inv < 20 and _chance(_l("wild")): _throw_out(f, gap); return _play(o)
	if look and _then in ["in", "up"] and _mode == "air" and dx < 8.0: _dir = 0.0
	elif look and _then == "safe": _dir = _drift_home(f, gap, to)
	elif look and _then == "in" and dx > 14.0: _dir = to
	var x := _dir * 0.9
	if x != 0.0 and _mode != "hunt" and _edge(sim, x) - f.pos.x * signf(x) < 16.0: x = -signf(f.pos.x)
	o.stick = Vector2(x, 0)
	if f.vel.y <= 0.0 and not f.fast_falling and high < 24.0 and level > 2 and ((_then == "in" and gap.y < 6.0) or (_then == "safe" and dx > 22.0)) and _mode == "air" and over.x > SimFighter.NOWHERE and _left % 5 == 0: o.stick = Vector2(0, -0.69 if over.x >= 0.0 else -1.0)
	return o
## Down again away from the opponent, but not towards the edge.
func _drift_home(f: SimFighter, gap: Vector2, to: float) -> float: return -signf(f.pos.x) if absf(f.pos.x) > 50.0 else (-to if absf(gap.x) < 36.0 else to * 0.5)
## Nothing is surely in reach, but the opponent is close: put something in between.
func _throw_out(f: SimFighter, gap: Vector2) -> void:
	var ahead := gap.x * f.facing > 0.0; var id := _draw({"n_air": 1.0 * _fresh("n_air"), "f_air": 1.2 * _fresh("f_air")} if ahead else {"b_air": 1.4 * _fresh("b_air"), "n_air": 0.8 * _fresh("n_air")}); _press(f, id, f.facing, 0)
func _air_special(sim: MatchSim, f: SimFighter, s: Dictionary, gap: Vector2, dx: float, to: float) -> bool:
	var c := {}; _special_card(sim, f, s, "d_special", gap, dx, to, c); _special_card(sim, f, s, "n_special", gap, dx, to, c)
	if c.is_empty(): return false
	var id := _draw(c); _press(f, id, to, 0); return true

# ---------------------------------------------------------------- edge of the stage
## The opponent is outside. Go out and meet it on its way (a back air, or the down air from above), or stay and cover the place where it must come up.
func _edge_guard(sim: MatchSim, f: SimFighter, t: SimFighter, s: Dictionary, edge: float) -> void:
	var side := signf(_at.x); var g := float(_l("guard")); var out := absf(_at.x) - edge; var at_edge := absf(f.pos.x - side * edge) < 34.0; var c := {}
	if not at_edge and f.platform < 0: _go("rush", 12, side, "none"); return
	if f.jumps_left > 0 and _tab.rise.get(f.kit.can_start(sim, f, "u_special"), 0.0) > 0.0 and _chance(g):
		if _jump_plan(sim, f, t, s, {"n": 46, "open": maxi(CpuEye.opening(s), 8), "kinds": ["short", "full", "off"], "ids": MoveTable.AIR, "out": float(_l("far_out")), "low": -34.0 - 2.0 * level, "turn": true, "fade": 40.0}, 3.0): return
	_special_card(sim, f, s, "n_special", Vector2(_at.x - f.pos.x, 0.0), absf(_at.x - f.pos.x), side, c)
	c.wait = 0.6; c.trap = 1.6; c.charge = 0.3 + 0.3 * g if out < 26.0 and _at.y < 12.0 else 0.0
	match _draw(c):
		"charge": _hold = rng.randi_range(8, 34); _hold_dir = Vector2(side, 0) if _at.y > -8.0 else Vector2(0, -1); _note("f_heavy" if _hold_dir.y == 0.0 else "d_heavy"); _plan([[2, Vector2.ZERO, [], _hold_dir]]); debug = "charge at the edge"
		"wait": _go("wait", 8)
		"trap": _go("trap", 12)
		_: _press(f, "n_special", side, 1); debug = "shot at the edge"

func _ledge(f: SimFighter) -> void:
	var close := absf(_at.x - f.pos.x) < 30.0; var a: Array = {"climb": [2, Vector2(0, 1)], "roll": [2, Vector2.ZERO, ["shield"]], "jump": [2, Vector2.ZERO, ["jump"]], "attack": [2, Vector2.ZERO, ["attack"]]}[_draw({"climb": 1.0, "roll": 1.0 if close else 0.4, "jump": 0.8, "attack": 1.2 if close else 0.2})]
	_plan([[rng.randi_range(3, 40 - level * 2), Vector2.ZERO], a, [4, Vector2.ZERO]], false); _dir = float(-1 if f.ledge == 1 else 1); _full = true; debug = "ledge"

## Is there a thing of mine on the stage that a "zip" can fly to?
func _anchor(sim: MatchSim, f: SimFighter) -> bool:
	return sim.articles.any(func(a: SimArticle) -> bool: return a.owner == f.index and absf(a.pos.x) < _edge(sim, a.pos.x) - 2.0 and a.pos.y > -2.0 and a.pos.distance_to(f.pos) < 100.0)

## Home from outside. Simple rule of good players: wait as long as it is safe, keep the second jump for low, the rising special for last.
func _recover(sim: MatchSim, f: SimFighter, o: InputFrame) -> InputFrame:
	var side := signf(f.pos.x); var dx := absf(f.pos.x) - _edge(sim, side); var y := f.pos.y; var v := f.vel.y + f.kb_vel.y
	var home := _home(sim, f); o.stick = Vector2(home, 0.0); debug = "recover"
	if f.state == "special_fall": return o
	if dx < 1.5 and y > 1.0: return o
	var id := f.kit.can_start(sim, f, "u_special"); var rise: float = _tab.rise.get(id, 0.0); var far_special: float = float(persona.specials.get("s_special", {}).get("recover", 0.0)); var press := sim.frame % 6 < 2
	var climb := rise + 14.0; var glide := climb * 0.62 + 6.0                # what the special gains: up, and sideways with the fall afterwards
	if v > 0.3 and y > -climb * 0.5: return o
	if far_special > 0.0 and f.vars.get("boot", true) and dx > 46.0 and y > 6.0 and not f.air_used.has("s_special") and v < 0.2: o.special = press; return o
	var low := -climb * (0.45 + 0.03 * level) if dx < glide * 0.7 else -4.0 + maxf(0.0, dx - glide) * -0.1
	if f.jumps_left > 0:
		if y < maxf(low, -26.0) or dx > glide or (y < -3.0 and dx < 12.0): o.jump = press
		return o
	if rise <= 0.0:                                          # no lift of its own: it flies to a thing that lies about. Early, and only if that lies better than this
		o.stick = Vector2(home * 0.3, 0.9) if _anchor(sim, f) else Vector2(-side, 0.0); o.special = press and y < 8.0 and _anchor(sim, f); return o
	if y < -30.0 and dx < 5.0: o.stick = Vector2(side, 0.0)          # under the edge: out first
	elif (y < low or y < -climb + 16.0) and dx < 11.0 and y < -14.0: o.stick = Vector2(-side * 0.25, 0.85); o.special = press      # up along the wall, looking home: the ledge is caught from the front
	elif y < low or dx > glide - 4.0 or y < -climb + 16.0: o.stick = Vector2(-side * 0.7 if dx > 8.0 else home * 0.2, 0.8); o.special = press
	return o

# ---------------------------------------------------------------- hit, held, thrown down
func _hurt(sim: MatchSim, f: SimFighter, o: InputFrame) -> InputFrame:
	if not _was_hurt:
		_was_hurt = true; _stop(); _think = rng.randi_range(0, 6); _di = Vector2.ZERO; _hold = 0
		if _chance(_l("di")):                                 # survival: push the launch towards the far upper corner, never along it
			var a := deg_to_rad(f.launch_angle); var d := Vector2(cos(a), sin(a)); var p := Vector2(-d.y, d.x)
			_di = p if (absf(d.x) > 0.35 and p.y > 0.0) or (absf(d.x) <= 0.35 and p.x * f.pos.x < 0.0) else -p
	o.stick = _di
	if f.tumble and f.hitlag == 0 and f.kb_vel.y + f.vel.y < 0.0 and hash([sim.frame / 20, f.index]) % 100 < int(100 * _l("tech")):
		var h := f.pos.y - sim.stage.below(f.pos.x, f.pos.y).y
		if h < 9.0 and h > -1.0: o.shield = true; o.stick = Vector2([-1.0, 0.0, 1.0][hash([sim.frame / 20, f.index, 1]) % 3], 0)
	return o
func _mash(sim: MatchSim, o: InputFrame) -> InputFrame:
	var every := 13 - level; var n := sim.frame % every
	if n < 2: o.attack = true
	elif n < 4: o.stick = Vector2(1.0 if sim.frame / every % 2 == 0 else -1.0, 0)
	return o
func _get_up(_f: SimFighter) -> void:
	var r := _draw({"attack": 0.8 if absf(_at.x - _f.pos.x) < 22.0 else 0.1, "left": 0.7, "right": 0.7, "stand": 1.0})
	_plan([[rng.randi_range(14, 40 - level * 2), Vector2.ZERO], {"attack": [2, Vector2.ZERO, ["attack"]], "left": [2, Vector2(-1, 0)], "right": [2, Vector2(1, 0)], "stand": [2, Vector2(0, 1)]}[r], [8, Vector2.ZERO]], false); debug = "get up " + r

func _throw(sim: MatchSim, f: SimFighter, t: SimFighter) -> void:
	var w := {}; var steps := []; var pct := t.percent; var fx := float(f.facing)
	for i in rng.randi_range(0, 1 + int(minf(pct, 120.0) / 45.0)): steps.append([2, Vector2.ZERO, ["attack"]]); steps.append([rng.randi_range(14, 17), Vector2.ZERO])
	for id: String in ["f_throw", "b_throw", "u_throw", "d_throw"]:
		if not _tab.rows.has(id): continue
		var h: Dictionary = f.data.moves[id]["throw"]; var side := fx * (-1.0 if h.get("back", false) else 1.0); var v := 1.0
		if CpuEye.kills(sim, h, h.damage, pct, t.data.weight, f.pos, side) and level > 2: v = 9.0
		elif absf(h.angle - 90.0) < 20.0: v = 1.0 + (2.5 if h.bkb < 60.0 else 0.5) * float(_l("follow")) if pct < 90.0 else 0.6      # low and up: something follows
		elif f.pos.x * side > 20.0: v = 2.0
		w[id] = v * _fresh(id)
	var id := _draw(w); _note(id); debug = id
	steps.append([2, {"f_throw": Vector2(fx, 0), "b_throw": Vector2(-fx, 0), "u_throw": Vector2(0, 1), "d_throw": Vector2(0, -1)}[id]]); _plan(steps, false)

## Nobody left to fight for a moment: back to the middle.
func _alone(sim: MatchSim, f: SimFighter, o: InputFrame) -> InputFrame:
	if not _q.is_empty(): return _play(o)
	if f.state == "respawn": return o
	if _off_stage(sim, f) and f.ledge < 0 and not _busy(f): return _recover(sim, f, o)
	if f.ledge >= 0: _plan([[14, Vector2.ZERO], [2, Vector2(0, 1)], [30, Vector2.ZERO]], false); return _play(o)
	_mode = ""
	if f.grounded and not _busy(f) and absf(f.pos.x) > 26.0 and f.platform < 0: o.stick = Vector2(-signf(f.pos.x) * 0.6, 0)
	elif f.grounded and not _busy(f) and _chance(0.004): _plan([[2, Vector2.ZERO, ["taunt"]], [60, Vector2.ZERO]], false)
	return o
