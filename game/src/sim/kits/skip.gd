extends Kit
## Skip. Her boot is on (heavy kicks, Go Big) or off (faster, one more jump, weaker kicks), and off means that it is a thing in the match:
## it flies, hits once, lies on the stage, can be stood on (by her), kicked away (by everybody), called back, zipped to, or hopped into.
## Public: vars.boot, vars.boot_wait (frames until a lost boot comes back), vars.aim (x of the giant shoe) while the ultimate runs.

const SOLE := 3.4                       # middle of the boot above its sole
const STAND := 6.6                      # height of a lying boot to stand on
const HALF := 4.2
const WALL := 3.0                       # half thickness of the boot against the side of the stage

var boot: SimArticle = null
var wait := 0                           # lost off stage: frames until it comes back by itself
var zip := false
var gave_jump := false
var ult := {}                           # {t, x, shoe}

func reset(sim: MatchSim, f: SimFighter) -> void:
	if boot != null: sim.remove_article(boot, "reset")
	if ult.get("shoe") != null: sim.remove_article(ult.shoe, "reset")
	boot = null; wait = 0; zip = false; gave_jump = false; ult = {}; f.vars.boot = true; f.vars.boot_wait = 0; f.vars.erase("aim")

func on(f: SimFighter) -> bool: return f.vars.boot
func fx(sim: MatchSim, f: SimFighter, name: String, at: Vector2) -> void: sim.emit("fx", {"fighter": f.index, "name": name, "at": at})

func stat(f: SimFighter, name: String, v: float) -> float:
	if on(f): return v
	match name:
		"run", "dash": return v * f.data.kit_data.run_mult_off
		"extra_jumps": return v + f.data.kit_data.extra_jump_off
		"go_big": return 0.0
	return v

func gait(f: SimFighter) -> String: return f.state if on(f) or f.state != "run" else "run_off"

func can_start(_sim: MatchSim, f: SimFighter, slot: String) -> String:
	return slot + "_off" if not on(f) and slot in ["n_special", "s_special", "u_special", "d_special"] else slot

func modify_hit(_sim: MatchSim, f: SimFighter, hit: Dictionary, _v: SimFighter) -> void:
	if not on(f) and hit.article < 0 and not (hit.id in f.data.kit_data.get("not_kicks", [])) and not f.move.has("throw"): hit.damage *= f.data.kit_data.kick_mult_off

# ---------- moves
func move_start(sim: MatchSim, f: SimFighter) -> void:
	zip = false
	match f.move.id:
		"n_special_off", "u_special_off": fx(sim, f, "skip_whistle", f.center())

func move_frame(sim: MatchSim, f: SimFighter) -> void:
	var m := f.move; var n := f.move_frame
	match m.id:
		"n_special":
			if n == m.spawn.frame: _kick_off(sim, f, m.spawn)
		"n_special_off":
			if n == int(m.recall.frame): _call_back(sim, f)
		"u_special":
			if n == m.motion[0].frames[0]: fx(sim, f, "skip_rocket", f.pos)
		"u_special_off": _zip(sim, f, m.zip, n)
		"s_special":
			for q: Dictionary in m.motion:
				if q.has("vy") and n == q.frames[0]: fx(sim, f, "skip_skim", f.pos)
		"d_special":
			if n == m.hitboxes[0].frames[0]: fx(sim, f, "skip_heel_fall", f.pos)
		"d_special_land":
			if n == 1: fx(sim, f, "skip_heel_land", f.pos)
		"d_special_off":
			if boot != null and n >= 3 and n <= int(m.fetch.frame) and _near_boot(f, m.fetch.range): f.vel.x = clampf((boot.pos.x - f.pos.x) / maxf(1.0, m.fetch.frame - n), -3.0, 3.0)
			if n == int(m.fetch.frame) and boot != null and _near_boot(f, m.fetch.range): _put_on(sim, f)

func _near_boot(f: SimFighter, d: float) -> bool: return boot != null and boot.pos.distance_to(f.pos) <= d

