extends RefCounted
## Humph: the tank, the two ends of everything that burns fuel, specials, ultimate, and what happens when something is cut off in the middle.

const R := Vector2(1, 0); const L := Vector2(-1, 0); const U := Vector2(0, 1); const D := Vector2(0, -1)
func pair(t: TestRig, gap := 11.0, other := "test_c", o := {}) -> void: Dummy.data(); t.start(["humph", other], o); t.put(0, 0, 0, 1); t.put(1, gap, 0, -1)
func tank(t: TestRig, v := -1.0, i := 0) -> float:
	if v >= 0.0: t.f(i).vars.tank = v
	return t.f(i).vars.tank
func things(t: TestRig, kind: String) -> Array: return t.sim.articles.filter(func(a: SimArticle) -> bool: return a.kind == kind)
func cues(t: TestRig, name: String) -> Array: return t.events("fx").filter(func(e: Dictionary) -> bool: return e.name == name)
func fly(t: TestRig, dir: Vector2, n: int, i := 0) -> void: t.hold(i, {"special": true, "stick": U}); t.run(1); t.hold(i, {"special": true, "stick": dir}); t.run(n - 1)
func flight(t: TestRig) -> Dictionary: return t.f().data.moves.u_special.flight
func hurl(t: TestRig, i: int, by: int, kb: float) -> void:      # a hit of this power
	var h := SimHits.make_hit(FighterData.get_for("skip").moves.f_tilt.hitboxes[0], "x"); h.set_kb = kb; h.dir = 1.0; h.at = t.f(i).center(); SimHits.strike(t.sim, t.f(by), t.f(i), h)
func data_ok() -> FighterData: return FighterData.get_for("humph")

func test_data_is_complete(t: TestRig) -> void:
	var d := data_ok()
	for s in "jab1 jab2 jab3 dash_attack f_tilt u_tilt d_tilt f_heavy u_heavy d_heavy n_air f_air b_air u_air d_air grab dash_grab pummel f_throw b_throw u_throw d_throw getup_attack ledge_attack n_special s_special u_special d_special ultimate".split(" "): t.check(d.moves.has(s), "no " + s)
	for s in ["f_heavy", "u_heavy", "d_heavy"]: t.same([d.moves[s].charge.max, d.moves[s].charge.mult, d.moves[s].big.part], [48, 1.35, "dish_h"], s + ": charge")
	for k: String in FighterData.get_for("skip").raw: t.check(d.raw.has(k), "fighter.json has no " + k)
	var g: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/fighters/humph/guide.json"))
	for r: Dictionary in g.rows: t.check(str(r.get("text", "")).length() <= 36, "too long for the moves page: " + str(r.get("text"))); t.check(d.moves.has(r.get("move", r.slot)), "guide: no move " + r.slot)

## Marks of docs/contracts/TUNING.md: forward heavy about 90 from the middle, nobody out under 40 at the edge, also with a full charge and against the light Skip.
func test_ko_marks(t: TestRig) -> String:
	var d := data_ok(); var r := SimRules.get_rules(); var st := SimStage.load_id("open_palm"); var low := [999, ""]; var h: Dictionary = d.moves.f_heavy.hitboxes[0]; var mid := SimPredict.ko_percent(st, d, r, h, 0.0); t.near(mid, 90, 8, "forward heavy from the middle")
	for id: String in d.moves:
		var m: Dictionary = d.moves[id]; var list: Array = m.hitboxes.duplicate()
		if m.has("throw"): list.append(m["throw"])
		if m.has("spawn") and m.spawn.set_kb <= 0.0: list.append(m.spawn)
		for x: Dictionary in list:
			var q := x.duplicate(); if m.has("charge"): q.damage *= m.charge.mult
			for v: String in ["humph", "skip"]:
				var p := SimPredict.ko_percent(st, FighterData.get_for(v), r, q, 75.0); if p < low[0]: low = [p, id]
	t.check(low[0] >= 40, "%s puts out at %d%% from the edge" % [low[1], low[0]]); return "forward heavy %d%%, earliest at the edge %d%% (%s, full charge)" % [mid, low[0], low[1]]

## Reach has a price: the arm behind the barrel can be hit from further away than the body.
func test_arm_can_be_hit(t: TestRig) -> String:
	var far := {}
	for busy: bool in [false, true]:
		for gap in range(14, 46):
			t.start(["humph", "skip"]); t.put(0, 0, 0, 1); t.put(1, gap, 0, -1)
			if busy: SimMoves.start(t.sim, t.f(), "f_tilt"); t.run(9)
			SimMoves.start(t.sim, t.f(1), "f_tilt"); t.run(12); if t.events("hit").any(func(e: Dictionary) -> bool: return e.victim == 0): far[busy] = gap
	t.check(far[true] >= far[false] + 2, "gaps: %s" % [far]); return "standing %d u, arm out %d u" % [far[false], far[true]]

# ---------- the tank
func test_prices(t: TestRig) -> void:
	pair(t, 70.0); t.same(tank(t), 100.0, "full at the start"); t.tap(0, {"special": true}); t.run(30); t.near(tank(t), 88, 0.01, "shot 12")
	pair(t, 70.0); t.hold(0, {"special": true}); t.run(34); t.hold(0, {}); t.run(12); t.near(tank(t), 70, 0.01, "flare 30")
	pair(t, 70.0); t.put(0, 0, 60, 1); t.tap(0, {"cstick": L}); t.run(14); t.near(tank(t), 92, 0.01, "Backfire 8")
	pair(t, 70.0); t.put(0, 0, 60, 1); t.tap(0, {"cstick": D}); t.run(16); t.near(tank(t), 92, 0.01, "Downwash 8")
	pair(t, 70.0); fly(t, U, 13); t.near(tank(t), 100 - 8 - 1.6 * 10, 0.01, "jet 8 and 1.6 a frame")
	pair(t, 70.0); t.tap(0, {"special": true, "stick": R}); t.run(50); t.tap(0, {"cstick": R}); t.run(60); t.near(tank(t), 100, 0.01, "the hatch and the dish are free")

