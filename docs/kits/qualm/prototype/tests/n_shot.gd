extends SceneTree
## real shots against the light
func _initialize() -> void:
	for q in [["skip", 40.0, 2], ["humph", 34.0, 2], ["high_five", 34.0, 2]]:
		var t := TestRig.new(); t.start(["qualm", q[0]], {"stage": "open_palm"}); t.put(0, -20, 0, 1); t.put(1, 60, 0, -1); t.tap(0, {"special": true, "stick": Vector2(0, -1)}); t.run(28); t.put(0, -70, 0, 1); t.put(1, -20 + q[1], 0, -1); var n := 0; var o := []
		while t.f().kit.light != null and n < 5: t.tap(1, {"special": true}, q[2]); n += 1; t.run(60); o.append(t.f().kit.light.vars.hp if t.f().kit.light != null else "gone")
		print("real shots of ", q[0], ": ", n, " hp ", o, " fx ", t.events("fx").filter(func(e): return str(e.name).begins_with("qualm")).map(func(e): return "%d %s" % [e.frame, e.name]))
	quit()
