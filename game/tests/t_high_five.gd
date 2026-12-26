extends RefCounted
## High Five: the five lamps, the long blade, his specials and the ultimate. One test per rule of docs/kits/high_five/KIT.md.

const R := Vector2(1, 0); const L := Vector2(-1, 0); const U := Vector2(0, 1); const D := Vector2(0, -1)
const THROW := 0; const SPECIAL := 1; const HEAVY := 2; const AIR := 3; const QUICK := 4
const DARK := [false, false, false, false, false]; const FULL := [true, true, true, true, true]
const CHECK := ["jab1", "f_tilt", "u_tilt", "d_tilt", "f_heavy", "u_heavy", "d_heavy", "dash_attack", "n_air", "f_air", "b_air", "u_air", "d_air", "s_special", "u_special", "d_special"]

func pair(t: TestRig, gap := 11.0, line := DARK, foe := "test_c", o := {}) -> void:
	Dummy.data(); t.start(["high_five", foe], o); t.put(0, 0, 0, 1); t.put(1, gap, 0, -1); line_up(t, line)
func line_up(t: TestRig, line: Array, i := 0) -> void: t.f(i).kit.set_lamps(t.f(i), line)
func lamps(t: TestRig, i := 0) -> Array: return t.f(i).vars.lamps
func fx(t: TestRig, name: String) -> Array: return t.events("fx").filter(func(e: Dictionary) -> bool: return e.name == name)
func but(i: int) -> Array: var l := FULL.duplicate(); l[i] = false; return l
func go(t: TestRig, id: String, i := 0) -> void: SimMoves.start(t.sim, t.f(i), id)
## Frame of the match on which the first hit of a move lands after its press.
func first(t: TestRig, from: int, type := "hit") -> int: var h := t.events(type).filter(func(e: Dictionary) -> bool: return e.frame > from); return h[0].frame - from if not h.is_empty() else -1

# ---------- the roll call
func test_each_kind_lights_its_lamp(t: TestRig) -> void:
	pair(t, 9.0); t.tap(0, {"attack": true}); t.run(6); t.same(lamps(t), [false, false, false, false, true], "jab: quick"); t.same(fx(t, "five_lamp_on").size(), 1, "one event"); t.same([fx(t, "five_lamp_on")[0].lamp, fx(t, "five_lamp_on")[0].count], [QUICK, 1], "which lamp, how many")
	pair(t, 16.0); t.tap(0, {"cstick": R}); t.run(30); t.same(lamps(t), [false, false, true, false, false], "forward heavy: heavy")
	pair(t, 40.0); t.tap(0, {"special": true}); t.run(40); t.same(lamps(t), [false, true, false, false, false], "beam: special")
	pair(t, 5.0); t.put(0, 0, 6, 1); t.tap(0, {"attack": true}, 3); t.run(12); t.same(lamps(t), [false, false, false, true, false], "neutral air: air")
	pair(t, 11.0); t.tap(0, {"grab": true}); t.run(14); t.same(t.f().state, "grab_hold", "holds"); t.tap(0, {"attack": true}); t.run(20); t.same(lamps(t), DARK, "grab and pummel light nothing"); t.tap(0, {"stick": R}); t.run(30); t.same(lamps(t), [true, false, false, false, false], "throw: throw")
	# every attack belongs to exactly one kind
	var k: Dictionary = t.f().data.kit_data; var seen := {}
	for q: String in k.kinds: for id: String in k.calls[q]: t.check(not seen.has(id) and t.f().data.moves.has(id), "%s is in one kind and exists" % id); seen[id] = q
	for id: String in t.f().data.moves:
		var m: Dictionary = t.f().data.moves[id]
		if (not m.hitboxes.is_empty() or m.has("throw") or m.has("spawn")) and not id.ends_with("_five"): t.check(seen.has(id), id + " has a kind")

func test_same_kind_again_does_nothing(t: TestRig) -> void:
	pair(t, 9.0); t.tap(0, {"attack": true}); t.run(40); t.put(0, 0, 0, 1); t.put(1, 9, 0, -1); t.tap(0, {"attack": true, "stick": Vector2(0, -0.6)}); t.run(12); t.same(t.events("hit").size(), 2, "two hits"); t.same(fx(t, "five_lamp_on").size(), 1, "one lamp")

func test_shield_counts_but_not_for_the_fifth(t: TestRig) -> void:
	pair(t, 15.0); t.hold(1, {"shield": true}); t.run(12); t.tap(0, {"attack": true, "stick": Vector2(0.5, 0)}); t.run(30); t.same(t.events("block").size(), 1, "blocked"); t.same(lamps(t), [false, false, false, false, true], "lights quick")
	pair(t, 40.0); t.hold(1, {"shield": true}); t.run(12); t.tap(0, {"special": true}); t.run(40); t.same(t.events("block").size(), 1, "beam blocked"); t.same(lamps(t), [false, true, false, false, false], "lights special")
	pair(t, 15.0, but(QUICK)); t.same(t.f().vars.missing, QUICK, "one is missing"); t.hold(1, {"shield": true}); t.run(12); t.tap(0, {"attack": true, "stick": Vector2(0.5, 0)}); t.run(40); t.same(lamps(t), but(QUICK), "the fifth is not lit by a shield")
	pair(t, 40.0, but(SPECIAL)); t.hold(1, {"shield": true}); t.run(12); t.tap(0, {"special": true}); t.run(60); t.same(lamps(t), but(SPECIAL), "nor by a blocked beam")
	pair(t, 15.0, but(QUICK)); t.tap(0, {"attack": true, "stick": Vector2(0.5, 0)}); t.run(12); t.same(lamps(t), FULL, "but by a clean hit"); t.same(fx(t, "five_ready").size(), 1, "and he says so"); t.same(t.f().vars.missing, -1, "nothing is missing")

