extends Kit
## Humph. One tank of star fuel feeds the ray blaster and the jet, and everything that burns fuel throws him the other way: a shot slides him back,
## the flame of the jet hits whoever is behind him, Backfire hits behind and pushes him on. Rules: docs/kits/humph/KIT.md. Numbers: data/fighters/humph.
## Public, in f.vars:
##   tank 0..100    red 0 no, 1 pumping above the red line, 2 full: let go now    hold 0..1 how far the flare is loaded (1 = ready)
##   lane -1, 0, 1 where the shot is aimed    dish "pack", "hand"    jet true while it burns    aim (only in the ultimate) x of the light on the floor
## Things on the stage: ray_shot, flare, jet (the flame), hatch, returned (vars.look = what it was), pillar (vars.left = frames until it strikes, vars.r, vars.wide).

const SPECIAL := SimInput.SPECIAL
const SHOTS := ["n_special", "n_special_up", "n_special_dn"]
const DRY := ["n_special_dry", "u_special_dry", "b_air_dry", "d_air_dry"]

var rest := 0                           # frames on the ground since the last use of fuel or the last hit
var held := 0                           # frames the shot has been held
var over := 0                           # frames he has pumped with a full tank
var strokes := 0
var flown := 0                          # frames the jet of this move has burnt
var speed := Vector2.ZERO               # of the jet
var hit_at := -1                        # match frame in which this air attack has really hit (not a shield)
var links := 0                          # Afterburns in this airtime
var jet: SimArticle = null
var hatch: SimArticle = null
var flare: SimArticle = null
var ult := {}                           # {t, x, u, pillars: [articles]}

func reset(sim: MatchSim, f: SimFighter) -> void:
	for a: SimArticle in sim.articles:
		if a.owner == f.index: sim.remove_article(a, "reset")
	jet = null; hatch = null; flare = null; ult = {}; rest = 0; held = 0; over = 0; strokes = 0; flown = 0; hit_at = -1; links = 0; speed = Vector2.ZERO
	f.vars.merge({"tank": float(f.data.kit_data.tank_respawn), "red": 0, "hold": 0.0, "lane": 0, "dish": "pack", "jet": false}, true); f.vars.erase("aim")

func fx(sim: MatchSim, f: SimFighter, name: String, at: Vector2, more := {}) -> void: more.merge({"fighter": f.index, "name": name, "at": at}); sim.emit("fx", more)
func _off(sim: MatchSim, a: SimArticle, why: String) -> void:
	if a != null and a.alive: sim.remove_article(a, why)

# ---------- the tank
## Fuel goes out: burnt or leaked. Tells once when it falls below what the jet needs.
func _lose(sim: MatchSim, f: SimFighter, n: float) -> void:
	var low: float = f.data.kit_data.low; var before: float = f.vars.tank; f.vars.tank = maxf(0.0, before - n); rest = 0
	if before >= low and f.vars.tank < low: fx(sim, f, "humph_low", f.center())

## Only an answer, it changes nothing: the CPU player asks too.
func can_start(_sim: MatchSim, f: SimFighter, slot: String) -> String:
	var t: float = f.vars.tank; var dry: Dictionary = f.data.kit_data.air_dry
	if slot == "n_special" and t < f.data.moves[slot].fuel: return "n_special_dry"
	if slot == "u_special" and t < f.data.moves[slot].flight.min_tank: return "u_special_dry"
	return dry[slot] if dry.has(slot) and t < f.data.moves[slot].fuel else slot

## A hit that tumbles him shakes fuel out of the gauge.
func on_hurt(sim: MatchSim, f: SimFighter, _hit: Dictionary, _attacker: SimFighter) -> void:
	var k := f.data.kit_data; rest = 0
	if not f.tumble or f.vars.tank <= k.leak_floor: return
	_lose(sim, f, minf(k.leak, f.vars.tank - k.leak_floor)); fx(sim, f, "humph_leak", f.center())

func on_hit(sim: MatchSim, f: SimFighter, hit: Dictionary, _v: SimFighter) -> void:
	if hit.article < 0 and str(hit.id) == str(f.move.get("id", "")): hit_at = sim.frame

