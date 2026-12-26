extends RefCounted
## The training mode of the simulation: dummies, damage that stays or comes back, unlimited cores, frame data.
const TILT := {"attack": true, "stick": Vector2(0.5, 0)}

func room(t: TestRig, foe := {}, x := 11.0) -> void:
	var b := {"id": "skip", "palette": 1}; b.merge(foe); t.start(["skip", "skip"], {"practice": {}, "stocks": 0, "fighters": [{"id": "skip"}, b]}); t.put(0, 0, 0, 1); t.put(1, x, 0, -1)

func test_off_in_a_normal_match(t: TestRig) -> void: t.start(["skip", "skip"]); t.check(t.sim.practice == null, "no training object"); t.put(0, 0, 0, 1); t.put(1, 11, 0, -1); t.tap(0, TILT); t.run(60); t.same(t.events("advantage").size(), 0, "no event advantage")

func test_dummies(t: TestRig) -> void:
	room(t, {"dummy": "stand"}, 40.0); t.hold(1, {"attack": true, "stick": Vector2.LEFT}); t.run(80); t.same([t.f(1).state, t.f(1).pos.x], ["idle", 40.0], "stands, whatever its controller says")
	room(t, {"dummy": "shield"}); t.run(400); t.same([t.f(1).state, t.events("shield_break").size()], ["shield", 0], "the shield does not run out"); t.tap(0, TILT); t.run(30); t.same([t.events("block").size(), t.events("hit").size()], [1, 0], "blocks")
	room(t, {"dummy": "jump"}, 40.0); var top := 0.0
	for k in 100: t.run(1); top = maxf(top, t.f(1).pos.y)
	t.check(top > 25.0, "jumps: %.0f u" % top)
	room(t, {"dummy": "attack"}); t.run(90); t.check(t.events("hit").any(func(e: Dictionary) -> bool: return e.attacker == 1), "attacks who stands in front of it"); t.put(0, 22, 0, -1); t.put(1, 11, 0, -1); t.run(120); t.same(t.f(1).facing, 1, "turns round")
	room(t, {"dummy": "stand"}); t.sim.practice.set_dummy(1, ""); t.hold(1, {"stick": Vector2.RIGHT}); t.run(20); t.check(t.f(1).pos.x > 15.0, "given back to its controller")

func test_damage_comes_back_or_stays(t: TestRig) -> void:
	room(t, {"dummy": "stand", "percent": 40.0}); t.put(0, -60, 0, 1); t.put(1, -49, 0, -1); t.tap(0, TILT); t.run(60); t.near(t.f(1).percent, 40.0 + t.dmg("f_tilt"), 0.01, "free: adds up")
	room(t, {"dummy": "stand", "percent": 40.0, "percent_mode": "back"}); t.tap(0, TILT); t.run(20); t.check(t.f(1).percent > 45.0, "is hurt first"); t.run(250); t.near(t.f(1).percent, 40.0, 0.01, "comes back")
	room(t, {"dummy": "stand"}); t.sim.practice.set_percent(1, 60.0, "held"); var kb := []
	for k in 3: t.put(0, 0, 0, 1); t.put(1, 11, 0, -1); t.f().stale.clear(); t.tap(0, TILT); t.run(90); kb.append(t.last("hit").kb); t.near(t.f(1).percent, 60.0, 0.01, "stays")
	t.same([kb[1], kb[2]], [kb[0], kb[0]], "every hit has the same power")

func test_unlimited_and_reset(t: TestRig) -> void:
	room(t, {"dummy": "stand", "percent": 30.0})
	for k in 5: t.toss(1, Vector2(0, -150)); t.run(100)
	t.same([t.sim.phase, t.events("ko").size()], ["fight", 5], "nobody runs out"); t.sim.practice.fill_meter = true; t.run(1); t.near(t.f().meter, t.rule().meter_max, 0.001, "full gauge")
	t.tap(0, {"special": true}); t.run(30); t.sim.practice.fill_meter = false; t.sim.practice.reset(); t.run(1); t.same([t.f(1).percent, t.sim.articles.size(), t.f().state, t.f().vars.boot], [30.0, 0, "idle", true], "all back to the start"); t.check(t.f().pos.distance_to(t.sim.stage.spawns[0]) < 1.0, "at the starting place")

func test_frame_data(t: TestRig) -> void:
	room(t, {"dummy": "stand"}, 40.0); t.same(t.sim.practice.frame_data(0), {}, "nothing runs"); t.tap(0, TILT); var m: Dictionary = t.f().data.moves.f_tilt; var seen := {}
	while t.f().state == "attack": var d := t.sim.practice.frame_data(0); seen[d.phase] = seen.get(d.phase, 0) + 1; t.same([d.id, d.total, d.first_hit, d.last_hit], ["f_tilt", m.total, m.first_hit, m.last_hit], "what runs"); t.run(1)
	t.same([seen.startup, seen.active], [m.first_hit - 1, m.last_hit - m.first_hit + 1], "startup and active frames")
	for id: String in t.f().data.moves: t.same(SimPractice.move_data(t.f().data.moves[id]).id, id, "readable for a move list")

## Plus = the attacker is free first. Checked against counting by hand.
func test_advantage(t: TestRig) -> String:
	var out := []
	for q: Array in [["f_tilt", "stand", 0.0], ["f_tilt", "shield", 0.0], ["d_tilt", "stand", 30.0], ["f_heavy", "shield", 0.0]]:
		room(t, {"dummy": q[1], "percent": q[2]}); t.run(10); SimMoves.start(t.sim, t.f(), q[0]); var a := -1; var v := -1; var hit := false
		for k in 160:
			t.run(1); hit = hit or not t.events("hit").is_empty() or not t.events("block").is_empty()
			if hit and a < 0 and SimPractice.is_free(t.f()): a = k
			if hit and v < 0 and SimPractice.is_free(t.f(1)): v = k
		t.same(t.events("advantage").size(), 1, q[0] + ": one answer"); if t.events("advantage").is_empty(): continue
		var e := t.last("advantage"); t.same([e.frames, e.on, t.sim.practice.last.advantage], [v - a, "block" if q[1] == "shield" else "hit", v - a], "%s on %s" % [q[0], q[1]]); out.append("%s %s %+d" % [q[0], e.on, e.frames])
	return ", ".join(out)