func test_rest_fills_to_forty(t: TestRig) -> void:
	pair(t, 70.0); tank(t, 10); t.run(30); t.near(tank(t), 10, 0.01, "not in the first 30 frames"); t.run(10); t.near(tank(t), 13, 0.31, "then 0.3 a frame"); t.run(200); t.near(tank(t), 40, 0.001, "up to 40")
	tank(t, 60); t.run(100); t.near(tank(t), 60, 0.001, "above 40 it neither falls nor rises"); tank(t, 10); t.put(0, 0, 60, 1); t.run(30); t.near(tank(t), 10, 0.001, "not in the air")
	pair(t, 70.0); tank(t, 10); t.run(28); hurl(t, 0, 1, 20.0); t.run(28); t.near(tank(t), 10, 0.001, "a hit starts the wait again")

func test_tumble_leaks(t: TestRig) -> void:
	pair(t); hurl(t, 0, 1, 60.0); t.near(tank(t), 100, 0.001, "a light hit leaks nothing"); pair(t); hurl(t, 0, 1, 100.0); t.near(tank(t), 85, 0.001, "a tumble 15"); t.run(1)
	pair(t); tank(t, 27); hurl(t, 0, 1, 100.0); t.near(tank(t), 20, 0.001, "never below 20"); pair(t); tank(t, 6); hurl(t, 0, 1, 100.0); t.near(tank(t), 6, 0.001, "and never up")

func test_dry_versions(t: TestRig) -> void:
	for q: Array in [["n_special", 12, {"special": true}, 0.0], ["u_special", 14, {"special": true, "stick": U}, 0.0], ["b_air", 8, {"cstick": L}, 60.0], ["d_air", 8, {"cstick": D}, 60.0]]:
		pair(t, 70.0); t.put(0, 0, q[3], 1); tank(t, q[1] - 0.1); var before: int = t.f().vars.hash(); t.same(t.f().kit.can_start(t.sim, t.f(), q[0]), q[0] + "_dry", q[0]); t.same(t.f().vars.hash(), before, "asking changes nothing")
		t.tap(0, q[2]); t.same(t.f().move.get("id"), q[0] + "_dry", "too little fuel"); t.same(cues(t, "humph_dry").size(), 1, "and it says so"); t.run(20); t.near(tank(t), q[1] - 0.1, 0.001, "costs nothing"); t.check(t.sim.articles.is_empty(), "nothing comes out")
		pair(t, 70.0); t.put(0, 0, q[3], 1); tank(t, q[1]); t.same(t.f().kit.can_start(t.sim, t.f(), q[0]), q[0], "exactly enough is enough: " + q[0])
	pair(t, 70.0); tank(t, 30); t.tap(0, {"special": true}); t.run(40); t.same(cues(t, "humph_low").size(), 0, "18 left: no warning"); t.tap(0, {"special": true}); t.run(40); t.same(cues(t, "humph_low").size(), 1, "one warning when the jet is gone")

# ---------- blaster
func test_shot_pushes_back(t: TestRig) -> String:
	pair(t, 60.0); t.tap(0, {"special": true}); t.run(60); var h := t.events("hit"); t.same(h.size(), 1, "one hit"); t.near(h[0].damage, t.dmg("n_special"), 0.01, "damage"); t.same(h[0].id, "n_special", "name"); t.check(h[0].article >= 0, "by the shot"); t.check(t.sim.articles.is_empty(), "gone")
	t.check(t.f().pos.x < -3.0 and t.f().pos.x > -5.0, "he slides back: %.1f" % t.f().pos.x); var slid := t.f().pos.x
	pair(t, 230.0); t.toss(1, Vector2(0, 150)); t.tap(0, {"special": true}); var far := 0.0
	for k in 40: t.run(1); far = maxf(far, things(t, "ray_shot")[0].pos.x if not things(t, "ray_shot").is_empty() else 0.0)
	t.check(far > 60.0 and far < 85.0, "it ends half a floor ahead: %.0f" % far); t.same(t.last("despawn").reason, "old", "by itself"); return "slides %.1f u, reaches %.0f u" % [slid, far]

func test_shot_lanes(t: TestRig) -> void:
	for q: Array in [[0.0, U, 1], [0.0, D, 0], [60.0, D, -1], [60.0, U, 1]]:
		pair(t, 230.0); t.toss(1, Vector2(-200, 100)); t.put(0, 0, q[0], 1); t.tap(0, {"special": true}); t.hold(0, {"stick": q[1]}); t.run(9); t.same(t.f().vars.lane, q[2], "aim shows, stick %s, height %.0f" % [q[1], q[0]]); var v0 := t.f().vel.y; t.run(2); var a: SimArticle = things(t, "ray_shot")[0]
		t.same(int(signf(a.vel.y)), q[2], "and there it goes"); t.near(a.vel.length(), 3.3, 0.02, "always as fast"); t.near(tank(t), 88, 0.01, "same price")
		if q[2] == -1: t.check(t.f().vel.y > v0 + 0.5, "the shot down lifts him")
	pair(t, 230.0); t.toss(1, Vector2(-200, 100)); t.put(0, 0, 150, 1)
	for k in 4: t.tap(0, {"special": true}); t.run(34); t.f().pos.y = 150.0
	t.same(t.events("fx").filter(func(e: Dictionary) -> bool: return e.name == "humph_shot").size(), 3, "three in one airtime")

func test_shot_is_stopped(t: TestRig) -> void:
	pair(t, 40.0); t.hold(1, {"shield": true}); t.run(20); t.tap(0, {"special": true}); t.run(30); t.same([t.events("block").size(), t.events("hit").size()], [1, 0], "by a shield"); t.check(t.sim.articles.is_empty(), "and is gone")
	var good := 0; for late in range(8, 26):                         # the shield goes up in each of these frames once
		pair(t, 40.0); t.tap(0, {"special": true}); t.run(late); t.hold(1, {"shield": true})
		for k in 26 - late: t.run(1); if not t.events("parry").is_empty(): good += 1; t.check(t.sim.articles.is_empty(), "gone too"); t.check(t.f().hitlag == 0, "he is not frozen for it"); break
	t.near(good, t.sim.rules.parry_window + 2, 1, "by a parry: the frames of the rule, and those in which it is already inside the shield but not yet at the body")
	pair(t, 230.0); t.toss(1, Vector2(-200, 100)); t.put(0, 0, 30, 1); t.tap(0, {"special": true}); t.hold(0, {"stick": D}); t.run(30); t.same(t.last("despawn").reason, "floor", "by the floor"); t.near(t.last("despawn").at.y, 0.0, 0.01, "at its height")
	pair(t, 0.0); t.toss(0, Vector2(-110, -14)); t.f().facing = 1; t.tap(0, {"special": true}); t.f().pos.y = -14.0; t.run(26); t.same(t.last("despawn").get("reason"), "wall", "by the side of the stage")