func test_parry_lights_nothing(t: TestRig) -> void:
	pair(t, 15.0); t.tap(0, {"attack": true, "stick": Vector2(0.5, 0)}); t.run(5); t.hold(1, {"shield": true}); t.run(50); t.same(t.events("parry").size(), 1, "parried"); t.same(lamps(t), DARK, "no lamp")
	pair(t, 40.0); t.tap(0, {"special": true}); t.run_until(func() -> bool: return not t.sim.articles.is_empty() and t.sim.articles[0].pos.x > 26.0, 60); t.hold(1, {"shield": true}); t.run(50); t.same(t.events("parry").size(), 1, "beam parried"); t.same(lamps(t), DARK, "no lamp"); t.check(t.sim.articles.is_empty(), "beam is gone")

func test_things_light_nothing(t: TestRig) -> void:
	pair(t, 60.0, DARK, "skip"); t.put(0, -75, 0, 1); t.put(1, 40, 0, -1); t.tap(1, {"special": true}); t.run(130); t.check(t.sim.articles[0].vars.resting, "her boot lies there"); var x := t.sim.articles[0].pos.x; line_up(t, DARK); t.log.clear(); t.put(0, x - 13.0, 0, 1); t.put(1, 75, 0, -1); t.tap(0, {"attack": true, "stick": Vector2(0, -0.6)}); t.run(30); t.check(t.sim.articles.is_empty() or not t.sim.articles[0].vars.resting or absf(t.sim.articles[0].pos.x - x) > 1.0, "he has kicked it"); t.same(lamps(t), DARK, "no lamp")

# ---------- the long blade
## Slot, stick or right stick, first hit with the 6 frames in which the blade grows.
func test_long_blade(t: TestRig) -> void:
	for q: Array in [["f_heavy", {"cstick": R}, 25, 28.0], ["u_heavy", {"cstick": U}, 18, 14.0], ["d_heavy", {"cstick": D}, 16, 26.0], ["s_special", {"special": true, "stick": R}, 24, 62.0]]:
		pair(t, q[3], FULL); var from := t.sim.frame; t.tap(0, q[1]); t.same(t.f().move.get("id"), q[0] + "_five", q[0] + " becomes the long one"); t.same(lamps(t), FULL, "still lit in the wind-up")
		t.run_until(func() -> bool: return fx(t, "five_spent").size() > 0, 60); t.same(t.sim.frame - from, q[2], q[0] + ": first active frame"); t.same(lamps(t), DARK, "all dark on it"); t.near(t.f().vars.blade, 1.0, 0.001, "blade is full"); t.same(fx(t, "five_grow").size(), 1, "one chord before it"); t.run(30); t.same(t.events("hit").size(), 1, q[0] + " hits at %.0f u" % q[3])
		t.same(lamps(t), DARK, "it lights nothing itself"); t.run(60); t.tap(0, q[1]); t.same(t.f().move.get("id"), q[0], "the next one is short again")
	for q: Array in [["f_tilt", {"attack": true, "stick": Vector2(0.5, 0)}], ["n_special", {"special": true}], ["d_special", {"special": true, "stick": D}]]: pair(t, 70.0, FULL); t.tap(0, q[1]); t.run(2); t.same(t.f().move.get("id"), q[0], "no long " + q[0]); t.run(70); t.same(lamps(t), FULL, "and it costs nothing")

func test_long_blade_missed_or_broken_up(t: TestRig) -> void:
	pair(t, 70.0, FULL); t.tap(0, {"cstick": R}); t.run(70); t.same([lamps(t), t.events("hit").size()], [DARK, 0], "a miss spends the line too")
	pair(t, 9.0, FULL); t.tap(0, {"cstick": R}); t.run(8); t.tap(1, {"attack": true}); t.run(20); t.same(t.events("hit").size(), 1, "hit in the wind-up"); t.same(lamps(t), FULL, "he keeps the line"); t.check(t.f().move.is_empty() or t.f().state != "attack", "the swing is lost")

func test_long_blade_has_no_charge(t: TestRig) -> void:
	pair(t, 70.0, FULL); t.hold(0, {"cstick": R}); t.run(90); t.same([t.events("charge").size(), t.events("big").size()], [0, 0], "neither charge nor Go Big"); t.same(fx(t, "five_spent").size(), 1, "it goes on by itself")

func test_tip_and_hand(t: TestRig) -> void:
	var tip := t.start(["high_five"]).dmg("f_heavy", 0, 1); var near := t.dmg("f_heavy"); pair(t, 10.0); t.tap(0, {"cstick": R}); t.run(30); t.near(t.last("hit").damage, near, 0.01, "close: weak"); pair(t, 20.0); t.tap(0, {"cstick": R}); t.run(30); t.near(t.last("hit").damage, tip, 0.01, "far: strong"); t.check(near < tip * 0.85, "about three quarters")
	for gap in [8.0, 30.0]: pair(t, gap, FULL); t.tap(0, {"cstick": R}); t.run(40); t.near(t.last("hit").damage, t.dmg("f_heavy_five"), 0.01, "long blade: the same at %.0f u" % gap)

