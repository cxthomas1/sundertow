extends SceneTree
const R := Vector2(1, 0)
## what turns the push of the lane: distance and height for several values
func _initialize() -> void:
	Dummy.data()
	for q in [[18, 12], [18, 6], [10, 12], [26, 12]]:
		var h: Dictionary = FighterData.get_for("qualm").moves.s_special.hitboxes[0]; h.bkb = q[0]; h.set_kb = q[1]; var o := []
		for foe in ["skip", "test_c", "high_five"]:
			for p in [0, 100]:
				var t := TestRig.new(); t.start(["qualm", foe], {"stage": "open_palm"}); t.put(0, -40, 0, 1); t.put(1, -10, 0, -1); t.f(1).percent = p; t.tap(0, {"special": true, "stick": R}, 2); t.run(70); o.append(snappedf(t.f(1).pos.x + 10, 0.1))
		print("bkb ", q[0], " set_kb ", q[1], " pushes ", o)
	quit()