func test_flare(t: TestRig) -> void:
	pair(t, 60.0); t.hold(0, {"special": true}); t.run(20); t.check(t.f().vars.hold > 0.2 and t.f().vars.hold < 1.0, "it loads: %.2f" % t.f().vars.hold); t.hold(0, {}); t.run(12); t.same(things(t, "flare").size(), 0, "let go too early: a normal shot"); t.same(cues(t, "humph_shot").size(), 1, "a normal shot")
	pair(t, 60.0); t.hold(0, {"special": true}); t.run(32); t.near(t.f().vars.hold, 1.0, 0.001, "ready"); t.same(cues(t, "humph_flare_ready").size(), 1, "and it says so"); t.same(things(t, "flare").size(), 0, "he waits"); t.hold(0, {}); t.run(8); t.same(things(t, "flare").size(), 1, "out"); var a: SimArticle = things(t, "flare")[0]; t.check(a.shot and a.hurt, "a free shot that can be hit"); t.near(t.f().vars.hold, 0.0, 0.001, "the gauge of the hold is empty")
	t.run(60); t.same(t.events("hit").size(), 1, "one hit"); t.near(t.events("hit")[0].damage, 13, 0.01, "damage"); t.check(t.f().pos.x < -4.0, "thrown back further")
	pair(t, 230.0); t.toss(1, Vector2(-200, 100)); t.hold(0, {"special": true}); t.run(61); t.same(things(t, "flare").size(), 0, "held on"); t.run(8); t.same(things(t, "flare").size(), 1, "54 frames at most, then it goes by itself"); t.hold(0, {}); t.run(40)
	t.hold(0, {"special": true}); t.run(20); t.same([things(t, "flare").size(), cues(t, "humph_shot").size()], [1, 1], "one flare at a time: the second is a normal shot, at once"); t.hold(0, {}); t.run(80); t.same(things(t, "flare").size(), 0, "ends by itself")
	pair(t, 230.0); t.toss(1, Vector2(-200, 100)); tank(t, 29); t.hold(0, {"special": true}); t.run(12); t.same(cues(t, "humph_shot").size(), 1, "too little for a flare: no waiting"); t.near(tank(t), 17, 0.01, "price of a shot")

func test_flare_can_be_popped(t: TestRig) -> void:
	for q: Array in [["f_tilt", true], ["jab1", false]]:
		pair(t, 60.0, "skip"); t.hold(0, {"special": true}); t.run(33); t.hold(0, {}); t.run_until(func() -> bool: return not things(t, "flare").is_empty() and things(t, "flare")[0].pos.x > 33.0, 90); var m: String = q[0]
		SimMoves.start(t.sim, t.f(1), m); t.run(int(t.f(1).data.moves[m].last_hit) + 1); t.same(cues(t, "humph_pop").size(), 1 if q[1] else 0, m); t.same(things(t, "flare").is_empty(), q[1], "gone after " + m)
		if q[1]: t.run(40); t.same(t.events("hit").size(), 0, "and nobody is hurt"); t.same(t.f().kit.flare, null, "forgotten"); t.hold(0, {}); t.run(5); t.hold(0, {"special": true}); t.run(34); t.near(t.f().vars.hold, 1.0, 0.001, "he can load the next one")
	pair(t, 230.0); t.toss(1, Vector2(-200, 100)); t.hold(0, {"special": true}); t.run(34); t.hold(0, {}); t.run(40); t.put(0, things(t, "flare")[0].pos.x - 4.0, 0, 1); SimMoves.start(t.sim, t.f(), "f_tilt"); t.run(12); t.same(things(t, "flare").size(), 1, "not by himself")

# ---------- hatch
func test_hatch(t: TestRig) -> void:
	pair(t, 11.0); t.tap(0, {"special": true, "stick": R}); t.run(5); t.same(things(t, "hatch").size(), 1, "opens"); t.run(12); t.same(t.events("hit").size(), 1, "slams"); t.near(t.last("hit").damage, t.dmg("s_special"), 0.01, "damage"); var g := t.last("hit"); t.check(g.angle < 35.0 and g.kb > 76.0, "flat and far, from the first percent: %.0f, %.0f" % [g.angle, g.kb]); t.run(60); t.check(t.sim.articles.is_empty(), "folded away")
	pair(t, 60.0); t.tap(0, {"special": true, "stick": R}); t.run(8); hurl(t, 0, 1, 50.0); t.run(1); t.check(things(t, "hatch").is_empty(), "hit in the middle: it folds")
	pair(t, 60.0); t.put(0, 0, 100, 1); t.tap(0, {"special": true, "stick": R}); t.run(20); t.near(things(t, "hatch")[0].pos.y, t.f().pos.y, 0.01, "falls with him"); t.run(30); t.f().pos.y = 100.0; t.tap(0, {"special": true, "stick": R}); t.check(t.f().move.get("id") != "s_special", "once in the air")

func _shot_at(t: TestRig, late: int, o := {}) -> void: Dummy.data(); t.start(["humph", "humph"], o); t.put(0, 0, 0, 1); t.put(1, 45, 0, -1); t.tap(1, {"special": true}); t.run(late); t.tap(0, {"special": true, "stick": R}); t.run(60)
func test_hatch_returns_shots(t: TestRig) -> void:
	_shot_at(t, 6); t.same(cues(t, "humph_return").size(), 1, "back it goes"); t.same(cues(t, "humph_return")[0].get("look"), "ray_shot", "and still looks like what it was"); var h := t.events("hit"); t.same(h.size(), 1, "one hit"); t.same([h[0].attacker, h[0].victim, h[0].id], [0, 1, "s_special"], "on the one who shot"); t.near(h[0].damage, t.dmg("n_special") * 1.2, 0.01, "a fifth harder"); t.check(t.sim.articles.is_empty(), "gone")
	Dummy.data(); t.start(["humph", "humph"]); t.put(0, 0, 0, 1); t.put(1, 45, 0, -1); t.tap(0, {"special": true, "stick": R}); t.run(12); t.tap(1, {"special": true}); t.run(40); t.same([cues(t, "humph_return").size(), t.events("hit").size()], [0, 1], "after frame 20 it is only a plate")
	_shot_at(t, 6, {"teams": [0, 0]}); t.same(cues(t, "humph_return").size(), 0, "shots of the own team pass")