# ---------- what puts the line out
func test_go_big_puts_the_line_out(t: TestRig) -> void:
	Dummy.data(); t.start(["high_five", "skip"]); t.put(0, 0, 0, 1); t.put(1, 13, 0, -1); line_up(t, but(THROW)); t.hold(1, {"cstick": L}); t.run_until(func() -> bool: return t.events("hit").size() > 0, 120); t.check(t.last("hit").big, "a Go Big kick"); t.same(lamps(t), DARK, "all dark"); t.same([fx(t, "five_lamps_out").size(), fx(t, "five_lamps_out")[0].count], [1, 4], "event with the number that went out")
	t.start(["high_five", "skip"]); t.put(0, 0, 0, 1); t.put(1, 13, 0, -1); line_up(t, but(THROW)); t.tap(1, {"cstick": L}); t.run(40); t.same([t.events("hit").size(), t.last("hit").big], [1, false], "a normal heavy"); t.same(lamps(t), but(THROW), "costs nothing")

func test_own_ko_puts_the_line_out(t: TestRig) -> void:
	pair(t, 15.0, but(THROW)); t.f(1).percent = 300.0; t.tap(0, {"attack": true, "stick": Vector2(0.5, 0)}); t.run_until(func() -> bool: return t.events("ko").size() > 0, 200); t.run(2); t.same(t.events("ko")[0].attacker, 0, "his KO"); t.same(lamps(t), DARK, "stands down"); t.same(fx(t, "five_stand_down").size(), 1, "once"); t.run(60); t.same(lamps(t), DARK, "and the move does not light its lamp again")
	Dummy.data(); t.start(["high_five", "test_c", "test_c"]); t.put(0, -60, 0, 1); t.put(1, 0, 0, 1); t.put(2, 9, 0, -1); line_up(t, but(THROW)); t.f(2).percent = 300.0; t.tap(1, {"cstick": R}); t.run_until(func() -> bool: return t.events("ko").size() > 0, 200); t.run(2); t.same([t.events("ko")[0].attacker, lamps(t)], [1, but(THROW)], "somebody else's KO costs nothing")

func test_lost_core_gives_two_back(t: TestRig) -> void:
	pair(t, 60.0); t.toss(0, Vector2(0, -200)); t.run(1); t.same(t.events("ko").size(), 1, "out"); t.run_until(func() -> bool: return t.f().state == "respawn", 90); t.same(lamps(t), [false, false, false, true, true], "comes back with air and quick"); t.same(fx(t, "five_lamp_on").size(), 2, "and shows it"); t.run(20); t.same(lamps(t).count(true), 2, "not more")
	pair(t, 60.0, but(HEAVY)); t.toss(0, Vector2(0, -200)); t.run(70); t.same(lamps(t), but(HEAVY), "with more than two he keeps what he had")
	pair(t, 60.0, [true, false, false, false, false]); t.toss(0, Vector2(0, -200)); t.run(70); t.same(lamps(t), [true, false, false, false, true], "one lit: one more")

func test_new_start_is_dark(t: TestRig) -> void:
	pair(t, 60.0, FULL, "test_c", {"practice": {}}); t.sim.practice.reset(); t.same(lamps(t), DARK, "training reset"); t.toss(0, Vector2(0, -200)); t.run(70); t.same(lamps(t).count(true), 2, "a fall in training"); t.sim.practice.reset(); t.same(lamps(t), DARK, "reset again"); t.run(40); t.same(lamps(t), DARK, "stays dark")
	pair(t, 60.0, FULL, "test_c", {"stocks": 1}); t.toss(0, Vector2(0, -200)); t.toss(1, Vector2(30, -200)); t.run(1); t.check(t.sim.sudden_death, "both out in one frame: sudden death"); t.same(lamps(t), DARK, "starts dark for everybody")

# ---------- specials
func test_guiding_light(t: TestRig) -> void:
	pair(t, 40.0); var from := t.sim.frame; t.tap(0, {"special": true}); t.run(14); var a := t.sim.articles[0]; t.same([t.sim.frame - from, a.kind, a.shot], [15, "palm_beam", true], "a shot on frame 15"); t.run(20); t.near(t.last("hit").damage, t.dmg("n_special"), 0.01, "tapped"); t.check(t.sim.articles.is_empty(), "one hit, then gone"); t.same(t.f().state, "attack", "he still stands there"); t.run(21); t.check(t.f().state != "attack", "54 frames in all")
	pair(t, 40.0, but(SPECIAL)); t.tap(0, {"special": true}); t.run(34); t.near(t.last("hit").damage, t.dmg("n_special") + 4.0, 0.01, "one more for each lit lamp"); t.same(t.events("spawn").size(), 1, "one beam")
	pair(t, 40.0); t.hold(0, {"special": true}); t.run(30); t.check(t.sim.articles.is_empty(), "held: waits"); t.near(t.f().vars.beam, 0.5, 0.03, "vars.beam grows"); t.run(60); t.near(t.last("hit").damage, t.dmg("n_special") + float(t.f().data.moves.n_special.hold.damage), 0.01, "goes off by itself after 40 frames"); t.same(t.events("spawn").size(), 1, "once")
	pair(t, 11.0); t.hold(0, {"special": true}); t.run(25); t.tap(1, {"attack": true}); t.run(60); t.same(t.events("spawn").size(), 0, "hit while he holds it: no beam"); t.near(t.f().vars.beam, 0.0, 0.001, "and nothing left of it")

