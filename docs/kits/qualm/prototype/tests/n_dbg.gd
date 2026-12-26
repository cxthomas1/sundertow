extends "res://tests/n_throw.gd"
func _initialize() -> void:
	Dummy.data(); var c := {}
	for w in range(0, 26, 3): var r := go("skip", D, 20, {"attack": true, "stick": U * 0.6}, w, 4, false, 0.6); c[w] = r
	print(c)
	var t := TestRig.new(); t.start(["qualm", "skip"], {"stage": "open_palm"}); t.put(0, 0, 0, 1); t.put(1, 10, 0, -1); t.f(1).percent = 20; t.tap(0, {"grab": true}); t.run_until(func() -> bool: return t.f().state == "grab_hold", 40); t.tap(0, {"stick": D}); print(t.f().state, " ", t.f().move.get("id"))
	print(t.run_until(func() -> bool: return t.f().state == "idle" and t.f(1).state != "held" and t.f(1).state != "thrown", 90), " ", t.f().state)
	t.hold(0, {"jump": true, "stick": R * 0.6})
	for k in 40:
		if k == 9: t.hold(0, {"jump": true, "attack": true, "stick": U * 0.6})
		if k == 10: t.hold(0, {"jump": true})
		t.run(); if k % 3 == 0: print(k, " ", t.f().state, " ", t.f().move.get("id"), " ", t.f().pos.round(), " / ", t.f(1).state, " ", t.f(1).pos.round(), " stun ", t.f(1).hitstun)
	quit()