func tick(sim: MatchSim, f: SimFighter) -> void:
	var k := f.data.kit_data
	if jet != null and not jet.alive: jet = null
	if hatch != null and not hatch.alive: hatch = null
	if flare != null and not flare.alive: flare = null
	if flown > 0 and f.move.get("id") == "u_special": speed = f.vel                       # a wall or a ceiling has taken some of it
	if f.grounded or f.ledge >= 0 or f.state == "hurt": links = 0
	if not f.grounded or f.state == "hurt": rest = 0
	else:
		rest += 1
		if rest > int(k.rest_frames) and f.vars.tank < k.rest_cap: f.vars.tank = minf(k.rest_cap, f.vars.tank + k.rest_gain)
	if not ult.is_empty(): _ult(sim, f)

# ---------- moves
func move_start(sim: MatchSim, f: SimFighter) -> void:
	var m := f.move; held = 0; over = 0; strokes = 0; flown = 0; hit_at = -1; f.vars.dish = "hand" if m.heavy or m.id == "ultimate" else "pack"
	if m.id in DRY: fx(sim, f, "humph_dry", f.center(), {"move": m.id})
	if m.has("burst"):                                                                    # pumped too long
		f.percent = minf(999.0, f.percent + m.burst.damage); f.stats.taken += m.burst.damage; f.vars.tank = float(m.burst.tank_left); f.vel = Vector2.ZERO; fx(sim, f, "humph_burst", f.center(), {"damage": m.burst.damage})

func move_end(sim: MatchSim, f: SimFighter) -> void:
	_off(sim, jet, "off"); jet = null; _off(sim, hatch, "folded"); hatch = null
	f.vars.merge({"red": 0, "hold": 0.0, "lane": 0, "dish": "pack", "jet": false}, true)

func move_frame(sim: MatchSim, f: SimFighter) -> void:
	if _afterburn(sim, f): return
	if f.move.id in SHOTS: _aim(sim, f)
	var m := f.move; var n := f.move_frame
	match m.id:
		"u_special": _fly(sim, f, m.flight, n)
		"d_special": _pump(sim, f, m.pump, n)
		"s_special":
			if n == int(m.hatch.frame): hatch = sim.spawn_article(f, "hatch", f.world(FighterData.vec(m.hatch.offset)), Vector2.ZERO); hatch.life = 0; fx(sim, f, "humph_hatch", hatch.pos)
			if n == m.first_hit: fx(sim, f, "humph_slam", f.world(m.hitboxes[0].offset))
	if m.has("recoil") and n == int(m.recoil.frame) and f.move == m: _kick(sim, f, m)

## Third hit: up + special in an air attack that has hit goes straight into the jet. A press during the freeze counts, however long the freeze is.
func _afterburn(sim: MatchSim, f: SimFighter) -> bool:
	var k: Dictionary = f.data.kit_data.afterburn; var i := f.inp
	if hit_at < 0 or not (f.move.id in k.moves) or links >= int(k.max) or f.grounded or can_start(sim, f, "u_special") != "u_special": return false
	if sim.frame - i.special_since < hit_at - sim.rules.buffer or i.dir[SPECIAL].y < sim.rules.special_stick or i.dir[SPECIAL].y < absf(i.dir[SPECIAL].x): return false
	i.clear()
	if not SimMoves.start(sim, f, "u_special"): return false
	links += 1; fx(sim, f, "humph_afterburn", f.center()); return true

## The other end of everything that burns fuel: pay, let the shot out, and be thrown the other way.
func _kick(sim: MatchSim, f: SimFighter, m: Dictionary) -> void:
	var r: Dictionary = m.recoil; _lose(sim, f, m.fuel)
	if m.has("spawn"): _shoot(sim, f, m.spawn)
	else: fx(sim, f, "humph_backfire" if m.id == "b_air" else "humph_downwash", f.world(m.hitboxes[0].offset))
	if f.grounded: f.vel.x += float(r.get("ground", 0.0)) * f.facing; return
	var up := float(r.vy); f.vel.x += float(r.vx) * f.facing; f.fast_falling = false
	f.vel.y = maxf(f.vel.y, 0.0) + up if up > 0.0 else f.vel.y + up

