extends Kit
## High Five. Five lamps on his crest, one for each kind of attack: throw, special, heavy, air, quick. A hit of a kind lights its lamp. With all five lit the next
## heavy or side special is the long blade: the move "<slot>_five". Paper and reasons: docs/kits/high_five/KIT.md.
## Public: vars.lamps (five booleans), vars.missing (the dark lamp when four are lit, else -1), vars.blade 0..1 (length of the drawn blade), vars.hilt (false: the hand is open),
## vars.beam 0..1 (how long Guiding Light has been held). Keys in fighter.json "kit": kinds, calls, five_slots, easy_cap, back_with, easy_first, blade_*, sword_moves, open_hand.
## Keys in moves.json: grow, early, hold, per_lamp, aim, pose. JSON numbers are floats: frames go through int().

const LAMPS := 5

var station := {}                       # move id -> its lamp, from kit.calls
var kos := 0                            # f.stats.kos and .falls as they were when last looked at: the KO events are gone before tick comes
var falls := 0
var waited := 0                         # frames this move has stood still: the hold of the beam, the growing of the blade
var clean := false                      # nobody has touched him since this move began
var counted := false                    # this move has had its call: without it a KO during the move would light its lamp again
var parried := {}                       # who has parried this move: that is the one touch on a shield that lights nothing
var fly := Vector2.ZERO                 # speed of Lift Off, chosen once
var ult := {}                           # {t, blade} from the lock of the ultimate until the blast is over

func setup(f: SimFighter) -> void:
	var k := f.data.kit_data
	for i in LAMPS:
		for id: String in k.calls[k.kinds[i]]: station[id] = i
	f.vars.lamps = [false, false, false, false, false]; _show(f)

## Out (dead), back on the platform (in the air), or stood on the floor for a new start: match, sudden death, training. A new start is dark, a lost core is not.
func reset(sim: MatchSim, f: SimFighter) -> void:
	_end_ultimate(sim, f)
	waited = 0; clean = false; counted = false; parried.clear(); fly = Vector2.ZERO; kos = f.stats.kos
	if f.dead: return
	if f.grounded: f.vars.lamps = [false, false, false, false, false]; falls = f.stats.falls
	elif f.stats.falls > falls:
		falls = f.stats.falls
		for i: float in f.data.kit_data.easy_first:
			if lit(f) < int(f.data.kit_data.back_with): _light(sim, f, int(i))
	_show(f)

func fx(sim: MatchSim, f: SimFighter, name: String, at: Vector2, more := {}) -> void:
	var d := {"fighter": f.index, "name": name, "at": at}; d.merge(more); sim.emit("fx", d)

# ---------- the five lamps
func lit(f: SimFighter) -> int: return (f.vars.lamps as Array).count(true)
func crest(f: SimFighter) -> Vector2: return f.pos + Vector2(0, f.data.height)

## Set the line by hand: training and tests.
func set_lamps(f: SimFighter, line: Array) -> void:
	for i in LAMPS: f.vars.lamps[i] = bool(line[i])
	_show(f)

func _light(sim: MatchSim, f: SimFighter, i: int) -> void:
	if i < 0 or f.vars.lamps[i]: return
	f.vars.lamps[i] = true; var n := lit(f); _show(f)
	fx(sim, f, "five_lamp_on", crest(f), {"lamp": i, "count": n})
	if n == LAMPS: fx(sim, f, "five_ready", crest(f))

## All dark. why = name of the event: five_spent, five_lamps_out, five_stand_down.
func _dark(sim: MatchSim, f: SimFighter, why: String) -> void:
	var n := lit(f)
	if n == 0: return
	(f.vars.lamps as Array).fill(false); _show(f); fx(sim, f, why, crest(f), {"count": n})

## What is worth less than a clean hit (a shield, Stand Tall) never lights the fifth.
func _cheap(f: SimFighter) -> bool: return lit(f) < int(f.data.kit_data.easy_cap)
## The lamp Stand Tall would light now, -1 = none.
func _easiest(f: SimFighter) -> int:
	if _cheap(f):
		for i: float in f.data.kit_data.easy_first:
			if not f.vars.lamps[int(i)]: return int(i)
	return -1

func modify_hit(_sim: MatchSim, _f: SimFighter, hit: Dictionary, v: SimFighter) -> void:
	if hit.article < 0 and v.is_shielding() and v.parry_left > 0: parried[v.index] = true

func on_hit(sim: MatchSim, f: SimFighter, hit: Dictionary, v: SimFighter) -> void:
	if v.team != f.team: _light(sim, f, station.get(hit.id, -1))

## A Go Big hit that launches him puts the line out. Nothing else an opponent does costs a lamp.
func on_hurt(sim: MatchSim, f: SimFighter, hit: Dictionary, _a: SimFighter) -> void:
	clean = false
	if hit.big and f.launch_pending: _dark(sim, f, "five_lamps_out")

