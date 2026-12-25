extends "res://tests/qa_base.gd"
## Presses that must not get lost, and presses that must not do anything.

const R := Vector2(1, 0); const L := Vector2(-1, 0); const U := Vector2(0, 1); const D := Vector2(0, -1)
const ACTS := {"jump": ["jumpsquat", ""], "shield": ["shield", ""], "grab": ["attack", "grab"], "special": ["attack", "n_special"], "attack": ["attack", "jab1"]}

## After each ground move, each button pressed 1 to 9 frames before its end comes out on the first free frame.
func qa_buffer_after_every_move(t: TestRig) -> String:
	var n := 0; var all: Dictionary = FighterData.get_for("skip").moves
	for id: String in all:
		var m: Dictionary = all[id]
		if m.air or m.has("throw") or m.has("pummel") or m.has("ultimate") or m.special_fall or id in ["s_special", "d_special", "ledge_attack", "n_special"] or id.ends_with("_off") or m.has("is_landing"): continue
		for b: String in ACTS:
			for early: int in [1, 5, 9]:
				t.start(["skip"]); t.put(0, 0, 0, 1); SimMoves.start(t.sim, t.f(), id); var last: int = mini(m.total, m.cancel_frame - 1)
				t.run(last - 1 - early + 1 - 1); t.tap(0, {b: true}); t.run(early); n += 1
				if m.has("cancel") and b == "attack": continue
				t.same([t.f().state, t.f().move.get("id", "")], ACTS[b], "%s, %s pressed %d frames early" % [id, b, early])
	return "%d cases" % n

func qa_after_go_big(t: TestRig) -> String:           # each button after the big heavy; hit, whiff, blocked and held to the end
	var n := 0
	for id: String in ["f_heavy", "u_heavy", "d_heavy"]:
		var dir: Vector2 = {"f_heavy": R, "u_heavy": U, "d_heavy": D}[id]
		for how: String in ["whiff", "hit", "held", "button"]:
			for b: String in ACTS:
				Dummy.data(); t.start(["skip", "test_c"]); t.put(0, -40, 0, 1); t.put(1, 60 if how != "hit" else -26, 0, -1); t.run(4)
				if how == "button": t.hold(0, {"attack": true, "stick": dir}); t.run(2); t.hold(0, {"attack": true})
				else: t.hold(0, {"cstick": dir})
				t.run(120 if how == "held" else 72); t.same(t.events("big").size(), 1, "%s %s swells" % [id, how]); t.hold(0, {}); t.run_until(func() -> bool: return t.f().move_frame == t.f().move.get("total", 0) - 4 and t.f().hitlag == 0, 120); t.tap(0, {b: true}); t.run(4); n += 1
				t.same([t.f().state, t.f().move.get("id", "")], ACTS[b], "%s (%s), then %s" % [id, how, b]); t.run(12); t.near(t.f().big, 1.0, 0.001, "small again")
	return "%d cases" % n

func qa_go_big_is_let_go_when_hit(t: TestRig) -> void: # hit while charging: nothing stays big, held, or charged
	Dummy.data(); t.start(["skip", "test_c"]); t.put(0, 0, 0, 1); t.put(1, 11, 0, -1); t.hold(0, {"cstick": R}); t.run(66); t.check(t.f().go_big, "big"); t.tap(1, {"attack": true}); t.run(12); t.check(t.f().state != "attack", "is hit: %s" % t.f().state); t.run(60); t.near(t.f().big, 1.0, 0.001, "small"); t.same([t.f().go_big, t.f().holding, t.f().charge], [false, false, 0.0], "nothing left"); t.check(t.f().state in ["idle"], "the held stick does not start again: %s %s" % [t.f().state, t.f().move.get("id", "")])

func qa_press_during_freeze(t: TestRig) -> String:    # jab, press again during its freeze: jab 2 must come
	var lost := []
	for k in range(1, 8):
		Dummy.data(); t.start(["skip", "test_c"]); t.put(0, 0, 0, 1); t.put(1, 11, 0, -1); t.tap(0, {"attack": true}); t.run_until(func() -> bool: return t.f().hitlag > 0, 9); t.run(k - 1); t.tap(0, {"attack": true}); t.run(14)
		if not t.events("move").any(func(e: Dictionary) -> bool: return e.id == "jab2"): lost.append(k)
	t.check(lost.is_empty(), "lost when pressed on freeze frame %s" % [lost]); return "7 cases"

func qa_landing_buffer(t: TestRig) -> void:           # jump, shield, grab, heavy pressed up to 9 frames before the end of a landing
	for c: Array in [[{"jump": true}, "jumpsquat", ""], [{"grab": true}, "attack", "grab"], [{"cstick": U}, "attack", "u_heavy"], [{"attack": true, "stick": Vector2(0, -0.5)}, "attack", "d_tilt"]]:
		t.start(["skip"]); t.put(0, 0, 30, 1); t.f().jumps_left = 0; t.tap(0, {"cstick": R}); t.run_until(func() -> bool: return t.f().state == "land", 60); t.check(t.f().state == "land", "lands in the aerial"); t.run(1); t.tap(0, c[0]); t.run(9); t.same([t.f().state, t.f().move.get("id", "")], [c[1], c[2]], "after landing: %s" % [c[0]])

func qa_fast_fall_in_freeze(t: TestRig) -> void:      # 11.7: a flick during the freeze of an aerial counts after it
	Dummy.data(); t.start(["skip", "test_c"]); t.put(0, 0, 40, 1); t.put(1, 12, 40, -1); t.f().vel.y = -0.2; t.tap(0, {"cstick": R}); t.run_until(func() -> bool: return t.f().hitlag > 0, 20); t.run(2); t.hold(0, {"stick": D}); t.run(16); t.check(t.f().fast_falling, "falls fast after the freeze")

func qa_nonsense(t: TestRig) -> void:                 # everything held at once, opposite directions every frame, not-a-number sticks
	for mode in 4:
		t.start(["skip", "skip"], {"stage": "open_palm"}); var seen := {}
		for k in 1200:
			for i in 2:
				var c := {"attack": true, "special": true, "jump": true, "shield": true, "grab": true, "taunt": true, "stick": R, "cstick": U}
				if mode == 1: c = {"stick": R if (k + i) % 2 else L, "jump": k % 2 == 0, "attack": k % 3 == 0}
				if mode == 2: c = {"stick": Vector2(NAN, INF), "cstick": Vector2(NAN, NAN), "attack": k % 7 == 0}
				if mode == 3: c = {"stick": Vector2(9, -9), "special": k % 5 == 0, "cstick": Vector2(50, 0) if k % 9 == 0 else Vector2.ZERO}
				t.hold(i, c)
			t.run(1); var p := Soak.problem(t.sim, seen); if p != "": t.check(false, "mode %d: %s" % [mode, p]); break
			if t.sim.phase == "done": break