# ---------- blaster
## Frames 6 to 10: the stick aims. On frame 8 he waits while the button is held; long enough, and it is the flare.
func _aim(sim: MatchSim, f: SimFighter) -> void:
	var b: Dictionary = f.data.moves.n_special; var h: Dictionary = b.hold; var n := f.move_frame; var y := f.inp.stick.y
	if n < int(b.aim.frame) or n >= b.spawn.frame: return
	f.vars.lane = 1 if y > b.aim.stick else (-1 if y < -b.aim.stick and not f.grounded else 0)
	f.move = f.data.moves[b.aim.up if f.vars.lane == 1 else (b.aim.down if f.vars.lane == -1 else "n_special")]
	if n != int(h.at): return
	if f.inp.held[SPECIAL] == 1 and held < int(h.max) and f.vars.tank >= f.data.moves[h.into].fuel and (flare == null or not flare.alive):
		held += 1; f.move_frame -= 1; f.vars.hold = minf(1.0, held / float(h.full))
		if held == int(h.full): fx(sim, f, "humph_flare_ready", f.center())
	elif held >= int(h.full): SimMoves.start(sim, f, h.into)
	else: f.vars.hold = 0.0

func _shoot(sim: MatchSim, f: SimFighter, s: Dictionary) -> void:
	var h := s.duplicate(); h.id_move = "n_special"; h.group = 0
	var a := sim.spawn_article(f, s.kind, f.world(s.offset), Vector2(s.vx * f.facing, s.vy), h); a.shot = true; a.life = int(s.life); a.radius = s.radius; a.angle = rad_to_deg(a.vel.angle())
	if s.kind == "flare": flare = a; a.hurt = true; a.hit_by[f.index] = 1 << 30; fx(sim, f, "humph_flare", a.pos)      # he cannot pop his own
	else: fx(sim, f, "humph_shot", a.pos, {"lane": f.vars.lane})

# ---------- jet
## Steers with its own speed. The flame is an article behind him: there is nothing in front.
func _fly(sim: MatchSim, f: SimFighter, q: Dictionary, n: int) -> void:
	var last := int(q.loop[1]); var st := f.inp.stick; var push := st.length() >= sim.rules.stick_dead
	if n < int(q.start): f.vel *= float(q.brake); return
	if n > last: speed.y = minf(speed.y, q.carry_up) - float(q.sink); f.vel = speed; return      # let go: the last frames, still with the speed
	if flown == 0:
		var go := st.normalized() if push else Vector2(0, 1)
		if f.grounded: go = Vector2(go.x, maxf(go.y, q.take_off)).normalized(); SimMotion.leave_ground(f)
		speed = Vector2(f.vel.x * float(q.keep), 0.0) + go * float(q.kick); _lose(sim, f, q.cost_start); fx(sim, f, "humph_ignite", f.pos)
		var s: Dictionary = f.move.spawn; var h := s.duplicate(); h.id_move = "u_special"; h.group = 0
		jet = sim.spawn_article(f, "jet", _behind(f, s), Vector2.ZERO, h); jet.life = 0; jet.radius = s.radius; f.vars.jet = true
	if flown >= int(q.min_frames):                                                        # first of all: what ends it takes no speed and no fuel any more
		if _cuts(sim, f): fx(sim, f, "humph_cut", f.pos); f.set_state("fall"); f.vel = Vector2(speed.x, minf(speed.y, q.carry_up)); return
		if f.inp.held[SPECIAL] != 1: fx(sim, f, "humph_cut", f.pos); _off(sim, jet, "off"); f.vars.jet = false; f.move_frame = last; f.vel = speed; return
	flown += 1; _lose(sim, f, q.cost)
	speed = speed.move_toward(st * float(q.speed) if push else Vector2.ZERO, q.accel)
	if f.pos.y > float(q.ceiling): speed.y = minf(speed.y, 0.0)
	f.vel = speed
	if f.vars.tank <= 0.0:
		fx(sim, f, "humph_dry", f.pos, {"move": "u_special"}); f.set_state("special_fall"); f.fall_lag = int(q.dry_lag); f.vel.y = minf(f.vel.y, q.carry_up); return
	if n == last: f.move_frame = int(q.loop[0]) - 1

## A fresh attack, jump or dodge ends the jet at once and then happens. One that he cannot do any more leaves the jet alone.
func _cuts(sim: MatchSim, f: SimFighter) -> bool:
	var i := f.inp
	return i.fresh(SimInput.ATTACK, sim.rules) or i.fresh(SimInput.CSTICK, sim.rules) or (i.fresh(SimInput.JUMP, sim.rules) and f.jumps_left > 0) or (i.fresh(SimInput.SHIELD, sim.rules) and not f.air_dodged)

func _behind(f: SimFighter, s: Dictionary) -> Vector2: return f.world(s.offset) - (speed.normalized() if speed.length() > 0.3 else Vector2(0, 1)) * float(s.dist)

