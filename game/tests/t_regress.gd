extends RefCounted
## One test for each fault that QA found in the simulation. Name = what was wrong.

const R := Vector2(1, 0); const L := Vector2(-1, 0); const U := Vector2(0, 1); const D := Vector2(0, -1)

func pair(t: TestRig, gap := 11.0, o := {}, ids := ["skip", "skip"]) -> void: Dummy.data(); t.start(ids, o); t.put(0, 0, 0, 1); t.put(1, gap, 0, -1)
func off(t: TestRig) -> void: t.tap(0, {"special": true}); t.run(70)

## Both hit in one frame: the hit that was applied second had lost its move (name, charge, staling), and its victim lost the pain pose and SDI.
func test_trade_is_even(t: TestRig) -> void:
	pair(t); t.put(0, 0, 40, 1); t.put(1, 14, 40, -1); t.hold(0, {"cstick": R}); t.hold(1, {"cstick": L}); t.run_until(func() -> bool: return t.events("hit").size() > 0, 20); var h := t.events("hit"); t.same(h.size(), 2, "both hit")
	if h.size() < 2: return
	for k in 2: t.same(h[k].id, "f_air", "move of hit %d" % k); t.near(h[k].damage, t.dmg("f_air"), 0.001, "damage of hit %d" % k); t.same(t.f(k).stale, ["f_air"], "stale queue"); t.check(t.f(k).hitlag_victim, "%d is a victim in the freeze" % k); t.same(t.f(k).anim, "hurt_air", "pain pose of %d" % k)
	t.near(h[0].kb, h[1].kb, 0.001, "same launch")

## The hold time stood still during a pummel, and so did mashing: 45 pummels from one grab at 0%.
func test_pummel_does_not_stop_the_clock(t: TestRig) -> String:
	var out := []
	for mash: bool in [false, true]:
		pair(t, 9.0); t.tap(0, {"grab": true}); t.run(8); var n := 0
		while t.f(1).state == "held" and n < 900:
			t.hold(0, {"attack": n % 2 == 0}); t.hold(1, {"jump": n % 4 < 2, "attack": n % 4 >= 2} if mash else {}); t.run(1); n += 1
		var hits := t.events("hit").filter(func(e: Dictionary) -> bool: return e.id == "pummel").size(); out.append("%d in %d frames" % [hits, n]); t.check(n < (60 if mash else 112), "held for %d frames, mashing %s" % [n, mash]); t.check(hits <= 8, "%d pummels" % hits)
	return ", ".join(out)

## Attack and special together while holding somebody: the ultimate started, the victim hung in the air for ever.
func test_ultimate_out_of_a_hold(t: TestRig) -> void:
	for throw: bool in [false, true]:
		pair(t, 9.0); t.f().meter = 100.0; t.tap(0, {"grab": true}); t.run(12); t.same(t.f(1).state, "held", "caught")
		if throw: t.tap(0, {"stick": R}); t.run(1)
		t.tap(0, {"attack": true, "special": true}); t.run(330); t.check(not (t.f(1).state in ["held", "thrown"]) and t.f(1).grabbed_by < 0, "victim is free again: %s" % t.f(1).state); t.same(t.f().grab_target, -1, "nobody in the hand")

## The ledge jump cleared the count of catches: jump, fast fall, catch again was a stall with full protection each time.
func test_ledge_jump_does_not_refresh(t: TestRig) -> String:
	t.start(["skip", "skip"]); t.put(1, 40, 0, 1); t.put(0, -86, -6, 1); t.f().vel.y = -1.0; t.run_until(func() -> bool: return t.f().state == "ledge_hang", 20); var inv := []; var catches := 0; var was := ""
	for k in 1400:
		var f := t.f(); var n := {}
		if f.state == "ledge_hang":
			if was != "ledge_hang": catches += 1
			if f.state_frame == 3: inv.append(f.invuln)
			if f.state_frame > 9 and k % 2 == 0: n = {"jump": true}
		elif f.ledge < 0 and not f.grounded: n = {"stick": Vector2(-0.6 if f.pos.x > -84.0 else (0.4 if f.pos.x < -88.0 else 0.0), -1.0 if f.vel.y < 0.0 and not f.fast_falling and f.pos.y > 10.0 else 0.0)}
		was = f.state; t.hold(0, n); t.run(1)
		if f.dead: break
	t.check(catches <= 5, "%d catches without landing" % catches)
	for k in range(1, inv.size()): t.check(inv[k] < inv[k - 1] or inv[k] == 0, "protection falls: %s" % [inv])
	return "protection %s" % [inv]