## Only free shots. What can be hit away (the boot, a flare) and what hangs on somebody (the flame) stays what it is.
func test_hatch_leaves_the_rest(t: TestRig) -> void:
	pair(t, 45.0, "skip"); t.tap(1, {"special": true}); t.run(9); t.tap(0, {"special": true, "stick": R}); t.run(16); t.same(cues(t, "humph_return").size(), 0, "her boot is not turned back"); t.check(t.sim.articles.any(func(a: SimArticle) -> bool: return a.kind == "boot"), "it is still hers"); t.run(80); t.check(t.f(1).kit.boot != null or t.f(1).vars.boot or t.f(1).vars.boot_wait > 0, "and she still knows where it is")
	Dummy.data(); t.start(["humph", "humph"]); t.put(0, 0, 0, 1); t.put(1, 45, 0, -1); t.hold(1, {"special": true}); t.run(34); t.hold(1, {}); t.run(18); t.tap(0, {"special": true, "stick": R}); t.run(20); t.same(cues(t, "humph_return").size(), 0, "a flare neither")
	pair(t, 40.0); var hit: Dictionary = t.f(1).data.moves.jab1.hitboxes[0]; var a := t.sim.spawn_article(t.f(1), "thing", Vector2(16, 8), Vector2(-1, 0), hit); a.life = 60; SimMoves.start(t.sim, t.f(), "s_special"); t.run(20); t.same(cues(t, "humph_return").size(), 0, "nor a thing that is no shot")

## Two hatches face to face: it goes back and forth, and it does not grow for ever.
func test_two_hatches(t: TestRig) -> void:
	t.start(["humph", "humph"]); t.put(0, 0, 0, 1); t.put(1, 40, 0, -1); for i in 2: SimMoves.start(t.sim, t.f(i), "s_special")
	t.run(7); var s: Dictionary = t.f(1).data.moves.n_special.spawn; var h := s.duplicate(); h.id_move = "n_special"; h.group = 0; var a := t.sim.spawn_article(t.f(1), "ray_shot", Vector2(20, 8), Vector2(-3.3, 0), h); a.shot = true; a.life = 60; var n := 0
	for k in 200:
		for i in 2: if t.f(i).move_frame > 10: t.f(i).move_frame = 8       # both hold the plate up all the time
		t.run(1); if t.sim.articles.size() > n: n = t.sim.articles.size()
	var top := 0.0; for b: SimArticle in things(t, "returned"): top = maxf(top, b.hit.damage); t.check(b.vel.length() <= 7.01, "speed %.1f" % b.vel.length()); t.same(b.vars.look, "ray_shot", "look")
	t.check(cues(t, "humph_return").size() > 8, "back and forth %d times" % cues(t, "humph_return").size()); t.check(top > 10.0 and top <= 20.0, "damage %.1f" % top); t.check(n <= 4, "things: %d" % n)

# ---------- jet
func test_jet_steers(t: TestRig) -> void:
	for q: Vector2 in [U, R, L, Vector2(0.7, 0.7), Vector2(-0.7, 0.7)]:
		pair(t, 70.0); fly(t, q, 24); var way := t.f().pos; t.check(way.normalized().dot(q.normalized()) > 0.8 and way.length() > 20.0, "stick %s flies %s" % [q, way]); t.check(t.f().vars.jet, "burns")
	pair(t, 70.0); t.put(0, 0, 100, 1); fly(t, D, 24); t.check(t.f().pos.y < 75.0, "also down")
	pair(t, 70.0); t.put(0, 0, 112, 1); fly(t, U, 40); t.check(t.f().pos.y < 126.0, "no lift above 120: %.0f" % t.f().pos.y)
	pair(t, 70.0); fly(t, D, 5); t.check(not t.f().grounded, "from the floor he always takes off"); t.run(20); t.same(t.f().move.get("id", ""), "", "and is down again"); t.check(things(t, "jet").is_empty(), "flame out")

## The flame is behind him, and there is nothing in front.
func test_flame_is_behind(t: TestRig) -> void:
	pair(t, 230.0); t.put(0, 0, 40, 1); t.toss(1, Vector2(-9, 40)); t.hold(1, {}); fly(t, R, 7); var h := t.events("hit"); t.same(h.size(), 1, "whoever stands behind burns"); t.near(h[0].damage, 2, 0.01, "a little"); t.same(h[0].id, "u_special", "name"); t.check(t.f(1).kb_vel.x < 0.0 or t.f(1).launch_angle > 90.0, "pushed away from him"); t.check(t.f().hitlag == 0, "he does not stop for it")
	pair(t, 230.0); t.put(0, 0, 40, 1); fly(t, R, 5)
	for k in 26: t.f(1).pos = t.f().pos + Vector2(8, 0); t.f(1).prev_pos = t.f(1).pos; t.run(1)
	t.same(t.events("hit").size(), 0, "in front: nothing")
	pair(t, 230.0); t.put(0, 0, 40, 1); fly(t, R, 5)
	for k in 26: t.f(1).pos = t.f().pos - Vector2(9, 0); t.f(1).prev_pos = t.f(1).pos; t.run(1)
	t.near(t.events("hit").size(), 3, 1, "again every 12 frames")
	pair(t, -9.0, "skip"); fly(t, R, 6); t.run(30); var pushed := -9.0 - t.f(1).pos.x; t.check(pushed > 7.0 and pushed < 16.0, "a push one can see: %.1f u" % pushed)

func test_jet_cuts(t: TestRig) -> void:
	for q: Array in [[{"attack": true}, "attack"], [{"cstick": R}, "attack"], [{"jump": true}, "double_jump"], [{"shield": true}, "air_dodge"]]:
		pair(t, 70.0); fly(t, R, 14); var v := t.f().vel.x; t.hold(0, q[0]); t.run(2); t.same(t.f().state, q[1], "cut by %s" % [q[0]]); t.check(things(t, "jet").is_empty() and not t.f().vars.jet, "flame out"); if q[1] == "attack": t.check(t.f().vel.x > v * 0.9, "keeps the speed")
	pair(t, 70.0); fly(t, R, 14); t.f().jumps_left = 0; t.hold(0, {"special": true, "stick": R, "jump": true}); t.run(2); t.check(t.f().vars.jet, "a jump he does not have does not cut it")
	pair(t, 70.0); fly(t, Vector2(0.7, 0.7), 14); t.hold(0, {}); t.run(1); t.check(things(t, "jet").is_empty(), "let go: out"); t.run(6); t.same(t.f().state, "fall", "he falls normally"); t.same(t.f().jumps_left, 1, "with his jump"); var left := tank(t); t.run(6); t.near(tank(t), left, 0.001, "and pays no more")