func test_beam_ends(t: TestRig) -> String:
	var ends := []
	for held in [false, true]:
		pair(t, 78.0); t.put(0, -75, 0, 1); t.hold(0, {"special": held}); if not held: t.tap(0, {"special": true})
		var far := -99.0
		for k in 110: t.run(); for a in t.sim.articles: far = maxf(far, a.pos.x + a.radius)
		ends.append(far + 75.0); t.same(t.events("hit").size(), 0, "nothing at 150 u")
	t.near(ends[0], 65.0, 3.0, "tapped it ends"); t.near(ends[1], 75.0, 4.0, "held it ends")
	pair(t, 78.0, DARK, "test_c", {"stage": "test_flat"}); t.toss(0, Vector2(-100, -30)); t.f().facing = 1; t.f().vel = Vector2.ZERO; go(t, "n_special"); t.run(40); t.check(t.events("despawn").any(func(e: Dictionary) -> bool: return e.reason == "wall"), "the stage stops it")
	return "%.0f u tapped, %.0f u held" % ends

func test_sword_hand(t: TestRig) -> void:
	pair(t, 45.0); var from := t.sim.frame; t.tap(0, {"special": true, "stick": R}); t.run(40); t.same(first(t, from), 18, "runs in, cuts on 18"); t.near(t.last("hit").damage, t.dmg("s_special"), 0.01, "damage")
	pair(t, 10.0); from = t.sim.frame; t.tap(0, {"special": true, "stick": R}); t.run(40); t.same(first(t, from), 10, "somebody is close: cuts on 10")
	pair(t, -10.0); from = t.sim.frame; t.tap(0, {"special": true, "stick": R}); t.run(40); t.same(t.events("swing")[0].frame - from, 18, "behind him does not count"); t.check(t.f().pos.x > 25.0, "about 30 u: %.0f" % t.f().pos.x)
	pair(t, 70.0); t.put(0, -20, 40, 1); t.tap(0, {"special": true, "stick": R}); t.run(8); var y := t.f().pos.y; t.run(10); t.near(t.f().pos.y, y, 3.0, "does not fall while he dashes"); t.put(0, -20, 60, 1); t.f().air_used = {"s_special": 1}; line_up(t, FULL); t.tap(0, {"special": true, "stick": R}); t.check(t.f().state != "attack", "once per airtime, the long one too"); t.put(0, -20, 60, 1); t.f().air_used = {"s_special_five": 1}; line_up(t, DARK); t.tap(0, {"special": true, "stick": R}); t.check(t.f().state != "attack", "and the other way round")

func test_lift_off(t: TestRig) -> String:
	var xs := []; var top := 0.0
	for st: Vector2 in [U, Vector2(0.6, 0.8), Vector2(-0.6, 0.8), Vector2(0.2, 0.98)]:
		t.start(["high_five"]); t.put(0, 0, 0, 1); t.hold(0, {"special": true, "stick": st}); t.run(12); t.hold(0, {"stick": -st}); t.run_until(func() -> bool: return t.f().state != "attack", 60); xs.append(t.f().pos.x); top = maxf(top, t.f().pos.y); t.same(t.f().state, "special_fall", "then helpless")
		t.same(fx(t, "five_jet").size(), 1, "one jet")
	t.near(xs[0], 0.0, 2.0, "straight up"); t.near(xs[1], -xs[2], 2.0, "both sides alike"); t.check(xs[1] > 25.0, "32 degrees: %.0f u to the side" % xs[1]); t.check(xs[3] > 5.0 and xs[3] < xs[1], "in between"); t.run_until(func() -> bool: return t.f().grounded, 120); t.same([t.f().state, t.f().state_len], ["land", 26], "with landing lag")
	pair(t, 3.0); t.tap(0, {"special": true, "stick": U}); t.run(30); t.same(t.events("hit").size() >= 1, true, "hits at the feet")
	t.start(["high_five"], {"stage": "open_palm"}); t.toss(0, Vector2(105, -45)); t.f().facing = -1; t.f().jumps_left = 0; t.hold(0, {"special": true, "stick": Vector2(-0.6, 0.8)}); t.run(12); t.hold(0, {"stick": L}); t.run(60); t.check(t.f().ledge == 1 or t.f().grounded, "catches the ledge from 25 u out and 45 below")
	return "%.0f u high, %.0f u to the side" % [top, xs[1]]

