class_name CpuPlayer
extends RefCounted
## A CPU opponent. Reads the match, returns an InputFrame like a person would. It sees the opponent as they were some frames ago,
## its timing is imperfect, and it never touches the simulation. Levels 1 to 9. Design: docs/research/03-mechanics.md section 13.

const LV := {
	"react": [45, 38, 32, 28, 24, 21, 18, 16, 14], "think": [40, 34, 28, 24, 20, 17, 14, 12, 10], "jitter": [12, 10, 8, 6, 5, 4, 3, 2, 1],
	"drop": [0.30, 0.24, 0.18, 0.14, 0.10, 0.07, 0.05, 0.03, 0.02], "block": [0.05, 0.12, 0.20, 0.30, 0.40, 0.50, 0.60, 0.68, 0.75],
	"di": [0.0, 0.1, 0.25, 0.4, 0.5, 0.65, 0.8, 0.9, 0.95], "tech": [0.0, 0.05, 0.15, 0.3, 0.4, 0.55, 0.7, 0.8, 0.9], "aggro": [0.35, 0.42, 0.5, 0.56, 0.62, 0.68, 0.74, 0.8, 0.85], "guard": [0.0, 0.0, 0.1, 0.2, 0.35, 0.5, 0.7, 0.85, 1.0]}
const FREE := ["idle", "walk", "dash", "run", "skid", "turn", "crouch", "jump", "double_jump", "fall", "fast_fall", "air", "shield", "tumble", "shield_drop"]

var level := 5
var rng := RandomNumberGenerator.new()   # own generator, seeded from the match, never the simulation's
var _seen := []                          # ring of what the target looked like
var _q: Array = []                       # planned input: [{n: frames, stick, cstick, b: [buttons]}]
var _think := 0
var _recent: Array = []
var _was_hurt := false
var _di := Vector2.ZERO
var _seeded := false
var persona := {"zone": 0.25, "grab": 0.2, "special": 0.25, "jumpy": 0.45}
var debug := ""

func _init(lv := 5) -> void: level = clampi(lv, 1, 9)
func _l(k: String): return LV[k][level - 1]
func _chance(p: float) -> bool: return rng.randf() < p

func decide(sim, me: int) -> InputFrame:
	var f = sim.fighters[me]; var out := InputFrame.new()
	if not _seeded:
		_seeded = true; rng.seed = hash([sim.rng.seed if "rng" in sim else 1, me, level, "cpu"])
		var p := "res://data/fighters/%s/ai.json" % f.id
		if FileAccess.file_exists(p): persona.merge(JSON.parse_string(FileAccess.get_file_as_string(p)), true)
	if sim.phase != "fight" or f.dead: _q.clear(); return out
	var t = _target(sim, f)
	if t == null: return out
	_seen.push_back({"pos": t.pos, "vel": t.vel + t.kb_vel, "grounded": t.grounded, "move": t.move, "mf": t.move_frame, "stun": t.hitstun, "state": t.state, "pct": t.percent, "facing": t.facing, "inv": t.invuln, "shield": t.state.begins_with("shield")})
	if _seen.size() > int(_l("react")) + 1: _seen.pop_front()
	if f.hitstun > 0 or (f.hitlag > 0 and f.hitlag_victim): return _hurt(sim, f, out)
	_was_hurt = false
	if f.state in ["respawn"]: return _put(out, Vector2(signf(-f.pos.x) if absf(f.pos.x) > 5 else 0.0, -1.0 if _chance(0.03) else 0.0), Vector2.ZERO, [])
	if f.grabbed_by >= 0: return _put(out, Vector2(1.0 if sim.frame % 4 < 2 else -1.0, 0), Vector2.ZERO, ["attack"] if sim.frame % 5 == 0 else [])
	var off := _offstage(sim, f)
	if off and f.ledge < 0 and not _busy(f): _q.clear(); return _recover(sim, f, out)
	if not _q.is_empty(): return _play(out)
	if f.ledge >= 0: _ledge(f); return _play(out)
	if f.grab_target >= 0: _throw(sim, f, t); return _play(out)
	if f.state in ["down", "getup"]: _plan([[rng.randi_range(4, 24), Vector2.ZERO, Vector2.ZERO, []], [2, [Vector2(0, 1), Vector2(1, 0), Vector2(-1, 0)][rng.randi() % 3], Vector2.ZERO, []]]); return _play(out)
	if _busy(f): return _charge_hold(f, out)
	var s := _perceive(f)
	_think -= 1
	if _defend(sim, f, s): return _play(out)
	if _think <= 0: _think = int(_l("think")) + rng.randi_range(-3, 5); _choose(sim, f, t, s)
	if not _q.is_empty(): return _play(out)
	return _drift(sim, f, s, out)

