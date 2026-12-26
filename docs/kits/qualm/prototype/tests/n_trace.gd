extends SceneTree
const R := Vector2(1, 0); const D := Vector2(0, -1)
func _initialize() -> void:
	Dummy.data()
	var t := TestRig.new(); t.start(["qualm", "test_c"], {"stage": "open_palm"}); t.put(1, 78, 0); t.put(0, -45, 0, 1); t.tap(0, {"special": true, "stick": D}); t.run(30); var th: SimArticle = t.sim.articles[0]; th.pos.x = 9; th.prev_pos = th.pos
	t.put(0, -45, 0, 1); t.put(1, -19, 0, -1); t.f(1).percent = 20; t.log.clear(); t.tap(0, {"special": true, "stick": R}, 2)
	for k in 80:
		t.run()
		if k % 4 == 0 or not t.sim.events.is_empty(): print(t.sim.frame, " she ", t.f().state, " x ", snappedf(t.f().pos.x + 45, 0.1), " | he ", t.f(1).state, " x ", snappedf(t.f(1).pos.x + 45, 0.1), " stun ", t.f(1).hitstun, " lag ", t.f(1).hitlag, " ", t.sim.events.map(func(e): return e.type + ":" + str(e.get("name", e.get("id", "")))))
	quit()