func test_stand_tall(t: TestRig) -> void:
	pair(t, 70.0); t.tap(0, {"special": true, "stick": D}); t.run(42); t.same(lamps(t), DARK, "not before frame 44"); t.run(1); t.same(lamps(t), [false, false, false, false, true], "quick first"); t.same(fx(t, "five_burst")[0].lamp, QUICK, "the burst has shown which one")
	for want: int in [AIR, HEAVY, SPECIAL]: t.run(20); t.tap(0, {"special": true, "stick": D}); t.run(44); t.check(lamps(t)[want], "then lamp %d" % want)
	t.run(20); t.tap(0, {"special": true, "stick": D}); t.run(60); t.same(lamps(t), but(THROW), "never the fifth"); t.same(fx(t, "five_burst")[-1].lamp, -1, "and the burst says so")
	pair(t, 11.0); t.tap(0, {"special": true, "stick": D}); t.run(20); t.same(t.events("hit").size(), 0, "the front is open"); t.tap(1, {"attack": true}); t.run(50); t.same(lamps(t), DARK, "just touched: no lamp")
	pair(t, -10.0); t.tap(0, {"special": true, "stick": D}); t.run(20); t.same(t.events("hit").size(), 1, "hits behind him"); t.check(lamps(t)[SPECIAL], "and that is a special")
	pair(t, 70.0); t.put(0, 0, 70, 1); t.tap(0, {"special": true, "stick": D}); t.run(44); t.check(not t.f().grounded, "in the air"); t.same(lamps(t), DARK, "no lamp in the air")

# ---------- ultimate
func ult(t: TestRig, gap := 40.0, o := {}) -> void: pair(t, gap, DARK, "test_c", o); t.f().meter = 100.0; t.f(1).percent = 60.0; t.tap(0, {"attack": true, "special": true})

func test_ultimate(t: TestRig) -> void:
	ult(t); t.same(t.f().move.get("id"), "ultimate", "both buttons"); t.run(9); t.same([t.events("ult_start").size(), t.sim.cinema.get("owner")], [1, 0], "freezes the others"); t.hold(1, {"stick": L}); var x := t.f(1).pos.x; t.run(30); t.near(t.f(1).pos.x, x, 0.001, "the other one stands still"); t.hold(1, {}); t.run(49); t.same(t.events("hit").size(), 0, "nothing until 89"); t.run(1)
	t.same([t.f().move_frame, t.events("hit").size(), t.events("ult_hit").size()], [90, 1, 1], "the cut on 90"); t.near(t.last("hit").damage, float(t.f().data.moves.ultimate.stomp.damage), 0.01, "damage"); var cut := t.sim.frame; t.run_until(func() -> bool: return t.events("launch").size() > 0, 60)
	t.same([t.events("launch")[0].frame - cut, fx(t, "five_boom")[0].frame - cut], [34, 34], "launch and blast in the same frame"); t.run(40); t.same([t.events("ult_end").size(), t.sim.articles.size(), lamps(t)], [1, 0, DARK], "ends, blade is gone, no lamp"); t.check(t.f().state != "attack", "he is free")
	t.start(["high_five", "test_c"], {"stocks": 1}); t.put(0, 0, 0, 1); t.put(1, 40, 0, -1); t.f().meter = 100.0; t.f(1).percent = 200.0; t.tap(0, {"attack": true, "special": true}); t.run(89); cut = t.sim.frame; t.same(t.events("final_hit").size(), 1, "last core"); t.run_until(func() -> bool: return t.events("launch").size() > 0, 80); t.same([t.events("launch")[0].frame - cut, fx(t, "five_boom")[0].frame - cut], [34, 34], "the same on the last core")

func test_ultimate_turns_and_misses(t: TestRig) -> void:
	ult(t, -30.0); t.run(89); t.same(t.events("hit").size(), 0, "nothing behind him"); t.run(80); t.same([t.events("ult_end").size(), fx(t, "five_boom").size()], [1, 1], "ends without a hit")
	ult(t, -30.0); t.run(52); t.hold(0, {"stick": L}); t.run(4); t.hold(0, {}); t.run(33); t.same([t.f().facing, t.events("hit").size()], [-1, 1], "he can turn round")
	ult(t, -30.0); t.run(76); t.hold(0, {"stick": L}); t.run(13); t.same([t.f().facing, t.events("hit").size()], [1, 0], "not after 76")
	ult(t, 70.0); t.f(1).pos.x = 88.0; t.f(1).pos.y = 60.0; SimMotion.leave_ground(t.f(1)); t.f(1).set_state("fall"); t.run(89); t.same(t.events("hit").size(), 0, "88 u away: out of reach")
	pair(t, 30.0); t.put(0, 0, 60, 1); t.f().meter = 100.0; t.tap(0, {"attack": true, "special": true}); var y := t.f().pos.y; t.run(88); t.near(t.f().pos.y, y, 0.5, "in the air he stays where he is"); t.run(2); t.same(t.events("hit").size(), 0, "and somebody 60 u lower is safe"); t.run(100); t.same(t.events("ult_end").size(), 1, "ends")