func test_jet_runs_dry(t: TestRig) -> void:
	pair(t, 70.0); tank(t, 30); fly(t, U, 40); t.same(t.f().state, "special_fall", "dry: helpless"); t.near(tank(t), 0, 0.001, "empty"); t.check(things(t, "jet").is_empty(), "no flame"); t.hold(0, {}); t.run_until(func() -> bool: return t.f().grounded, 120); t.same([t.f().state, t.f().state_len], ["land", 22], "long landing")
	pair(t, 70.0); fly(t, U, 12); t.hold(0, {}); t.f().pos.y = 10.0
	t.put(0, 0, 90, 1); var n := 0
	for k in 5: t.f().pos.y = 90.0; tank(t, 100); t.hold(0, {"special": true, "stick": U}); t.run(8); n += 1 if t.f().move.get("id") == "u_special" else 0; t.hold(0, {}); t.run(12)
	t.same(n, 3, "three starts in one airtime")

func test_jet_lands_and_catches(t: TestRig) -> void:
	pair(t, 70.0); t.put(0, 0, 12, 1); fly(t, D, 4); t.run_until(func() -> bool: return t.f().grounded, 30); t.same([t.f().state, t.f().state_len], ["land", 8], "eight frames"); t.run(1); t.check(things(t, "jet").is_empty(), "flame out")
	t.start(["humph"], {"stage": "open_palm"}); t.toss(0, Vector2(-96, -20)); t.f().facing = 1; fly(t, Vector2(0.6, 0.8), 4); t.run_until(func() -> bool: return t.f().ledge >= 0, 60); t.same(t.f().state, "ledge_hang", "catches the ledge"); t.run(1); t.check(things(t, "jet").is_empty() and not t.f().vars.jet, "flame out"); t.same(t.f().kit.links, 0, "ready again")

func test_flame_out(t: TestRig) -> void:
	pair(t, 70.0); tank(t, 5); t.tap(0, {"special": true, "stick": U}); var y := 0.0; for k in 42: t.run(1); y = maxf(y, t.f().pos.y)
	t.check(y > 10.0 and y < 30.0, "a small hop: %.0f" % y); t.check(t.f().state in ["special_fall", "land"], "then helpless: " + t.f().state)

# ---------- Afterburn
func _third_hit(t: TestRig, o := {}) -> void:
	pair(t, 230.0); tank(t, o.get("tank", 100.0)); t.put(0, 0, 40, 1); t.toss(1, Vector2(0, 52))
	t.tap(0, {"cstick": U}); t.run_until(func() -> bool: return not t.events("hit").is_empty(), 14); t.run(o.get("wait", 1)); t.tap(0, {"special": true, "stick": U}); t.run(16)
func test_afterburn(t: TestRig) -> void:
	_third_hit(t); t.same(t.f().move.get("id"), "u_special", "from the hit into the jet"); t.same(cues(t, "humph_afterburn").size(), 1, "and it says so"); t.same(t.f().kit.links, 1, "counted")
	_third_hit(t, {"wait": 8}); t.same(cues(t, "humph_afterburn").size(), 1, "pressed anywhere in the freeze"); _third_hit(t, {"tank": 13.0}); t.same(cues(t, "humph_afterburn").size(), 0, "not without fuel")
	_third_hit(t); t.f().set_state("fall"); t.toss(1, t.f().pos + Vector2(0, 12)); t.f().kit.hit_at = -1; t.tap(0, {"cstick": U}); t.run(12); t.tap(0, {"special": true, "stick": U}); t.run(14); t.same(cues(t, "humph_afterburn").size(), 1, "once in the air")
	pair(t, 6.0); t.hold(1, {"shield": true}); t.run(20); t.put(0, 0, 10, 1); t.tap(0, {"attack": true}); t.run_until(func() -> bool: return not t.events("block").is_empty(), 20); t.same(t.events("block").size(), 1, "on a shield"); t.run(1); t.check(not t.f().grounded, "still in the air"); t.tap(0, {"special": true, "stick": U}); t.run(8); t.same(cues(t, "humph_afterburn").size(), 0, "a shield does not count")
	pair(t, 230.0); t.put(0, 0, 40, 1); t.tap(0, {"cstick": U}); t.run(8); t.tap(0, {"special": true, "stick": U}); t.run(6); t.same(t.f().move.get("id"), "u_air", "a miss goes nowhere")

## What the fuel buys: a third hit that he does not get with his jump, on somebody who has not got out of the second one yet.
func test_afterburn_is_a_third_hit(t: TestRig) -> String:
	var got := {}; var way := Vector2.from_angle(deg_to_rad(45))
	for burn: bool in [true, false]:
		got[burn] = []
		for pct in [30, 60]:
			t.start(["humph", "skip"], {"stage": "open_palm"}); t.put(0, 0, 14, 1); t.toss(1, Vector2(80, 14)); t.f(1).percent = pct; SimMoves.start(t.sim, t.f(), "n_air"); t.f().vel = Vector2(0.4, 0.9); t.run(9); t.toss(1, t.f().pos + Vector2(6, 2)); t.run_until(func() -> bool: return not t.events("hit").is_empty(), 14)
			if burn: t.run(1); t.hold(0, {"special": true, "stick": U}); t.run(1); t.hold(0, {"special": true, "stick": way}); t.run_until(func() -> bool: return t.f().kit.flown >= 4, 40)
			else: t.run_until(func() -> bool: return t.f().state != "attack" or t.f().move_frame >= int(t.f().move.cancel_frame) - 1, 60); t.hold(0, {"jump": true, "stick": way}); t.run(5)
			t.hold(0, {"cstick": U, "stick": Vector2(way.x, 0)}); var spare := -1
			for k in 14:
				var was := t.f(1).hitstun; t.run(1)
				if t.events("hit").size() > 1: spare = was; break
			got[burn].append(spare)
	t.check(got[true].min() > 5, "with the jet, frames to spare: %s" % [got[true]]); t.check(got[false].max() <= 0, "with the jump it must not be there: %s" % [got[false]]); return "frames to spare at 30 and 60%%: jet %s, jump %s" % [got[true], got[false]]