func land(_sim: MatchSim, f: SimFighter) -> void:
	if flown > 0 and f.move.get("id") == "u_special": f.set_state("land", f.data.moves.u_special.landing_lag)

# ---------- pump
func _pump(sim: MatchSim, f: SimFighter, c: Dictionary, n: int) -> void:
	var a := int(c.loop[0]); var b := int(c.loop[1]); var top: float = f.data.kit_data.tank_max; var before: float = f.vars.tank; var go_on := f.inp.held[SPECIAL] == 1
	if n < a or n > b: return
	if n == a: fx(sim, f, "humph_pump", f.center(), {"tank": before})
	f.vars.tank = minf(top, before + float(c.ground if f.grounded else c.air)); rest = 0
	if before < c.red and f.vars.tank >= c.red: fx(sim, f, "humph_red", f.center())
	if before < top and f.vars.tank >= top: fx(sim, f, "humph_full", f.center())
	if f.vars.tank >= top: over += 1
	f.vars.red = 2 if over > 0 else (1 if f.vars.tank >= c.red else 0)
	if not go_on and over > 0: f.move_frame = int(c.neat) - 1; f.vars.red = 0; return     # stopped in time: a short, proud end
	if over > int(c.grace): SimMoves.start(sim, f, c.burst); return
	if not go_on and strokes > 0: f.move_frame = b; f.vars.red = 0; return
	if n == b:
		strokes += 1
		if go_on: f.move_frame = a - 1
		else: f.vars.red = 0

# ---------- things
func article_tick(sim: MatchSim, a: SimArticle) -> void:
	var f: SimFighter = sim.fighters[a.owner]
	match a.kind:
		"jet":
			var s: Dictionary = f.data.moves.u_special.spawn; a.pos = _behind(f, s); a.vel = (a.pos - f.world(s.offset)).normalized(); a.angle = rad_to_deg(a.vel.angle())
			if a.age % int(s.rehit) == 0: a.hits.clear()
		"hatch":
			var d: Dictionary = f.data.moves.s_special.hatch; a.pos = f.world(FighterData.vec(d.offset))
			if f.move.get("id") == "s_special" and f.move_frame >= int(d.reflect[0]) and f.move_frame <= int(d.reflect[1]): _turn_back(sim, f, d)
			if f.move_frame > int(d.frame) + int(d.life): _off(sim, a, "folded")
		"ray_shot", "flare", "returned":
			a.vel.y -= a.gravity; a.vel.x *= a.drag; var from := a.pos; a.pos += a.vel; a.angle = rad_to_deg(a.vel.angle()); var floor_ := sim.stage.below(a.pos.x, from.y)
			if a.vel.y < 0.0 and floor_.x > SimFighter.NOWHERE and a.pos.y <= floor_.y + 0.5: a.pos.y = floor_.y; _off(sim, a, "floor")
			elif sim.stage.out_side(a.pos) != "": _off(sim, a, "out")
			else:
				for i in sim.stage.ground.size():
					var b := sim.stage.block(i)
					if a.pos.x > b.x and a.pos.x < b.y and a.pos.y < b.z and a.pos.y > sim.stage.ground[i].y_bottom: _off(sim, a, "wall")

## The plate sends free shots back to where they came from. Only things that say `shot`, and nothing that can be hit away (`hurt`).
func _turn_back(sim: MatchSim, f: SimFighter, d: Dictionary) -> void:
	for a: SimArticle in sim.articles.duplicate():
		if not a.shot or a.hurt or not a.alive or a.owner == f.index or a.hit.is_empty() or (a.team == f.team and not sim.team_attack): continue
		for k in 3:                                                                       # where it is, and its way in this frame
			var p := a.pos + a.hit_offset + a.vel * 0.5 * k; var l := Vector2((p.x - f.pos.x) * f.facing, p.y - f.pos.y)
			if l.x < d.reach[0] - a.radius or l.x > d.reach[1] + a.radius or l.y < d.height[0] - a.radius or l.y > d.height[1] + a.radius: continue
			var h := a.hit.duplicate(); h.damage = maxf(h.damage, minf(h.damage * d.mult, d.max_damage)); h.id_move = "s_special"; h.group = 0
			var v := (Vector2(maxf(absf(a.vel.x), d.least_speed) * f.facing, -a.vel.y) * float(d.speed)).limit_length(d.max_speed); sim.remove_article(a, "hatch")
			var b := sim.spawn_article(f, "returned", p, v, h); b.shot = true; b.radius = a.radius; b.life = maxi(int(d.returned_life), a.life - a.age); b.gravity = a.gravity; b.drag = a.drag; b.vars.look = a.vars.get("look", a.kind)
			fx(sim, f, "humph_return", p, {"look": b.vars.look}); break