# ---------- helpers
func _target(sim, f):
	var best = null; var bd := 1e9
	for o in sim.fighters:
		if o == f or o.dead or o.team == f.team: continue
		var d: float = o.pos.distance_to(f.pos) + (60.0 if o.invuln > 40 else 0.0)
		if d < bd: bd = d; best = o
	return best
func _busy(f) -> bool: return not f.move.is_empty() or not (f.state in FREE)
func _put(o: InputFrame, st: Vector2, cs: Vector2, b: Array) -> InputFrame:
	o.stick = st; o.cstick = cs
	for k in b: o.set(k, true)
	return o
func _plan(steps: Array, sloppy := true) -> void:
	_q.clear()
	if sloppy and _chance(_l("drop")): _q.append({"n": rng.randi_range(4, 14), "stick": Vector2.ZERO, "cstick": Vector2.ZERO, "b": []}); return
	for s in steps: _q.append({"n": int(s[0]), "stick": s[1], "cstick": s[2], "b": s[3]})
func _play(o: InputFrame) -> InputFrame:
	if _q.is_empty(): return o
	var s: Dictionary = _q[0]; _put(o, s.stick, s.cstick, s.b); s.n -= 1
	if s.n <= 0: _q.pop_front()
	return o
func _jit() -> int: return rng.randi_range(0, int(_l("jitter")))
func _edge(sim) -> float: return sim.stage.ground[0].x1
func _offstage(sim, f) -> bool: return not f.grounded and (absf(f.pos.x) > _edge(sim) - 1.0 or f.pos.y < -2.0)

## The target as last seen, moved forward by its old velocity for the reaction time.
func _perceive(f) -> Dictionary:
	var s: Dictionary = _seen[0].duplicate(); var dt := float(_seen.size() - 1); var g := 0.0 if s.grounded else -0.03
	s.pred = s.pos + Vector2(s.vel.x * dt * 0.8, clampf(s.vel.y * dt * 0.6 + g * dt * dt, -30.0, 30.0))
	if s.grounded: s.pred.y = s.pos.y
	s.rel = s.pred - f.pos; s.dist = absf(s.rel.x); s.dir = signf(s.rel.x) if absf(s.rel.x) > 0.5 else float(f.facing); return s

# ---------- situations
func _hurt(sim, f, o: InputFrame) -> InputFrame:
	if not _was_hurt:
		_was_hurt = true; _q.clear(); _think = rng.randi_range(0, 6); _di = Vector2.ZERO
		if _chance(_l("di")): # survival: push the launch towards the far upper corner, never along it
			var a := deg_to_rad(f.launch_angle); var d := Vector2(cos(a), sin(a)); var p := Vector2(-d.y, d.x)
			_di = p if (absf(d.x) > 0.35 and p.y > 0.0) or (absf(d.x) <= 0.35 and p.x * f.pos.x < 0.0) else -p
	o.stick = _di
	if f.tumble and f.hitlag == 0 and f.kb_vel.y + f.vel.y < 0.0 and f.pos.y < 9.0 and f.pos.y > -1.0 and absf(f.pos.x) < _edge(sim) and hash([sim.frame / 20, f.index]) % 100 < int(100 * _l("tech")): o.shield = true
	return o

