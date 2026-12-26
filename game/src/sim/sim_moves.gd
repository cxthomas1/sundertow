class_name SimMoves
extends RefCounted
## Runs one move: start, frames, charge and Go Big, its own motion, landing, and the list of active hitboxes.

const HELD := [SimInput.ATTACK, SimInput.CSTICK]

## slot = what the player asked for; the kit may swap or refuse it. side: 1 or -1 turns the fighter, 0 keeps the facing.
static func start(sim: MatchSim, f: SimFighter, slot: String, side := 0) -> bool:
	var id := f.kit.can_start(sim, f, slot)
	if id == "" or not f.data.moves.has(id): return false
	var m: Dictionary = f.data.moves[id]
	if not f.grounded:
		if m.air_uses > 0 and f.air_used.get(id, 0) >= m.air_uses: return false
		if m.air_uses > 0: f.air_used[id] = f.air_used.get(id, 0) + 1
	if f.grab_target >= 0 and not m.has("throw") and not m.has("pummel"): SimGrab.let_go(sim, f)      # both hands are needed
	if f.move_open: f.kit.move_end(sim, f)
	if side != 0 and not m.air: f.facing = side
	var slide := f.vel.x
	f.set_state("attack"); f.move = m; f.move_frame = 1; f.move_open = true
	f.hit_list = {}; f.landed_hit = false; f.staled = false; f.holding = false; f.charge = 0.0; f.charge_frames = 0; f.hold_frames = 0; f.finger_frames = 0
	f.go_big = false; f.big_frames = 0; f.tumble = false
	if not f.grounded and not m.air:       # specials brake the fall a little, so that they are easy to place
		f.vel *= sim.rules.special_air_brake; f.fast_falling = false; f.rise_frames = 0
	elif f.grounded and f.kb_vel != Vector2.ZERO: f.kb_vel = Vector2.ZERO
	if m.has("motion") and not m.motion.is_empty() and f.grounded: f.vel.x = slide * 0.5
	sim.emit("move", {"fighter": f.index, "id": id, "at": f.pos})
	f.kit.move_start(sim, f)
	return true

static func advance(sim: MatchSim, f: SimFighter) -> void:
	var m := f.move
	if f.holding:
		f.charge_frames += 1; f.charge = clampf(f.charge_frames / float(m.charge.max), 0.0, 1.0)
		if f.charge_frames % 6 == 0: sim.emit("charge", {"fighter": f.index, "amount": f.charge, "at": f.center()})
		if f.charge_frames == m.charge.max and m.has("big") and f.stat("go_big", 1.0) > 0.0:
			f.go_big = true; f.big_frames = 0; sim.emit("big", {"fighter": f.index, "at": f.center(), "part": m.big.part})
		var h := false
		for b: int in HELD: h = h or f.inp.held[b] == 1
		if h and f.charge_frames < m.charge.max + m.charge.hold: return
		f.holding = false
	elif m.until_land and not f.grounded and f.move_frame == m.hold_at and f.hold_frames < sim.rules.until_land_max: f.hold_frames += 1; return
	elif SimActions.finger_open(f, sim.rules): f.finger_frames += 1; return
	f.move_frame += 1
	if f.move_frame > m.total: finish(sim, f)

static func finish(sim: MatchSim, f: SimFighter) -> void:
	var m := f.move; var fall: bool = m.special_fall and not f.grounded
	f.kit.move_end(sim, f); f.move_open = false
	if m.has("pummel") and f.grab_target >= 0: f.set_state("grab_hold"); return
	if f.move != m: return
	if m.id == "ledge_attack": SimLedge.arrive(f)
	f.go_free()
	if fall: f.set_state("special_fall"); f.fall_lag = m.landing_lag

## The speed of this frame, and everything that happens on it.
static func drive(sim: MatchSim, f: SimFighter) -> void:
	var m := f.move; var n := f.move_frame; var r := sim.rules; var st := f.inp.stick
	if m.has("charge") and n == m.charge.frame and f.charge_frames == 0:
		for b: int in HELD: f.holding = f.holding or f.inp.held[b] == 1
	if m.has("invuln") and n == m.invuln[0]: f.invuln = maxi(f.invuln, m.invuln[1] - m.invuln[0] + 1)
	var moved := false
	for q: Dictionary in m.motion:
		if n < q.frames[0] or n > q.frames[1]: continue
		moved = true
		if q.has("vx"): f.vel.x = float(q.vx) * f.facing + st.x * float(q.get("steer", 0.0))
		if q.has("vy"):
			f.vel.y = float(q.vy)
			if f.vel.y > 0.0 and f.grounded: SimMotion.leave_ground(f); f.short_hop = false
	if not moved:
		if f.grounded: SimStates.friction(f, f.stat("traction", f.data.traction), r)
		elif m.air: SimStates.air_drift(f, r, 1.0)
		elif f.state == "attack" and m.id != "ultimate": SimStates.air_drift(f, r, r.special_drift)
	if n == m.first_hit or (m.has("grab") and n == m.grab.frames[0]): sim.emit("swing", {"fighter": f.index, "id": m.id, "at": f.world(m.get("swing_at", Vector2(8, 8)))})
	if m.last_hit > 0 and n == m.last_hit + 1 and not f.landed_hit: sim.emit("whiff", {"fighter": f.index, "id": m.id, "at": f.world(m.get("swing_at", Vector2(8, 8)))})
	if m.has("throw"): SimGrab.throw_frame(sim, f)
	if m.has("pummel") and n == m.pummel.frame: SimGrab.pummel(sim, f)
	if m.id == "ultimate": f.kit.ultimate_frame(sim, f)
	if f.move == m: f.kit.move_frame(sim, f)