## No jump left: a jump press blocked every attack behind it for as long as the button was down.
func test_dead_jump_press_does_not_block(t: TestRig) -> void:
	for c: Array in [[{"jump": true, "attack": true}, "n_air"], [{"jump": true, "cstick": R}, "f_air"]]:
		t.start(["skip"]); t.put(0, 0, 90, 1); t.f().jumps_left = 0; t.hold(0, c[0]); t.run(3); t.same(t.f().move.get("id", ""), c[1], "same frame")
	t.start(["skip"]); t.put(0, 0, 150, 1); t.f().jumps_left = 0; t.tap(0, {"cstick": R}); t.run(28); t.tap(0, {"attack": true}); t.hold(0, {"jump": true}); t.run(10); t.same(t.f().move.get("id", ""), "n_air", "attack first, then a jump that is not there")

## Down and jump at once on a platform: she jumped, and then fell through the platform that she came down on.
func test_drop_then_jump_lands_again(t: TestRig) -> void:
	for wait in 2:
		t.start(["skip"], {"stage": "test_trio"}); t.put(0, 0, 54); t.hold(0, {"stick": D}); t.run_until(func() -> bool: return not t.f().grounded, 9); t.run(wait); t.hold(0, {"jump": true}); t.run(1); t.hold(0, {}); var rose := false
		for k in 120:
			t.run(1); rose = rose or t.f().pos.y > 60.0
			if t.f().grounded: break
		t.check(rose, "jumped"); t.near(t.f().pos.y, 54.0, 0.1, "comes down on the platform (jump %d frames later)" % wait)

## An attack that beats another one by more than 9% must go on and hit. It was used up by the clash.
func test_clank_winner_hits(t: TestRig) -> void:
	pair(t, 20.0); t.hold(0, {"cstick": R}); t.run(50); t.hold(0, {}); t.run(5); t.hold(1, {"attack": true}); t.run(1); t.hold(1, {}); t.run(10); t.same(t.events("clash").size(), 1, "they meet"); var h := t.events("hit"); t.same(h.map(func(e: Dictionary) -> int: return e.victim), [1], "only the jab loses")

## Hit out of a shield break: the shield stayed at zero and could not be raised for seven seconds.
func test_shield_comes_back_after_a_punish(t: TestRig) -> void:
	pair(t); t.hold(1, {"shield": true}); t.run(4); t.f(1).shield = 0.2; t.run(3); t.hold(1, {}); t.run(50); t.same(t.f(1).state, "shield_break", "dizzy"); t.put(0, t.f(1).pos.x - 11.0, 0, 1); t.tap(0, {"attack": true, "stick": Vector2(0.5, 0)}); t.run(8); t.check(not t.events("hit").is_empty(), "is hit"); t.near(t.f(1).shield, t.rule().shield_after_break, 1.0, "shield")

## Skip stands on her boot, one kick hits both: a push of the stick in the freeze put her in the middle of the stage.
func test_sdi_on_a_boot_that_is_gone(t: TestRig) -> void:
	pair(t, -60.0); off(t); var b: SimArticle = t.sim.articles[0]; t.put(0, b.pos.x, 12); t.run(20); t.check(t.f().grounded and t.f().surface >= SimStage.ARTICLE_BASE, "stands on it"); t.put(1, b.pos.x - 12.0, 0, 1)
	t.tap(1, {"attack": true, "stick": Vector2(0.5, 0)}); t.run_until(func() -> bool: return t.f().hitlag > 0, 12); t.check(t.f().hitlag > 0, "hit"); var x := t.f().pos.x; t.run(1); t.hold(0, {"stick": R}); t.run(1); t.near(t.f().pos.x, x, 2.0, "moved by the stick from %.0f" % x)