func _kick_off(sim: MatchSim, f: SimFighter, s: Dictionary) -> void:
	if boot != null: sim.remove_article(boot, "reset")
	f.vars.boot = false
	if not f.grounded and not gave_jump: f.jumps_left += int(f.data.kit_data.extra_jump_off); gave_jump = true
	elif f.grounded: f.refresh_air()
	boot = sim.spawn_article(f, "boot", f.world(s.offset) - Vector2(0, SOLE), Vector2(s.vx * f.facing, s.vy), _boot_hit(s))
	boot.shot = true; boot.life = 0; boot.gravity = s.gravity; boot.drag = s.get("drag", 1.0); boot.radius = s.radius; boot.hit_offset = Vector2(0, SOLE); boot.hurt = true; boot.spin = -13.0; boot.vars = {"resting": false, "returning": false}; boot.hit_by[f.index] = sim.frame + 8
	fx(sim, f, "skip_boot_kick", f.world(s.offset))

func _boot_hit(s: Dictionary, k := 1.0) -> Dictionary:
	var h := s.duplicate(); h.id_move = "n_special"; h.group = 0; h.damage = s.damage * k; return h

func _call_back(sim: MatchSim, f: SimFighter) -> void:
	if on(f): return                     # it came back while she whistled
	if boot == null:                     # it is off stage somewhere: it comes back at once
		wait = 0; _from_outside(sim, f); return
	if boot.vars.returning: return
	fx(sim, f, "skip_lace_yank", boot.pos); _loose(sim); boot.vars.returning = true; boot.hit = {}; boot.hurt = false

func _from_outside(sim: MatchSim, f: SimFighter) -> void:
	var b := sim.stage.blast; var x := clampf(f.pos.x * 1.6, b.l + 5.0, b.r - 5.0)
	boot = sim.spawn_article(f, "boot", Vector2(x, maxf(b.b + 5.0, f.pos.y - 120.0)), Vector2.ZERO); boot.life = 0; boot.spin = 17.0; boot.hit_offset = Vector2(0, SOLE); boot.vars = {"resting": false, "returning": true}

## Lace out to the boot, then along it. Out of reach: a small hop, and the boot starts to come back.
func _zip(sim: MatchSim, f: SimFighter, z: Dictionary, n: int) -> void:
	var a := int(z.frames[0]); var b := int(z.frames[1])
	if n < a or n > b: return
	if n == a:
		zip = boot != null and not boot.vars.returning and boot.pos.distance_to(f.pos) <= z.max_range
		if zip: fx(sim, f, "skip_lace_yank", boot.pos); f.facing = 1 if boot.pos.x >= f.pos.x else -1
		else: _call_back(sim, f)
	if zip and boot == null: zip = false
	if zip:
		var goal := _round_the_lip(sim, f, boot.pos); var d := goal - f.pos
		if goal == boot.pos and d.length() <= z.speed + 3.0:
			zip = false; _put_on(sim, f); f.vel = Vector2(f.facing * 0.6, 1.9)
			SimMotion.leave_ground(f); f.move_open = false; f.set_state("fall"); return
		f.vel = d.limit_length(z.speed)
		if f.grounded:
			if d.y > 5.0: SimMotion.leave_ground(f)
			else: f.vel = Vector2(signf(d.x) * z.speed, 0.0)
	elif n < a + 7:
		if f.grounded: SimMotion.leave_ground(f)
		f.vel.y = 3.4 - 0.35 * (n - a)

## From outside and below, the lace runs over the lip of the stage: first up to the ledge, then to the boot. Straight on it would pull her into the wall.
func _round_the_lip(sim: MatchSim, f: SimFighter, to: Vector2) -> Vector2:
	for side in 2:
		var l := sim.stage.ledge(side); var s := -1.0 if side == 0 else 1.0
		if (f.pos.x - l.x) * s > 0.0 and f.pos.y < l.y + 1.0 and (to.x - l.x) * s < 0.0 and to.y > l.y - 4.0: return l + Vector2(s * (f.data.width * 0.5 + 0.5), 2.0)
	return to