func _recover(sim, f, o: InputFrame) -> InputFrame:
	var ex := _edge(sim); var side := signf(f.pos.x); var dx := absf(f.pos.x) - ex; var below: float = -f.pos.y; var v: float = f.vel.y + f.kb_vel.y
	o.stick = Vector2(-side, 0.0)
	var up_reach := float(f.data.raw.get("ai_up_reach", 58.0)) if f.data and "raw" in f.data else 58.0
	if f.state == "special_fall": return o
	var can_wait: bool = v > 0.2 or (below < 4.0 and dx < 40.0 and f.jumps_left > 0) or f.pos.y > 30.0
	if can_wait: return o
	if f.jumps_left > 0 and (below > 6.0 or dx > 34.0) and sim.frame % 3 == 0: o.jump = true; debug = "djump"; return o
	if f.jumps_left <= 0 and (below > up_reach * 0.30 or (dx > 30.0 and below > -10.0)): o.stick = Vector2(-side * (0.7 if dx > 8.0 else 0.25), 0.8); o.special = sim.frame % 2 == 0; debug = "upb"
	return o

func _ledge(f) -> void:
	var inward := float(-1 if f.ledge == 1 else 1); var w := rng.randi_range(4, 34 - level * 2); var r := rng.randf()
	var act: Array = [2, Vector2(0, 1), Vector2.ZERO, []] if r < 0.34 else [2, Vector2.ZERO, Vector2.ZERO, ["shield"]] if r < 0.58 else [2, Vector2.ZERO, Vector2.ZERO, ["jump"]] if r < 0.82 else [2, Vector2.ZERO, Vector2.ZERO, ["attack"]]
	_plan([[w, Vector2.ZERO, Vector2.ZERO, []], act, [6, Vector2(inward * 0.6, 0), Vector2.ZERO, []]], false)

func _throw(sim, f, t) -> void:
	var toward := signf(f.pos.x) if absf(f.pos.x) > 25.0 else float(f.facing); var hits := 1 if t.percent > 40.0 else 0; var steps := []
	for i in hits: steps.append([1, Vector2.ZERO, Vector2.ZERO, ["attack"]]); steps.append([9, Vector2.ZERO, Vector2.ZERO, []])
	var d: Vector2 = Vector2(toward, 0) if t.percent > 70.0 or absf(f.pos.x) > 45.0 else [Vector2(0, -1), Vector2(0, 1)][rng.randi() % 2]; steps.append([2, d, Vector2.ZERO, []]); _plan(steps, false)

func _charge_hold(f, o: InputFrame) -> InputFrame: # keep a heavy held while the target is off stage or stunned
	if f.charge > 0.0 and _hold > 0: _hold -= 1; o.cstick = _hold_dir; o.attack = true
	return o
var _hold := 0
var _hold_dir := Vector2.ZERO

func _defend(sim, f, s: Dictionary) -> bool:
	if not f.grounded: return false
	if s.move.is_empty(): return _guard_ahead(sim, f, s)
	var t := MoveTable.get_for(_tid(sim, f), {}); var id := str(s.move.get("id", "")); if not t.rows.has(id): return false
	var r: Dictionary = t.rows[id]; var now: int = s.mf + _seen.size() - 1
	if now > int(r.end) or int(r.start) - now > 10: return false
	var rel := Vector2(-s.rel.x * float(s.facing), 9.0 - s.rel.y)
	if not t.reaches(id, rel, 6.0, 9.0): return false
	var key := hash([id, sim.frame / 24, f.index]); if key % 100 >= int(100.0 * _l("block")): return false
	var hold := maxi(6, int(r.end) - now + 4)
	if key % 7 == 0: _plan([[2, Vector2(-s.dir, 0), Vector2.ZERO, ["shield"]], [8, Vector2.ZERO, Vector2.ZERO, []]], false)
	else: _plan([[hold, Vector2.ZERO, Vector2.ZERO, ["shield"]], [2, Vector2.ZERO, Vector2.ZERO, ["shield", "attack"] if s.dist < 15.0 else []], [3, Vector2.ZERO, Vector2.ZERO, []]], false)
	debug = "block"; return true