func tick(sim: MatchSim, f: SimFighter) -> void:
	if f.landed_hit and f.state == "attack" and not counted:                   # on_hit does not come for a hit on a shield
		counted = true
		if _cheap(f) and _met_opponent(sim, f): _light(sim, f, station.get(f.move.id, -1))
	if not ult.is_empty() and not ult.blade.alive: _end_ultimate(sim, f)      # somebody has taken the blade away
	if f.stats.kos > kos: kos = f.stats.kos; _dark(sim, f, "five_stand_down")
	_show(f)

func _met_opponent(sim: MatchSim, f: SimFighter) -> bool:
	return f.move.has("throw") or f.hit_list.keys().any(func(k: int) -> bool: return sim.fighters[k / 100].team != f.team and not parried.has(k / 100))

## Everything the view and the HUD read.
func _show(f: SimFighter) -> void:
	var k := f.data.kit_data; var id: String = f.move.id if f.state == "attack" else ""; var n := f.move_frame
	f.vars.missing = (f.vars.lamps as Array).find(false) if lit(f) == LAMPS - 1 else -1
	f.vars.hilt = not (id in k.open_hand or f.grab_target >= 0)
	f.vars.beam = waited / float(f.move.hold.max) if id == "n_special" else 0.0
	var b := 0.0
	if not f.vars.hilt: pass
	elif id == "": b = k.blade_rest
	elif f.move.has("grow"): b = lerpf(k.blade_short, k.blade_full, waited / float(f.move.grow.frames))
	elif f.move.has("ultimate"): b = lerpf(k.blade_rest, k.blade_full, clampf((n - f.move.ultimate.startup) / float(f.move.ultimate.freeze), 0.0, 1.0))
	elif id in k.sword_moves: b = k.blade_short
	f.vars.blade = b

# ---------- moves
func can_start(_sim: MatchSim, f: SimFighter, slot: String) -> String:
	if slot == "s_special" and not f.grounded and (f.air_used.has("s_special") or f.air_used.has("s_special_five")): return ""      # one dash in the air, short or long
	return slot + "_five" if lit(f) == LAMPS and slot in f.data.kit_data.five_slots else slot

func move_start(_sim: MatchSim, _f: SimFighter) -> void: waited = 0; clean = true; counted = false; parried.clear()

func move_frame(sim: MatchSim, f: SimFighter) -> void:
	var m := f.move; var n := f.move_frame
	if m.has("grow"):
		if n == int(m.grow.frame) and waited < int(m.grow.frames):             # the chord: everybody can see what is coming
			if waited == 0: fx(sim, f, "five_grow", f.world(Vector2(f.data.width, f.data.height * 0.6)))
			_stand_still(f); return
		if n == m.first_hit: _dark(sim, f, "five_spent")                       # hit or miss. Interrupted before this he keeps the line
	if m.has("early") and n >= int(m.early.from) and n < m.first_hit - 1 and _in_reach(sim, f, m.early): f.move_frame = m.first_hit - 1
	match m.id:
		"n_special": _beam(sim, f, m, n)
		"u_special": _lift_off(sim, f, m, n)
		"d_special":
			if n == m.first_hit: fx(sim, f, "five_burst", crest(f), {"lamp": _easiest(f) if f.grounded else -1})
			if n == int(m.pose.frame) and clean and f.grounded: _light(sim, f, _easiest(f))

func _stand_still(f: SimFighter) -> void: waited += 1; f.move_frame -= 1

## Somebody stands within a sword's length: cut now, do not run through.
func _in_reach(sim: MatchSim, f: SimFighter, e: Dictionary) -> bool:
	for v: SimFighter in sim.fighters:
		var d := v.pos - f.pos; var x := d.x * f.facing
		if v.team != f.team and not v.dead and v.state != "respawn" and x > 0.0 and x <= e.range and absf(d.y) <= e.height: return true
	return false

## Guiding Light: longer held = faster, thicker, stronger. Every lit lamp adds damage.
func _beam(sim: MatchSim, f: SimFighter, m: Dictionary, n: int) -> void:
	if n == int(m.hold.frame) and f.inp.held[SimInput.SPECIAL] and waited < int(m.hold.max): _stand_still(f); return
	if n != m.spawn.frame: return
	var s: Dictionary = m.spawn; var t := waited / float(m.hold.max)
	var h := s.duplicate(); h.id_move = m.id; h.group = 0; h.damage = s.damage + m.hold.damage * t + m.per_lamp * lit(f)
	var a := sim.spawn_article(f, s.kind, f.world(s.offset), Vector2(lerpf(s.vx, m.hold.vx, t) * f.facing, 0.0), h)
	a.shot = true; a.life = int(s.life); a.radius = lerpf(s.radius, m.hold.radius, t); a.vars = {"lines": f.vars.lamps.duplicate(), "power": t}