## A perfect attacker with the jet, mixed moves, no gap at all: it ends, and nobody is out early. The long search is the same with more tries.
func test_no_endless_strings(t: TestRig) -> String:
	var g := RandomNumberGenerator.new(); g.seed = 11; var most := [0, [], 0.0]; var hard := [0.0, []]; var tries := 260
	for k in tries:
		var l := Looper.new(); l.rng = g; l.pool = ["jab1", "f_tilt", "u_tilt", "d_tilt", "f_heavy", "u_heavy", "d_heavy", "dash_attack", "n_air", "f_air", "b_air", "u_air", "d_air", "s_special", "jab2", "jab3", "grab"]; l.lead = [6, 10, 16][g.randi() % 3]; l.full = g.randf() < 0.4; l.dive = g.randf() < 0.7
		var h := HumphHand.new(); h.rng.seed = k; h.chase = 0.9; var pct: float = 0.0 if k % 2 == 0 else [20.0, 40.0, 70.0][g.randi() % 3]; var push := g.randi() % 4; var x: float = [-10.0, 66.0][k / 2 % 2]
		t.start(["humph", "skip"], {"stage": "open_palm"}); t.put(0, x - 9.0, 0, 1); t.put(1, x, 0, -1); t.f(1).percent = pct; var v := t.f(1); var hits := 0; var ids := []
		for n in 420:
			t.hold(0, l.controls(t.sim, 0, 1)); t.inputs[0] = h.over(t.sim, 0, 1, t.inputs[0]); t.hold(1, Looper.escape(t.sim, 1, 0, push, "jump") if hits > 0 else {}); t.run()
			for e: Dictionary in t.sim.events: if e.type == "hit" and e.victim == 1: hits += 1; ids.append(e.id)
			if v.dead: t.check(pct > 40.0, "out from %.0f%% by %s" % [pct, ids]); break
			if (hits > 0 and v.hitstun <= 0 and v.hitlag <= 0 and not v.launch_pending and not (v.state in ["held", "thrown"])) or (hits == 0 and n > 90): break
		if hits > most[0]: most = [hits, ids, pct]
		if v.percent - pct > hard[0] and not v.dead: hard = [v.percent - pct, ids]
	t.check(most[0] <= 9, "%d hits without a gap: %s" % [most[0], most[1]]); t.check(hard[0] <= 50.0, "%.0f%% without a gap: %s" % [hard[0], hard[1]]); return "%d tries, most hits %d, most damage %.0f%% (%s)" % [tries, most[0], hard[0], "-".join(hard[1])]

func test_both_ends(t: TestRig) -> void:
	pair(t, 230.0); t.put(0, 0, 60, 1); t.toss(1, Vector2(-12, 60)); t.tap(0, {"cstick": L}); t.run(8); var v := t.f().vel.x; t.run_until(func() -> bool: return t.f().hitlag == 0 and t.f().move_frame > 10, 40); t.same(t.events("hit").size(), 1, "Backfire hits behind him"); t.check(t.f().vel.x > v + 0.5, "and throws him forward: %.2f" % t.f().vel.x); t.same(cues(t, "humph_backfire").size(), 1, "cue")
	pair(t, 230.0); t.put(0, 0, 60, 1); t.toss(1, Vector2(0, 45)); t.f(1).percent = 50.0; t.tap(0, {"cstick": D}); t.run(12); t.toss(1, t.f().pos + Vector2(0, -13)); t.run(3); t.same(t.events("hit").size(), 1, "Downwash hits below"); t.same(int(t.last("hit").angle), 270, "straight down"); t.run_until(func() -> bool: return t.f().hitlag == 0, 40); t.run(1); t.check(t.f().vel.y > 0.5, "and lifts him: %.2f" % t.f().vel.y)

# ---------- pump
func test_pump(t: TestRig) -> void:
	pair(t, 70.0); tank(t, 0); t.tap(0, {"special": true, "stick": D}); t.run(8); t.near(tank(t), 0, 0.001, "nothing before frame 10"); t.run(9); t.near(tank(t), 12, 0.001, "one stroke 12"); t.run(10); t.hold(0, {"shield": true}); t.run(1); t.same(t.f().state, "attack", "still rooted on frame 29"); t.run(2); t.same(t.f().state, "shield", "free on 30")
	pair(t, 70.0); tank(t, 60); t.hold(0, {"special": true, "stick": D}); t.run(20); t.same(t.f().vars.red, 0, "below the line"); t.run(5); t.same([t.f().vars.red, cues(t, "humph_red").size()], [1, 1], "red line at 80"); t.run_until(func() -> bool: return tank(t) >= 100.0, 60); t.same([t.f().vars.red, cues(t, "humph_full").size()], [2, 1], "full: let go"); t.run(5); t.hold(0, {}); t.run(7); t.same(t.f().state, "idle", "on the last frame of six, in time: a short end"); t.near(tank(t), 100, 0.001, "full"); t.near(t.f().percent, 0, 0.001, "unhurt"); t.same(t.f().vars.red, 0, "red is off")
	pair(t, 70.0); tank(t, 90); t.hold(0, {"special": true, "stick": D}); t.run_until(func() -> bool: return t.f().move.get("id") == "d_special_burst", 60); t.same(cues(t, "humph_burst").size(), 1, "Blowout"); t.near(t.f().percent, 8, 0.001, "hurts himself"); t.near(tank(t), 50, 0.001, "half is left"); t.hold(0, {"shield": true}); t.run(60); t.same(t.f().state, "attack", "helpless for 62 frames"); t.run(3); t.check(t.f().state == "shield", "then free")
	pair(t, 70.0); t.put(0, 0, 90, 1); tank(t, 0); t.hold(0, {"special": true, "stick": D}); t.run(17); t.near(tank(t), 4.8, 0.001, "slower while he falls"); t.hold(0, {}); t.run(20); t.f().pos.y = 90.0; t.tap(0, {"special": true, "stick": D}); t.check(t.f().move.get("id") != "d_special", "once in the air")

func test_go_big_dish(t: TestRig) -> void:
	pair(t, 26.0); t.same(t.f().vars.dish, "pack", "on his back"); t.hold(0, {"cstick": R}); t.run(20); t.same(t.f().vars.dish, "hand", "in his hand"); t.run(45); t.same(t.events("big").size(), 1, "grows"); t.same(t.events("big")[0].part, "dish_h", "the dish"); t.hold(0, {}); t.run(20); t.same(t.events("hit").size(), 1, "reaches further"); t.near(t.last("hit").damage, t.dmg("f_heavy") * 1.35, 0.01, "1.35"); t.run(50); t.same(t.f().vars.dish, "pack", "back in its place")

