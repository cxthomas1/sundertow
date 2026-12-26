extends RefCounted
## Hits: freeze, hitstun, launch, KO in the running match, staling, heavies, Go Big, grab and throws, techs.

const R := Vector2(1, 0); const L := Vector2(-1, 0); const U := Vector2(0, 1); const D := Vector2(0, -1)

func pair(t: TestRig, gap := 11.0, o := {}, ids := ["skip", "test_c"]) -> void:
	Dummy.data(); t.start(ids, o); t.put(0, 0, 0, 1); t.put(1, gap, 0, -1)

func test_every_skip_move_reaches_its_active_frames(t: TestRig) -> String:
	var ground := {"jab1": {"attack": true}, "f_tilt": {"attack": true, "stick": Vector2(0.5, 0)}, "u_tilt": {"attack": true, "stick": Vector2(0, 0.5)}, "d_tilt": {"attack": true, "stick": Vector2(0, -0.5)}, "f_heavy": {"cstick": R}, "u_heavy": {"cstick": U}, "d_heavy": {"cstick": D},
		"grab": {"grab": true}, "n_special": {"special": true}, "s_special": {"special": true, "stick": R}, "u_special": {"special": true, "stick": U}, "d_special": {"special": true, "stick": D}}
	var air := {"n_air": {"attack": true}, "f_air": {"cstick": R}, "b_air": {"cstick": L}, "u_air": {"cstick": U}, "d_air": {"cstick": D}}
	var seen := {}
	t.start(["skip"]); var all: Dictionary = t.f().data.moves
	for boot: bool in [true, false]:
		for set: Dictionary in [ground, air]:
			for k: String in set:
				t.start(["skip"]); t.put(0, 0, 0.0 if set == ground else 60.0, 1)
				if not boot: t.tap(0, {"special": true}, 1); t.run(60); t.put(0, 0, 0.0 if set == ground else 60.0, 1)
				t.tap(0, set[k], 1); _track(t, seen, 70)
	t.start(["skip"]); t.put(0, -60, 0, 1); t.hold(0, {"stick": R}); t.run(13); t.hold(0, {"stick": R, "attack": true}); t.run(1); _track(t, seen, 40)
	t.start(["skip"]); t.put(0, -60, 0, 1); t.hold(0, {"stick": R}); t.run(13); t.hold(0, {"grab": true}); t.run(1); _track(t, seen, 40)
	t.start(["skip"]); t.put(0, 0, 0, 1)
	for k in 3: t.tap(0, {"attack": true}, 1); _track(t, seen, 7)
	_track(t, seen, 10)
	for d: Vector2 in [R, L, U, D, Vector2.ZERO]:
		pair(t, 9.0); t.tap(0, {"grab": true}, 1); t.run(12); t.tap(0, {"stick": d} if d != Vector2.ZERO else {"attack": true}, 1); _track(t, seen, 30)
	pair(t); t.f().set_state("down"); t.run(25); t.tap(0, {"attack": true}); _track(t, seen, 30)
	t.start(["skip"]); t.put(0, -86, -10, 1); t.f().vel.y = -1.0; t.run(14); t.tap(0, {"attack": true}); _track(t, seen, 40)
	pair(t); t.f().meter = 100.0; t.tap(0, {"attack": true, "special": true}); _track(t, seen, 60)
	var miss := []
	for id: String in all:
		var m: Dictionary = all[id]; var need := 0
		for q: int in [m.first_hit, m.grab.frames[0] if m.has("grab") else 0, m.pummel.frame if m.has("pummel") else 0, m["throw"].release if m.has("throw") else 0, m.spawn.frame if m.has("spawn") else 0, int(m.recall.frame) if m.has("recall") else 0]: need = maxi(need, q)
		if seen.get(id, 0) < maxi(1, need): miss.append("%s reached %d of %d" % [id, seen.get(id, 0), need])
	t.check(miss.is_empty(), "not reached: " + ", ".join(miss)); return "%d moves" % all.size()
