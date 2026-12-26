extends RefCounted
## Match rules: phases, stocks, respawn, timer, sudden death, teams, meter, determinism.

func test_phases(t: TestRig) -> void:
	t.start(["skip", "skip"], {"ready": 150, "stage": "test_trio"}); t.hold(0, {"stick": Vector2(1, 0), "attack": true}); t.run(149); t.same([t.sim.phase, t.f().state], ["ready", "entrance"], "waits"); t.run(1); t.same([t.sim.phase, t.events("match_start").size()], ["fight", 1], "starts after 150 frames"); t.same(t.f().facing, 1, "looks inwards"); t.same(t.f(1).facing, -1, "looks inwards")

func test_stocks_and_respawn(t: TestRig) -> void:
	t.start(["skip", "skip"]); t.f().percent = 50.0; t.f().meter = 40.0; t.f().last_attacker = 1; t.f().last_attacked = 0; t.toss(0, Vector2(-260, 0)); t.run(1); var e := t.last("ko"); t.same([e.victim, e.attacker, e.side, t.f().stocks, t.f().dead], [0, 1, "left", 2, true], "KO"); t.run(59); t.check(t.f().dead, "gone for 60 frames"); t.run(1); t.same([t.f().dead, t.f().state, t.f().percent, t.f().meter], [false, "respawn", 0.0, 40.0], "comes back, meter stays")
	t.run(20); t.hold(0, {"stick": Vector2(0, -1)}); t.run(1); t.same(t.f().state, "fall", "leaves the platform"); t.check(t.f().invuln > 60, "protected: %d" % t.f().invuln); t.hold(0, {}); t.toss(0, Vector2(0, 260)); t.f().vel = Vector2.ZERO; t.run(1); t.same(t.f().dead, false, "nobody dies at the top without being hit")
	t.start(["skip", "skip"]); t.toss(0, Vector2(0, -150)); t.run(62); t.run(t.rule().respawn_platform - 3); t.same(t.f().state, "respawn", "the platform waits"); t.run(3); t.same(t.f().state, "fall", "and is gone after four seconds")

func test_match_end(t: TestRig) -> void:
	t.start(["skip", "skip"], {"stocks": 1}); t.toss(0, Vector2(0, -150)); t.run(1); t.same([t.sim.phase, t.sim.winner], ["over", 1], "last one standing wins"); t.run(91); t.same(t.sim.phase, "done", "done after 90 frames"); var h := t.sim.state_hash(); t.run(10); t.same(t.sim.state_hash(), h, "nothing moves any more")

func test_time_and_sudden_death(t: TestRig) -> void:
	t.start(["skip", "skip"], {"time_sec": 2}); t.f(1).percent = 20.0; t.same(t.sim.time_left, 120, "time in frames"); t.run(120); t.same([t.sim.phase, t.sim.winner], ["over", 0], "less damage wins on time")
	t.start(["skip", "skip"], {"time_sec": 1}); t.run(60); t.same([t.sim.phase, t.f().percent, t.f().stocks], ["ready", t.rule().sudden_death_percent, 1], "tie: sudden death"); t.run(95); t.toss(0, Vector2(400, 0)); t.run(1); t.same(t.sim.winner, 1, "decided")
	t.start(["skip", "skip"], {"stocks": 1}); t.toss(0, Vector2(400, 0)); t.toss(1, Vector2(400, 0)); t.run(1); t.same(t.sim.sudden_death, true, "both out in the same frame"); t.same([t.f().stocks, t.f(1).stocks, t.f().dead], [1, 1, false], "both come back")

func test_teams(t: TestRig) -> void:
	Dummy.data(); t.start(["skip", "test_c", "skip", "skip"], {"teams": [0, 0, 1, 1], "stocks": 1}); t.put(0, 0, 0, 1); t.put(1, 11, 0, -1); t.put(2, 12, 0, -1); t.put(3, -60, 0); t.tap(0, {"attack": true, "stick": Vector2(0.5, 0)}); t.run(10); var v := t.events("hit").map(func(e: Dictionary) -> int: return e.victim); t.same(v, [2], "no friendly fire")
	t.toss(2, Vector2(400, 0)); t.run(1); t.same(t.sim.phase, "fight", "one of the team is left"); t.toss(3, Vector2(400, 0)); t.run(1); t.same([t.sim.phase, t.sim.winner_team], ["over", 0], "team wins")

func test_meter(t: TestRig) -> void:
	Dummy.data(); t.start(["skip", "test_c"]); t.put(0, 0, 0, 1); t.put(1, 11, 0, -1); t.tap(0, {"attack": true, "stick": Vector2(0.5, 0)}); t.run(10); var d: float = t.last("hit").damage; t.near(t.f().meter, d * 0.25, 0.001, "dealt"); t.near(t.f(1).meter, d * 0.35, 0.001, "taken"); t.f().meter = 99.9; t.run(40); t.put(0, 0, 0, 1); t.put(1, 11, 0, -1); t.tap(0, {"attack": true, "stick": Vector2(0.5, 0)}); t.run(10); t.same(t.events("meter_full").size(), 1, "one event when it is full"); t.near(t.f().meter, 100.0, 0.001, "stops at 100")

func test_three_in_one_fight(t: TestRig) -> void:
	Dummy.data(); t.start(["skip", "test_c", "test_c"]); t.put(0, 0, 0, 1); t.put(1, 10, 0, -1); t.put(2, 13, 0, -1); t.tap(0, {"cstick": Vector2(1, 0)}); t.run(20); t.same(t.events("hit").size(), 2, "one heavy hits both"); t.check(t.last("hit").hitlag < CombatMath.hitlag(15 * 1.05), "shorter freeze with three players")

## The same seed and inputs give the same hash on every tick, twice.
func test_determinism(t: TestRig) -> String:
	var runs := []
	for k in 2:
		t.start(["skip", "skip"], {"seed": 11, "stage": "test_trio"}); var g := RandomNumberGenerator.new(); g.seed = 99; var hs := PackedInt64Array(); var ins := [InputFrame.new(), InputFrame.new()]
		for n in 2400: Soak.shuffle(g, ins, t.sim); t.sim.tick(ins); hs.append(t.sim.state_hash())
		runs.append(hs)
	t.check(runs[0] == runs[1], "hashes differ"); t.check(runs[0][100] != runs[0][101], "the hash changes"); return "2400 ticks, last hash %d" % runs[0][-1]