## The clock of the blast belongs to the blade: whoever hits him after the cut does not stop it.
func test_ultimate_when_he_is_hit_or_out(t: TestRig) -> void:
	Dummy.data(); t.start(["high_five", "test_c", "test_c"]); t.put(0, 0, 0, 1); t.put(1, 40, 0, -1); t.put(2, -10, 0, 1); t.f().meter = 100.0; t.tap(0, {"attack": true, "special": true}); t.run(89); var cut := t.sim.frame; t.same(t.events("hit").size(), 1, "cut"); t.run(3); t.tap(2, {"cstick": R}); t.run_until(func() -> bool: return t.events("hit").size() > 1, 30); t.same(t.last("hit").victim, 0, "a third one hits him"); t.run(60); t.same([fx(t, "five_boom")[0].frame - cut, t.events("launch").filter(func(e: Dictionary) -> bool: return e.victim == 1)[0].frame - cut], [34, 34], "blast and launch on time"); t.same([t.events("ult_end").size(), t.sim.articles.size()], [1, 0], "and it ends")
	ult(t); t.run(95); t.toss(0, Vector2(0, -200)); t.run(1); t.same([t.events("ko").size(), t.events("ult_end").size(), t.sim.articles.size()], [1, 1, 0], "he is out between cut and blast: blade gone, over"); t.run(120); t.same(t.events("launch").size(), 1, "the other one still flies"); t.same(t.events("ult_end").size(), 1, "only one end")
	ult(t); t.run(80); t.sim.remove_article(t.sim.articles[0], "test"); t.run(20); t.same([t.events("hit").size(), t.events("ult_end").size()], [0, 1], "somebody took the blade: it is over"); t.run(60); t.check(t.f().state != "attack", "and he is free")
	ult(t, 40.0, {"practice": {}}); t.run(82); t.sim.practice.reset(); t.run(1); t.same([t.sim.articles.size(), t.f().kit.ult, t.f().state], [0, {}, "idle"], "training reset in the middle"); t.run(60); t.same(t.events("hit").size(), 0, "nothing comes after it")

func test_two_ultimates_at_once(t: TestRig) -> void:
	t.start(["high_five", "high_five"]); t.put(0, -20, 0, 1); t.put(1, 20, 0, -1)
	for i in 2: t.f(i).meter = 100.0; t.hold(i, {"attack": true, "special": true})
	t.run(1); t.hold(0, {}); t.hold(1, {}); t.run(260); t.same([t.events("ult_start").size(), t.events("ult_end").size()], [2, 2], "one after the other, both end"); t.check(t.sim.cinema.is_empty() and t.sim.articles.is_empty(), "nothing is left"); t.check(t.events("hit").size() >= 1, "somebody is hit")

# ---------- edges
## Out in the middle of anything: nothing stays behind, and he comes back fresh.
func test_out_in_the_middle(t: TestRig) -> void:
	for q: Array in [["n_special", {"special": true}, 25], ["n_special", {"special": true}, 16], ["s_special", {"special": true, "stick": R}, 12], ["u_special", {"special": true, "stick": U}, 14], ["d_special", {"special": true, "stick": D}, 20], ["f_heavy_five", {"cstick": R}, 10], ["f_heavy", {"cstick": R}, 30], ["ultimate", {"attack": true, "special": true}, 78]]:
		pair(t, 70.0, FULL if q[0].ends_with("_five") else DARK); t.f().meter = 100.0 if q[0] == "ultimate" else 0.0; t.hold(0, q[1]); t.run(q[2] if q[0] != "ultimate" else 1); t.hold(0, {} if q[0] in ["ultimate", "u_special"] else q[1]); t.run(q[2] if q[0] == "ultimate" else 0); t.same(t.f().move.get("id"), q[0], "in " + q[0]); var had := lamps(t).count(true); t.hold(0, {})
		t.toss(0, Vector2(0, -200)); t.run(1); t.same(t.events("ko").size(), 1, "out in " + q[0]); t.run(80); t.same([t.f().state, t.f().vars.hilt, t.f().vars.beam], ["respawn", true, 0.0], q[0] + ": back, sword in hand"); t.near(t.f().vars.blade, 0.3, 0.001, "blade at rest"); t.same(lamps(t).count(true), maxi(2, had), q[0] + ": his lamps"); t.check(t.sim.articles.is_empty() and t.sim.cinema.is_empty(), q[0] + ": nothing left behind")

func test_beam_taken_by_others(t: TestRig) -> void:
	pair(t, 50.0); t.tap(0, {"special": true}); t.run(15); var a := t.sim.articles[0]; a.hitlag = 40; t.run(20); t.near(a.pos.x, a.prev_pos.x, 0.001, "somebody holds it: it waits"); t.sim.remove_article(a, "returned"); t.run(60); t.same([t.events("hit").size(), lamps(t)], [0, DARK], "somebody takes it: nothing happens")

func test_two_of_him(t: TestRig) -> void:
	t.start(["high_five", "high_five"]); t.put(0, 0, 0, 1); t.put(1, 9, 0, -1); t.tap(0, {"attack": true}); t.run(6); t.same([lamps(t), lamps(t, 1)], [[false, false, false, false, true], DARK], "each has his own line"); t.run(40); line_up(t, FULL); line_up(t, FULL, 1); t.put(0, 0, 0, 1); t.put(1, 24, 0, -1); t.hold(0, {"cstick": R}); t.hold(1, {"cstick": L}); t.run(2); t.hold(0, {}); t.hold(1, {}); t.run(40); t.same([lamps(t), lamps(t, 1)], [DARK, DARK], "both spend it"); t.same(t.events("clash").size() + t.events("hit").size() > 0, true, "the blades meet")