func _track(t: TestRig, seen: Dictionary, n: int) -> void:
	for k in n:
		if not t.f().move.is_empty(): seen[t.f().move.id] = maxi(seen.get(t.f().move.id, 0), t.f().move_frame)
		t.run(1)

func test_freeze_and_hitstun_frames(t: TestRig) -> void:
	pair(t); t.f(1).percent = 40.0; t.tap(0, {"attack": true, "stick": Vector2(0.5, 0)}, 1)
	t.run_until(func() -> bool: return t.f(1).hitlag > 0, 20); var h := t.last("hit"); var x := t.f(1).pos.x; var mf := t.f().move_frame
	t.same(mf, 6, "hits on its first active frame"); t.same(h.hitlag, CombatMath.hitlag(h.damage), "hitlag"); t.near(h.damage, t.dmg("f_tilt"), 0.001, "fresh damage")
	t.run(h.hitlag - 1); t.same([t.f(1).pos.x, t.f().move_frame], [x, mf], "both stand still in the freeze"); t.run(1); t.check(t.f(1).pos.x > x, "then the victim flies"); t.same(t.f().move_frame, mf + 1, "and the move goes on")
	var n := 1 + t.run_until(func() -> bool: return t.f(1).state != "hurt", 80); t.same(n, CombatMath.hitstun(h.kb) + 1, "hitstun of %.1f knockback" % h.kb)

func test_ko_in_the_match(t: TestRig) -> String:     # the running match gives what the prediction says
	var want := SimPredict.ko_percent(SimStage.load_id("test_flat"), Dummy.data(), SimRules.get_rules(), Dummy.hit("f_heavy"), 0.0); var got := -1
	for p in range(want - 8, want + 16, 2):
		pair(t, 11.0, {}, ["test_c", "test_c"]); t.put(0, -11, 0, 1); t.put(1, 0, 0, -1); t.f(1).percent = p; t.f().stale = []
		t.tap(0, {"cstick": R}); t.run(130)
		if not t.events("ko").is_empty() and t.last("ko").side == "right": got = p; break
	t.near(got, want, 6.0, "f heavy KO percent"); return "%d (predicted %d)" % [got, want]

func test_final_hit(t: TestRig) -> void:
	pair(t, 11.0, {"stocks": 1}); t.f(1).percent = 180.0; t.tap(0, {"cstick": R}); t.run(25); t.same(t.events("final_hit").size(), 1, "zoom on a sure KO"); t.check(t.f(1).hitlag_total > t.last("hit").hitlag, "longer freeze"); t.run(240)
	t.same([t.sim.phase, t.sim.winner], ["done", 0], "match is over"); t.same(t.events("match_end").size(), 1, "one end event")
	pair(t, 11.0, {"stocks": 1}); t.f(1).percent = 20.0; t.tap(0, {"cstick": R}); t.run(25); t.same(t.events("final_hit").size(), 0, "no zoom on a weak hit")
	pair(t, 11.0, {"stocks": 2}); t.f(1).percent = 180.0; t.tap(0, {"cstick": R}); t.run(25); t.same(t.events("final_hit").size(), 0, "no zoom with stocks left")

## A player who follows the victim and presses again as soon as the next up tilt can reach it. Question from docs/contracts/REQUESTS.md.
func test_u_tilt_does_not_loop(t: TestRig) -> String:
	var best := 0; var at: int = 0
	for p in range(0, 100, 5):
		pair(t, 5.0); t.f(1).percent = p; var n := 0
		for k in 500:
			var a := t.f(); var v := t.f(1); var ready: bool = (a.state != "attack" or a.move_frame >= a.move.cancel_frame - 1) and a.hitlag == 0; var dx := v.pos.x + v.kb_vel.x * 5.0 - a.pos.x; var y := v.pos.y + (v.kb_vel.y + v.vel.y) * 6.0
			t.hold(0, {"attack": true, "stick": Vector2(0, 0.5)} if ready and absf(dx) < 9.0 and y < 22.0 and k % 2 == 0 else {"stick": Vector2(clampf(dx * 0.15, -0.6, 0.6), 0)}); t.run(1)
			if n > 0 and v.state != "hurt": break
			n = t.events("hit").size()
		if n > best: best = n; at = p
	t.check(best <= 4, "%d up tilts in a row without a gap, from %d%%" % [best, at]); return "at most %d in a row, from %d%%" % [best, at]

