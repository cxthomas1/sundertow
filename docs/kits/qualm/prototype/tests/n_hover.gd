extends SceneTree
const L := Vector2(-1, 0)
func _initialize() -> void:
	for rel in [4, 14, 18, 20, 22, 24, 26, 28, 30, 999]:
		var t := TestRig.new(); t.start(["qualm", "skip"]); t.put(0, 0, 0, 1); t.put(1, 70, 0, -1); var top := 0.0; var at := -1; var topat := 0; var hy := 0.0
		for k in 140:
			t.hold(0, {"jump": true} if k < rel else {}); t.run()
			if t.f().pos.y > top: top = t.f().pos.y; topat = k
			if at < 0 and t.f().vars.hovering: at = k; hy = t.f().pos.y
			if k > 8 and t.f().grounded: print("jump held %d frames: top %.1f at %d, hover from %d (y %.1f), used %d, lands %d" % [rel, top, topat, at, hy, 48 - 48 if at < 0 else 0, k]); break
	# fresh press while falling, no jumps left
	for st in ["fall", "double_jump"]:
		var t := TestRig.new(); t.start(["qualm", "skip"]); t.put(1, 70, 0, -1); t.toss(0, Vector2(0, 60)); t.f().jumps_left = 0; t.f().set_state(st); t.run(12); t.hold(0, {"jump": true}); var y := t.f().pos.y; var n := 0
		for k in 20: 
			t.run()
			if t.f().vars.hovering: n = k + 1; break
		print("fresh press in ", st, " hovers after ", n, " frames, lost ", snappedf(y - t.f().pos.y, 0.1), " u")
	# double jump, button held through
	var t := TestRig.new(); t.start(["qualm", "skip"]); t.put(1, 70, 0, -1); t.toss(0, Vector2(0, 30)); t.f().jumps_left = 1; t.hold(0, {"jump": true}); var hv := -1; var tp := 0; var yy := 0.0
	for k in 80:
		t.run()
		if t.f().pos.y > yy: yy = t.f().pos.y; tp = k
		if hv < 0 and t.f().vars.hovering: hv = k
	print("double jump held: top at ", tp, " hover at ", hv)
	# an air attack pressed with jump held must not start it; hovering then attacking keeps it
	t = TestRig.new(); t.start(["qualm", "skip"]); t.put(0, 0, 0, 1); t.put(1, 70, 0, -1); t.hold(0, {"jump": true}); t.run(5); t.hold(0, {"jump": true, "attack": true}); t.run(1); t.hold(0, {"jump": true}); var c := 0
	for k in 45: t.run(); c += 1 if t.f().vars.hovering and t.f().state == "attack" else 0
	print("short attack with jump held: hover frames inside the attack ", c)
	t = TestRig.new(); t.start(["qualm", "skip"]); t.put(0, 0, 0, 1); t.put(1, 70, 0, -1); t.hold(0, {"jump": true}); t.run_until(func() -> bool: return t.f().vars.hovering, 60); t.run(2); t.hold(0, {"jump": true, "attack": true}); t.run(1); t.hold(0, {"jump": true}); c = 0
	for k in 45: t.run(); c += 1 if t.f().vars.hovering and t.f().state == "attack" else 0
	print("attack from a hover: hover frames inside the attack ", c)
	quit()
