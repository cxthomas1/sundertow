extends SceneTree
const R := Vector2(1, 0); const L := Vector2(-1, 0); const U := Vector2(0, 1); const D := Vector2(0, -1)
func st(ids: Array, o := {}) -> TestRig: var t := TestRig.new(); var q := {"stage": "open_palm"}; q.merge(o, true); t.start(ids, q); return t
func hits(t: TestRig) -> String: return ", ".join(t.events("hit").map(func(e: Dictionary) -> String: return "f%d %s %d>%d %.1f" % [e.frame, e.id, e.attacker, e.victim, e.damage]))
func _initialize() -> void:
	var t := st(["qualm", "humph"]); t.put(0, -40, 0, 1); t.put(1, 2, 0, 1); t.tap(0, {"special": true, "stick": D}); t.run(28); var a: SimArticle = t.sim.articles[0]; a.pos.x = 32; a.prev_pos = a.pos; t.tap(0, {"attack": true, "stick": R * 0.5}, 2); t.run(23); t.tap(1, {"special": true, "stick": R}); t.run(60)
	var m: String = t.f().vars.echo; t.run(400); print("door vs ring in front of it: ", hits(t), " fx ", t.events("fx").map(func(e): return "%d %s" % [e.frame, e.name]), " mind ", m, " after 400 more: ", t.f().vars.echo)
	# recovery envelopes: deepest y from which each gets home (ledge or floor), per x, best of a family of plans
	for id in ["skip", "humph", "high_five", "qualm"]:
		var line := []
		for x in [90, 120, 150, 180, 210]:
			var best := 999.0
			for y in range(40, -139, -8):
				if _home(id, float(x), float(y)): best = y
			line.append("x%d: %s" % [x, str(best) if best < 900 else "lost at 40"])
		print("deepest way home ", id, "  ", line)
	quit()
func _home(id: String, x: float, y: float) -> bool:
	for plan in 60:
		var t := st([id, "test_c"]) if false else st([id, "skip"]); t.put(1, -40, 0, 1); t.toss(0, Vector2(x, y)); var f := t.f(); f.jumps_left = 1; f.facing = -1
		if id == "humph": f.vars.tank = [85.0, 40.0][0 if tank_full else 1]
		if id == "skip": pass
		var wait := (plan % 5) * 8; var gap := 8 + (plan / 5 % 4) * 9; var ang: float = [0.0, 0.5, 1.0][plan / 20]; var phase := 0; var c := 0
		for k in 260:
			var i := {"stick": L if f.pos.x > 82 else (Vector2.ZERO if f.pos.x > 78 else R)}
			c += 1
			if f.state != "attack" and f.state != "special_fall":
				if phase == 0 and c > wait: i.jump = true; phase = 1; c = 0
				elif phase == 1 and c > gap: 
					if id == "qualm" and f.vars.hover > 0 and not f.vars.get("used", false) and f.pos.y > -60 and absf(f.pos.x) > 100: i.jump = true
					else: i.special = true; i.stick = Vector2(-0.4 * ang - 0.05, 1); phase = 2; c = 0
				elif phase == 1 and id == "qualm": i.jump = f.vel.y <= 0.3 and f.pos.x > 95
				elif phase == 2 and c > 4: i.special = k % 4 == 0; i.stick = Vector2(-0.4 * ang - 0.05, 1)
			elif f.state == "attack":
				if id == "humph": i.special = true; i.stick = (Vector2(82, 4 if f.pos.x > 84 else 20) - f.pos).normalized()
				elif id == "high_five": i.stick = Vector2(-ang, 0.6 if ang < 1.0 else 0.3)
				elif f.pos.x > 82: i.stick = Vector2(-1.0 if ang > 0.0 else 0.0, 0.3)
			t.hold(0, i); t.run()
			if f.ledge >= 0 or f.grounded: return true
			if f.dead or f.pos.y < -138: break
	return false
var tank_full := true
