extends RefCounted
## Movement, jumps, platforms, buffer.

const R := Vector2(1, 0); const L := Vector2(-1, 0); const U := Vector2(0, 1); const D := Vector2(0, -1)

static func top(t: TestRig, i := 0) -> float:
	var y := t.f(i).pos.y
	for k in 80:
		t.run(); y = maxf(y, t.f(i).pos.y)
		if t.f(i).vel.y < 0.0: break
	return y

func test_jump_heights(t: TestRig) -> String:
	var out := ""
	Dummy.data()
	for id: String in ["skip", "test_c"]:
		t.start([id]); var d := t.f().data; var full: float = d.raw.jump; var small: float = d.raw.short_hop
		t.put(0, 0); t.hold(0, {"jump": true}); t.run(3); t.same(t.f().state, "jumpsquat", "three frames of jumpsquat"); t.run(1); var y4 := t.f().pos.y; t.run(3)
		t.check(t.f().pos.y >= full * 0.549, "%s: 55%% of the jump in four frames, got %.1f of %.0f" % [id, t.f().pos.y, full]); t.check(y4 > 0.0, "leaves on frame 4")
		var a := top(t); t.near(a, full, 0.8, id + " full hop")
		t.hold(0, {}); t.run(1); t.put(0, 0); t.tap(0, {"jump": true}, 2); var b := top(t); t.near(b, small, 0.5, id + " short hop")
		t.put(0, 0); t.hold(0, {"jump": true}); t.run(30); t.hold(0, {}); t.run(1); var y := t.f().pos.y; t.tap(0, {"jump": true}, 1); var c := top(t) - y; t.near(c, d.raw.get("double_jump", full), 0.8, id + " double jump")
		out += "%s %.1f/%.1f/%.1f  " % [id, a, b, c]
	return out

func test_platform_heights(t: TestRig) -> void:
	t.start(["skip"], {"stage": "test_trio"}); t.put(0, -40)
	t.hold(0, {"jump": true}); t.run(60); t.same(t.f().platform, 0, "one full hop reaches the side platform")
	t.hold(0, {}); t.run(5); t.hold(0, {"jump": true, "stick": R}); t.run(20); t.hold(0, {"jump": true, "stick": Vector2(0.5, 0)}); t.run(40); t.same(t.f().platform, 2, "one full hop from there reaches the top platform (at %.0f, %.0f)" % [t.f().pos.x, t.f().pos.y])
	t.hold(0, {}); t.run(5); t.tap(0, {"stick": D}, 3); t.check(not t.f().grounded, "tap down drops through"); t.run(60); t.near(t.f().pos.y, 0.0, 0.01, "lands on the floor below"); t.same(t.f().platform, -1, "main floor")

func test_open_palm_layout(t: TestRig) -> void:
	for s: String in ["test_trio", "open_palm"]:
		if not FileAccess.file_exists("res://data/stages/%s.json" % s): continue
		var st := SimStage.load_id(s); t.same(st.block(0), Vector3(-80, 80, 0), s + " floor"); t.same(st.platforms.size(), 3, s + " platforms")
		var got := []
		for i in st.platforms.size(): got.append(st.span(i))
		for w: Vector3 in [Vector3(-60, -22, 27), Vector3(22, 60, 27), Vector3(-19, 19, 54)]: t.check(got.has(w), "%s has no platform %s" % [s, w])
		t.same([st.blast.l, st.blast.r, st.blast.t, st.blast.b], [-240.0, 240.0, 200.0, -140.0], s + " blast zones")

func test_ground_speed_and_dash_dance(t: TestRig) -> void:
	t.start(["skip"]); t.put(0, -70, 0, 1); t.hold(0, {"stick": Vector2(0.5, 0)}); t.run(20); t.same(t.f().state, "walk", "half stick walks"); t.check(t.f().vel.x < 1.0, "walks slowly"); t.hold(0, {}); t.run(15); t.same(t.f().state, "idle", "stops")
	t.hold(0, {"stick": R}); t.run(1); t.same(t.f().state, "dash", "full push dashes at once"); t.near(t.f().vel.x, 2.2, 0.01, "dash speed")
	t.hold(0, {"stick": L}); t.run(1); t.same([t.f().state, t.f().facing], ["dash", -1], "dash dance"); t.hold(0, {"stick": R}); t.run(1); t.same([t.f().state, t.f().facing], ["dash", 1], "and back")
	t.run(12); t.same(t.f().state, "run", "holding on runs"); t.near(t.f().vel.x, 2.3, 0.01, "run speed"); t.hold(0, {}); t.run(1); t.same(t.f().state, "skid", "letting go skids"); t.run(16); t.same(t.f().state, "idle", "skid ends"); t.near(t.f().vel.x, 0.0, 0.01, "stands")

