extends SceneTree
func _initialize() -> void:
	for held in [0, 60]:
		var best := 0; var dm := {}
		for n in [0, 5]:
			for x in range(24, 100, 2):
				var g := TestRig.new(); g.start(["high_five", "skip"], {"stage": "open_palm"}); g.put(0, -70, 0, 1); g.put(1, -70 + x, 0, -1)
				g.f().kit.up.assign(range(n)); g.f().kit._show(g.f()); g.hold(0, {"special": held > 0}); SimMoves.start(g.sim, g.f(), "n_special")
				for k in 120: g.run(); if k == 55: g.hold(0, {})
				if g.f(1).percent > 0.0: best = maxi(best, x); dm[n] = snappedf(g.f(1).percent, 0.1)
		print("beam held ", held, ": reaches ", best, " damage by lamps ", dm)
	quit()
