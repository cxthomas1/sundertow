class_name SimMotion
extends RefCounted
## Gravity, launch flight, and collision with the stage. Long steps are cut into pieces, so nothing passes through a floor.

const STEP := 3.5                      # longest piece of a move, in u
const STOP_AT_EDGE := ["idle", "turn", "crouch", "shield", "shield_drop", "spot_dodge", "roll_f", "roll_b", "tech", "tech_roll", "getup", "getup_roll", "down", "taunt", "attack", "grab_hold", "shield_break", "skid"]
const NO_BODY := ["ledge_hang", "ledge_climb", "ledge_roll", "ledge_jump", "held", "thrown", "respawn", "entrance", "tech_wall"]

static func leave_ground(f: SimFighter) -> void:
	if f.grounded: f.airtime = 0
	f.grounded = false; f.surface = SimFighter.NOWHERE; f.platform = -1

static func stand_on(f: SimFighter, s: int, y: float) -> void:
	f.grounded = true; f.surface = s; f.platform = s if s >= 0 and s < SimStage.ARTICLE_BASE else -1; f.pos.y = y; f.vel.y = 0.0

static func tick(sim: MatchSim, f: SimFighter) -> void:
	if f.state in NO_BODY or f.ledge >= 0: return
	var d := f.vel
	if f.kb_vel != Vector2.ZERO or f.virt > 0.0: d += flight(f, f.kb_vel)
	if f.grounded and f.surface != SimFighter.NOWHERE: d += sim.stage.carry(f.surface)
	travel(sim, f, d)
	if not f.grounded: gravity(f, sim.rules)
	if f.hitstun > 0 and f.state == "hurt": f.hitstun -= 1
	if not f.grounded: f.airtime += 1
	if f.coyote > 0 and not f.grounded: f.coyote -= 1
	if f.drop_through != SimFighter.NOWHERE:
		var s := sim.stage.span(f.drop_through)
		if f.grounded or f.vel.y + f.kb_vel.y > 0.0 or f.pos.y < s.z - 1.0 or f.pos.x < s.x or f.pos.x > s.y: f.drop_through = SimFighter.NOWHERE

## Runs after the step, so a jump's first frame uses its full speed (note 03, 11.7).
static func gravity(f: SimFighter, r: SimRules) -> void:
	if f.state in NO_BODY: return
	if f.state == "attack" and SimMoves.floats(f): return
	if f.state == "air_dodge" and f.dodge_dir != Vector2.ZERO and f.state_frame <= int(f.state_data.move): return
	if f.rise_frames > 0: f.rise_frames -= 1; f.vel.y -= f.rise_g; return      # 55% of a jump in the first four frames
	var g := f.stat("gravity", f.data.gravity); var top := f.stat("fall", f.data.fall)
	if f.state == "hurt" and f.launch_vertical: g = CombatMath.vertical_gravity(f.stat("weight", f.data.weight)); top = r.vertical_fall
	elif f.fast_falling: top = f.stat("fast_fall", f.data.fast_fall)
	if f.vel.y < -top: f.vel.y = minf(f.vel.y + 0.3, -top)
	else: f.vel.y = maxf(f.vel.y - g, -top)

## One real frame of launch flight. A strong launch plays several of its frames in one (note 03, 1.7). Returns the way, slows kb_vel down.
static func flight(f: SimFighter, v: Vector2) -> Vector2:
	var l := {"v": v, "virt": f.virt}
	var d := fly(l, f.virt_last, f.virt_top)
	f.kb_vel = l.v; f.virt = l.virt
	return d
## The same without a fighter, for predictions. l = {v, virt}.
static func fly(l: Dictionary, last: float, top: float) -> Vector2:
	var m := 1.0; var speed: float = l.v.length(); var dir: Vector2 = l.v / speed if speed > 0.0 else Vector2.ZERO; var way := 0.0
	if l.virt > 0.0: m = CombatMath.launch_step(l.virt, last, top); l.virt = maxf(0.0, l.virt - m)
	while m > 0.0 and speed > 0.0:
		var k := minf(1.0, m); way += speed * k; speed = maxf(0.0, speed - CombatMath.LAUNCH_DECAY * k); m -= k
	l.v = dir * speed
	return dir * way

static func travel(sim: MatchSim, f: SimFighter, d: Vector2) -> void:
	var n := maxi(1, int(ceilf(d.length() / STEP))); var st := f.state
	for i in n:
		if f.grounded: _ground_step(sim, f, d.x / n)
		else: _air_step(sim, f, d / n)
		if f.state != st or f.dead: return      # landed, bounced, caught a ledge ...: the rest of the way is lost
	if f.grounded and f.surface != SimFighter.NOWHERE: f.pos.y = sim.stage.span(f.surface).z