func test_slow_push_is_no_dash(t: TestRig) -> void:
	t.start(["skip"]); t.put(0, -50, 0, 1)
	for k in 8: t.hold(0, {"stick": Vector2(0.12 * k, 0)}); t.run(1)
	t.check(t.events("dash").is_empty(), "a slow push walks first"); t.hold(0, {"stick": R}); t.run(14); t.check(not t.events("dash").is_empty(), "held to the end it becomes a run")

func test_fast_fall(t: TestRig) -> void:
	t.start(["skip"]); t.put(0, 0, 60); t.run(6); t.hold(0, {"stick": D}); t.run(1); t.check(t.f().fast_falling, "tap down falls fast"); t.run(1); t.near(t.f().vel.y, -2.88, 0.02, "fast fall speed")
	t.put(0, 0); t.hold(0, {"jump": true}); t.run(8); t.tap(0, {"stick": D}, 1); t.check(not t.f().fast_falling, "not on the way up")

func test_coyote(t: TestRig) -> void:
	t.start(["skip"]); t.put(0, 72, 0, 1); t.hold(0, {"stick": R}); var n := t.run_until(func() -> bool: return not t.f().grounded, 40); t.check(n > 0, "runs off the edge")
	t.run(2); var before := t.f().jumps_left; t.tap(0, {"jump": true, "stick": L}, 1); t.same([t.f().state, t.f().jumps_left], ["jump", before], "ground jump just after the edge")
	t.put(0, 72, 0, 1); t.hold(0, {"stick": R}); t.run_until(func() -> bool: return not t.f().grounded, 40); t.run(6); t.tap(0, {"jump": true}, 1); t.same(t.f().state, "double_jump", "too late: double jump")

func test_buffer_is_nine_frames(t: TestRig) -> void:
	for early: int in [9, 10]:
		t.start(["skip"]); t.put(0, 0); t.tap(0, {"attack": true, "stick": Vector2(0, -0.5)}, 1); var total: int = t.f().data.moves.d_tilt.total
		t.same(t.f().move.id, "d_tilt", "tilt starts"); t.run(total - early - 1); t.tap(0, {"jump": true}, 1); t.run(early - 1); t.same(t.f().state, "attack", "still in the tilt"); t.run(1)
		t.same(t.f().state, "jumpsquat" if early == 9 else "idle", "pressed %d frames early" % early)
	t.start(["skip"]); t.put(0, 0); t.tap(0, {"attack": true, "stick": Vector2(0, -0.5)}, 1); t.hold(0, {"jump": true}); t.run(25); t.check(t.f().state != "idle" and t.f().state != "attack", "a held button waits for as long as it takes")

func test_attack_directions(t: TestRig) -> void:
	var cases := {"jab1": {"attack": true}, "f_tilt": {"attack": true, "stick": Vector2(0.5, 0)}, "u_tilt": {"attack": true, "stick": Vector2(0, 0.5)}, "d_tilt": {"attack": true, "stick": Vector2(0, -0.5)},
		"f_smash": {"attack": true, "stick": R}, "u_smash": {"attack": true, "stick": U}, "d_smash": {"attack": true, "stick": D}}
	for k: String in cases:
		t.start(["skip"]); t.put(0, 0, 0, 1); t.run(3); t.tap(0, cases[k], 1); t.same(t.f().move.get("id"), k, "stick and attack")
	for c: Array in [["f_smash", R], ["f_smash", L], ["u_smash", U], ["d_smash", D]]:
		t.start(["skip"]); t.put(0, 0, 0, 1); t.tap(0, {"cstick": c[1]}, 1); t.same(t.f().move.get("id"), c[0], "c-stick on the ground")
		if c[1].x != 0.0: t.same(t.f().facing, int(c[1].x), "smash turns")
	for c: Array in [["f_air", R], ["b_air", L], ["u_air", U], ["d_air", D]]:
		t.start(["skip"]); t.put(0, 0, 50, 1); t.tap(0, {"cstick": c[1]}, 1); t.same(t.f().move.get("id"), c[0], "c-stick in the air"); t.same(t.f().facing, 1, "aerials keep the facing")
	t.start(["skip"]); t.put(0, -60, 0, 1); t.hold(0, {"stick": R}); t.run(12); t.hold(0, {"stick": R, "attack": true}); t.run(1); t.same(t.f().move.get("id"), "dash_attack", "attack from a run")
	t.start(["skip"]); t.put(0, 0, 0, 1); t.hold(0, {"stick": U}); t.run(12); t.hold(0, {"stick": U, "attack": true}); t.run(1); t.same(t.f().move.get("id"), "u_tilt", "held up is a tilt")

