extends SceneTree
const R := Vector2(1, 0); const L := Vector2(-1, 0); const U := Vector2(0, 1); const D := Vector2(0, -1)
func st(ids: Array) -> TestRig: var t := TestRig.new(); t.start(ids, {"stage": "open_palm"}); return t
func _initialize() -> void:
	# how many shots break the light
	for q in [["skip", "n_special", 6], ["humph", "n_special", 4], ["high_five", "n_special", 4], ["humph", "n_special_full", 1]]:
		var d := FighterData.get_for(q[0]); var s: Dictionary = d.moves[q[1]].spawn; var t := st(["qualm", q[0]]); t.put(0, -60, 0, 1); t.put(1, 60, 0, -1); t.tap(0, {"special": true, "stick": D}); t.run(28); var n := 0; var lt: SimArticle = t.f().kit.light
		while lt.alive and n < 6:
			var a := t.sim.spawn_article(t.f(1), "x", lt.pos + Vector2(0, 9.5), Vector2.ZERO, {}); var h: Dictionary = s.duplicate(); FighterData._clean_hit(h); h.group = 0; h.id_move = "x"; a.hit = h; a.radius = s.radius; a.life = 8; a.shot = true; n += 1; t.run(16)
		print("shots of ", q[0], " ", q[1], " (", s.damage, ") to break the light: ", n, " rest ", t.f().vars.rest)
	# someone else removes the light, idle, loaded and striking
	for wait in [0, 20, 39]:
		var t := st(["qualm", "skip"]); t.put(0, -40, 0, 1); t.put(1, 70, 0, -1); t.tap(0, {"special": true, "stick": D}); t.run(28); if wait > 0: t.tap(0, {"attack": true, "stick": R * 0.5}, 2); t.run(wait)
		var was: String = t.f().vars.echo; t.sim.remove_article(t.f().kit.light, "test"); t.run(2); print("removed while ", was, ": now ", t.f().vars.echo, " rest ", t.f().vars.rest, " pointer ", t.f().kit.light)
	# ultimate: from which frame can she be hit
	var t := st(["qualm", "skip"]); t.put(0, -20, 0, 1); t.put(1, 60, 0, -1); t.f().meter = 100; t.tap(0, {"attack": true, "special": true}); var last := 0; var safe := 0; var start := -1
	for k in 240:
		t.run(); if t.f().move.get("id") == "ultimate" and start < 0: start = t.sim.frame - t.f().move_frame
		if t.f().untouchable(): safe += 1; last = t.f().move_frame if t.f().state == "attack" else 999
	print("ultimate: untouchable frames ", safe, ", last one is move frame ", last, ", free at move frame ", t.f().data.moves.ultimate.total + 1)
	quit()
