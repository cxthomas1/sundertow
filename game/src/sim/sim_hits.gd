class_name SimHits
extends RefCounted
## Finds hits (swept capsules), then applies them all together, so that two fighters can hit each other in the same frame.

static var _near := [Vector2.ZERO, Vector2.ZERO]

static func run(sim: MatchSim) -> void:
	for f: SimFighter in sim.fighters: SimMoves.build_boxes(f, sim.rules)
	_clashes(sim)
	var found: Array = []
	for a: SimFighter in sim.fighters:
		if a.boxes.is_empty(): continue
		for v: SimFighter in sim.fighters:
			if v == a or v.untouchable() or (v.team == a.team and not sim.team_attack): continue
			var t := _touch(sim, a.boxes, a.hit_list, v)
			if not t.is_empty(): t.attacker = a; t.article = null; found.append(t)
		for art: SimArticle in sim.articles:
			if art.hurt and art.alive and sim.frame - int(art.hit_by.get(a.index, -99)) > 12 and art.hitlag == 0: _hit_article(sim, a, art)
	for art: SimArticle in sim.articles:
		if art.hit.is_empty() or not art.alive or art.hitlag > 0: continue
		var box := {"h": art.hit, "a": art.pos + art.hit_offset, "b": art.pos + art.hit_offset, "pa": art.prev_pos + art.hit_offset, "pb": art.prev_pos + art.hit_offset, "r": art.radius}
		for v: SimFighter in sim.fighters:
			if v.index == art.owner or v.untouchable() or (v.team == art.team and not sim.team_attack): continue
			var t := _touch(sim, [box], art.hits, v)
			if not t.is_empty(): t.attacker = sim.fighters[art.owner]; t.article = art; found.append(t)
	for t: Dictionary in found: _prepare(sim, t)      # all of them first: a trade changes both fighters, and each hit must still know its move
	for t: Dictionary in found: _land(sim, t)

# ---------- finding
## First box that reaches v, on shield or body. {victim, h, at, shield, part}
static func _touch(sim: MatchSim, boxes: Array, done: Dictionary, v: SimFighter) -> Dictionary:
	for b: Dictionary in boxes:
		if done.has(v.index * 100 + b.h.group): continue
		if v.is_shielding():
			var s := v.shield_ball(sim.rules); var c := Vector2(s.x, s.y)
			if swept(b, v, c, c, s.z): return {"victim": v, "h": b.h, "at": _surface_point(s.z), "shield": true, "part": false}
		var part := SimMoves.big_part(v, sim.rules)
		if not part.is_empty() and swept(b, v, part[0], part[1], part[2]): return {"victim": v, "h": b.h, "at": _surface_point(part[2]), "shield": false, "part": true}
		for h: Dictionary in v.hurtboxes():
			if swept(b, v, v.world(h.a), v.world(h.b), h.r): return {"victim": v, "h": b.h, "at": _surface_point(h.r), "shield": false, "part": false}
	return {}

## Does box b touch capsule c-d of fighter v, anywhere between the last frame and this one? Leaves the nearest points in _near.
static func swept(b: Dictionary, v: SimFighter, c: Vector2, d: Vector2, r: float) -> bool:
	var rr: float = (b.r + r) * (b.r + r)
	if CombatMath.seg_near(b.a, b.b, c, d, _near) <= rr: return true
	var back := v.prev_pos - v.pos; var way := maxf(((b.pa - b.a) as Vector2 - back).length(), ((b.pb - b.b) as Vector2 - back).length()); var n := int(ceilf(way / maxf(b.r + r, 1.0)))
	if back.length() > 60.0: return false          # respawned or placed: not a real movement
	for i in range(1, n + 1):
		var t := float(i) / n; var o := back * t
		if CombatMath.seg_near((b.a as Vector2).lerp(b.pa, t), (b.b as Vector2).lerp(b.pb, t), c + o, d + o, _near) <= rr: return true
	return false

## Contact point on the skin of the target.
static func _surface_point(r: float) -> Vector2: return _near[1] + (_near[0] - _near[1]).limit_length(r)