static func _ground_step(sim: MatchSim, f: SimFighter, dx: float) -> void:
	var s := sim.stage.span(f.surface); var x := f.pos.x + dx
	if s.x > s.y: _fall_off(sim, f); return    # the floor is gone
	if x >= s.x and x <= s.y: f.pos.x = x; return
	var out := x < s.x
	if f.pos.x < s.x - 0.01 or f.pos.x > s.y + 0.01: _fall_off(sim, f); return
	var hold: bool = f.state in STOP_AT_EDGE and not f.move.get("edge_slide", false)
	if f.state == "walk": hold = absf(f.inp.stick.x) < 0.6
	if f.state == "land": hold = absf(f.vel.x) < 0.5
	if f.state == "shield_stun": hold = false
	if hold: f.pos.x = s.x if out else s.y; f.vel.x = 0.0; f.kb_vel.x = 0.0; return
	f.pos.x = x; _fall_off(sim, f)

static func _fall_off(sim: MatchSim, f: SimFighter) -> void:
	var go := f.state in ["walk", "dash", "run"]
	leave_ground(f); f.fast_falling = false
	if f.state == "hurt" or f.state == "attack": return
	if f.is_shielding(): sim.emit("shield_off", {"fighter": f.index, "at": f.center()})
	if f.state == "jumpsquat": SimActions.jump(sim, f, "full"); return
	if go: f.coyote = sim.rules.coyote
	if f.state != "shield_break" and f.state != "clash" and f.state != "grab_release": f.set_state("fall")

static func _air_step(sim: MatchSim, f: SimFighter, d: Vector2) -> void:
	var from := f.pos; var to := from + d
	var hit := _floor_between(sim, f, from, to)
	if hit.x > SimFighter.NOWHERE: f.pos = Vector2(hit.z, hit.y); land(sim, f, int(hit.x)); return
	f.pos = _solid(sim, f, from, to)
	if f.dead or f.grounded: return
	SimLedge.try_grab(sim, f)

## The surface that a step comes down on: (surface, y, x). NOWHERE = none.
static func _floor_between(sim: MatchSim, f: SimFighter, a: Vector2, b: Vector2) -> Vector3:
	var best := Vector3(SimFighter.NOWHERE, -1e9, b.x)
	if b.y > a.y or (b.y == a.y and f.vel.y > 0.0): return best
	var st := sim.stage; var soft := passes_platforms(f, sim.rules)
	for i in st.ground.size(): best = _lower(best, -1 - i, st.block(i), a, b)
	if not soft:
		for i in st.platforms.size():
			if i != f.drop_through: best = _lower(best, i, st.span(i), a, b)
		for id: int in st.extra:
			if st.extra[id].owner == f.index and id + SimStage.ARTICLE_BASE != f.drop_through: best = _lower(best, id + SimStage.ARTICLE_BASE, st.span(id + SimStage.ARTICLE_BASE), a, b)
	return best
static func _lower(best: Vector3, s: int, sp: Vector3, a: Vector2, b: Vector2) -> Vector3:
	if a.y < sp.z - 0.05 or b.y > sp.z or sp.z <= best.y: return best
	var x := b.x if a.y == b.y else lerpf(a.x, b.x, clampf((a.y - sp.z) / (a.y - b.y), 0.0, 1.0))
	return Vector3(s, sp.z, x) if x >= sp.x and x <= sp.y else best

## Holding down falls through platforms. Not in hitstun, and not at the end of a Heel Drop kind of move.
static func passes_platforms(f: SimFighter, r: SimRules) -> bool:
	if f.state == "hurt" or f.state == "tumble" or f.state == "special_fall" or f.state == "shield_break" or f.state == "ledge_trump": return false
	if f.state == "attack" and not f.move.air: return false
	return f.inp.stick.y <= -r.plat_pass_stick and (f.inp.flick_y_age > 4 or f.fast_falling)

## Walls and underside of the ground blocks. A body half over the edge slides out softly.
static func _solid(sim: MatchSim, f: SimFighter, a: Vector2, b: Vector2) -> Vector2:
	var hw := f.data.width * 0.5; var h := f.data.height; var st := sim.stage
	for i in st.ground.size():
		var s := st.block(i); var low: float = st.ground[i].y_bottom
		if b.x <= s.x - hw or b.x >= s.y + hw or b.y >= s.z or b.y + h <= low: continue
		if a.y + h <= low + 0.01:
			b.y = low - h; f.vel.y = minf(f.vel.y, 0.0)
			if f.kb_vel.y > 0.0: _bounce(sim, f, Vector2(1, -1)); b.y -= 0.02
			continue
		var left := a.x < (s.x + s.y) * 0.5; var edge := s.x - hw if left else s.y + hw; var deep := absf(b.x - edge)
		if (a.x > s.x - hw and a.x < s.y + hw) and deep < hw * 1.5: b.x = move_toward(b.x, edge, maxf(sim.rules.wall_slide, absf(b.x - a.x)))
		else:
			b.x = edge
			var into := signf(edge - (s.x + s.y) * 0.5)      # outward
			if f.kb_vel.x * into < 0.0 and f.tumble: _bounce(sim, f, Vector2(-1, 1))
			elif f.vel.x * into < 0.0: f.vel.x = 0.0; f.kb_vel.x = 0.0
	return b

