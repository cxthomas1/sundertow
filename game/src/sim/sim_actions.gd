class_name SimActions
extends RefCounted
## What a press or a push of the stick starts, for a fighter that is free to act. Called once per tick, before the state runs.

const A := SimInput.ATTACK; const S := SimInput.SPECIAL; const J := SimInput.JUMP; const SH := SimInput.SHIELD
const G := SimInput.GRAB; const T := SimInput.TAUNT; const C := SimInput.CSTICK

static func run(sim: MatchSim, f: SimFighter) -> void:
	if f.inp.cur.finger > 1 and _turn(sim, f): return
	match f.state:
		"idle", "walk", "dash", "run", "skid", "turn", "crouch": ground(sim, f)
		"jump", "double_jump", "fall", "tumble": air(sim, f)
		"special_fall": _fall_only(sim, f, sim.rules)
		"attack": _in_move(sim, f)
		"jumpsquat": _squat(sim, f)
		"shield": _shield(sim, f)
		"spot_dodge":
			if f.state_frame >= int(f.state_data.get("cancel", 999)) and f.inp.newest([A, C]) >= 0: ground(sim, f, true)
		"grab_hold": SimGrab.actions(sim, f)
		"down": _down(sim, f)
		"ledge_hang": SimLedge.actions(sim, f)
		"respawn": _leave_platform(sim, f)

# ---------- ground
static func ground(sim: MatchSim, f: SimFighter, attacks_only := false) -> void:
	var i := f.inp; var r := sim.rules
	if _ultimate(sim, f): return
	var b := i.newest([A, C] if attacks_only else [J, S, G, A, C, SH, T])
	if b == A and i.held[SH] and not attacks_only: b = G; i.age[G] = i.age[A]        # shield + attack = grab
	match b:
		J: i.use(J); jumpsquat(sim, f); return
		S:
			if _special(sim, f): return
		G:
			i.use(G); i.age[A] = -1
			if SimMoves.start(sim, f, "dash_grab" if f.state in ["dash", "run"] else "grab"): return
		A:
			if _ground_attack(sim, f): return
		C:
			var d: Vector2 = i.dir[C]; i.use(C)
			if SimMoves.start(sim, f, _heavy(d), _side(d)): return
		SH:
			i.use(SH); raise_shield(sim, f); return
		T:
			i.use(T)
			if f.state == "idle" or f.state == "walk": f.set_state("taunt", r.taunt_frames); return
	if attacks_only: return
	if i.held[SH] and f.state != "dash": raise_shield(sim, f); return
	_stick(sim, f)

static func _heavy(d: Vector2) -> String:
	return "f_heavy" if absf(d.x) >= absf(d.y) else ("u_heavy" if d.y > 0.0 else "d_heavy")
## Facing asked for by a direction: 0 = keep.
static func _side(d: Vector2) -> int: return int(signf(d.x)) if absf(d.x) > 0.25 and absf(d.x) >= absf(d.y) else 0

## Stick strength decides: a quick full push with the button = heavy, a held or light push = tilt.
static func _ground_attack(sim: MatchSim, f: SimFighter) -> bool:
	var i := f.inp; var r := sim.rules; var d: Vector2 = i.dir[A]; var slot := "jab1"
	var moving := f.state == "run" or (f.state == "dash" and f.state_frame > r.dash_heavy_window + 1); var side := _side(d)
	if d.length() >= r.stick_dead and absf(d.y) > absf(d.x):
		var up := d.y > 0.0; var hard := absf(d.y) >= r.heavy_stick and i.flick_with(A, 1, 1 if up else -1, r.dash_heavy_window)
		slot = ("u_heavy" if hard else "u_tilt") if up else ("d_heavy" if hard else "d_tilt")
	elif moving: slot = "dash_attack"; side = 0
	elif d.length() >= r.stick_dead:
		slot = "f_heavy" if absf(d.x) >= r.heavy_stick and i.flick_with(A, 0, side, r.dash_heavy_window) else "f_tilt"
	i.use(A)
	return SimMoves.start(sim, f, slot, side)