func test_heavy_charge_and_go_big(t: TestRig) -> void:
	pair(t, 11.0); t.hold(0, {"attack": true, "stick": R}); t.run(1); t.hold(0, {"attack": true}); t.run(30); t.check(t.f().charge > 0.3 and t.f().holding, "holding charges"); t.same(t.f().move_frame, 5, "waits on the charge frame"); t.hold(0, {}); t.run(15)
	var d: float = t.last("hit").damage; t.check(d > 15.5 and d < 22.0, "half a charge hits harder: %.1f" % d); t.near(t.f().big, 1.0, 0.001, "nothing grows")
	pair(t, 28.0); t.hold(0, {"cstick": R}); t.run(70); t.same(t.events("big").size(), 1, "full charge swells"); t.near(t.f().big, 2.5, 0.001, "2.5 times"); t.hold(0, {}); t.run(14); var h := t.last("hit")
	t.check(not h.is_empty() and h.big, "reaches 28 u"); t.near(h.get("damage", 0.0), t.dmg("f_heavy") * float(t.f().data.moves.f_heavy.charge.mult), 0.01, "damage of a full charge"); t.run(60); t.near(t.f().big, 1.0, 0.001, "small again")
	pair(t, 28.0); t.tap(0, {"cstick": R}); t.run(20); t.check(t.events("hit").is_empty(), "the normal heavy does not reach that far")

func test_go_big_is_a_target(t: TestRig) -> void:
	var kb := []
	for big: bool in [false, true]:
		pair(t, -40.0, {}, ["skip", "skip"]); t.f().percent = 50.0; t.hold(0, {"cstick": R}); t.run(74 if big else 20)
		var p := SimMoves.big_part(t.f(), t.sim.rules); t.same(p.is_empty(), not big, "big part is there")
		t.put(1, t.f().pos.x + (p[0].x if big else 0.0) - 12.0, 0, 1); t.tap(1, {"attack": true, "stick": Vector2(0.5, 0)}); t.run(8); var h := t.last("hit"); t.check(not h.is_empty() and h.attacker == 1, "hit"); kb.append(h.get("kb", 0.0)); t.same(h.get("part"), big, "on the big part")
	t.near(kb[1] / kb[0], 1.3, 0.001, "flies 1.3 times as far")

func test_go_big_clash(t: TestRig) -> void:
	pair(t, 40.0, {}, ["skip", "skip"]); t.hold(0, {"cstick": R}); t.hold(1, {"cstick": L}); t.run(72); t.hold(0, {}); t.hold(1, {}); t.run(16)
	t.same(t.events("clash").size(), 1, "two swollen boots meet"); t.check(t.events("hit").is_empty(), "nobody is hit"); t.same([t.f().state, t.f(1).state], ["clash", "clash"], "both bounce back"); t.run(60); t.same(t.f().state, "idle", "and recover")

func test_clank(t: TestRig) -> void:
	pair(t, 26.0, {}, ["skip", "skip"]); t.hold(0, {"attack": true, "stick": Vector2(0.5, 0)}); t.hold(1, {"attack": true, "stick": Vector2(-0.5, 0)}); t.run(1); t.hold(0, {}); t.hold(1, {}); t.run(8)
	t.same(t.events("clash").size(), 1, "equal tilts stop each other"); t.check(t.events("hit").is_empty(), "no hit")

func test_trade(t: TestRig) -> void:                  # aerials do not clank: both are hit in the same frame
	pair(t, 12.0, {}, ["skip", "skip"]); t.put(0, 0, 40, 1); t.put(1, 14, 40, -1); t.hold(0, {"cstick": R}); t.hold(1, {"cstick": L}); t.run(12); var h := t.events("hit"); t.same(h.size(), 2, "both hit")
	if h.size() == 2: t.same(h[0].frame, h[1].frame, "in the same frame")