## Most attacks are faster than anybody's reaction. People block because somebody is coming at them, so this looks at the approach, not at the attack.
func _guard_ahead(sim, f, s: Dictionary) -> bool:
	var coming: float = -signf(s.rel.x) * s.vel.x; var above: bool = not s.grounded and s.vel.y < 0.4 and s.rel.y < 26.0
	if s.stun > 0 or s.shield or s.dist > 30.0 or (coming < 0.9 and not (above and s.dist < 16.0)): return false
	var key := hash(["ahead", sim.frame / 30, f.index]); if key % 100 >= int(55.0 * _l("block")): return false
	match key % 9:
		0: _plan([[2, Vector2(0, -1), Vector2.ZERO, ["shield"]], [6, Vector2.ZERO, Vector2.ZERO, []]], false); debug = "spot dodge"
		1: _plan([[2, Vector2.ZERO, Vector2.ZERO, ["shield"]], [2, Vector2(-s.dir, 0), Vector2.ZERO, ["shield"]], [6, Vector2.ZERO, Vector2.ZERO, []]], false); debug = "roll"
		_: _plan([[10 + key % 12, Vector2.ZERO, Vector2.ZERO, ["shield"]], [2, Vector2.ZERO, Vector2.ZERO, ["shield", "attack"] if s.dist < 18.0 else []], [2, Vector2.ZERO, Vector2.ZERO, []]], false); debug = "guard"
	return true
func _tid(sim, f) -> String: var t = _target(sim, f); return t.id if t != null else f.id

func _choose(sim, f, t, s: Dictionary) -> void:
	var tab := MoveTable.get_for(f.id, f.data.moves); MoveTable.get_for(t.id, t.data.moves)
	if f.meter >= 100.0 and s.dist < 90.0 and _chance(0.5): _plan([[2, Vector2.ZERO, Vector2.ZERO, ["special", "attack"]]]); debug = "ult"; return
	var edge := _edge(sim); var t_off: bool = not s.grounded and (absf(s.pred.x) > edge + 2.0 or s.pred.y < -4.0)
	if t_off: _edgeguard(f, s, edge); return
	var opts := []; var pool: Array = MoveTable.GROUND + ["grab"] if f.grounded else MoveTable.AIR
	if s.inv > 10: _plan([[12, Vector2(-s.dir, 0), Vector2.ZERO, []]]); return
	for id in pool:
		if not tab.rows.has(id): continue
		var r: Dictionary = tab.rows[id]; var lead := float(r.start) * 0.7; var face: float = float(f.facing) if not f.grounded else s.dir
		var rel := Vector2((s.rel.x + s.vel.x * lead * 0.5 - f.vel.x * lead) * face, s.rel.y + 8.0 - (f.vel.y * lead if not f.grounded else 0.0)); var hw := 4.0 + level * 0.15
		if id == "dash_attack": rel.x -= 18.0
		if not tab.reaches(id, rel, hw, 8.0): continue
		if id == "grab" and (not s.grounded or s.stun > 0): continue
		var sc: float = 4.0 + r.damage * 0.6 - r.start * 0.12
		if s.pct > 75.0: sc += r.kill * clampf((s.pct - 60.0) / 60.0, 0.0, 1.2) * 0.5
		if id == "grab": sc = 7.0 * persona.grab * 4.0 + (5.0 if s.shield else 0.0)
		if s.shield and id != "grab": sc *= 0.55
		if s.stun > int(r.start): sc *= 1.5
		opts.append([sc * _fresh(id) * rng.randf_range(0.6, 1.4), id])
	opts.sort_custom(func(a, b): return a[0] > b[0])
	if not opts.is_empty() and (_chance(0.45 + 0.5 * _l("aggro")) or s.stun > 0): _do(f, s, opts[mini(rng.randi() % 2, opts.size() - 1)][1]); return
	_neutral(sim, f, s)