## Two hits in one frame: the weaker one came last and took back a KO launch.
func test_strongest_of_two_hits_counts(t: TestRig) -> void:
	for order in 2:
		Dummy.data(); t.start(["skip", "skip", "test_c"], {"teams": [0, 0, 1]}); var s := order; var j := 1 - order; t.put(s, 0, 0, 1); t.put(j, 30, 0, -1); t.put(2, 16, 0, -1); t.f(2).percent = 90.0
		t.tap(s, {"cstick": R}); t.run(10); t.tap(j, {"attack": true}); t.run(8); var h := t.events("hit").filter(func(e: Dictionary) -> bool: return e.victim == 2)
		if not t.check(h.size() == 2 and h[0].frame == h[1].frame, "two hits in one frame: %s" % [h.map(func(e: Dictionary) -> int: return e.frame)]): continue
		t.near(t.f(2).launch_kb, maxf(h[0].kb, h[1].kb), 0.01, "launch of the heavy, hit order %d" % order)

func test_parry_stops_two_at_once(t: TestRig) -> void:
	t.start(["skip", "skip", "skip"]); t.put(0, 0, 0, 1); t.put(1, 13, 0, -1); t.put(2, 26, 0, -1); t.hold(0, {"attack": true}); t.hold(2, {"attack": true}); t.run(1); t.hold(0, {}); t.hold(2, {}); t.hold(1, {"shield": true}); t.run(3)
	t.same(t.events("parry").size(), 2, "both parried"); t.check(t.events("block").is_empty(), "no shield stun")

## After the end nobody loses a stock any more.
func test_winner_keeps_the_stock(t: TestRig) -> void:
	t.start(["skip", "skip"], {"stocks": 1}); t.toss(0, Vector2(0, -150)); t.toss(1, Vector2(120, -132)); t.f(1).vel.y = -1.8; t.run(1); t.same(t.sim.winner, 1, "won"); t.run(91); t.same([t.sim.phase, t.f(1).stocks], ["done", 1], "stocks of the winner"); t.same(t.events("ko").size(), 1, "one KO")

## Both press on the same frame: the first one got no cinema.
func test_two_ultimates_at_once(t: TestRig) -> void:
	pair(t, 60.0); var seen := {}
	for i in 2: t.f(i).meter = 100.0; t.hold(i, {"attack": true, "special": true})
	t.run(1); t.hold(0, {}); t.hold(1, {})
	for k in 420:
		t.run(1)
		if not t.sim.cinema.is_empty(): seen[t.sim.cinema.owner] = seen.get(t.sim.cinema.owner, 0) + 1
	t.same(seen.keys().size(), 2, "each has a cinema"); t.near(seen.get(0, 0), seen.get(1, 0), 1.0, "of the same length"); t.same(t.events("ult_end").size(), 2, "both end"); t.check(t.sim.articles.is_empty(), "nothing left"); t.same([t.f().state, t.f(1).state], ["idle", "idle"], "both free")

## Whistling while the boot was already on its way in: a second boot came in from outside, and the next Kick Off left it hanging in the air for ever.
func test_never_two_boots(t: TestRig) -> void:
	for wait in range(0, 26):
		pair(t, -70.0); off(t); t.tap(0, {"special": true}); t.run(8 + wait); t.f().go_free(); t.tap(0, {"special": true}); t.run(12); var n := t.sim.articles.size()
		if not t.check(n + (1 if t.f().vars.boot else 0) == 1, "%d boots on the stage, boot on: %s, second whistle after %d" % [n, t.f().vars.boot, wait]): return

## Three attacks meet: the first two threw each other back, then the first was compared with the third although its move was over (script error).
func test_three_attacks_meet(t: TestRig) -> void:
	t.start(["skip", "skip", "skip"]); t.put(0, 0, 0, 1); t.put(1, 26, 0, -1); t.put(2, 27, 0, -1)
	for i in 3: t.hold(i, {"attack": true, "stick": Vector2(0.5 if i == 0 else -0.5, 0)})
	t.run(1); for i in 3: t.hold(i, {})
	t.run(6); t.check(t.events("clash").size() >= 1, "they meet"); t.run(40); t.same([t.f().state, t.f(1).state], ["idle", "idle"], "all free again")

## Kick Off with the toe against the side of the stage: the boot flew through the inside of the stage for a second.
func test_boot_does_not_enter_the_stage(t: TestRig) -> void:
	for at: Vector2 in [Vector2(-86, -3), Vector2(-86, -12), Vector2(86, -20)]:
		pair(t); t.put(0, at.x, at.y, 1 if at.x < 0.0 else -1); t.tap(0, {"special": true}); var inside := 0
		for k in 120:
			if not t.sim.articles.is_empty() and t.sim.articles[0].pos.y < -0.5 and t.sim.articles[0].pos.y > -59.0 and absf(t.sim.articles[0].pos.x) < 78.0: inside += 1
			t.run(1)
		t.check(inside < 3, "%d frames inside, kicked from %s" % [inside, at])