## True on frames whose own motion sets the height: no gravity then.
static func floats(f: SimFighter) -> bool:
	if f.move.get("float", false): return true
	for q: Dictionary in f.move.motion:
		if q.has("vy") and f.move_frame >= q.frames[0] and f.move_frame <= q.frames[1]: return true
	return false

## The fighter touched the ground in a move. Returns the landing lag, 0 = the move goes on.
static func land(sim: MatchSim, f: SimFighter) -> int:
	var m := f.move; var r := sim.rules; var n := f.move_frame
	if m.air:
		for w: Array in m.get("autocancel", []):
			if n >= w[0] and n <= w[1]: return r.land_hard
		return m.landing_lag
	if m.until_land:
		if f.data.moves.has(m.id + "_land"):
			var stale := f.staled; start(sim, f, m.id + "_land"); f.staled = stale; return 0
		return m.landing_lag
	if m.special_fall: return m.landing_lag
	return 0

# ---------- hitboxes
## Active boxes of this frame in world space, with the place they had one frame before (for sweeps).
static func build_boxes(f: SimFighter, r: SimRules) -> void:
	f.boxes.clear()
	if f.state != "attack" or f.hitlag > 0 or f.dead or f.holding: return
	var n := f.move_frame; var hs: Array = f.move.hitboxes
	if n < f.move.first_hit or n > f.move.last_hit: return
	for h: Dictionary in hs:
		if n < h.frames[0] or n > h.frames[1]: continue
		var before: Dictionary = h
		if n == h.frames[0]: before = hs[h.prev] if h.prev >= 0 else {}
		var k: float = 1.0 if not f.go_big else (f.move.big.reach if f.move.has("big") else r.go_big_reach)
		var now := box_at(h, k, k); var o: Vector2 = now[0]; var o2: Vector2 = now[1]; var rad: float = now[2]
		var p := o; var p2 := o2
		if not before.is_empty(): var was := box_at(before, k, k); p = was[0]; p2 = was[1]
		var a := f.world(o); var b := f.world(o2); var pa := a; var pb := b
		if not before.is_empty():
			pa = f.prev_pos + Vector2(p.x * f.facing, p.y); pb = f.prev_pos + Vector2(p2.x * f.facing, p2.y)
		f.boxes.append({"h": h, "a": a, "b": b, "pa": pa, "pb": pb, "r": rad})

## Go Big moves a box outwards along its longer side, so that the whole move reaches k times as far.
static func grow(o: Vector2, k: float) -> Vector2: return Vector2(o.x * k, o.y) if absf(o.x) >= absf(o.y) else Vector2(o.x, o.y * k)

## Offset, offset2 and radius of a hitbox at size k (1 = normal, full = the whole Go Big reach). A hitbox may say in "big" where its big version sits,
## for poses in which the part grows sideways and not outwards.
static func box_at(h: Dictionary, k: float, full: float) -> Array:
	if k <= 1.0: return [h.offset, h.offset2, h.radius]
	if not h.has("big"): return [grow(h.offset, k), grow(h.offset2, k), h.radius * k]
	var w := clampf((k - 1.0) / maxf(full - 1.0, 0.001), 0.0, 1.0)
	return [(h.offset as Vector2).lerp(h.big.offset, w), (h.offset2 as Vector2).lerp(h.big.offset2, w), lerpf(h.radius, h.big.radius, w)]

## The swollen part as a target: [a, b, radius] in world space, or [] when it is not big.
static func big_part(f: SimFighter, r: SimRules) -> Array:
	if f.big < r.go_big_part_from or not f.move.has("big"): return []
	var m := f.move; var k := lerpf(1.0, float(m.big.reach), (f.big - 1.0) / (r.go_big_scale - 1.0)); var best := {}
	if f.move_frame < m.first_hit:
		var w: Vector2 = m.big.windup; return [f.world(w), f.world(w), m.big.radius * k]
	for h: Dictionary in m.hitboxes:
		if h.frames[0] <= f.move_frame: best = h
	var c := box_at(best, k, m.big.reach); var from: Vector2 = c[0] if best.has("big") else c[1]; return [f.world(from), f.world(c[1]), c[2]]

## Growth and shrinking of the big part. The view reads f.big.
static func tick_big(f: SimFighter, r: SimRules) -> void:
	if f.go_big and f.state == "attack" and f.move_frame <= f.move.last_hit + r.go_big_linger:
		f.big_frames += 1; f.big = lerpf(1.0, r.go_big_scale, clampf(f.big_frames / float(r.go_big_grow), 0.0, 1.0))
	elif f.big > 1.0: f.big = maxf(1.0, f.big - (r.go_big_scale - 1.0) / r.go_big_shrink)
	if f.state != "attack": f.go_big = false