# ---------- attack against attack
## Ground attacks that meet stop each other if they are about equally strong. Two swollen parts always clash. Aerials never do.
static func _clashes(sim: MatchSim) -> void:
	var r := sim.rules
	for i in sim.fighters.size():
		var a: SimFighter = sim.fighters[i]
		if a.boxes.is_empty(): continue
		for j in range(i + 1, sim.fighters.size()):
			var b: SimFighter = sim.fighters[j]
			if a.boxes.is_empty(): break                           # already thrown back by an earlier one
			if b.boxes.is_empty() or b.team == a.team or a.go_big != b.go_big: continue
			if not a.go_big and (a.move.air or b.move.air or not a.grounded or not b.grounded): continue
			var ha := {}; var hb := {}; var at := Vector2.ZERO
			for x: Dictionary in a.boxes:
				for y: Dictionary in b.boxes:
					if a.hit_list.has(b.index * 100 + x.h.group) or b.hit_list.has(a.index * 100 + y.h.group): continue
					if ha.is_empty() and CombatMath.seg_near(x.a, x.b, y.a, y.b, _near) <= (x.r + y.r) * (x.r + y.r): ha = x.h; hb = y.h; at = (_near[0] + _near[1]) * 0.5
			if ha.is_empty(): continue
			var da: float = attack_hit(sim, a, ha, b).damage; var db: float = attack_hit(sim, b, hb, a).damage
			if a.go_big or absf(da - db) <= r.clank_range: _rebound(sim, a, b, da); _rebound(sim, b, a, db)
			elif da > db: _rebound(sim, b, a, db)                # the stronger one goes on, and may hit in this very frame
			else: _rebound(sim, a, b, da)
			sim.emit("clash", {"a": a.index, "b": b.index, "at": at, "big": a.go_big})

static func _rebound(sim: MatchSim, f: SimFighter, other: SimFighter, damage: float) -> void:
	var r := sim.rules; var big := f.go_big; var away := signf(f.pos.x - other.pos.x) if f.pos.x != other.pos.x else float(-f.facing)
	f.set_state("clash", r.go_big_clash_frames if big else r.clank_frames); f.boxes.clear()
	f.vel = Vector2(away * (r.go_big_clash_push if big else 0.6), f.vel.y); freeze(f, CombatMath.hitlag(damage), false)

static func freeze(f: SimFighter, n: int, victim: bool) -> void:
	f.hitlag = maxi(f.hitlag, n); f.hitlag_total = f.hitlag; f.hitlag_victim = victim or f.launch_pending      # in a trade both are victims

# ---------- applying
static func _dir(h: Dictionary, from: Vector2, facing: int, v: SimFighter) -> float:
	var x: float = (h.offset.x + h.offset2.x) * 0.5 if h.has("offset2") else 0.0
	if h.has("away") or absf(x) < 3.0: return signf(v.pos.x - from.x) if absf(v.pos.x - from.x) > 0.3 else float(facing)
	return signf(x) * facing

## Working copy of a hit that kits may change.
static func make_hit(h: Dictionary, id: String) -> Dictionary:
	return {"id": id, "damage": h.damage, "angle": h.angle, "bkb": h.bkb, "kbg": h.kbg, "set_kb": h.set_kb, "hitlag": h.hitlag, "sdi": h.sdi, "shieldstun": h.shieldstun,
		"effect": h.effect, "sfx": h.sfx, "launch": [1.0], "article": -1, "big": false, "part": false, "group": h.get("group", 0)}

## The hit that box h of fighter a gives to v: charge, short hop, Go Big and the kit are in it.
static func attack_hit(sim: MatchSim, a: SimFighter, h: Dictionary, v: SimFighter, part := false) -> Dictionary:
	var r := sim.rules; var hit := make_hit(h, str(a.move.get("id", h.get("id_move", "")))); hit.kind = "heavy" if a.move.get("heavy", false) else ("air" if a.move.get("air", false) else "")
	hit.dir = _dir(h, a.pos, a.facing, v); hit.part = part
	if a.move.has("charge"): hit.damage *= lerpf(1.0, a.move.charge.mult, a.charge)
	if a.go_big: hit.launch.append(r.go_big_launch); hit.big = true
	if a.short_hop and a.move.get("air", false): hit.damage *= r.short_hop_damage
	_finish_hit(sim, a, hit, v); return hit