static func _special(sim: MatchSim, f: SimFighter) -> bool:
	var i := f.inp; var d: Vector2 = i.dir[S]; var slot := "n_special"; var side := 0
	if d.length() >= sim.rules.special_stick:
		if absf(d.x) >= absf(d.y): slot = "s_special"; side = int(signf(d.x))
		else:
			slot = "u_special" if d.y > 0.0 else "d_special"
			if slot == "u_special" and absf(d.x) > 0.2: side = int(signf(d.x))
	elif absf(d.x) > 0.25: side = int(signf(d.x))
	i.use(S)
	return SimMoves.start(sim, f, slot, side)

static func _ultimate(sim: MatchSim, f: SimFighter) -> bool:
	if f.meter < sim.rules.meter_max or not f.inp.both_pressed(sim.rules) or not f.data.moves.has("ultimate"): return false
	f.inp.clear()
	if not SimMoves.start(sim, f, "ultimate"): return false
	f.meter = 0.0
	return true

static func jumpsquat(sim: MatchSim, f: SimFighter) -> void:
	f.set_state("jumpsquat", f.data.jumpsquat); f.jump_released = not f.inp.held[J]; f.rise_frames = 0
	if f.kb_vel != Vector2.ZERO: f.vel += f.kb_vel; f.kb_vel = Vector2.ZERO
	sim.emit("jump_start", {"fighter": f.index, "at": f.pos})

static func raise_shield(sim: MatchSim, f: SimFighter) -> void:
	var i := f.inp; var r := sim.rules
	if i.flick_x != 0 and i.flick_x_age <= r.dash_heavy_window and absf(i.stick.x) >= r.dash_stick and f.state != "run": roll(sim, f, i.flick_x); return
	if f.shield <= 0.5: return
	f.set_state("shield"); f.parry_ok = sim.frame - f.last_raise > r.parry_rest; f.last_raise = sim.frame
	f.parry_left = r.parry_window if f.parry_ok else 0
	sim.emit("shield_on", {"fighter": f.index, "at": f.center()})

static func _stick(sim: MatchSim, f: SimFighter) -> void:
	var i := f.inp; var r := sim.rules; var x := i.stick.x; var side := int(signf(x)) if absf(x) >= r.walk_stick else 0
	var flick := i.flick_x if i.flick_x_age <= r.buffer and absf(x) >= r.dash_stick and i.flick_x == side else 0
	# down first: crouch, and through a platform after a short tap
	if i.stick.y <= -r.crouch_stick and absf(i.stick.y) >= absf(x) and f.state != "dash":
		if f.state != "crouch" and f.state != "run" and f.state != "skid": f.set_state("crouch")
	if f.platform >= 0 and i.flick_y == -1 and i.flick_y_age <= r.plat_drop_buffer and i.flick_y_age >= 2: drop(sim, f); return
	match f.state:
		"crouch":
			if i.stick.y > -r.crouch_stick * 0.8: f.set_state("idle")
			else: return
		"dash":
			if flick == -f.facing or (flick == f.facing and f.state_frame >= f.data.dash_frames - 2): dash(sim, f, flick)
			return
		"run":
			if x * f.facing < r.run_stick: f.set_state("skid", r.skid_frames); sim.emit("skid", {"fighter": f.index, "at": f.pos})
			return
		"skid":
			if side == -f.facing and f.state_frame >= r.skid_turn_frame: dash(sim, f, side)
			return
	if flick != 0: dash(sim, f, flick); return
	if side == 0:
		if f.state == "walk": f.set_state("idle")
		return
	if side != f.facing:
		f.facing = side; f.set_state("turn", r.turn_frames); sim.emit("turn", {"fighter": f.index, "at": f.pos}); return
	if f.state == "turn": return
	if f.state != "walk": f.set_state("walk")
	elif f.state_frame > r.walk_to_dash and absf(x) >= 0.95: dash(sim, f, side)      # holding the stick all the way always ends in a run

static func dash(sim: MatchSim, f: SimFighter, side: int) -> void:
	f.facing = side; f.inp.flick_x_age = SimInput.NONE
	f.set_state("dash", f.data.dash_frames); sim.emit("dash", {"fighter": f.index, "at": f.pos})

