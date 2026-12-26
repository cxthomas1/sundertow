extends "res://tests/rv3.gd"
func _initialize() -> void:
	for tank in [100, 70, 55, 40, 25]:
		var line := []; T = tank
		for x in [120, 160, 200]:
			var best := 999.0
			for y in range(40, -139, -8):
				if _home2(float(x), float(y)): best = y
			line.append("x%d: %s left %d" % [x, str(best) if best < 900 else "lost at 40", int(left)])
		print("humph tank ", tank, "  ", line)
	quit()
var T := 100; var left := 0.0
func _home2(x: float, y: float) -> bool:
	for plan in 12:
		var t := st(["humph", "skip"]); t.put(1, -40, 0, 1); t.toss(0, Vector2(x, y)); var f := t.f(); f.jumps_left = 1; f.facing = -1; f.vars.tank = float(T); var wait := (plan % 3) * 6; var gap := 8 + (plan / 3) * 8; var phase := 0; var c := 0
		for k in 260:
			var i := {"stick": L if f.pos.x > 82 else R}; c += 1
			if f.state == "attack": i.special = true; i.stick = (Vector2(82, 4 if f.pos.x > 84 else 20) - f.pos).normalized()
			elif f.state != "special_fall":
				if phase == 0 and c > wait: i.jump = true; phase = 1; c = 0
				elif phase == 1 and c > gap: i.special = true; i.stick = Vector2(-0.4, 1); phase = 2; c = 0
				elif phase == 2: i.special = k % 4 == 0; i.stick = Vector2(-0.4, 1)
			t.hold(0, i); t.run()
			if f.ledge >= 0 or f.grounded: left = f.vars.tank; return true
			if f.dead or f.pos.y < -138: break
	return false
