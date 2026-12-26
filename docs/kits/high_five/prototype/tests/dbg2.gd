extends "res://tests/rules.gd"
func _initialize() -> void:
	g = TestRig.new(); g.start(["high_five", "skip"], {"stage": "open_palm"})
	g.start(["high_five", "skip"], {"stage": "open_palm"}); g.put(0, -60, 0, 1); g.put(1, 0, 0, -1); g.tap(1, {"special": true}); g.run(110); var b: SimArticle = g.sim.articles[0]; g.put(1, 70, 0, -1); g.put(0, b.pos.x - 12.0, 0, 1); print(b.vars, b.pos, " me ", g.f().pos, g.f().grounded); print("surface ", g.f().surface, " span ", g.sim.stage.span(g.f().surface), " below ", g.sim.stage.below(g.f().pos.x, 0.1)); g.run(1); print("after a tick without a move ", g.f().pos, g.f().state, " surface ", g.f().surface); SimMoves.start(g.sim, g.f(0), "d_tilt")
	for k in 12: g.run(); print(k, " v ", g.f().vel, g.f().kb_vel, " plat ", g.f().platform, " lag ", g.f().hitlag, " cin ", g.sim.cinema, " grabbed ", g.f().grabbed_by, " tgt ", g.f().grab_target, " skip ", g.f(1).pos, g.f(1).state, " ", g.f().state, g.f().move_frame, " boxes ", g.f().boxes.size(), " boot ", b.pos, b.vel, b.alive, " me ", g.f().pos)
	print(g.events("fx").map(func(e): return [e.fighter, e.name, e.frame]))
	quit()