static func drop(_sim: MatchSim, f: SimFighter) -> void:
	f.inp.flick_y_age = SimInput.NONE; f.drop_through = f.surface
	f.set_state("fall"); SimMotion.leave_ground(f); f.vel.y = -0.5

# ---------- jumpsquat: up heavy, up special and grab come straight out of it. An attack waits and makes it a short hop.
static func _squat(sim: MatchSim, f: SimFighter) -> void:
	var i := f.inp
	if not i.held[J]: f.jump_released = true
	if i.pending(S) and i.dir[S].y >= sim.rules.special_stick and i.dir[S].y > absf(i.dir[S].x): _special(sim, f); return
	if i.pending(C) and i.dir[C].y > absf(i.dir[C].x): i.use(C); SimMoves.start(sim, f, "u_heavy"); return
	if i.pending(G): i.use(G); SimMoves.start(sim, f, "grab")

static func jump(sim: MatchSim, f: SimFighter, kind: String) -> void:
	var r := sim.rules; var v: Vector2 = f.data.jump_v[kind]; var top := f.stat("air_speed", f.data.air_speed)
	if kind == "double":
		f.jumps_left -= 1; f.short_hop = false
		var want := f.inp.stick.x * top; f.vel.x = want if absf(f.inp.stick.x) > r.walk_stick else f.vel.x * 0.6
		if f.kb_vel != Vector2.ZERO: f.kb_vel *= 0.5
		f.set_state("double_jump"); sim.emit("double_jump", {"fighter": f.index, "at": f.pos})
	else:
		f.vel.x = clampf(f.vel.x * r.jump_carry + f.inp.stick.x * r.jump_drift, -top * r.jump_vx_max_mult, top * r.jump_vx_max_mult)
		SimMotion.leave_ground(f); f.short_hop = kind == "short"
		f.set_state("jump"); sim.emit("jump", {"fighter": f.index, "at": f.pos, "short": f.short_hop})
	f.vel.y = v.x; f.rise_g = v.y; f.rise_frames = r.jump_rise_frames; f.fast_falling = false; f.tumble = false; f.coyote = 0

# ---------- air
static func air(sim: MatchSim, f: SimFighter) -> void:
	var i := f.inp; var r := sim.rules
	if _ultimate(sim, f): return
	# a press that can do nothing now waits (for the landing) and does not stand in the way of the others
	var b := i.newest([S, J, A, C, SH], J if f.coyote <= 0 and f.jumps_left <= 0 else -1, SH if f.air_dodged or not i.fresh(SH, r) else -1)
	match b:
		S:
			if _special(sim, f): return
		J:
			if f.coyote > 0: i.use(J); jump(sim, f, "full"); return
			if f.jumps_left > 0: i.use(J); jump(sim, f, "double"); return
		A, C:
			var d: Vector2 = i.dir[b]; var slot := "n_air"
			if d.length() >= r.stick_dead:
				if absf(d.x) >= absf(d.y): slot = "f_air" if d.x * f.facing > 0.0 else "b_air"
				else: slot = "u_air" if d.y > 0.0 else "d_air"
			i.use(b)
			if SimMoves.start(sim, f, slot): return
		SH: i.use(SH); air_dodge(sim, f); return
	_fall_only(sim, f, r)
	if f.state == "tumble" and i.stick_flick and f.state_frame > 2: f.tumble = false; f.set_state("fall")

## Fast fall: also while an aerial runs.
static func _fall_only(sim: MatchSim, f: SimFighter, r: SimRules) -> void:
	var i := f.inp
	if not f.fast_falling and f.vel.y <= 0.0 and i.flick_y == -1 and i.flick_y_age <= r.fast_fall_buffer and i.stick.y <= -0.5 and f.state != "tumble":
		f.fast_falling = true; i.flick_y_age = SimInput.NONE; f.vel.y = -f.stat("fast_fall", f.data.fast_fall)
		sim.emit("fast_fall", {"fighter": f.index, "at": f.center()})

