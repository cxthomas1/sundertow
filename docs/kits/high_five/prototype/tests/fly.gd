extends SceneTree
## longest time off the floor: random button mashing up and away, per fighter, nobody hits
func _initialize() -> void:
	for id in ["skip", "humph", "high_five", "qualm"]:
		var best := 0; var g := RandomNumberGenerator.new(); g.seed = 5; var top := 0.0
		for tr in 160:
			var t := TestRig.new(); t.start([id, "skip"], {"stage": "open_palm"}); t.put(0, -20, 0, 1); t.put(1, 78, 0, -1); var air := 0; var o := {}; var held := 0
			for k in 520:
				if held <= 0:
					held = g.randi_range(2, 22); o = {"stick": Vector2(clampf(-t.f().pos.x / 60.0, -1, 1), [0, 0, 1, 1][g.randi() % 4]), "jump": g.randf() < 0.6, "special": g.randf() < 0.35 and (id != "qualm" or g.randf() < 0.5)}
				held -= 1; t.hold(0, o); t.run()
				var f := t.f(); top = maxf(top, f.pos.y)
				if f.grounded or f.ledge >= 0 or f.dead: air = 0
				else: air += 1; best = maxi(best, air)
		print(id, " longest off the floor ", best, " frames, highest y ", snappedf(top, 1.0))
	quit()
