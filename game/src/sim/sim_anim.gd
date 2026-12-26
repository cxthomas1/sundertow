class_name SimAnim
extends RefCounted
## Chooses f.anim and f.anim_frame, the only two values the view needs to pick a pose. Names: docs/contracts/ANIMATION.md.

static func update(sim: MatchSim, f: SimFighter) -> void:
	if f.hitlag > 0 and f.hitlag < f.hitlag_total and not f.hitlag_victim: return      # an attacker holds the contact pose, which is set on the tick of the hit itself
	var n := float(f.state_frame); var a := f.anim
	match f.state:
		"attack":
			f.anim = f.move.anim; f.anim_frame = clip_frame(f.move, f.move_frame)
			if f.holding: f.anim = f.move.anim + "_charge"; f.anim_frame = float(f.charge_frames)
			elif f.hold_frames > 0 and f.move_frame == f.move.hold_at: f.anim_frame = float(f.move_frame)
			return
		"idle", "dash", "skid", "turn", "crouch", "jumpsquat", "special_fall", "shield", "taunt", "getup", "tech", "ledge_hang", "ledge_climb", "ledge_roll", "grab_hold", "held", "spot_dodge", "roll_f", "roll_b", "air_dodge", "down", "entrance", "respawn": f.anim = f.state
		"walk":                                                 # feet follow the real speed
			_stride(sim, f, clampf(absf(f.vel.x) / f.data.walk, 0.4, 1.3)); return
		"run": _stride(sim, f, clampf(absf(f.vel.x) / f.data.run, 0.6, 1.3)); return
		"jump", "double_jump": f.anim = f.state if f.vel.y > -0.9 or n < 22.0 else "fall"
		"fall": f.anim = "fast_fall" if f.fast_falling else "fall"
		"land":
			f.anim = "land_heavy" if f.state_len >= sim.rules.land_heavy_from else "land"
			if f.state_len > sim.rules.land_hard: n = n * maxf(1.0, 22.0 / maxf(f.state_len, 1.0)) if f.anim == "land_heavy" else n
		"shield_stun": f.anim = "shield_hit"
		"parry": f.anim = "shield_hit"
		"shield_drop": f.anim = "land"; n += 2.0
		"shield_break": f.anim = "dizzy" if f.grounded else "hurt_air"
		"tech_roll", "getup_roll": f.anim = "roll_f" if f.dodge_dir.x * f.facing > 0.0 else "roll_b"
		"tech_wall": f.anim = "tech"
		"ledge_jump": f.anim = "ledge_climb"; n += 6.0
		"ledge_trump": f.anim = "hurt_air"
		"thrown": f.anim = "held"
		"clash", "grab_release": f.anim = "hurt_light"
		"hurt": _hurt(f); return
		"tumble": f.anim_frame = (f.anim_frame if a == "tumble" else 0.0) + 1.0; f.anim = "tumble"; return
		_: f.anim = "idle"
	f.anim_frame = n

## Frame of the animation for frame n of a move. A move may be longer or shorter than its clip: "anim_end" in moves.json is the length of the clip,
## and the part after the last hit is stretched over the rest of the move. Everything up to the last hit stays frame for frame.
static func clip_frame(m: Dictionary, n: int) -> float:
	if m.anim_end == m.total or n <= m.last_hit or m.total <= m.last_hit: return float(maxi(n, 0))
	return m.last_hit + (n - m.last_hit) * (m.anim_end - m.last_hit) / float(m.total - m.last_hit)

## Walk and run: the picture goes on by k. A footstep is sent when it passes a frame on which a foot comes down (fighter.json "steps", made from the animation).
## Event footstep: fighter, at, foot (0 = near, 1 = far), run.
static func _stride(sim: MatchSim, f: SimFighter, k: float) -> void:
	var from := f.anim_frame if f.anim == f.state else 0.0; f.anim = f.state; f.anim_frame = from + k
	var s: Dictionary = f.data.steps.get(f.kit.gait(f), {})
	if s.is_empty() or not f.grounded: return
	var n := float(s.len)
	for i in s.at.size():
		if floorf((f.anim_frame - s.at[i]) / n) > floorf((from - s.at[i]) / n): sim.emit("footstep", {"fighter": f.index, "at": f.pos, "foot": i, "run": f.state == "run"})

## The first picture of a hit is the strongest pain pose, held for the whole freeze. Then a flat flight, then a spin.
static func _hurt(f: SimFighter) -> void:
	if f.launch_pending:
		f.anim = "hurt_heavy" if f.grounded and f.hurt_level > 0 else ("hurt_light" if f.grounded else "hurt_air"); f.anim_frame = 0.0; return
	if f.tumble:
		var speed := (f.kb_vel + f.vel).length()
		if f.anim == "tumble" or (f.state_frame > 8 and speed < 3.2): f.anim_frame = (f.anim_frame if f.anim == "tumble" else 0.0) + clampf(speed * 0.55, 0.7, 2.0); f.anim = "tumble"
		else: f.anim = "launch"; f.anim_frame = float(f.state_frame)
		return
	if not f.grounded: f.anim = "hurt_air"
	elif not f.anim.begins_with("hurt_") or f.anim == "hurt_air": f.anim = "hurt_light"
	f.anim_frame = float(f.state_frame)