static func _finish_hit(sim: MatchSim, a: SimFighter, hit: Dictionary, v: SimFighter) -> void:
	if hit.dir == 0.0: hit.dir = float(a.facing)
	if hit.part: hit.launch.append(sim.rules.go_big_target_mult)
	a.kit.modify_hit(sim, a, hit, v)

static func _prepare(sim: MatchSim, t: Dictionary) -> void:
	var a: SimFighter = t.attacker; var v: SimFighter = t.victim; var h: Dictionary = t.h; var art: SimArticle = t.article
	if art == null: t.hit = attack_hit(sim, a, h, v, t.part); a.hit_list[v.index * 100 + t.hit.group] = true; a.landed_hit = true
	else:
		var hit := make_hit(h, str(h.get("id_move", ""))); hit.article = art.id; hit.part = t.part; art.hits[v.index * 100 + hit.group] = true
		hit.dir = signf(art.vel.x) if absf(art.vel.x) > 0.2 else signf(v.pos.x - art.pos.x); _finish_hit(sim, a, hit, v); t.hit = hit
	t.hit.at = t.at

static func _land(sim: MatchSim, t: Dictionary) -> void:
	var a: SimFighter = t.attacker; var v: SimFighter = t.victim
	if v.untouchable(): return
	if t.shield: _block(sim, a, v, t.hit, t.article)
	else: strike(sim, a, v, t.hit, t.article)
	_stale(sim.rules, a, t.hit.id, t.article)

static func _stale(r: SimRules, a: SimFighter, id: String, art: SimArticle) -> void:
	if art != null:
		if art.vars.get("_staled", false): return
		art.vars["_staled"] = true
	elif a.staled: return
	else: a.staled = true
	a.stale.push_front(id)
	if a.stale.size() > r.stale.size(): a.stale.pop_back()

static func _block(sim: MatchSim, a: SimFighter, v: SimFighter, hit: Dictionary, art: SimArticle) -> void:
	var r := sim.rules; var d: float = hit.damage * CombatMath.stale_mult(a.stale, hit.id, r); var lag := CombatMath.hitlag(d, hit.hitlag, _electric(hit, r), r.shield_hitlag)
	var ev := {"attacker": a.index, "victim": v.index, "at": hit.at, "damage": d, "article": hit.article, "id": hit.id}
	if v.state == "shield_break": return                            # another hit of this frame has broken it
	if v.parry_left > 0 and (v.state == "shield" or v.state == "parry"):
		freeze(v, r.parry_defender_hitlag, false); v.set_state("parry", 1); v.last_raise = -9999
		if art == null: freeze(a, lag + r.parry_attacker_hitlag, false)
		sim.emit("shield_off", {"fighter": v.index, "at": v.center()}); sim.emit("parry", ev)
		if art != null: a.kit.article_hit(sim, art, v, true)
		return
	v.shield -= d * r.shield_damage_mult
	var kind := 1.0
	if art != null: kind = r.shield_stun_projectile
	elif hit.get("kind") == "heavy": kind = r.shield_stun_heavy
	elif hit.get("kind") == "air": kind = r.shield_stun_air
	var stun := CombatMath.shieldstun(d * hit.shieldstun, kind, r)
	freeze(v, lag, true); v.launch_kb = 0.0; v.set_state("shield_stun", stun); v.state_frame = 0; v.vel.x = hit.dir * minf(r.shield_push_max, (stun + 1) * r.shield_push)
	if art == null:
		freeze(a, lag, false)
		if a.grounded: a.vel.x -= hit.dir * d * r.shield_push_attacker
	sim.emit("block", ev)
	if art != null: a.kit.article_hit(sim, art, v, true)
	if v.shield <= 0.0: SimStates.break_shield(sim, v)

static func _electric(hit: Dictionary, r: SimRules) -> float: return r.electric_hitlag if hit.effect == "electric" else 1.0

