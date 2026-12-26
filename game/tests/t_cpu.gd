extends RefCounted
## What the levels of the CPU player are for: follow up, guard the edge, punish; and be kind at the bottom. Counts over fixed seeds, no chance outside the simulation.

func _room(t: TestRig, seed_: int, lv: int, pct := 0.0) -> CpuPlayer:
	t.start(["skip", "skip"], {"seed": seed_, "stage": "open_palm", "stocks": 3, "fighters": [{"id": "skip"}, {"id": "skip", "palette": 1}]}); t.f(1).percent = pct; return CpuPlayer.new(lv)

func test_levels_are_complete(t: TestRig) -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/cpu_levels.json"))
	for k: String in d:
		if k != "_note": t.same(d[k].size(), 9, k + ": one value for each level")
	for k: String in ["react", "mercy", "drop"]: t.check(d[k][0] > d[k][8], k + " falls with the level")

## An up tilt at 70% has a true follow-up. Level 7 takes it most of the time, level 1 leaves the beginner alone.
func test_follows_up_after_a_starter(t: TestRig) -> String:
	var got := {1: 0, 7: 0}
	for lv: int in got:
		for sd in 8:
			var cp := _room(t, 100 + sd, lv, 70.0); t.put(0, -4, 0, 1); t.put(1, 4, 0, -1)
			for k in 4: cp.decide(t.sim, 0); t.run()
			SimMoves.start(t.sim, t.f(), "u_tilt"); var hits := 0; var hit := false
			for k in 70:
				t.inputs[0] = cp.decide(t.sim, 0); t.run(); hits = t.events("hit").size(); hit = hit or hits > 0
				if hit and t.f(1).hitstun <= 0 and t.f(1).hitlag == 0 and not t.f(1).launch_pending: break
			got[lv] += 1 if hits > 1 else 0
	t.check(got[7] >= 4, "level 7 follows up %d of 8 times" % got[7]); t.check(got[1] <= 1, "level 1 does it %d times" % got[1]); return "level 7: %d of 8, level 1: %d of 8" % [got[7], got[1]]

## Somebody comes back from far outside without a jump. High levels meet him there or at the ledge.
func test_guards_the_edge(t: TestRig) -> String:
	var got := {1: 0, 8: 0}; var back := 0
	for lv: int in got:
		for sd in 10:
			var cp := _room(t, 200 + sd, lv, 80.0); t.put(0, 40, 0, 1); t.toss(1, Vector2(125 + sd, 30)); t.f(1).jumps_left = 0; var hit := false
			for k in 110:
				t.inputs[0] = cp.decide(t.sim, 0); var v := t.f(1); var n := InputFrame.new(); n.stick = Vector2(-0.6, 0.8); n.special = v.pos.y < -14.0 and k % 4 < 2; t.inputs[1] = n; t.run()
				if t.events("hit").any(func(e: Dictionary) -> bool: return e.attacker == 0): hit = true; break
				if v.grounded and v.pos.x < 80.0: break
			got[lv] += 1 if hit else 0; back += 1 if lv == 8 and t.f(0).dead else 0
	t.check(got[8] >= 3 and got[8] > got[1], "level 8 meets him %d of 10 times, level 1 %d times" % [got[8], got[1]]); t.same(back, 0, "and does not throw itself off"); return "level 8: %d of 10, level 1: %d of 10" % [got[8], got[1]]

## A clean down air off stage against the best way home there is (level 9): a finish from about 60%, never at 0%.
func test_down_air_off_stage(t: TestRig) -> void:
	for q: Array in [[0.0, 1, false], [0.0, 0, false], [30.0, 1, false], [30.0, 0, false], [70.0, 1, true], [70.0, 0, true]]:
		for at: Vector2 in [Vector2(92, 6), Vector2(120, 10)]:
			var cp := CpuPlayer.new(9); t.start(["skip", "skip"], {"stage": "open_palm"}); var f := t.f(); var v := t.f(1); t.toss(1, at); v.jumps_left = q[1]; v.percent = q[0]; t.toss(0, at + Vector2(0, 9)); SimMoves.start(t.sim, f, "d_air"); var hit := false
			for k in 280:
				if not hit: v.pos = f.pos + Vector2(0, -8); v.vel = Vector2.ZERO
				var i := cp.decide(t.sim, 1); t.inputs[1] = i if hit else InputFrame.new(); t.run(); hit = hit or not t.events("hit").is_empty()
				if hit and f.hitlag == 0: f.pos = Vector2(-60, 60)                  # out of the way
				if v.dead or (k > 40 and (v.grounded or v.ledge >= 0)): break
			t.same(v.dead, q[2], "at %.0f%% with %d jumps left, from %s" % [q[0], q[1], at])

## The forward heavy alone is no plan, not even against level 3.
func test_one_button_does_not_win(t: TestRig) -> String:
	var cp := _room(t, 903, 3); var kos := [0, 0]
	while t.sim.phase != "done" and t.sim.frame < 24000:
		var f := t.f(); var o := t.f(1); var i := InputFrame.new(); var to := 1.0 if o.pos.x >= f.pos.x else -1.0
		if not f.grounded and f.ledge < 0 and (absf(f.pos.x) > 80.0 or f.pos.y < -3.0): i.stick = Vector2(-signf(f.pos.x) * 0.6, 0.9); i.jump = f.jumps_left > 0 and t.sim.frame % 6 < 3; i.special = f.jumps_left == 0 and t.sim.frame % 8 < 3
		elif f.state == "respawn": i.stick = Vector2(0, -1)
		elif f.state == "down" or f.ledge >= 0: i.stick = Vector2(0, 1.0 if t.sim.frame % 20 < 3 else 0.0)
		elif t.sim.frame % 4 < 2: i.cstick = Vector2(to, 0)
		t.sim.tick([i, cp.decide(t.sim, 1)])
		for e in t.sim.events:
			if e.type == "ko": kos[1 - e.victim] += 1
	t.same(t.sim.winner, 1, "level 3 wins, KOs %d : %d" % kos); return "KOs %d : %d" % kos