func test_what_the_view_reads(t: TestRig) -> void:
	pair(t, 70.0); var v := t.f().vars; t.run(1); t.near(v.blade, 0.3, 0.001, "at rest"); t.check(v.hilt, "sword in hand"); t.same(v.missing, -1, "nothing is close to full")
	t.tap(0, {"attack": true, "stick": Vector2(0.5, 0)}); t.run(6); t.near(v.blade, 0.5, 0.001, "short blade in a sword move"); t.run(40); t.tap(0, {"attack": true}); t.run(4); t.near(v.blade, 0.0, 0.001, "folded in for a fist"); t.check(v.hilt, "hilt stays"); t.run(40); t.tap(0, {"special": true}); t.run(5); t.check(not v.hilt, "open hand for the beam"); t.run(60)
	line_up(t, FULL); t.tap(0, {"cstick": R}); var grow := []
	for k in 24: t.run(); grow.append(v.blade)
	t.near(grow[0], 0.5, 0.001, "long blade starts short"); t.near(grow[-1], 1.0, 0.001, "and ends full"); var back := 0
	for k in range(1, grow.size()): back += 1 if grow[k] < grow[k - 1] - 0.001 else 0
	t.same(back, 0, "it only grows")

# ---------- numbers
## Marks of docs/contracts/TUNING.md: the forward heavy about 90% from the middle, nothing under 40% at the edge, 48 frames and 1.35 for a full charge.
func test_ko_marks(t: TestRig) -> String:
	var d := FighterData.get_for("high_five"); var st := SimStage.load_id("open_palm"); var r := SimRules.get_rules(); var low := [999, ""]; var fh := []
	for foe: String in ["skip", "high_five"]:
		var v := FighterData.get_for(foe); fh.append(SimPredict.ko_percent(st, v, r, d.moves.f_heavy.hitboxes[1], 0.0)); fh.append(SimPredict.ko_percent(st, v, r, d.moves.f_heavy.hitboxes[1], 75.0))
		for id: String in d.moves:
			var m: Dictionary = d.moves[id]; var all: Array = m.hitboxes.duplicate()
			for k in ["throw", "spawn", "stomp"]: if m.has(k): all.append(m[k])
			if m.has("charge"): t.same([m.charge.max, m.charge.mult], [48, 1.35], id + " charge")
			for h: Dictionary in all:
				var q := h.duplicate(); q.damage *= m.charge.mult if m.has("charge") else 1.0; if id == "n_special": q.damage += m.hold.damage + 5.0 * m.per_lamp
				var p := SimPredict.ko_percent(st, v, r, q, 75.0); if p < low[0]: low = [p, id + " on " + foe]
	t.near((fh[0] + fh[2]) * 0.5, 92.0, 8.0, "forward heavy from the middle, Skip and himself"); t.check(low[0] >= 40, "%s puts out at %d%% from the edge" % [low[1], low[0]]); return "f_heavy on Skip %d/%d, on himself %d/%d; earliest %d%% (%s)" % (fh + low)

## Nothing he throws at a shield is free: on the ground he is open for at least 12 frames, in the air for 5.
func test_everything_on_a_shield_has_a_price(t: TestRig) -> String:
	var out := []
	for q: Array in [["jab1", 8, 0, 12], ["jab3", 8, 0, 12], ["dash_attack", 14, 0, 12], ["f_tilt", 18, 0, 12], ["u_tilt", 8, 0, 12], ["d_tilt", 14, 0, 12], ["f_heavy", 20, 0, 12], ["u_heavy", 10, 0, 12], ["d_heavy", 15, 0, 12], ["s_special", 30, 0, 12], ["d_special", -10, 0, 12], ["f_heavy_five", 34, 0, 12], ["d_heavy_five", 28, 0, 12], ["s_special_five", 50, 0, 12], ["n_special", 60, 0, 12], ["n_air", 6, 7, 5], ["f_air", 14, 18, 5], ["b_air", -12, 9, 5], ["u_air", 6, 7, 5], ["d_air", 6, 20, 5]]:
		pair(t, q[1], DARK, "skip", {"practice": {}}); t.hold(1, {"shield": true}); t.run(12)
		if q[2] > 0: t.put(0, 0, q[2], 1); t.f().vel.y = -0.6
		go(t, q[0]); t.run(120); var e := t.last("advantage")
		if t.check(not e.is_empty() and e.on == "block" and e.id == q[0], q[0] + " meets the shield"): t.check(e.frames <= -q[3], "%s: %d on a shield" % [q[0], e.frames]); out.append("%s %d" % [q[0], e.frames])
	return ", ".join(out)

## The same search as in t_loops.gd with his moves: nothing hits four times in a row without a way out, nobody is out from 0%.
func test_no_loops(t: TestRig) -> String:
	var top := []; var g := RandomNumberGenerator.new(); g.seed = 11
	for id: String in CHECK:
		var most := [0, 0]
		for pct in [0, 25, 50, 80, 110]:
			var least := 99
			for push in 4:
				for way: String in ["jump", "dodge", "hit"]:
					if least <= maxi(most[0], 1): break
					var best := 0
					for style: Array in [[10, false, true], [16, true, true]]:
						if best >= 5 or (style[1] and not id.ends_with("_air")): continue
						var l := Looper.new(); l.pool = [id]; l.lead = style[0]; l.full = style[1]; l.dive = style[2]; best = maxi(best, chain(t, l, pct, -10.0, push, way, 14).n)
					least = mini(least, best)
			if least < 99 and least > most[0]: most = [least, pct]
		t.check(most[0] <= 3, "%s hits %d times in a row from %d%%" % [id, most[0], most[1]])
		if most[0] > 1: top.append("%s %d" % [id, most[0]])
	var hard := {"damage": 0.0, "hits": 0, "ids": []}; var hits := 0
	for k in 400:
		var l := Looper.new(); l.rng = g; l.pool = CHECK.duplicate(); l.pool.append_array(["jab2", "jab3", "grab"]); l.lead = [6, 10, 16][g.randi() % 3]; l.full = g.randf() < 0.4; l.dive = g.randf() < 0.7; var pct: float = [0.0, 0.0, 30.0, 60.0][k % 4]
		var c := chain(t, l, pct, [-10.0, 66.0][k / 4 % 2], g.randi() % 4, ["jump", "dodge", "hit"][g.randi() % 3], 0); hits = maxi(hits, c.hits); if c.damage > hard.damage: hard = c
		t.check(not (c.ko and pct == 0.0), "out from 0%% by %s" % [c.ids])
	t.check(hits <= 9, "%d hits without a gap" % hits); t.check(hard.damage <= 55.0, "%.0f%% without a gap: %s" % [hard.damage, hard.ids]); return "twice or more in a row: %s; longest string %d hits, most damage %.0f%% (%s)" % [", ".join(top), hits, hard.damage, "-".join(hard.ids)]