# ---------- ultimate
func ult(t: TestRig, i := 0) -> void: t.f(i).meter = 100.0; t.tap(i, {"attack": true, "special": true})
func test_ultimate(t: TestRig) -> String:
	pair(t, 26.0); ult(t); t.same(t.f().move.get("id"), "ultimate", "both buttons"); t.run(9); t.same([t.events("ult_start").size(), cues(t, "humph_call").size(), t.sim.cinema.get("owner")], [1, 1, 0], "calls, freezes the others"); t.near(t.f().vars.aim, 26.0, 0.01, "the light starts in front of him"); t.run(41); t.check(t.sim.cinema.is_empty(), "freeze ends")
	var at := []; for k in 150:
		t.run(1); for a: SimArticle in things(t, "pillar"): if a.vars.left == 0: at.append([t.f().move_frame, a.vars.wide])
		if t.f(1).state in ["idle", "down"]: t.f(1).pos.x = 26.0
	t.same(at.size(), 6, "five narrow pillars and the wide one: %s" % [at]); t.same(at[-1] if not at.is_empty() else [], [156, true], "the wide one on frame 156"); var h := t.events("hit"); t.check(t.f(1).percent > 25.0 and t.f(1).percent <= 40.01, "damage %.0f in %d hits" % [t.f(1).percent, h.size()]); t.same(t.events("ult_hit").size(), 1, "paid in full"); t.same(t.events("ult_end").size(), 1, "ends"); t.check(t.sim.articles.is_empty() and not t.f().vars.has("aim"), "nothing left behind"); t.near(tank(t), 100, 0.001, "free of fuel"); return "%.0f%% on somebody who stands still" % t.f(1).percent

func test_ultimate_can_be_walked_out_of(t: TestRig) -> void:
	pair(t, 26.0); ult(t); t.run(50); t.hold(1, {"stick": R}); t.run(150); t.same(t.events("hit").size(), 0, "somebody who runs is not hit")
	pair(t, 26.0); ult(t); t.run(50); t.hold(0, {"stick": L}); t.run(60); t.check(t.f().vars.aim < -50.0, "the stick moves the light: %.0f" % t.f().vars.aim); t.run(60); t.near(t.f().vars.aim, -80, 0.01, "up to the edge of the stage"); t.hold(0, {"stick": R}); t.run(1); var x: float = t.f().vars.aim; t.run(3); t.near(t.f().vars.aim, x, 0.001, "fixed from frame 132 on")
	pair(t, 26.0, "test_c", {"teams": [0, 0]}); ult(t); t.run(210); t.same(t.events("hit").size(), 0, "not the own team"); pair(t, 26.0); ult(t); t.run(148); t.f(1).invuln = 20; t.run(12); t.same(t.events("ult_hit").size(), 0, "a dodge at the right moment gets through")

func test_ultimate_ko(t: TestRig) -> String:
	var d := data_ok(); var s: Dictionary = d.moves.ultimate.stomp; t.start(["humph"]); var p := SimPredict.ko_percent(t.sim.stage, d, t.sim.rules, s, 0.0); t.check(p > 35 and p < 90, "KO percent from the middle: %d" % p); return "the wide one puts out from %d%%" % p

## Two at once: the second waits for the cinema of the first, both are played to the end.
func test_two_ultimates(t: TestRig) -> void:
	t.start(["humph", "humph"]); t.put(0, -40, 0, 1); t.put(1, 40, 0, -1); for i in 2: t.f(i).meter = 100.0; t.hold(i, {"attack": true, "special": true})
	t.run(1); for i in 2: t.hold(i, {})
	t.run(330); t.same([t.events("ult_start").size(), t.events("ult_end").size()], [2, 2], "both"); t.check(t.sim.articles.is_empty(), "nothing left"); t.check(t.f(0).state != "attack" and t.f(1).state != "attack", "both free again")
	t.start(["humph"]); t.put(0, 0, 80, 1); ult(t); t.run(100); t.near(t.f().pos.y, 80, 3.0, "in the air he stays where he is"); t.run(110); t.same(t.events("ult_end").size(), 1, "and it ends")

# ---------- cut off in the middle
## Out in the middle of each thing: nothing of it stays, and the new core starts with a full tank.
func test_ko_in_the_middle(t: TestRig) -> void:
	for q: Array in [["jet", {"special": true, "stick": U}, 14], ["hold", {"special": true}, 28], ["hatch", {"special": true, "stick": R}, 10], ["pump", {"special": true, "stick": D}, 24], ["shot", {"special": true}, 14]]:
		pair(t, -60.0); tank(t, 60); t.hold(0, q[1]); t.run(q[2]); SimMotion.leave_ground(t.f()); t.f().pos = Vector2(0, -200); t.run(1); t.same(t.events("ko").size(), 1, q[0] + ": out"); t.check(t.sim.articles.is_empty(), q[0] + ": nothing of his stays: %s" % [t.sim.articles.map(func(a: SimArticle) -> String: return a.kind)]); t.hold(0, {})
		var v := t.f().vars; t.same([v.red, v.hold, v.lane, v.dish, v.jet], [0, 0.0, 0, "pack", false], q[0] + ": public values are clean"); t.run(62); t.same([t.f().state, tank(t)], ["respawn", 100.0], q[0] + ": full tank on the platform"); t.run(30); t.hold(0, {"stick": D}); t.run(2); t.hold(0, {}); t.run(60); t.check(t.f().state in ["idle", "fall", "land"], q[0] + ": plays on")
	pair(t, 70.0); t.hold(0, {"special": true}); t.run(34); t.hold(0, {}); t.run(12); t.same(things(t, "flare").size(), 1, "a flare is on its way"); t.toss(0, Vector2(0, -200)); t.run(1); t.check(t.sim.articles.is_empty(), "it goes out with him")

func test_hit_in_the_middle(t: TestRig) -> void:
	for q: Array in [[{"special": true, "stick": U}, 14], [{"special": true}, 28], [{"special": true, "stick": D}, 24]]:
		pair(t, 60.0); t.hold(0, q[0]); t.run(q[1]); hurl(t, 0, 1, 60.0); t.run(1); var v := t.f().vars; t.same([v.red, v.hold, v.lane, v.jet, t.sim.articles.size()], [0, 0.0, 0, false, 0], "stopped at once: %s" % [q[0]]); t.hold(0, {}); t.run(90); t.check(t.f().state in ["idle", "down", "fall"], "and goes on: " + t.f().state)