## A hit on the body. Also used by throws and kits. hit: see make_hit, plus dir (1 or -1) and at.
static func strike(sim: MatchSim, a: SimFighter, v: SimFighter, hit: Dictionary, art: SimArticle = null) -> void:
	var r := sim.rules; var m := CombatMath.stale_mult(a.stale, hit.id, r); var d: float = hit.damage * m; var dk: float = hit.damage * (1.0 + (m - 1.0) * r.stale_kb_share)
	if sim.practice != null: sim.practice.before_hit(v)
	var crouch := v.crouching() and v.grounded; var before := v.percent; var mult := sim.launch_rate
	var launch := 1.0
	for x: float in hit.launch:                                     # one launch change per hit: the largest one
		if absf(x - 1.0) > absf(launch - 1.0): launch = x
	mult *= launch
	if crouch: mult *= r.crouch_kb
	v.percent = minf(999.0, before + d); a.stats.dealt += d; a.stats.hits += 1; v.stats.taken += d
	var w := v.stat("weight", v.data.weight)
	var kb := CombatMath.knockback(v.percent, dk, w, hit.bkb, hit.kbg, mult) if hit.set_kb <= 0.0 else CombatMath.set_knockback(hit.set_kb, w, mult)
	var ang := CombatMath.resolve_angle(hit.angle, kb, v.grounded); var slam := false
	if v.grounded and ang > 180.0 and ang < 360.0: ang = 360.0 - ang; kb *= r.meteor_ground_mult; slam = true      # a meteor on somebody who stands: off the floor
	var lag := CombatMath.hitlag(d, hit.hitlag * (r.projectile_hitlag if art != null else 1.0), _electric(hit, r), 1.0, r.crouch_hitlag if crouch else 1.0, _crowd(sim))
	if hit.has("lag"): lag = hit.lag
	var level := 0
	for x: float in r.level_kb: level += 1 if kb >= x else 0
	_gain(sim, a, d * r.meter_dealt); _gain(sim, v, d * r.meter_taken)
	v.last_attacker = a.index; v.last_attacked = sim.frame
	var armor: Dictionary = v.move["armor"] if v.move.get("armor") != null else {}
	if not armor.is_empty() and v.move_frame >= armor.frames[0] and v.move_frame <= armor.frames[1] and kb < float(armor.get("kb", 60.0)):
		freeze(v, lag, false)
	else:
		if v.repeat_by == a.index and v.repeat_id == hit.id and (v.hitstun > 0 or v.repeat_free <= r.repeat_memory): v.repeat_count += 1
		else: v.repeat_by = a.index; v.repeat_id = hit.id; v.repeat_count = 1
		_launch(sim, v, hit, kb, ang, level, slam); freeze(v, lag, true)
		if v.stocks == 1 and sim.would_end(v) and SimPredict.is_final(sim, v):
			sim.emit("final_hit", {"attacker": a.index, "victim": v.index, "at": hit.at}); v.hitlag = int(lag * r.final_hitlag); v.hitlag_total = v.hitlag
	if art == null: freeze(a, lag, false)
	else: art.hitlag = mini(lag, 6)
	sim.emit("hit", {"attacker": a.index, "victim": v.index, "at": hit.at, "angle": v.launch_angle, "kb": kb, "damage": d, "hitlag": lag, "effect": hit.effect, "sfx": hit.sfx,
		"level": level, "article": hit.article, "big": hit.big, "part": hit.part, "id": hit.id})
	a.kit.on_hit(sim, a, hit, v); v.kit.on_hurt(sim, v, hit, a)
	if art != null: a.kit.article_hit(sim, art, v, false)