## Off a wall or the underside while launched: a tech stops it dead, otherwise it goes on in the mirrored direction.
static func _bounce(sim: MatchSim, f: SimFighter, m: Vector2) -> void:
	var r := sim.rules; var speed := (f.kb_vel + f.vel).length()
	if SimStates.can_tech(f, r, speed):
		f.hitstun = 0; f.tumble = false; f.kb_vel = Vector2.ZERO; f.vel = Vector2.ZERO; f.virt = 0.0
		f.set_state("tech_wall", r.tech_wall, {"invuln": [1, r.tech_wall]}); f.invuln = maxi(f.invuln, r.tech_wall + 6)
		f.jumps_left = maxi(f.jumps_left, 1); sim.emit("tech", {"fighter": f.index, "at": f.pos, "wall": true}); return
	f.kb_vel *= m * r.bounce_keep; f.vel *= m
	sim.emit("bounce", {"fighter": f.index, "at": f.pos, "speed": speed})

# ---------- landing
static func land(sim: MatchSim, f: SimFighter, s: int) -> void:
	var r := sim.rules; var v := f.vel + f.kb_vel; var speed := v.length(); var y := f.pos.y; var fast := f.fast_falling
	if f.state == "hurt" and f.tumble and not SimStates.can_tech(f, r, speed) and -v.y > r.bounce_speed:
		f.vel.y = 0.0; f.kb_vel = Vector2(v.x, -v.y) * r.bounce_keep; f.pos.y = y + 0.02; f.virt_top = 1.0
		sim.emit("bounce", {"fighter": f.index, "at": f.pos, "speed": speed}); return
	stand_on(f, s, y)
	f.refresh_air(); f.short_hop = false; f.fast_falling = false; f.rise_frames = 0; f.coyote = 0; f.ledge_count = 0; f.launch_vertical = false; f.airtime = 0
	var lag := 0; var heavy := false
	match f.state:
		"hurt":
			if f.tumble: SimStates.floor_hit(sim, f, speed); heavy = true
			else: f.kb_vel.y = 0.0
		"tumble": SimStates.floor_hit(sim, f, speed); heavy = true
		"attack": lag = SimMoves.land(sim, f)
		"special_fall": lag = maxi(f.fall_lag, r.land_hard)
		"air_dodge": lag = int(f.state_data.lag)
		"shield_break", "ledge_trump", "clash", "grab_release": f.vel.y = 0.0
		_: lag = r.land_hard if fast or v.y < -f.data.fall * 0.9 else r.land_soft
	if f.kb_vel != Vector2.ZERO and f.state != "hurt": f.vel.x += f.kb_vel.x; f.kb_vel = Vector2.ZERO; f.virt = 0.0
	if lag > 0:
		f.set_state("land", lag); heavy = heavy or lag >= r.land_heavy_from
	sim.emit("land", {"fighter": f.index, "at": f.pos, "heavy": heavy, "surface": s, "speed": speed})
	f.kit.land(sim, f)

# ---------- bodies
## Standing opponents push each other apart a little.
static func push_bodies(sim: MatchSim) -> void:
	for i in sim.fighters.size():
		var a: SimFighter = sim.fighters[i]
		if not _solid_body(a): continue
		for j in range(i + 1, sim.fighters.size()):
			var b: SimFighter = sim.fighters[j]
			if b.team == a.team or not _solid_body(b) or absf(a.pos.y - b.pos.y) > 4.0: continue
			var dx := b.pos.x - a.pos.x; var gap := (a.data.width + b.data.width) * 0.5 - absf(dx)
			if gap <= 0.0: continue
			var side := signf(dx) if dx != 0.0 else (1.0 if (a.index + sim.frame) % 2 == 0 else -1.0); var p := minf(sim.rules.push_speed, gap * 0.5)
			_push(sim, a, -side * p); _push(sim, b, side * p)
static func _solid_body(f: SimFighter) -> bool:
	return f.grounded and not f.dead and f.hitlag == 0 and f.grab_target < 0 and not (f.state in ["roll_f", "roll_b", "tech_roll", "getup_roll", "held", "thrown", "respawn", "entrance", "down", "ledge_climb", "ledge_roll"])
static func _push(sim: MatchSim, f: SimFighter, dx: float) -> void:
	var s := sim.stage.span(f.surface); f.pos.x = clampf(f.pos.x + dx, minf(s.x, f.pos.x), maxf(s.y, f.pos.x))

## Small shift by the player during a freeze (SDI). Stops at floors and walls.
static func shift(sim: MatchSim, f: SimFighter, d: Vector2) -> void:
	if f.grounded:
		var s := sim.stage.span(f.surface)
		if s.x <= s.y: f.pos.x = clampf(f.pos.x + d.x, s.x, s.y)      # else the floor has just gone (her boot was kicked away)
		return
	var to := f.pos + d; var hit := _floor_between(sim, f, f.pos, to)
	if hit.x > SimFighter.NOWHERE: to.y = hit.y + 0.02
	f.pos = _solid(sim, f, f.pos, to)