## Lift Off: the stick is read once, at take-off. From then on a straight line.
func _lift_off(sim: MatchSim, f: SimFighter, m: Dictionary, n: int) -> void:
	var go: Array = m.motion[0].frames
	if n == int(m.aim.frame):
		var st := f.inp.stick; var turn := 0.0 if st.length() < sim.rules.stick_dead else clampf(rad_to_deg(atan2(st.x, maxf(st.y, 0.0))), -m.aim.max_deg, m.aim.max_deg)
		fly = Vector2(sin(deg_to_rad(turn)), cos(deg_to_rad(turn))) * m.aim.speed
	if n == go[0]: fx(sim, f, "five_jet", f.pos, {"dir": fly.normalized()})
	if n >= go[0] and n <= go[1]: f.vel = fly
	elif n == m.motion[1].frames[0]: f.vel = fly * (m.motion[1].vy / m.aim.speed)

# ---------- things
func article_tick(sim: MatchSim, a: SimArticle) -> void:
	match a.kind:
		"palm_beam":
			a.pos += a.vel
			if _in_the_block(sim, a.pos): sim.remove_article(a, "wall")
		"great_blade": _great_blade(sim, sim.fighters[a.owner], a)

func article_hit(sim: MatchSim, a: SimArticle, v: SimFighter, blocked: bool) -> void:
	if a.kind != "palm_beam": return
	var f: SimFighter = sim.fighters[a.owner]
	if blocked and v.state != "parry" and _cheap(f): _light(sim, f, station.get(a.hit.id_move, -1))
	sim.remove_article(a, "hit")

func _in_the_block(sim: MatchSim, p: Vector2) -> bool:
	for i in sim.stage.ground.size():
		var b := sim.stage.block(i)
		if p.x > b.x and p.x < b.y and p.y < b.z and p.y > sim.stage.ground[i].y_bottom: return true
	return false

# ---------- ultimate: Five as One. The blade grows to the height of the stage, one cut, and the blast comes while he has already turned his back.
func ultimate_frame(sim: MatchSim, f: SimFighter) -> void:
	var u: Dictionary = f.move.ultimate; var n := f.move_frame
	f.vel = Vector2.ZERO
	if n == 1: f.invuln = 0; _end_ultimate(sim, f)
	if n == u.startup and not sim.cinema.is_empty(): f.move_frame -= 1; return      # another ultimate has just started: this one waits for its own cinema
	if n >= u.startup: f.kb_vel = Vector2.ZERO
	if n == u.startup:
		f.invuln = u.impact - u.startup + 1
		sim.emit("ult_start", {"fighter": f.index, "at": f.center(), "name": u.name}); sim.start_cinema(f, u.name, u.freeze)
	elif n > u.startup + u.freeze and n < u.lock and absf(f.inp.stick.x) > sim.rules.special_stick: f.facing = int(signf(f.inp.stick.x))
	elif n == u.lock:
		var a := sim.spawn_article(f, "great_blade", f.pos, Vector2.ZERO); a.life = 0; ult = {"t": n - 1, "blade": a}

## The clock of the ultimate from the lock on. It runs with the blade and not with him: somebody else may freeze or throw him between the cut and the blast.
func _great_blade(sim: MatchSim, f: SimFighter, a: SimArticle) -> void:
	if ult.get("blade") != a: sim.remove_article(a, "old"); return
	var u: Dictionary = f.data.moves.ultimate.ultimate; ult.t += 1; var t: int = ult.t
	if t <= u.impact: a.pos = f.pos; a.facing = f.facing
	if t == u.impact: _cut(sim, f, a, u)
	if t == int(u.boom): fx(sim, f, "five_boom", a.pos, {"facing": a.facing, "reach": u.reach})
	if t >= u.length: _end_ultimate(sim, f)

func _cut(sim: MatchSim, f: SimFighter, a: SimArticle, u: Dictionary) -> void:
	var any := false; var pause := int(u.boom) - int(u.impact)
	for v: SimFighter in sim.fighters:
		var x := (v.pos.x - a.pos.x) * a.facing; var y := v.pos.y - a.pos.y
		if v == f or v.untouchable() or (v.team == f.team and not sim.team_attack) or x < -u.back or x > u.reach or y > u.height or y < -u.below: continue
		var hit := SimHits.make_hit(f.data.moves.ultimate.stomp, "ultimate"); hit.dir = float(a.facing); hit.at = v.center(); hit.lag = pause; any = true
		SimHits.strike(sim, f, v, hit, a)
		v.hitlag = pause; v.hitlag_total = pause                                 # the launch waits for the blast, also on the last core, where the freeze would be longer
	a.hitlag = 0
	if any: sim.emit("ult_hit", {"fighter": f.index, "at": a.pos})

func _end_ultimate(sim: MatchSim, f: SimFighter) -> void:
	if ult.is_empty(): return
	sim.remove_article(ult.blade, "done"); ult = {}; sim.emit("ult_end", {"fighter": f.index, "at": f.center()})