static func chain(t: TestRig, l: Looper, pct: float, x: float, push: int, way: String, still: int) -> Dictionary:
	t.start(["high_five", "skip"], {"stage": "open_palm"}); t.put(0, x - (9.0 if l.pool != ["dash_attack"] else 40.0), 0, 1); t.put(1, x, 0, -1); t.f(1).percent = pct; l.uses = 0
	var o := {"n": 0, "hits": 0, "damage": 0.0, "ids": [], "ko": false}; var seen := 0; var free := 0; var v := t.f(1)
	for k in 420:
		t.hold(0, l.controls(t.sim, 0, 1)); t.hold(1, Looper.escape(t.sim, 1, 0, push, way) if o.n > 0 else {}); t.run()
		for e: Dictionary in t.sim.events:
			if e.type == "hit" and e.victim == 1:
				o.hits += 1; free = 0; o.damage = v.percent - pct
				if l.uses != seen: seen = l.uses; o.n += 1; o.ids.append(l.last)
			elif e.type == "hit" or (e.type in ["block", "parry"] and e.victim == 1): return o
		if v.dead: o.ko = o.n > 0; return o
		if o.n > 0 and v.hitstun <= 0 and v.hitlag <= 0 and not v.launch_pending and not (v.state in ["held", "thrown"]): free += 1
		if free > still or (o.n == 0 and k > 90): break
	return o

# ---------- whole matches
## Four fighters with random controls, him against himself and Skip: no error, nobody stuck, and the same controls give the same match.
func test_random_inputs(t: TestRig) -> String:
	var marks := []; var ev := {}
	for run in 2:
		var g := RandomNumberGenerator.new(); g.seed = 77; var ins := []; for i in 4: ins.append(InputFrame.new())
		t.start(["high_five", "skip", "high_five", "skip"], {"seed": 9, "stage": "open_palm", "stocks": 0}); var seen := {}
		for n in 6000:
			Soak.shuffle(g, ins, t.sim)
			if n % 600 == 0: t.f(n / 600 % 4).meter = 100.0
			if n % 200 == 100: line_up(t, but(n / 400 % 5) if n % 400 == 100 else FULL, n / 800 % 2 * 2)
			t.sim.tick(ins); var p := Soak.problem(t.sim, seen)
			if p != "": t.fails.append(p); return ""
			if run == 0: for e in t.sim.events: var k: String = e.name if e.type == "fx" else e.type; ev[k] = ev.get(k, 0) + 1
		marks.append(t.sim.state_hash())
	t.same(marks[0], marks[1], "same controls, same match")
	for k in ["five_lamp_on", "five_ready", "five_grow", "five_spent", "five_jet", "five_burst", "five_boom", "ult_end"]: t.check(ev.has(k), "never happened: " + k)
	return "%d hits, %d KOs, %d lamps, %d long blades" % [ev.get("hit", 0), ev.get("ko", 0), ev.get("five_lamp_on", 0), ev.get("five_spent", 0)]

## He plays as a CPU opponent although he has no model yet.
func test_cpu_plays_him(t: TestRig) -> String:
	var ev := {}; var ends := 0
	for lv: Array in [[7, 7], [3, 5]]:
		t.start(["high_five", "skip"], {"seed": 21 + ends, "stage": "open_palm", "stocks": 2, "time_sec": 90}); var cpus := [CpuPlayer.new(lv[0]), CpuPlayer.new(lv[1])]; var seen := {}
		for n in 5700:
			t.sim.tick([cpus[0].decide(t.sim, 0), cpus[1].decide(t.sim, 1)]); for e in t.sim.events: var k: String = e.name if e.type == "fx" else e.type; ev[k] = ev.get(k, 0) + 1
			var p := Soak.problem(t.sim, seen)
			if p != "": t.fails.append(p); return ""
			if t.sim.phase == "done": ends += 1; break
	t.same(ends, 2, "matches that end"); t.check(ev.get("hit", 0) > 40 and ev.get("five_lamp_on", 0) > 5, "they fight: %d hits, %d lamps" % [ev.get("hit", 0), ev.get("five_lamp_on", 0)]); return "%d hits, %d lamps, %d full lines" % [ev.get("hit", 0), ev.get("five_lamp_on", 0), ev.get("five_ready", 0)]
