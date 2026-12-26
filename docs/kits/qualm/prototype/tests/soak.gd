class_name Soak
extends RefCounted
## Random but plausible controls, and checks that hold in every frame.

const DIRS := [Vector2.ZERO, Vector2.ZERO, Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1), Vector2(0.5, 0), Vector2(-0.5, 0), Vector2(0, 0.5), Vector2(0, -0.6), Vector2(0.7, 0.7), Vector2(-0.7, 0.7)]

static func shuffle(g: RandomNumberGenerator, ins: Array, sim: MatchSim) -> void:
	for i in ins.size():
		var n: InputFrame = ins[i]
		var mood := hash([sim.frame / 100, i, g.seed]) % 6                   # for 100 frames at a time: charge, guard, chase, or anything
		if sim.fighters[i].tumble or sim.fighters[i].state in ["down", "grab_hold"]: mood = 5
		if mood == 0 and sim.frame % 100 > 4: n.attack = sim.frame % 100 < 86; n.stick = DIRS[2 + i % 4] if sim.frame % 100 < 8 else Vector2.ZERO; n.cstick = Vector2.ZERO; continue
		if mood == 1: n.shield = sim.frame % 100 < 80; n.stick = Vector2.ZERO; n.attack = false; continue
		if mood == 2 and g.randf() < 0.3:
			var o: SimFighter = sim.fighters[(i + 1) % sim.fighters.size()]; n.stick = Vector2(signf(o.pos.x - sim.fighters[i].pos.x) * (1.0 if g.randf() < 0.7 else 0.5), 0)
		elif g.randf() < 0.18: n.stick = DIRS[g.randi() % DIRS.size()]
		if g.randf() < 0.10 and absf(sim.fighters[i].pos.x) > 75.0: n.stick = Vector2(-signf(sim.fighters[i].pos.x), 0.9 if g.randf() < 0.5 else 0.0).limit_length(1.0)      # mostly comes back
		var me := sim.fighters[i]
		if me.tumble: n.shield = me.pos.y < 9.0 + 27.0 * (i % 3) and me.vel.y < 0.0 and sim.frame % 9 < 3; n.attack = false; continue
		if me.state == "grab_hold" and me.state_frame % 30 == 20: n.stick = DIRS[2 + sim.frame / 30 % 4]; continue
		if me.state == "down" and me.state_frame == 30: n.attack = not n.attack; continue
		n.cstick = DIRS[2 + g.randi() % 4] if g.randf() < (0.04 if n.cstick == Vector2.ZERO else 0.8) else Vector2.ZERO
		for b: Array in [["attack", 0.09, 0.4], ["special", 0.05, 0.5], ["jump", 0.05, 0.3], ["shield", 0.03, 0.12], ["grab", 0.02, 0.6], ["taunt", 0.001, 0.5]]:
			var on: bool = n.get(b[0]); if g.randf() < (b[2] if on else b[1]): n.set(b[0], not on)

static func problem(sim: MatchSim, seen: Dictionary) -> String:
	for f in sim.fighters:
		var who := "frame %d, fighter %d (%s %s): " % [sim.frame, f.index, f.state, f.move.get("id", "")]
		for v: float in [f.pos.x, f.pos.y, f.vel.x, f.vel.y, f.kb_vel.x, f.kb_vel.y, f.percent, f.shield, f.meter, f.big, f.anim_frame, f.charge]:
			if not is_finite(v): return who + "not a number"
		if f.dead: continue
		if absf(f.vel.x) > 12.0 or absf(f.vel.y) > 12.0: return who + "speed %s" % f.vel
		if f.pos.x < sim.stage.blast.l - 1.0 or f.pos.x > sim.stage.blast.r + 1.0 or f.pos.y < sim.stage.blast.b - 1.0: return who + "outside the blast zone at %s" % f.pos
		if f.pos.y < -0.5 and f.pos.y > sim.stage.ground[0].y_bottom + 1.0 and absf(f.pos.x) < 76.0 and not (f.state in ["held", "thrown"]): return who + "inside the stage at %s" % f.pos
		if f.grounded and f.surface == SimFighter.NOWHERE: return who + "stands on nothing"
		if (f.grab_target >= 0) and sim.fighters[f.grab_target].grabbed_by != f.index: return who + "holds somebody who is not held"
		if f.grabbed_by >= 0 and sim.fighters[f.grabbed_by].grab_target != f.index: return who + "held by nobody"
		if f.state in ["held", "thrown"] and f.grabbed_by < 0: return who + "stuck in a hold"
		if f.state == "ledge_hang" and f.ledge < 0: return who + "hangs on nothing"
		if f.jumps_left < 0 or f.jumps_left > 3: return who + "jumps %d" % f.jumps_left
		if f.hitlag > 60: return who + "frozen for %d" % f.hitlag
		# stuck: the same state for too long without a reason
		var key := f.state + str(f.move.get("id", "")); var s: Array = seen.get(f.index, ["", 0])
		seen[f.index] = [key, s[1] + 1 if s[0] == key else 0]
		if seen[f.index][1] > 420 and not (f.state in ["idle", "crouch", "shield", "respawn", "walk"]): return who + "stuck for %d frames" % seen[f.index][1]
	if sim.articles.size() > 12: return "too many articles"
	return ""