## Training puts everything back, in the middle of anything.
func test_things_taken_away(t: TestRig) -> void:
	for q: Array in [[{"special": true, "stick": U}, 14], [{"special": true, "stick": R}, 10], [{"special": true}, 40], [{"special": true, "stick": D}, 30], [{"attack": true, "special": true}, 90]]:
		pair(t, 60.0, "skip", {"practice": {}, "stocks": 0}); t.f().meter = 100.0; t.hold(0, q[0]); t.run(q[1]); t.sim.practice.reset(); t.hold(0, {}); t.run(3); t.check(t.sim.articles.is_empty(), "reset during %s" % [q[0]]); t.same([t.f().state, tank(t), t.f().vars.has("aim")], ["idle", 100.0, false], "back to the start"); t.run(120)
	pair(t, 60.0); fly(t, R, 12); for a: SimArticle in t.sim.articles: t.sim.remove_article(a, "x")
	t.run(12); t.check(t.f().move.get("id") == "u_special", "flies on without its flame"); t.hold(0, {}); t.run(20); t.check(t.f().state != "attack", "and ends")
	pair(t, 26.0); ult(t); t.run(70); for a: SimArticle in t.sim.articles: t.sim.remove_article(a, "x")
	t.run(150); t.same(t.events("ult_end").size(), 1, "the ultimate ends without its pillars")

# ---------- others at the table
func test_two_of_him(t: TestRig) -> void:
	t.start(["humph", "humph"]); t.put(0, -30, 0, 1); t.put(1, 30, 0, -1); tank(t, 50); fly(t, U, 12, 1); t.near(tank(t), 50, 0.001, "each has his own tank"); t.same([t.f(0).vars.jet, t.f(1).vars.jet], [false, true], "and his own jet"); t.toss(1, Vector2(0, -200)); t.run(1); t.near(tank(t), 50, 0.001, "one goes out, the other keeps his")

## Four players with random controls, two of him: no script error, nobody stuck, and the same match twice.
func test_four_players(t: TestRig) -> String:
	var hash_ := []; var ev := {}
	for turn in 2:
		var g := RandomNumberGenerator.new(); g.seed = 77; var ins := []; for i in 4: ins.append(InputFrame.new())
		t.start(["humph", "skip", "humph", "skip"], {"seed": 9, "stage": "open_palm", "stocks": 4}); var seen := {}
		for n in 5000:
			Soak.shuffle(g, ins, t.sim)
			if n % 700 == 0: t.f(n / 700 % 4).meter = 100.0
			if n % 500 == 250: t.f(0).vars.tank = 5.0               # so that the dry moves come up, too
			for i in [0, 2]:                                       # hold on to a special now and then
				if (n / 60 + i) % 5 == 0: ins[i].special = n % 60 > 2 and n % 60 < 50; ins[i].stick = [U, R, D, Vector2.ZERO, Vector2(-0.7, 0.7)][n / 300 % 5]
			t.sim.tick(ins)
			for e in t.sim.events: var k: String = e.type if e.type != "fx" else e.name; ev[k] = ev.get(k, 0) + 1
			var p := Soak.problem(t.sim, seen); if p != "": t.fails.append(p); return ""
			if t.sim.phase == "done": break
		hash_.append(t.sim.state_hash())
	t.same(hash_[0], hash_[1], "same seed, same match"); for k in ["humph_shot", "humph_flare", "humph_ignite", "humph_cut", "humph_dry", "humph_pump", "humph_hatch", "humph_leak", "ult_start"]: t.check(ev.has(k), "never happened: " + k)
	return "%d ticks, %d shots, %d flights, %d flares" % [t.sim.frame * 2, ev.get("humph_shot", 0), ev.get("humph_ignite", 0), ev.get("humph_flare", 0)]

## The whole kit in real matches: a CPU with hands that fly, pump, load and turn back (humph_hand.gd). Twice the same.
func test_whole_kit_in_a_match(t: TestRig) -> String:
	var hash_ := []; var ev := {}
	for turn in 2:
		t.start(["humph", "skip"], {"seed": 104, "stage": "open_palm", "stocks": 3, "time_sec": 120}); var cp := [CpuPlayer.new(7), CpuPlayer.new(7)]; var h := HumphHand.new(); h.rng.seed = 9; var seen := {}
		while t.sim.phase != "done" and t.sim.frame < 9000:
			t.sim.tick([h.over(t.sim, 0, 1, cp[0].decide(t.sim, 0)), cp[1].decide(t.sim, 1)]); var p := Soak.problem(t.sim, seen); if p != "": t.fails.append(p); return ""
			for e in t.sim.events: if e.type == "fx": ev[e.name] = ev.get(e.name, 0) + 1
		hash_.append(t.sim.state_hash())
	t.same(hash_[0], hash_[1], "same seed, same match"); for k in ["humph_ignite", "humph_cut", "humph_pump", "humph_shot", "humph_afterburn"]: t.check(ev.has(k), "never happened: " + k)
	return "%.0f s, %d flights, %d into the jet from a hit, %d strokes" % [t.sim.frame / 60.0, ev.get("humph_ignite", 0) / 2, ev.get("humph_afterburn", 0) / 2, ev.get("humph_pump", 0) / 2]

## A CPU plays him against Skip, without a model. It cannot use the jet or the pump yet (docs/contracts/REQUESTS.md): this only says that the match runs.
func test_cpu_match(t: TestRig) -> String:
	t.start(["humph", "skip"], {"seed": 21, "stage": "open_palm", "stocks": 2, "time_sec": 90}); var cp := [CpuPlayer.new(6), CpuPlayer.new(6)]; var seen := {}; var hits := [0, 0]
	while t.sim.phase != "done" and t.sim.frame < 6000:
		t.sim.tick([cp[0].decide(t.sim, 0), cp[1].decide(t.sim, 1)]); var p := Soak.problem(t.sim, seen); if p != "": t.fails.append(p); return ""
		for e in t.sim.events: if e.type == "hit": hits[e.attacker] += 1
	t.check(t.sim.phase == "done", "the match ends"); t.check(hits[0] > 5, "he hits: %d" % hits[0]); return "hits %d : %d in %.0f s" % [hits[0], hits[1], t.sim.frame / 60.0]
