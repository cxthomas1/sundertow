class_name HumphHand
extends RefCounted
## Hands for Humph in tests: what today's CPU player cannot do. It lays itself over the controls of somebody else (CpuPlayer, Looper, random): flies the jet home or at
## the victim, goes from a hit into the jet, pumps when there is room, loads flares, turns shots back. Not a CPU opponent.
var rng := RandomNumberGenerator.new()
var chase := 0.5                        # how often a hit goes on into the jet
var _job := ""; var _left := 0; var _links := 0

static func frame(d: Dictionary) -> InputFrame:
	var n := InputFrame.new()
	for k: String in d: n.set(k, d[k])
	return n

func over(sim: MatchSim, me: int, foe: int, given: InputFrame) -> InputFrame:
	var f: SimFighter = sim.fighters[me]; var v: SimFighter = sim.fighters[foe]; var id := str(f.move.get("id", "")); var half: float = sim.stage.block(0).y; var to := v.pos - f.pos; var off := absf(f.pos.x) > half + 1.0
	if id == "u_special":
		if f.move_frame < 4 and _job == "": _job = "home" if off else "at"
		if _job == "away" or (_job == "at" and f.kit.flown > 5 and to.length() < 13.0 and to.y > -2.0): _job = ""; return frame({"cstick": Vector2(0, 1) if to.y > 5.0 else Vector2(f.facing, 0), "stick": Vector2(signf(to.x), 0)})
		if _job == "at" and (f.kit.flown > 20 or f.vars.tank < 26.0): return frame({})
		var goal := Vector2(-signf(f.pos.x) * maxf(absf(f.pos.x) - half + 3.0, 0.0), 5.0 - f.pos.y + (9.0 if f.pos.y < 4.0 else 0.0)) if _job == "home" or off else to + Vector2(0, -6)
		if _job == "home" and not off and f.pos.y > 1.0: return frame({})
		return frame({"special": true, "stick": goal.normalized() if goal.length() > 1.0 else Vector2(0, 1)})
	_job = "" if id != "" and id != "d_special" and not id.begins_with("n_special") else _job
	if f.hitlag == 0 and f.hitstun > 0 or f.dead: _left = 0; return given
	# from the hit into the jet
	if id in ["n_air", "f_air", "u_air"] and f.landed_hit and f.kit.links == 0 and f.kit.hit_at >= 0 and f.vars.tank > 30.0 and not f.grounded and hash([sim.frame - f.hitlag, me, 3]) % 100 < int(chase * 100.0): return frame({"special": sim.frame % 2 == 0, "stick": Vector2(0, 1)})
	# home
	if off and f.pos.y < 6.0 and f.vel.y < 0.0 and not f.grounded and f.state in ["fall", "tumble", "double_jump"]:
		if f.jumps_left > 0: return frame({"jump": sim.frame % 2 == 0, "stick": Vector2(-signf(f.pos.x), 0)})
		_job = "home"; return frame({"special": sim.frame % 2 == 0, "stick": Vector2(0, 1)})
	if id == "d_special": return frame({"special": f.kit.over < 3 and to.length() > 30.0, "stick": Vector2(0, -1)}) if _job != "burst" else frame({"special": true, "stick": Vector2(0, -1)})
	if id.begins_with("n_special") and _job == "flare": return frame({"special": f.vars.hold < 1.0, "stick": Vector2(0, given.stick.y)})
	if f.state in ["idle", "walk", "run"] and _left <= 0:
		var free := absf(to.x) > 55.0 or v.dead or v.state == "respawn"
		if f.vars.tank < 45.0 and free: _job = "burst" if rng.randi() % 12 == 0 else "pump"; _left = 20; return frame({"special": true, "stick": Vector2(0, -1)})
		if f.vars.tank > 70.0 and free and rng.randi() % 40 == 0: _job = "flare"; _left = 90; return frame({"special": true})
		if rng.randi() % 260 == 0: _left = 60; _job = "at"; return frame({"special": true, "stick": Vector2(0, 1)})
		for a: SimArticle in sim.articles:
			if a.shot and not a.hurt and a.owner != me and absf(a.pos.x - f.pos.x) < 30.0 and rng.randi() % 3 == 0: _left = 40; return frame({"special": true, "stick": Vector2(signf(a.pos.x - f.pos.x), 0)})
	_left -= 1; return given