func test_grab_pummel_throws(t: TestRig) -> void:
	for c: Array in [["f_throw", R, 1], ["b_throw", L, -1], ["u_throw", U, 0], ["d_throw", D, 1]]:
		pair(t, 9.0); t.tap(0, {"grab": true}); t.run(8); t.same([t.f().state, t.f(1).state, t.f().grab_target, t.f(1).grabbed_by], ["grab_hold", "held", 1, 0], "caught"); t.run(4)
		t.tap(0, {"attack": true}); t.run(18); t.near(t.f(1).percent, 1.2, 0.001, "pummel"); t.tap(0, {"stick": c[1]}); t.same(t.f().move.get("id"), c[0], "throw starts"); t.same(t.f(1).state, "thrown", "victim follows"); t.run(26)
		t.same(t.events("throw").size(), 1, c[0] + " releases"); t.check(t.f(1).percent > 5.0, "throw damage"); t.same([t.f().grab_target, t.f(1).grabbed_by], [-1, -1], "let go")
		if c[2] != 0: t.same(signf(t.f(1).kb_vel.x), float(c[2]), c[0] + " direction")
		t.check(t.f(1).grab_immune > 0, "cannot be grabbed again at once")

func test_grab_beats_shield_and_runs_out(t: TestRig) -> void:
	pair(t, 9.0); t.hold(1, {"shield": true}); t.run(10); t.tap(0, {"grab": true}); t.run(8); t.same(t.f(1).state, "held", "grab beats shield"); t.hold(1, {}); var n := t.run_until(func() -> bool: return t.f().state != "grab_hold", 200); t.near(n, t.rule().grab_hold_base, 3, "hold time at 0%"); t.same(t.f(1).state, "grab_release", "slips out")
	pair(t, 9.0); t.tap(0, {"grab": true}); t.run(8); var m := 0
	while t.f().state == "grab_hold" and m < 200: t.hold(1, {"attack": m % 2 == 0, "stick": R if m % 4 < 2 else L}); t.run(1); m += 1
	t.check(m < 30, "mashing gets out sooner: %d" % m)

func test_tech_and_floor_options(t: TestRig) -> void:
	for y: float in [0.0, 27.0, 54.0]:                 # floor, side and top platform: tech, lie, get up
		var x := 0.0 if y != 27.0 else -41.0
		for c: String in ["tech", "tech_roll", "down"]:
			t.start(["skip"], {"stage": "test_trio"}); _tumble(t, x, y + 12.0); var n := t.run_until(func() -> bool: return t.f().pos.y < y + 5.0, 60); t.check(n >= 0, "falls")
			if c != "down": t.hold(0, {"shield": true, "stick": R if c == "tech_roll" else Vector2.ZERO})
			t.run_until(func() -> bool: return t.f().grounded, 30); t.same(t.f().state, c, "at height %.0f" % y); t.near(t.f().pos.y, y, 0.01, "lies on it"); t.hold(0, {})
			if c == "down": t.run(24); t.tap(0, {"stick": U}); t.same(t.f().state, "getup", "gets up"); t.run(32)
			else: t.check(t.f().invuln > 0, "protected"); t.run(42)
			t.same(t.f().state, "idle", "free again after " + c)
	t.start(["skip"]); _tumble(t, 0, 12); t.run(40); t.same(t.f().state, "down", "missed tech"); t.tap(0, {"stick": R}); t.same(t.f().state, "getup_roll", "rolls away"); t.run(40); t.check(t.f().pos.x > 25.0, "far: %.1f" % t.f().pos.x)
	t.start(["skip"]); _tumble(t, 0, 12); t.run(40); t.tap(0, {"attack": true}); t.same(t.f().move.get("id"), "getup_attack", "get-up attack")
	t.start(["skip"]); _tumble(t, 0, 12); t.run(250); t.same(t.f().state, "idle", "forced to stand after three seconds")
	t.start(["skip"]); _tumble(t, 0, 30); t.f().launch_kb = 150.0; t.f().kb_vel = Vector2(1, -4); t.hold(0, {}); t.run_until(func() -> bool: return not t.events("bounce").is_empty(), 20); t.check(not t.events("bounce").is_empty(), "a hard hit bounces off the floor")