func test_short_hop_aerial(t: TestRig) -> void:
	t.start(["skip"]); t.put(0, 0, 0, 1); t.hold(0, {"jump": true, "attack": true}); t.run(4); t.same(t.f().move.get("id"), "n_air", "jump and attack together"); t.check(t.f().short_hop, "is a short hop")
	var y := top(t); t.near(y, 18.5, 0.6, "short height")

func test_landing_lag(t: TestRig) -> void:
	t.start(["skip"]); var m: Dictionary = t.f().data.moves.f_air
	for c: Array in [[14, m.landing_lag, "lag in the middle of an aerial"], [31, SimRules.get_rules().land_hard, "autocancel at the end"]]:
		t.put(0, 0, 50, 1); t.tap(0, {"cstick": R}, 1); t.run_until(func() -> bool: return t.f().move_frame == c[0] - 1); t.f().pos.y = 0.5; t.f().vel.y = -1.5; t.run(1)
		t.same(t.f().state, "land", "lands"); var n := 1
		while t.f().state == "land" and n < 60: t.run(1); n += 1
		t.same(n - 1, c[1], c[2])

func test_crouch(t: TestRig) -> void:
	t.start(["skip"]); t.put(0, 0); t.hold(0, {"stick": D}); t.run(4); t.same(t.f().state, "crouch", "crouches"); t.check(t.f().hurtboxes() == t.f().data.crouch_hurtboxes, "small body"); t.hold(0, {}); t.run(1); t.same(t.f().state, "idle", "stands up")
	t.start(["skip"], {"stage": "test_trio"}); t.put(0, 0, 54); t.hold(0, {"stick": Vector2(0, -0.6)}); t.run(20); t.same([t.f().state, t.f().platform], ["crouch", 2], "a slow push crouches on a platform")

func test_nothing_tunnels(t: TestRig) -> void:        # 35 u in one frame must still land on the floor
	t.start(["skip"], {"stage": "test_trio"})
	for x: float in [-41.0, 0.0, 70.0]:
		t.put(0, x, 90); t.f().vel.y = -45.0; t.run(3); t.check(t.f().grounded, "caught at x %.0f, is at y %.1f" % [x, t.f().pos.y])
	t.put(0, -120, -30); t.f().vel = Vector2(45, 0); t.f().set_state("tumble"); t.run(1); t.check(t.f().pos.x < -80.0, "stage side is solid, x %.1f" % t.f().pos.x)

## Nobody presses stick and button in the same frame. A flick and a button up to three frames later is a smash, a stick held for longer is not.
func test_smash_flick_window(t: TestRig) -> void:
	for c: Array in [["f_smash", R], ["f_smash", L], ["d_smash", D]]:
		for late in 4: t.start(["skip"]); t.put(0, 0, 0, 1); t.run(3); t.hold(0, {"stick": c[1]}); t.run(late); t.hold(0, {"stick": c[1], "attack": true}); t.run(1); t.same(t.f().move.get("id"), c[0], "%s, button %d frames after the flick" % [c[1], late])
	t.start(["skip"]); t.put(0, 0, 0, 1); t.run(3); t.hold(0, {"stick": D}); t.run(8); t.hold(0, {"stick": D, "attack": true}); t.run(1); t.same(t.f().move.get("id"), "d_tilt", "held down for long")
	t.start(["skip"]); t.put(0, -60, 0, 1); t.run(3); t.hold(0, {"stick": R}); t.run(6); t.hold(0, {"stick": R, "attack": true}); t.run(1); t.same(t.f().move.get("id"), "dash_attack", "dashing for longer")