## Boot off and below the stage: the lace pulled her into the wall, or she fell helpless although the boot was back on her foot. No way home from 20 u down.
func test_lace_recovery(t: TestRig) -> String:
	var out := []
	for c: Array in [[Vector2(95, -35), 0.0], [Vector2(-95, -35), 0.0], [Vector2(110, -20), -70.0], [Vector2(-110, -20), 70.0]]:      # her place, place of the boot
		var at: Vector2 = c[0]; var s := signf(at.x); t.start(["skip", "skip"]); t.put(1, 0, 0, 1); t.f(1).invuln = 9999; t.put(0, -s * 20.0, 0, 1); off(t); t.f().kit.boot.pos.x = c[1]; t.put(0, at.x, at.y, int(-s)); t.f().jumps_left = 0; t.tap(0, {"special": true, "stick": U}); t.same(t.f().move.get("id"), "u_special_off", "lace")
		for k in 160:
			t.hold(0, {"special": true, "stick": Vector2(-s * 0.45, 0.88)} if t.f().state == "fall" and t.f().vars.boot and k % 2 == 0 else {"stick": Vector2(-s, 0)}); t.run(1)
			if t.f().grounded or t.f().ledge >= 0 or t.f().dead: break
		t.check(not t.f().dead and (t.f().grounded or t.f().ledge >= 0), "gets back from %s with the boot at %.0f: %s at %s" % [at, c[1], t.f().state, t.f().pos]); out.append(t.f().state)
	return ", ".join(out)

## The zoom of the last hit was wrong when the victim aimed for a corner of the blast zone: only nine angles were tried and she flew between two of them (b_air at 39,27 on The Open Palm, 161 to 164%). It also forgot the push during the freeze.
func test_final_hit_counts_the_push(t: TestRig) -> String:
	var zooms := 0; var lies := []
	for p4 in range(150 * 4, 190 * 4):
		var p := p4 * 0.25
		t.start(["skip", "skip"], {"stocks": 1, "stage": "open_palm"}); var v := t.f(1); t.put(0, 30, 0, 1); t.put(1, 39, 27, -1); v.percent = p; var hit := SimHits.make_hit(v.data.moves.b_air.hitboxes[0], "b_air"); hit.dir = -1.0; hit.at = v.center(); SimHits.strike(t.sim, t.f(), v, hit)
		if not t.sim.events.any(func(e: Dictionary) -> bool: return e.type == "final_hit"): continue
		zooms += 1
		for k in 140:
			t.hold(1, {"stick": (R if k % 2 == 0 else Vector2.ZERO) if v.hitlag > 1 else Vector2(0.970423, -0.241409)}); t.run(1)
			if v.dead or t.sim.phase != "fight" or v.hitstun <= 0: break
		if not v.dead and t.sim.phase == "fight": lies.append(p)
	t.check(zooms > 10, "only %d zooms" % zooms); t.check(lies.is_empty(), "no KO after the zoom at %s" % [lies]); return "%d zooms" % zooms

## The freeze showed the picture before the hit: the foot was still behind her while the other one already flew. Now the picture is the frame that hits, also on a shield.
func test_freeze_shows_the_frame_that_hits(t: TestRig) -> String:
	var seen := 0
	for id: String in ["jab1", "f_tilt", "u_tilt", "d_tilt", "f_heavy", "u_heavy", "d_heavy"]:
		for shield: bool in [false, true]:
			pair(t, 9.0)
			if shield: t.hold(1, {"shield": true}); t.run(8)
			SimMoves.start(t.sim, t.f(), id); t.run_until(func() -> bool: return t.f().hitlag > 0, 60)
			if not t.check(t.f().hitlag > 0, "%s did not land" % id): continue
			seen += 1; var want := float(t.f().move_frame)
			for k in t.f().hitlag: t.same([t.f().anim, t.f().anim_frame], [t.f().move.anim, want], "%s, tick %d of the freeze" % [id, k]); t.run()
	return "%d hits" % seen