func _fresh(id: String) -> float: var n := _recent.count(id); return 1.0 if n == 0 else 0.7 if n == 1 else 0.35
func _note(id: String) -> void: _recent.push_back(id); if _recent.size() > 5: _recent.pop_front()

func _do(f, s: Dictionary, id: String) -> void:
	_note(id); debug = id; var d: float = s.dir; var fx := float(f.facing); var st := Vector2.ZERO; var cs := Vector2.ZERO; var b := []; var pre := []
	if _jit() > 0 and f.grounded: pre.append([_jit() + 1, Vector2.ZERO, Vector2.ZERO, []])
	if f.grounded and d != fx and id != "d_heavy" and id != "u_heavy" and id != "u_tilt": pre.append([2, Vector2(d * 0.5, 0), Vector2.ZERO, []])
	match id:
		"jab1": _plan(pre + [[1, Vector2.ZERO, Vector2.ZERO, ["attack"]], [6, Vector2.ZERO, Vector2.ZERO, []], [1, Vector2.ZERO, Vector2.ZERO, ["attack"]], [7, Vector2.ZERO, Vector2.ZERO, []], [1, Vector2.ZERO, Vector2.ZERO, ["attack"]], [3, Vector2.ZERO, Vector2.ZERO, []]]); return
		"grab": b = ["grab"]
		"f_tilt": st = Vector2(d * 0.5, 0); b = ["attack"]
		"u_tilt": st = Vector2(0, 0.5); b = ["attack"]
		"d_tilt": st = Vector2(0, -0.6); pre.append([1, st, Vector2.ZERO, []]); b = ["attack"]
		"dash_attack": pre.append([5, Vector2(d, 0), Vector2.ZERO, []]); st = Vector2(d, 0); b = ["attack"]
		"f_heavy": cs = Vector2(d, 0)
		"u_heavy": cs = Vector2(0, 1)
		"d_heavy": cs = Vector2(0, -1)
		"n_air": b = ["attack"]
		"f_air": cs = Vector2(fx, 0); st = Vector2(d * 0.8, 0)
		"b_air": cs = Vector2(-fx, 0); st = Vector2(d * 0.8, 0)
		"u_air": cs = Vector2(0, 1); st = Vector2(d * 0.5, 0)
		"d_air": cs = Vector2(0, -1)
	if id.ends_with("_heavy"): _hold = (rng.randi_range(8, 40) if s.stun > 20 or s.state == "shield_break" else rng.randi_range(0, 6)); _hold_dir = cs
	_plan(pre + [[2, st, cs, b], [2, st if not f.grounded else Vector2.ZERO, Vector2.ZERO, []]])

func _edgeguard(f, s: Dictionary, edge: float) -> void:
	var side := signf(s.pred.x); var g := float(_l("guard")); debug = "edgeguard"
	if f.grounded and absf(f.pos.x - side * edge) > 16.0: _plan([[8, Vector2(signf(side * (edge - 9.0) - f.pos.x), 0), Vector2.ZERO, []]], false); return
	if f.grounded and _chance(g * 0.55) and absf(s.pred.x) < edge + 55.0 and s.pred.y > -45.0:
		_plan([[4, Vector2(side, 0), Vector2.ZERO, ["jump"]], [7, Vector2(side, 0), Vector2.ZERO, []], [2, Vector2(side, 0), Vector2(side, 0) if f.facing == side else Vector2(-f.facing * 1.0, 0), []], [10, Vector2(side * 0.3, 0), Vector2.ZERO, []], [18, Vector2(-side, 0), Vector2.ZERO, []]]); return
	if f.grounded and _chance(0.3): _hold = rng.randi_range(10, 40); _hold_dir = Vector2(side, 0) if _chance(0.5) else Vector2(0, -1); _plan([[2, Vector2.ZERO, _hold_dir, []]]); return
	if f.grounded and _chance(persona.zone): _plan([[2, Vector2(side * 0.4, 0), Vector2.ZERO, []], [2, Vector2.ZERO, Vector2.ZERO, ["special"]]]); return
	_plan([[8, Vector2.ZERO, Vector2.ZERO, []]], false)

