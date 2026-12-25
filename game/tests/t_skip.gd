extends RefCounted
## Skip's boot, specials and ultimate.

const R := Vector2(1, 0); const L := Vector2(-1, 0); const U := Vector2(0, 1); const D := Vector2(0, -1)
func pair(t: TestRig, gap := 11.0, o := {}) -> void: Dummy.data(); t.start(["skip", "test_c"], o); t.put(0, 0, 0, 1); t.put(1, gap, 0, -1)
func boot(t: TestRig) -> SimArticle: return t.sim.articles[0] if not t.sim.articles.is_empty() else null
func off(t: TestRig) -> void: t.tap(0, {"special": true}); t.run(70)

func test_kick_off_hits_once(t: TestRig) -> void:
	pair(t, 40.0); t.tap(0, {"special": true}); t.run(50); var h := t.events("hit"); t.same(h.size(), 1, "one hit"); t.check(h[0].article >= 0, "by the boot"); t.near(h[0].damage, t.dmg("n_special") * 1.05, 0.01, "damage"); t.same(t.f().vars.boot, false, "boot is off"); t.run(60); t.check(boot(t).vars.resting, "lies on the stage at x %.0f" % boot(t).pos.x)
	var x := t.f(1).percent; t.tap(0, {"special": true}); t.same(t.f().move.get("id"), "n_special_off", "same button calls it back"); t.run(60); t.near(t.f(1).percent, x, 0.001, "does not hit on the way home"); t.same(t.f().vars.boot, true, "boot is on"); t.check(t.sim.articles.is_empty(), "nothing left behind")

func test_boot_off_stats(t: TestRig) -> void:
	pair(t, 60.0); off(t); var f := t.f(); t.same(f.vars.boot, false, "off"); t.same(f.jumps_left, 2, "one more jump"); t.near(f.stat("run", f.data.run), 2.3 * 1.12, 0.001, "faster")
	t.put(0, -40, 0, 1); t.put(1, -29, 0, -1); t.tap(0, {"attack": true, "stick": Vector2(0.5, 0)}); t.run(10); t.near(t.last("hit").damage, t.dmg("f_tilt") * 0.7 * 1.05, 0.02, "weaker kicks"); t.run(40)
	t.put(0, -40, 0, 1); t.put(1, -31, 0, -1); t.f().stale.clear(); t.tap(0, {"attack": true}); t.run(6); t.near(t.last("hit").damage, t.dmg("jab1") * 1.05, 0.01, "punches stay the same"); t.run(30)
	t.put(1, 70, 0); t.put(0, -40, 0, 1); t.hold(0, {"cstick": R}); t.run(80); t.near(t.f().big, 1.0, 0.001, "no Go Big"); t.same(t.events("big").size(), 0, "no swelling")

func test_boot_is_a_thing(t: TestRig) -> void:
	pair(t, -60.0); off(t); var b := boot(t); t.check(b.vars.resting, "rests"); t.put(0, b.pos.x, 25); t.hold(0, {}); t.run(40); t.check(t.f().grounded and t.f().pos.y > 5.0, "Skip can stand on it: y %.1f" % t.f().pos.y)
	t.put(1, b.pos.x, 25); t.run(40); t.near(t.f(1).pos.y, 0.0, 0.01, "others cannot"); t.put(0, -70, 0); t.put(1, b.pos.x - 9.0, 0, 1); t.tap(1, {"attack": true, "stick": Vector2(0.5, 0)}); t.f(1).set_state("idle"); t.hold(1, {"cstick": R}); t.run(8); t.hold(1, {}); t.check(not b.vars.resting and b.vel.x > 0.5, "an opponent kicks it away"); t.run(90); t.check(not t.sim.articles.is_empty() or t.f().vars.boot_wait > 0, "it lands or is lost")

func test_lost_boot_returns(t: TestRig) -> void:
	pair(t, -60.0); t.put(0, 74, 0, 1); t.tap(0, {"special": true}); t.run_until(func() -> bool: return t.sim.articles.is_empty() and t.f().vars.boot == false and t.sim.frame > 60, 400); t.run(1); t.check(t.f().vars.boot_wait > 0, "lost off stage"); var n := t.run_until(func() -> bool: return t.f().vars.boot, 500); t.near(n, 330, 45, "back about five seconds later")

func test_skipping_stone(t: TestRig) -> void:
	t.start(["skip"]); t.put(0, -70, 0, 1); t.tap(0, {"special": true, "stick": R}); t.run(62); t.check(t.f().pos.x > -10.0, "crosses the stage: %.0f u" % (t.f().pos.x + 70.0)); t.check(t.f().grounded or t.f().pos.y < 15.0, "stays low")
	pair(t, 12.0); t.f(1).percent = 0.0; t.tap(0, {"special": true, "stick": R}); t.run(62); var h := t.events("hit"); t.check(h.size() >= 2, "several hits: %d" % h.size()); t.check(h[-1].damage > h[0].damage, "each harder")
	t.start(["skip"]); t.put(0, 0, 60, 1); t.tap(0, {"special": true, "stick": R}); t.run(61); t.check(not t.f().grounded or true, ""); t.put(0, 0, 60, 1); t.f().air_used = {"s_special": 1}; t.tap(0, {"special": true, "stick": R}); t.check(t.f().move.get("id") != "s_special", "once per airtime")

