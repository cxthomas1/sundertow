extends RefCounted
## Touch screen: one finger on ATTACK does everything (InputFrame.finger, SimActions._turn). The page decides what the finger does (web/pad.js), here is what the match makes of it.
## way: the frame it swipes on, up: the frame it is lifted on (it is down from frame 1)

func _finger(way: int, d: Vector2, up: int, stay := false) -> void: # one frame
	var n := t.sim.frame - _from; var o := InputFrame.new(); o.stick = _stick
	if n < up: 
		if n >= way: o.finger = 3 if stay else 2; o.cstick = d
		else: o.attack = true; o.finger = 1 if n < 3 or not stay else 0
	t.inputs[0] = o; t.run(1)
var t: TestRig; var _from := 0; var _stick := Vector2.ZERO
func _go(id: String, frames: int, way: int, d: Vector2, up: int, stay := false, y := 0.0) -> String:
	t.start([id, "skip"]); t.put(0, 0.0, y, 1); t.put(1, 90.0, 0.0, -1); t.run(1); return _again(frames, way, d, up, stay)
func _again(frames: int, way: int, d: Vector2, up: int, stay := false) -> String:
	_from = t.sim.frame; t.log.clear(); for i in frames: _finger(way, d, up, stay)
	return " ".join(t.events("move").map(func(e: Dictionary) -> String: return "%s@%d" % [e.id, e.frame - _from - 1]))

func test_tap_starts_at_once(rig: TestRig) -> void:
	t = rig; _stick = Vector2.ZERO
	t.same(_go("skip", 12, 99, Vector2.ZERO, 5), "jab1@0", "a tap"); t.same(t.f().move.get("id"), "jab1", "stays a jab")
	t.same(_go("skip", 12, 99, Vector2.ZERO, 1), "jab1@0", "one frame long"); t.same(t.f().move_frame, 12, "a tap that is over at once waits for nothing")
func test_swipe_becomes_the_heavy(rig: TestRig) -> void:
	t = rig; _stick = Vector2.ZERO
	for id: String in ["skip", "humph"]: for q: Array in [[Vector2(1, 0), "f_heavy", 1], [Vector2(-1, 0), "f_heavy", -1], [Vector2(0, 1), "u_heavy", 1], [Vector2(0, -1), "d_heavy", 1]]:
		for w in [0, 1, 3, 6, 9]:
			var said := _go(id, w + 4, w, q[0], w + 2); t.check(said.ends_with("%s@%d" % [q[1], w]), "%s: swipe %s on frame %d: %s" % [id, q[0], w, said]); t.same(t.f().facing, q[2], "%s looks to its side" % id)
func test_a_swipe_is_seen_before_the_jab_hits(rig: TestRig) -> void:
	t = rig; _stick = Vector2.ZERO
	t.start(["skip", "skip"]); t.put(0, 0.0, 0.0, 1); t.put(1, 9.0, 0.0, -1); t.run(1); var said := _again(40, 7, Vector2(1, 0), 9)
	t.check(said.ends_with("f_heavy@7") and t.events("hit").size() == 1 and String(t.events("hit")[0].get("id", "f_heavy")) == "f_heavy", "standing close, a slow swipe: %s, hits %s" % [said, str(t.events("hit").map(func(e: Dictionary) -> float: return e.damage))])
func test_a_jab_that_has_hit_stays_one(rig: TestRig) -> void:
	t = rig; _stick = Vector2.ZERO
	t.start(["skip", "skip"]); t.put(0, 0.0, 0.0, 1); t.put(1, 9.0, 0.0, -1); t.run(1); var said := _again(16, 12, Vector2(1, 0), 14)
	t.same(t.events("hit").size(), 1, "the jab hits when the finger is slower than finger_wait"); t.same(said, "jab1@0", "and is not taken back")