static func air_dodge(sim: MatchSim, f: SimFighter) -> void:
	var r := sim.rules; var st := f.inp.stick; f.air_dodged = true; f.tumble = false; f.kb_vel *= 0.4
	if st.length() >= 0.5: f.dodge_dir = st.normalized(); dodge(sim, f, "air_dodge", r.air_dodge_dir)
	else: f.dodge_dir = Vector2.ZERO; dodge(sim, f, "air_dodge", r.air_dodge)
	f.fall_lag = 0

# ---------- in a move
## Fingers are not exact: a direction that comes up to `late_direction` frames after the button still makes the tilt, the heavy or the aerial out of a jab.
static func _late(sim: MatchSim, f: SimFighter) -> bool:
	var i := f.inp; var r := sim.rules
	if f.move_frame > r.late_direction + 1 or i.attack_since > r.late_direction or not (f.move.id in ["jab1", "n_air"]) or f.landed_hit or i.stick.length() < r.stick_dead: return false
	i.age[A] = i.attack_since; i.dir[A] = i.stick
	if f.grounded: return _ground_attack(sim, f)
	air(sim, f); return true

## Touch screen: one finger on ATTACK does everything (InputFrame.finger, 0 for everybody else). The light attack starts at the touch, so nothing feels late. When the finger then swipes (2) or stays down (3), that comes as a new press
## of the heavy stick, and the heavy takes the place of the light attack, as long as it has touched nobody. In the air a swipe is the air attack to its side; a long press means nothing there.
const LIGHT := ["jab1", "f_tilt", "u_tilt", "d_tilt", "dash_attack", "n_air", "f_air", "b_air", "u_air", "d_air"]      # later parts of a jab string are not here: nobody gets a heavy out of a jab that has hit
static func _turn(sim: MatchSim, f: SimFighter) -> bool:
	var i := f.inp
	if i.cur.finger == 3 and (not f.grounded or f.grab_target >= 0 or f.move.has("charge")): i.age[C] = -1; return false       # a heavy that runs already only charges
	if i.cur.finger < 2 or i.pressed[C] == 0 or f.state != "attack" or f.landed_hit or f.move_frame > sim.rules.finger_turn: return false
	if not (f.move.id in LIGHT or (f.move.has("charge") and i.attack_since >= f.move_frame - 1)): return false          # the second: this same touch, with a flick of the stick, has begun a heavy to another side. The swipe says where
	if f.grounded: ground(sim, f, true)
	else: air(sim, f)
	return true
## The other half: the last frame before the hit waits, `finger_wait` frames at most, while the finger may still become a swipe (1). Otherwise the jab would be out before the swipe is seen.
static func finger_open(f: SimFighter, r: SimRules) -> bool:
	return f.inp.cur.finger == 1 and f.finger_frames < r.finger_wait and f.move_frame == int(f.move.first_hit) - 1 and f.move.id in LIGHT

static func _in_move(sim: MatchSim, f: SimFighter) -> void:
	var m := f.move; var i := f.inp; var r := sim.rules
	if f.move_frame <= r.ultimate_press_window + 1 and not f.landed_hit and f.grab_target < 0 and m.id != "ultimate" and _ultimate(sim, f): return
	if _late(sim, f): return
	if f.move_frame >= m.cancel_frame:
		if f.grounded: ground(sim, f)
		else: air(sim, f)
		return
	if m.has("cancel") and f.move_frame >= m.cancel.from:
		var b := i.newest([A, C])
		if b == A and i.dir[A].length() < r.stick_dead:
			for id: String in m.cancel.get("into", []): i.use(A); SimMoves.start(sim, f, id); return
	if not f.grounded and (m.air or m.id == "n_special"): _fall_only(sim, f, r)