func test_rocket_heel(t: TestRig) -> String:
	t.start(["skip"]); t.put(0, 0, 0, 1); t.tap(0, {"special": true, "stick": U}); var y := 0.0
	for k in 60: t.run(1); y = maxf(y, t.f().pos.y)
	t.check(y > 50.0 and y < 75.0, "rises %.0f u" % y); t.same(t.f().state, "special_fall", "then falls helpless"); t.run_until(func() -> bool: return t.f().grounded, 90); t.same([t.f().state, t.f().state_len], ["land", 24], "with landing lag"); return "%.0f u high" % y

func test_heel_drop(t: TestRig) -> void:
	pair(t, 30.0); t.put(0, 26, 60, 1); t.tap(0, {"special": true, "stick": D}); t.run(80); t.check(t.f().grounded, "lands"); var ids := t.events("move").map(func(e: Dictionary) -> String: return e.id); t.check(ids.has("d_special_land"), "with a shock wave"); t.check(not t.events("hit").is_empty(), "that hits")
	t.start(["skip"]); t.put(0, 120, 60, 1); t.tap(0, {"special": true, "stick": D}); t.run(90); t.check(t.f().state != "attack", "gives control back off stage")

func test_zip_and_fetch(t: TestRig) -> void:
	pair(t, -70.0); off(t); var b := boot(t); t.put(0, b.pos.x + 60.0, -20, -1); t.toss(0, Vector2(100, 20)); t.f().prev_pos = t.f().pos; t.tap(0, {"special": true, "stick": U}); t.same(t.f().move.get("id"), "u_special_off", "lace"); t.run(40); t.check(t.f().vars.boot, "zips to the boot and puts it on"); t.check(absf(t.f().pos.x - b.pos.x) < 14.0, "arrives there")
	pair(t, -70.0); off(t); b = boot(t); t.put(0, b.pos.x - 10.0, 0, 1); t.tap(0, {"special": true, "stick": D}); t.run(12); t.check(t.f().vars.boot, "hops into the boot")
	pair(t, -70.0); off(t); t.put(0, -75, 0, 1); t.tap(0, {"special": true, "stick": D}); t.run(12); t.check(not t.f().vars.boot, "too far: only a stomp")

func test_boot_resets_with_the_stock(t: TestRig) -> void:
	pair(t, -70.0); off(t); t.toss(0, Vector2(0, -200)); t.run(1); t.same(t.events("ko").size(), 1, "out"); t.check(t.sim.articles.is_empty(), "boot is gone"); t.run(62); t.same([t.f().vars.boot, t.f().state], [true, "respawn"], "new boot on the platform")

func test_ultimate(t: TestRig) -> void:
	pair(t, 40.0); t.f().meter = 100.0; t.f(1).percent = 30.0; t.tap(0, {"attack": true, "special": true}); t.same(t.f().move.get("id"), "ultimate", "both buttons"); t.near(t.f().meter, 0.0, 0.001, "meter is spent"); t.run(9); t.same(t.events("ult_start").size(), 1, "starts"); t.same(t.sim.cinema.get("owner"), 0, "freezes the others")
	t.hold(1, {"stick": R}); var x := t.f(1).pos.x; t.run(30); t.near(t.f(1).pos.x, x, 0.001, "the other one stands still"); t.run(12); t.check(t.sim.cinema.is_empty(), "freeze ends"); t.hold(1, {}); t.run(30); t.f(1).pos.x = t.f().vars.aim + 5.0; t.f(1).vel = Vector2.ZERO; t.run(80)
	t.same(t.events("ult_hit").size(), 1, "the shoe lands on somebody"); t.check(t.f(1).percent > 60.0, "hard"); t.run(60); t.same(t.events("ult_end").size(), 1, "ends"); t.check(t.sim.articles.is_empty(), "shoe is gone")
	pair(t, 40.0); t.f().meter = 100.0; t.tap(0, {"attack": true}); t.tap(0, {"special": true}); t.run(1); t.same(t.f().move.get("id"), "ultimate", "three frames apart is still together")
	pair(t, 40.0); t.f().meter = 99.0; t.tap(0, {"attack": true, "special": true}); t.check(t.f().move.get("id") != "ultimate", "not with 99")

func test_ultimate_aim_and_ko(t: TestRig) -> String:
	pair(t, 40.0); t.f().meter = 100.0; t.tap(0, {"attack": true, "special": true}); t.run(50); var a: float = t.f().vars.aim; t.hold(0, {"stick": L}); t.run(30); t.check(t.f().vars.aim < a - 40.0, "the stick moves the target")
	var d: FighterData = t.f().data; var s: Dictionary = d.moves.ultimate.stomp; var p := SimPredict.ko_percent(t.sim.stage, d, t.sim.rules, s, 0.0); t.check(p > 35 and p < 90, "KO percent from the middle: %d" % p); return "KO from %d%%" % p

## The animator keys this one from 0 to 200: the pose must keep counting while the others are frozen, and she stands braced when the shoe lands.
func test_ultimate_pose_clock(t: TestRig) -> void:
	pair(t, 40.0); t.f().meter = 100.0; t.tap(0, {"attack": true, "special": true}); var bad := 0; var hit_at := 0
	for k in 160:
		var f := t.f()
		if f.anim != "ultimate" or absf(f.anim_frame - f.move_frame) > 1.01: bad += 1
		if hit_at == 0 and not t.sim.articles.is_empty() and t.sim.events.any(func(e: Dictionary) -> bool: return e.type == "fx" and e.name == "skip_giant_stomp"): hit_at = f.move_frame
		t.run(1)
	t.same(bad, 0, "frames where the pose clock is off"); t.near(hit_at, 150, 1, "the shoe lands on the brace pose")