func test_wait_is_short(rig: TestRig) -> void:
	t = rig; _stick = Vector2.ZERO
	t.start(["skip", "skip"]); t.put(0, 0.0, 0.0, 1); t.put(1, 9.0, 0.0, -1); t.run(1); _from = t.sim.frame; t.log.clear()
	for i in 20: var o := InputFrame.new(); o.attack = true; o.finger = 1; t.inputs[0] = o; t.run(1)
	t.same(t.events("hit").map(func(e: Dictionary) -> int: return e.frame - _from), [int(t.f().data.moves.jab1.first_hit) + t.sim.rules.finger_wait], "a finger that never decides costs finger_wait frames and no more")
func test_charge_and_release(rig: TestRig) -> void:
	t = rig; _stick = Vector2.ZERO
	for stay: bool in [false, true]:
		_go("skip", 40, 12 if stay else 4, Vector2(1, 0), 999, stay); t.check(t.f().holding and t.f().charge > 0.3, "charges while the finger is down (long press %s): %s" % [stay, t.f().charge]); t.inputs[0] = InputFrame.new(); t.run(2); t.check(not t.f().holding and t.f().state == "attack", "lifted: it goes off"); t.run(60); t.check(t.f().move.is_empty() and t.events("move").size() == 2, "once")
func test_never_stuck(rig: TestRig) -> void:
	t = rig; _stick = Vector2.ZERO
	_go("skip", 260, 4, Vector2(1, 0), 999); t.same(t.events("move").size(), 2, "a finger that never leaves: one heavy, then nothing"); t.check(t.f().move.is_empty(), "and she is free again")
func test_air_swipe_and_stick(rig: TestRig) -> void:
	t = rig; _stick = Vector2.ZERO
	for q: Array in [[Vector2(1, 0), "f_air"], [Vector2(-1, 0), "b_air"], [Vector2(0, 1), "u_air"], [Vector2(0, -1), "d_air"]]:
		_stick = Vector2(-1, 0); var said := _go("skip", 8, 3, q[0], 5, false, 60.0); t.check(said.ends_with(q[1] + "@3"), "%s: %s" % [q[1], said]); t.check(t.f().vel.x < 0.0, "the stick steers on: %s" % t.f().vel); t.same(t.f().facing, 1, "and does not turn her"); _stick = Vector2.ZERO
func test_long_press_in_the_air_is_nothing(rig: TestRig) -> void:
	t = rig; _stick = Vector2.ZERO
	var said := _go("skip", 150, 12, Vector2(1, 0), 999, true, 40.0); t.same(said, "n_air@0", "only the light attack, also after landing: " + t.f().state)
func test_flick_and_attack_then_hold(rig: TestRig) -> void:
	t = rig; _stick = Vector2.ZERO
	t.start(["skip", "skip"]); t.put(0, 0.0, 0.0, 1); t.put(1, 90.0, 0.0, -1); t.run(3); _stick = Vector2(1, 0); var said := _again(200, 12, Vector2(1, 0), 999, true); _stick = Vector2.ZERO
	t.same(t.events("move").filter(func(e: Dictionary) -> bool: return e.id == "f_heavy").size(), 1, "stick and ATTACK at once is a heavy; the long press only charges it: " + said)
func test_swipe_throws(rig: TestRig) -> void:
	t = rig; _stick = Vector2.ZERO
	t.start(["skip", "skip"]); t.put(0, 0.0, 0.0, 1); t.put(1, 9.0, 0.0, -1); t.run(1); t.hold(0, {"grab": true}); t.run(12); t.hold(0, {}); t.run(4); t.same(t.f().state, "grab_hold", "she has them"); var said := _again(30, 3, Vector2(0, 1), 5); t.check(said.ends_with("u_throw@%s" % said.get_slice("u_throw@", 1)) and said.contains("u_throw"), "a swipe up throws up: " + said)
func test_only_with_the_flag(rig: TestRig) -> void: # the same presses from a gamepad: the jab stays
	t = rig; _stick = Vector2.ZERO
	t.start(["skip", "skip"]); t.put(0, 0.0, 0.0, 1); t.put(1, 90.0, 0.0, -1); t.run(1); t.hold(0, {"attack": true}); t.run(3); t.hold(0, {"cstick": Vector2(1, 0)}); t.run(2); t.same(t.f().move.get("id"), "jab1", "without InputFrame.finger nothing is different")
