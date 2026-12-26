extends SceneTree
const R := Vector2(1, 0); const D := Vector2(0, -1); const U := Vector2(0, 1)
func _initialize() -> void:
	Dummy.data()
	for foe in ["test_c", "skip"]:
		for p in [0, 80, 1000, 1080]:
			var t := TestRig.new(); t.start(["qualm", foe]); t.put(1, 78, 0); t.put(0, -45, 0, 1); t.tap(0, {"special": true, "stick": D}); t.run(30)
			var th: SimArticle = t.sim.articles[0]; th.pos.x = 9; th.prev_pos = th.pos; t.put(0, -45, 0, 1); t.put(1, -19, 0, -1); t.f(1).percent = p % 1000; t.log.clear(); t.tap(0, {"special": true, "stick": R}, 2)
			var free := -1; var echo := -1
			if p >= 1000: t.run_until(func() -> bool: return not t.events("hit").is_empty(), 60); t.run(6); t.hold(1, {"shield": true})
			for k in 90:
				t.run()
				for e in t.sim.events:
					if e.type == "hit" and e.id == "echo": echo = t.sim.frame
				if free < 0 and not t.events("hit").is_empty() and t.f(1).hitstun == 0 and t.f(1).hitlag == 0 and t.f(1).state in ["idle", "walk", "fall", "land"]: free = t.sim.frame
			print("lane ", foe, " ", p, " victim free f", free, " echo hit f", echo, " gap ", echo - free, " blocks ", t.events("block").size(), " (shield held)" if p >= 1000 else "")
	quit()