func _put_on(sim: MatchSim, f: SimFighter) -> void:
	if boot != null: sim.remove_article(boot, "returned")
	boot = null; wait = 0; f.vars.boot = true; f.vars.boot_wait = 0
	f.jumps_left = mini(f.jumps_left, f.data.jumps - 1); fx(sim, f, "skip_boot_on", f.pos)

func land(_sim: MatchSim, _f: SimFighter) -> void: gave_jump = false

# ---------- the boot on its own
func _loose(sim: MatchSim) -> void: boot.vars.resting = false; sim.stage.extra.erase(boot.id)

func tick(sim: MatchSim, f: SimFighter) -> void:
	if f.ledge >= 0: gave_jump = false
	if wait > 0:
		wait -= 1
		if wait == 0: _from_outside(sim, f)
	f.vars.boot_wait = wait
	if not ult.is_empty(): _shoe(sim, f)

func article_tick(sim: MatchSim, a: SimArticle) -> void:
	if a != boot: return
	var f: SimFighter = sim.fighters[a.owner]
	a.angle = fposmod(a.angle + a.spin * a.facing, 360.0) if not a.vars.resting else 0.0
	a.shot = not a.vars.resting and not a.vars.returning
	if a.vars.returning:
		var d := f.center() - Vector2(0, SOLE) - a.pos; var k: float = f.data.moves.n_special_off.recall.speed * (1.0 + a.age * 0.004)
		if d.length() <= k + 2.0:
			_put_on(sim, f)
			if not f.grounded and (f.state == "special_fall" or f.move.get("id") == "u_special_off"): f.set_state("fall")      # she whistled for it off stage: the heel rocket is back, so she may use it
			return
		a.vel = d.normalized() * minf(k, 8.0); a.pos += a.vel; return
	if a.vars.resting:
		if sim.stage.below(a.pos.x, a.pos.y + 0.5).y < a.pos.y - 0.5: _loose(sim)      # the floor went away
		return
	a.pos += a.vel; a.vel.y = maxf(a.vel.y - a.gravity, -2.6); a.vel.x *= a.drag
	var s := sim.stage.below(a.pos.x, a.prev_pos.y)
	if a.vel.y <= 0.0 and s.x > SimFighter.NOWHERE and a.pos.y <= s.y:
		a.pos.y = s.y; a.hit = {}; fx(sim, f, "boot_bounce", a.pos)
		if a.vel.y < -0.8: a.vel = Vector2(a.vel.x * 0.45, -a.vel.y * 0.4); a.gravity = 0.09
		else: a.vel = Vector2.ZERO; a.vars.resting = true; sim.stage.extra[a.id] = {"x0": a.pos.x - HALF, "x1": a.pos.x + HALF, "y": s.y + STAND, "owner": a.owner}
	else: _off_the_block(sim, a)
	if sim.stage.out_side(a.pos) != "" and a.pos.y < sim.stage.blast.t:
		sim.remove_article(a, "lost"); boot = null; wait = int(f.data.kit_data.boot_return_offstage)

## The stage is solid for the boot too, also when it is kicked with the toe already in the wall.
func _off_the_block(sim: MatchSim, a: SimArticle) -> void:
	for i in sim.stage.ground.size():
		var b := sim.stage.block(i); var low: float = sim.stage.ground[i].y_bottom
		if a.pos.y >= b.z or a.pos.y <= low or a.pos.x <= b.x - WALL or a.pos.x >= b.y + WALL: continue
		a.hit = {}
		if a.prev_pos.y <= low: a.pos.y = low; a.vel.y = -absf(a.vel.y) * 0.4; return
		var left := a.pos.x < (b.x + b.y) * 0.5; a.pos.x = b.x - WALL if left else b.y + WALL; a.vel.x = absf(a.vel.x) * (-0.4 if left else 0.4)

func article_hit(sim: MatchSim, a: SimArticle, v: SimFighter, blocked: bool) -> void:
	if a != boot: return
	a.hit = {}; a.vel = Vector2(-signf(a.vel.x) * (0.9 if blocked else 0.5), 1.5); a.gravity = 0.09; a.spin = 21.0
	fx(sim, v, "boot_bounce", a.pos)