# ---------- shield
static func _shield(sim: MatchSim, f: SimFighter) -> void:
	var i := f.inp; var r := sim.rules
	match i.newest([J, S, G, A, C]):
		J: i.use(J); _drop_shield(sim, f); jumpsquat(sim, f); return
		S:
			if i.dir[S].y >= r.special_stick and i.dir[S].y > absf(i.dir[S].x): _drop_shield(sim, f); _special(sim, f); return
			i.age[S] = -1
		G, A:
			var up: bool = i.pending(A) and i.dir[A].y >= r.heavy_stick and i.flick_with(A, 1, 1, r.dash_heavy_window)
			i.use(G if i.pending(G) else A); _drop_shield(sim, f)
			if SimMoves.start(sim, f, "u_heavy" if up else "grab") and not up: f.move_frame = 1 - r.shield_grab_delay
			return
		C:
			var d: Vector2 = i.dir[C]; i.use(C)
			if absf(d.x) >= absf(d.y): roll(sim, f, int(signf(d.x)))
			elif d.y > 0.0: _drop_shield(sim, f); SimMoves.start(sim, f, "u_heavy")
			else: dodge(sim, f, "spot_dodge", r.spot_dodge)
			return
	if i.flick_y == -1 and i.flick_y_age <= 2 and i.stick.y < -0.5: i.flick_y_age = SimInput.NONE; dodge(sim, f, "spot_dodge", r.spot_dodge); return
	if i.flick_x != 0 and i.flick_x_age <= 2 and absf(i.stick.x) >= r.dash_stick: roll(sim, f, i.flick_x); return
	if not i.held[SH] and f.state_frame > r.shield_min_hold: _drop_shield(sim, f); f.set_state("shield_drop", r.shield_drop)

static func _drop_shield(sim: MatchSim, f: SimFighter) -> void:
	sim.emit("shield_off", {"fighter": f.index, "at": f.center()})

static func roll(sim: MatchSim, f: SimFighter, side: int) -> void:
	if side == 0: side = f.facing
	f.inp.flick_x_age = SimInput.NONE; f.inp.age[SH] = -1; f.vel = Vector2.ZERO
	var r := sim.rules; f.dodge_dir = Vector2(side, 0)
	dodge(sim, f, "roll_f" if side == f.facing else "roll_b", r.roll_f if side == f.facing else r.roll_b); f.state_data["dist"] = r.roll_dist

## Start a dodge. Many dodges in a short time get slower and protect less.
static func dodge(sim: MatchSim, f: SimFighter, s: String, d: Dictionary) -> void:
	var r := sim.rules; var x := d.duplicate(); var inv: Array = d.invuln
	f.dodge_count += 1; f.dodge_timer = r.dodge_stale_time
	var level := clampi(f.dodge_count - r.dodge_stale_free, 0, r.dodge_stale_max)
	x.total = int(d.total) + level * r.dodge_stale_total; x.invuln = [int(inv[0]), maxi(int(inv[0]), int(inv[1]) - level * r.dodge_stale_invuln)]
	f.set_state(s, x.total, x); sim.emit("dodge", {"fighter": f.index, "at": f.pos, "kind": s})

# ---------- lying down, and the platform after a KO
static func _down(sim: MatchSim, f: SimFighter) -> void:
	var i := f.inp; var r := sim.rules
	if f.state_frame < r.down_min: return
	var b := i.newest([A, C, S, J, SH, G])
	if b == A or b == C or b == S: i.use(b); SimMoves.start(sim, f, "getup_attack"); return
	if absf(i.stick.x) >= 0.5 and absf(i.stick.x) > absf(i.stick.y): SimStates.floor_roll(sim, f, "getup_roll", int(signf(i.stick.x)), r.getup_roll); return
	if b >= 0 or i.stick.y >= 0.5 or f.state_frame >= r.down_max:
		if b >= 0: i.use(b)
		f.set_state("getup", int(r.getup.total), r.getup)

static func _leave_platform(sim: MatchSim, f: SimFighter) -> void:
	var i := f.inp; var r := sim.rules
	f.respawn = r.respawn_platform - f.state_frame
	if f.state_frame < 12: i.clear(); return
	if i.newest([J, S, A, C, SH, G]) < 0 and i.stick.length() < 0.5 and f.respawn > 0: return
	f.invuln = maxi(r.respawn_invuln_min, r.respawn_invuln - int(f.state_frame / 3.0)); f.respawn = 0
	f.set_state("fall"); f.coyote = 2; f.vel = Vector2.ZERO
	air(sim, f)