func article_hit(sim: MatchSim, a: SimArticle, _v: SimFighter, _blocked: bool) -> void:
	match a.kind:
		"jet": a.hitlag = 0                                                              # it stays at his back
		"ray_shot", "flare", "returned": _off(sim, a, "hit")

func article_hurt(sim: MatchSim, a: SimArticle, by: SimFighter, hit: Dictionary) -> void:
	if a.kind != "flare" or (by.team == a.team and not sim.team_attack) or hit.damage < sim.fighters[a.owner].data.kit_data.pop_damage: return
	fx(sim, by, "humph_pop", a.pos); _off(sim, a, "popped")

# ---------- ultimate: Paid in Full. The dish calls, a light on the floor shows the place, five narrow pillars come down, then the wide one.
func ultimate_frame(sim: MatchSim, f: SimFighter) -> void:
	var u: Dictionary = f.move.ultimate; var n := f.move_frame; f.vel = Vector2.ZERO
	if n == u.startup and not sim.cinema.is_empty(): f.move_frame -= 1; return            # another ultimate has just started: wait for its cinema
	if n == u.startup:
		var x := _on_stage(sim, f.pos.x + f.facing * float(u.start_ahead)); ult = {"t": n - 1, "x": x, "u": u, "pillars": []}; f.vars.aim = x; f.invuln = u.impact - u.startup + 1
		sim.emit("ult_start", {"fighter": f.index, "at": f.center(), "name": u.name}); sim.start_cinema(f, u.name, u.freeze); fx(sim, f, "humph_call", f.center())
	elif n > u.startup + u.freeze and n < u.lock and not ult.is_empty(): ult.x = _on_stage(sim, ult.x + f.inp.stick.x * u.aim_speed); f.vars.aim = ult.x
func _on_stage(sim: MatchSim, x: float) -> float: return clampf(x, sim.stage.block(0).x, sim.stage.block(sim.stage.ground.size() - 1).y)

func _ult(sim: MatchSim, f: SimFighter) -> void:
	var u: Dictionary = ult.u; ult.t += 1; var t: int = ult.t
	for a: SimArticle in ult.pillars.duplicate():
		if not a.alive: ult.pillars.erase(a); continue
		a.vars.left -= 1
		if a.vars.left == 0: _strike(sim, f, a)
		elif a.vars.left < -int(u.fade): _off(sim, a, "done")
	if t == u.lock: _pillar(sim, f, u.impact - t, u.radius, true)
	for x: float in u.marks:
		if t == int(x): _pillar(sim, f, int(u.mark_frames), u.mark_radius, false)
	if t < u.length: return
	for a: SimArticle in ult.pillars: _off(sim, a, "done")
	ult = {}; f.vars.erase("aim"); sim.emit("ult_end", {"fighter": f.index, "at": f.center()})

func _pillar(sim: MatchSim, f: SimFighter, left: int, r: float, wide: bool) -> void:
	var a := sim.spawn_article(f, "pillar", Vector2(ult.x, sim.stage.block(0).z), Vector2.ZERO); a.life = 0; a.vars = {"left": left, "r": r, "wide": wide}; ult.pillars.append(a)

func _strike(sim: MatchSim, f: SimFighter, a: SimArticle) -> void:
	var u: Dictionary = ult.u; var wide: bool = a.vars.wide; var high: float = u.height if wide else u.mark_height; var any := false; fx(sim, f, "humph_column" if wide else "humph_pillar", a.pos)
	for v: SimFighter in sim.fighters:
		if v == f or v.untouchable() or (v.team == f.team and not sim.team_attack) or absf(v.pos.x - a.pos.x) > a.vars.r or v.pos.y > a.pos.y + high or v.pos.y < a.pos.y - u.depth: continue
		var hit := SimHits.make_hit(f.data.moves.ultimate.stomp if wide else f.data.moves.ultimate.mark, "ultimate"); hit.dir = signf(v.pos.x - a.pos.x) if absf(v.pos.x - a.pos.x) > 0.5 else float(f.facing); hit.at = v.center(); any = true
		SimHits.strike(sim, f, v, hit, a)
	a.hitlag = 0
	if any and wide: sim.emit("ult_hit", {"fighter": f.index, "at": a.pos})