## Anybody can kick it. Her own kick makes it a shot again.
func article_hurt(sim: MatchSim, a: SimArticle, by: SimFighter, hit: Dictionary) -> void:
	if a != boot or a.vars.returning: return
	var f: SimFighter = sim.fighters[a.owner]; var own := by.index == a.owner; var k: float = f.data.kit_data.boot_opponent_kick_speed * (0.7 + hit.damage * 0.05); _loose(sim)
	a.vel = Vector2(hit.dir * k, 1.1 + hit.damage * 0.04); a.gravity = 0.05; a.spin = 19.0; a.facing = int(hit.dir); a.hits = {}; a.vars.erase("_staled")
	a.hit = _boot_hit(f.data.moves.n_special.spawn, 0.7) if own else {}
	if own: a.vel *= 1.35
	fx(sim, by, "skip_boot_kick", a.pos)

# ---------- ultimate: The Other Shoe. She whistles, points, and the giant's right boot comes down.
func ultimate_frame(sim: MatchSim, f: SimFighter) -> void:
	var u: Dictionary = f.move.ultimate; var n := f.move_frame
	f.vel = Vector2.ZERO
	if n == 1: f.invuln = 0
	if n == u.startup and not sim.cinema.is_empty(): f.move_frame -= 1; return      # another ultimate has just started: this one waits for its own cinema
	if n == u.startup:
		ult = {"t": n, "x": clampf(f.pos.x + f.facing * 34.0, -70.0, 70.0), "shoe": null, "u": u}; f.vars.aim = ult.x; f.invuln = u.impact - u.startup + 1
		sim.emit("ult_start", {"fighter": f.index, "at": f.center(), "name": u.name}); sim.start_cinema(f, u.name, u.freeze); fx(sim, f, "skip_whistle", f.center())
	elif n > u.startup + u.freeze and n < u.lock and not ult.is_empty():
		var g := sim.stage.block(0); ult.x = clampf(ult.x + f.inp.stick.x * u.aim_speed, g.x, sim.stage.block(sim.stage.ground.size() - 1).y); f.vars.aim = ult.x

func _shoe(sim: MatchSim, f: SimFighter) -> void:
	var u: Dictionary = ult.u; ult.t += 1; var t: int = ult.t; var y := sim.stage.block(0).z
	if t == u.lock:
		ult.shoe = sim.spawn_article(f, "other_shoe", Vector2(ult.x, y + 260.0), Vector2.ZERO); ult.shoe.life = 0
	if ult.shoe == null: return
	var a: SimArticle = ult.shoe
	if t <= u.impact: var k: float = (t - u.lock) / float(u.impact - u.lock); a.pos.y = y + 260.0 * (1.0 - k * k * k)
	if t == u.impact:
		fx(sim, f, "skip_giant_stomp", Vector2(ult.x, y)); var any := false
		for v: SimFighter in sim.fighters:
			if v == f or v.untouchable() or (v.team == f.team and not sim.team_attack) or absf(v.pos.x - ult.x) > u.radius or v.pos.y > y + u.height or v.pos.y < y - 10.0: continue
			var hit := SimHits.make_hit(f.data.moves.ultimate.stomp, "ultimate"); hit.dir = signf(v.pos.x - ult.x) if absf(v.pos.x - ult.x) > 0.5 else float(f.facing); hit.at = v.center(); any = true
			SimHits.strike(sim, f, v, hit, a)
		a.hitlag = 0
		if any: sim.emit("ult_hit", {"fighter": f.index, "at": Vector2(ult.x, y)})
	if t > u.impact + 14: a.pos.y = y + 260.0 * pow(clampf((t - u.impact - 14) / float(u.length - u.impact - 14), 0.0, 1.0), 2.0)
	if t >= u.length:
		sim.remove_article(a, "done"); ult = {}; f.vars.erase("aim"); sim.emit("ult_end", {"fighter": f.index, "at": f.center()})