func _neutral(sim, f, s: Dictionary) -> void:
	var d: float = s.dir; var r := rng.randf(); var ag := float(_l("aggro")); var above: float = s.rel.y
	if not f.grounded: return
	if above > 14.0 and s.dist < 60.0: # the target is on a platform or in the air: go up
		var n := 6 if above > 20.0 else 2; _plan([[2, Vector2(d * 0.4, 0), Vector2.ZERO, []], [n, Vector2(d * (0.8 if s.dist > 8.0 else 0.0), 0), Vector2.ZERO, ["jump"]], [9, Vector2(d * (0.6 if s.dist > 8.0 else 0.0), 0), Vector2.ZERO, []], [2, Vector2.ZERO, Vector2(0, 1), []], [6, Vector2.ZERO, Vector2.ZERO, []]]); debug = "chase up"; return
	if above < -14.0 and s.dist < 50.0: _plan([[2, Vector2(0, -1), Vector2.ZERO, []], [8, Vector2(d * 0.5, 0), Vector2.ZERO, []]], false); debug = "drop"; return
	if s.dist > 45.0 and r < persona.zone: _note("n_special"); _plan([[2, Vector2(d * 0.4, 0), Vector2.ZERO, []], [2, Vector2.ZERO, Vector2.ZERO, ["special"]], [4, Vector2.ZERO, Vector2.ZERO, []]]); debug = "zone"; return
	if s.dist > 26.0 and s.dist < 70.0 and r < persona.zone + persona.special * 0.5 and _fresh("s_special") > 0.6: _note("s_special"); _plan([[2, Vector2(d, 0), Vector2.ZERO, ["special"]]]); debug = "side b"; return
	if s.dist < 42.0 and r > 1.0 - persona.jumpy * ag: # short hop aerial
		var back: bool = float(f.facing) != d; var hold := 2 if _chance(0.75) else 6
		_plan([[hold, Vector2(d, 0), Vector2.ZERO, ["jump"]], [3 + rng.randi_range(0, 4), Vector2(d, 0), Vector2.ZERO, []], [2, Vector2(d, 0), Vector2(d, 0), []], [6, Vector2(d * 0.7, 0), Vector2.ZERO, []], [6, Vector2(d * (0.2 if not back else 0.6), -1.0), Vector2.ZERO, []]]); _note("f_air"); debug = "short hop"; return
	if r < ag: _plan([[int(clampf((s.dist - 10.0) / 2.2, 3.0, 14.0)), Vector2(d, 0), Vector2.ZERO, []]], false); _think = 1; debug = "approach"; return
	if s.dist < 34.0: _plan([[rng.randi_range(5, 11), Vector2(-d, 0), Vector2.ZERO, []], [2, Vector2(d * 0.5, 0), Vector2.ZERO, []]], false); debug = "space"; return
	_plan([[rng.randi_range(6, 14), Vector2(d * 0.45, 0), Vector2.ZERO, []]], false); debug = "walk"

func _drift(sim, f, s: Dictionary, o: InputFrame) -> InputFrame:
	if not f.grounded:
		var lim := _edge(sim) - 6.0; var want: float = s.dir if s.dist > 12.0 else 0.0
		if absf(f.pos.x + want * 8.0) > lim: want = -signf(f.pos.x)
		o.stick = Vector2(want * 0.8, 0.0)
	return o