## Put v into the hurt state. The launch itself starts when the freeze is over (end_freeze).
static func _launch(sim: MatchSim, v: SimFighter, hit: Dictionary, kb: float, ang: float, level: int, slam: bool) -> void:
	var r := sim.rules
	if v.is_shielding(): sim.emit("shield_off", {"fighter": v.index, "at": v.center()})
	SimGrab.let_go(sim, v)
	if v.launch_pending and v.launch_kb > kb: return              # still frozen by a stronger hit: that launch stays
	if v.state == "shield_break": v.shield = r.shield_after_break
	if v.ledge >= 0: v.ledge = -1
	v.set_state("hurt"); v.facing = int(-hit.dir); v.rot = 0.0
	v.launch_kb = kb; v.launch_angle = ang if hit.dir > 0.0 else 180.0 - ang; v.hurt_level = level
	v.tumble = kb >= r.tumble_kb; v.no_tech = slam; v.launch_pending = true; v.sdi_count = 0; v.sdi_mult = hit.sdi
	v.hitstun = maxi(1, CombatMath.hitstun(kb, r.tumble_kb) - r.repeat_hitstun * maxi(0, v.repeat_count - r.repeat_from + 1))
	v.launch_vertical = ang >= r.vertical_from and ang <= r.vertical_to
	v.vel = Vector2.ZERO; v.kb_vel = Vector2.ZERO; v.virt = 0.0; v.rise_frames = 0; v.fast_falling = false; v.short_hop = false; v.coyote = 0; v.ledge_count = 0; v.jumps_left = maxi(v.jumps_left, 0); v.air_dodged = false; v.air_used.clear()

static func _crowd(sim: MatchSim) -> float:
	var n := 0
	for f: SimFighter in sim.fighters: n += 1 if f.stocks > 0 or sim.endless else 0
	return sim.rules.hitlag_players[clampi(n, 0, sim.rules.hitlag_players.size() - 1)]

static func _gain(sim: MatchSim, f: SimFighter, x: float) -> void:
	var full := f.meter >= sim.rules.meter_max; f.meter = minf(sim.rules.meter_max, f.meter + x)
	if not full and f.meter >= sim.rules.meter_max: sim.emit("meter_full", {"fighter": f.index, "at": f.center()})

## During the freeze: each new push of the stick moves the victim a little.
static func in_freeze(sim: MatchSim, f: SimFighter) -> void:
	if not f.hitlag_victim or not f.launch_pending or not f.inp.stick_flick or f.sdi_count >= sim.rules.sdi_max: return
	f.sdi_count += 1; SimMotion.shift(sim, f, f.inp.stick.normalized() * sim.rules.sdi_dist * f.sdi_mult)

## The freeze is over: a hurt fighter flies off, in a direction it can bend a little.
static func end_freeze(sim: MatchSim, f: SimFighter) -> void:
	f.hitlag_victim = false
	if not f.launch_pending: return
	f.launch_pending = false
	var r := sim.rules
	if f.tumble:
		f.launch_angle = CombatMath.di(f.launch_angle, f.inp.stick, r.di_max_deg)
		var up := fposmod(f.launch_angle, 360.0); f.launch_vertical = up >= r.vertical_from and up <= r.vertical_to
	var a := deg_to_rad(f.launch_angle); f.kb_vel = Vector2(cos(a), sin(a)) * CombatMath.launch_speed(f.launch_kb)
	f.virt_last = float(CombatMath.virtual_frames(f.launch_kb)); f.virt = f.virt_last; f.virt_top = CombatMath.launch_top(f.launch_kb, r.tumble_kb)
	f.state_frame = 0
	if f.grounded:
		if f.kb_vel.y > 0.25 or f.tumble: SimMotion.leave_ground(f); f.pos.y += 0.02
		else: f.kb_vel = Vector2(signf(f.kb_vel.x) * f.kb_vel.length(), 0.0)
	if f.tumble: sim.emit("launch", {"victim": f.index, "angle": f.launch_angle, "kb": f.launch_kb, "at": f.center()})

static func _hit_article(sim: MatchSim, a: SimFighter, art: SimArticle) -> void:
	for b: Dictionary in a.boxes:
		if CombatMath.seg_near(b.a, b.b, art.pos + art.hit_offset, art.pos + art.hit_offset, _near) > (b.r + art.radius) * (b.r + art.radius): continue
		art.hit_by[a.index] = sim.frame
		var hit := make_hit(b.h, a.move.id); hit.dir = _dir(b.h, a.pos, a.facing, a) if absf(b.h.offset.x) >= 3.0 else (signf(art.pos.x - a.pos.x) if art.pos.x != a.pos.x else float(a.facing)); hit.at = _surface_point(art.radius)
		sim.fighters[art.owner].kit.article_hurt(sim, art, a, hit); return