func test_tech_lockout(t: TestRig) -> void:
	t.start(["skip"]); _tumble(t, 0, 60); t.tap(0, {"shield": true}); t.run_until(func() -> bool: return t.f().pos.y < 5.0, 90); t.tap(0, {"shield": true}); t.run(10); t.same(t.f().state, "down" if t.events("land")[0].frame < t.rule().tech_lockout + 2 else "tech", "a wrong press closes the window for a while (landed on frame %d)" % t.events("land")[0].frame)
static func _tumble(t: TestRig, x: float, y: float) -> void:
	t.put(0, x, y); var f := t.f(); f.set_state("hurt"); f.tumble = true; f.hitstun = 200; f.launch_kb = 90.0; f.kb_vel = Vector2.ZERO

func test_di_bends_the_launch(t: TestRig) -> void:
	var a := []
	for s: Vector2 in [Vector2.ZERO, U, D]:
		pair(t); t.f(1).percent = 80.0; t.tap(0, {"cstick": R}); t.hold(1, {"stick": s}); t.run_until(func() -> bool: return not t.events("launch").is_empty(), 60); a.append(t.last("launch").get("angle", 0.0))
	var base: float = t.rule().auto_angle.angle; var most: float = t.rule().di_max_deg * cos(deg_to_rad(base)); t.near(a[0], base, 0.01, "no DI"); t.near(a[1] - a[0], most, 0.01, "up"); t.near(a[0] - a[2], most, 0.01, "down")

func test_staling_in_the_match(t: TestRig) -> void:
	pair(t); var d := []
	for k in 3: t.put(0, 0, 0, 1); t.put(1, 11, 0, -1); t.f(1).percent = 0.0; t.tap(0, {"attack": true, "stick": Vector2(0.5, 0)}); t.run(60); d.append(t.last("hit").damage)
	var x := t.dmg("f_tilt"); var q: Array = t.rule().stale; t.near(d[0], x, 0.001, "fresh"); t.near(d[1], x * (1.0 - q[0]), 0.001, "second"); t.near(d[2], x * (1.0 - q[0] - q[1]), 0.001, "third")

func test_meteor(t: TestRig) -> void:
	pair(t, 0.0); t.put(1, 0, 0); t.put(0, 0, 25, 1); t.tap(0, {"cstick": D}); t.run_until(func() -> bool: return not t.events("hit").is_empty(), 20); t.run(20); t.check(t.f(1).pos.y > 0.5, "a grounded target bounces up")
	pair(t); t.put(1, 120, 0); t.put(0, 119, 14, 1); t.f(1).percent = 60.0; t.tap(0, {"cstick": D}); t.run(11); t.f(1).pos = Vector2(120, t.f().pos.y - 12.0); t.f(1).vel = Vector2.ZERO; t.run(1); t.check(not t.events("hit").is_empty(), "hits"); t.run(30); t.check(t.f(1).pos.y < -40.0, "off stage it goes down: %.0f" % t.f(1).pos.y)

## Every big box is bigger than the normal one and reaches at least as far, also the ones that say where they sit.
func test_go_big_boxes_grow(t: TestRig) -> void:
	for id in ["f_heavy", "u_heavy", "d_heavy"]:
		var m: Dictionary = FighterData.get_for("skip").moves[id]
		for h: Dictionary in m.hitboxes:
			var a := SimMoves.box_at(h, 1.0, m.big.reach); var b := SimMoves.box_at(h, m.big.reach, m.big.reach); var far := [0.0, 0.0]
			for k in 2: var c: Array = [a, b][k]; far[k] = maxf((c[0] as Vector2).length(), (c[1] as Vector2).length()) + c[2]
			t.check(b[2] > a[2], "%s %s: radius %.1f to %.1f" % [id, h.frames, a[2], b[2]]); t.check(far[1] > far[0] * 1.1, "%s %s: reach %.1f to %.1f" % [id, h.frames, far[0], far[1]])
