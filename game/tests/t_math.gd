extends RefCounted
## The formulas of the fight against numbers worked out apart from the game (from the values in docs/contracts/TUNING.md). Whoever changes rules.json changes these too.

func test_growth_factor(t: TestRig) -> void:
	var r := SimRules.get_rules(); var w := {62: 1.19, 80: 1.1, 100: 1.0, 110: 0.95, 135: 0.825}
	for k: int in w: t.near(CombatMath.weight_factor(k, r), w[k], 0.0001, "weight %d" % k)
	# by hand: p 50, d 10: 50 * (0.24 + 0.7) = 47; + 20 = 67; + 30 = 97
	t.near(CombatMath.knockback(50, 10, 100, 30, 100), 97.0, 0.001, "knockback"); t.near(CombatMath.knockback(80, 14.5, 80, 26, 106), 164.2664, 0.001, "light fighter")
	t.near(CombatMath.set_knockback(40, 80), 44.0, 0.001, "set knockback")

func test_hitstun_table(t: TestRig) -> void:
	var k := {30.0: 12, 50.0: 21, 75.9: 32, 80.9: 34, 100.6: 39, 120.3: 42, 150.7: 46, 198.1: 54, 260.0: 71}
	for kb: float in k: t.same(CombatMath.hitstun(kb), k[kb], "hitstun at %.1f" % kb)

func test_hitlag_table(t: TestRig) -> void:
	var k := {2: 6, 5: 8, 8: 10, 10: 12, 12: 13, 15: 15, 18: 17, 20: 19, 25: 22, 40: 28}
	for d: int in k: t.same(CombatMath.hitlag(d), k[d], "hitlag of %d" % d)
	var e := {2: 8, 8: 14, 15: 21, 25: 28}
	for d: int in e: t.same(CombatMath.hitlag(d, 1.0, SimRules.get_rules().electric_hitlag), e[d], "electric hitlag of %d" % d)

func test_auto_angle(t: TestRig) -> void:
	var a := CombatMath.AUTO_ANGLE
	t.near(CombatMath.resolve_angle(a, 50, true), 0.0, 0.001, "weak on the ground"); t.near(CombatMath.resolve_angle(a, 72, true), 18.0, 0.001, "half way"); t.near(CombatMath.resolve_angle(a, 95, true), 36.0, 0.001, "strong on the ground")
	t.near(CombatMath.resolve_angle(a, 30, false), 36.0, 0.001, "in the air"); t.near(CombatMath.resolve_angle(92, 30, true), 92.0, 0.001, "fixed angle")
	for w: Variant in ["auto", 361, 361.0]: t.near(FighterData.angle_of(w), a, 0.0, "written as %s" % w)

func test_vertical_gravity(t: TestRig) -> void:
	t.near(CombatMath.vertical_gravity(78), 0.0684, 1e-6, "weight 78"); t.near(CombatMath.vertical_gravity(127), 0.0831, 1e-6, "weight 127")

func test_jump_numbers(t: TestRig) -> void:           # the share of the height that the rules want is done after the frames they want
	var r := SimRules.get_rules()
	for q: Array in [[34, 0.115], [36, 0.09], [38, 0.14], [39, 0.12]]:
		var v := FighterData.jump_speeds(q[0], q[1]); var vy := v.x; var y := 0.0
		for k in r.jump_rise_frames: y += vy; vy -= v.y
		t.near(y, q[0] * r.jump_rise_share, 0.01, "height %d: the fast part" % q[0])
		while vy > 0.0: y += vy; vy -= q[1]
		t.near(y, q[0], 0.6, "height %d: the top" % q[0])

func test_shield_stun(t: TestRig) -> void:
	var r := SimRules.get_rules()
	for q: Array in [["jab", 2.2, 1.0, 4], ["tilt", 8, 1.0, 8], ["heavy", 14.5, r.shield_stun_heavy, 10], ["in the air", 12, r.shield_stun_air, 6]]: t.same(CombatMath.shieldstun(q[1], q[2]), q[3], q[0])

func test_staling(t: TestRig) -> void:
	var r := SimRules.get_rules()
	t.near(CombatMath.stale_mult([], "a", r), 1.0, 1e-6, "fresh"); t.near(CombatMath.stale_mult(["a", "b", "a"], "a", r), 0.80, 1e-6, "two of three")
	var q := []; q.resize(9); q.fill("a"); t.near(CombatMath.stale_mult(q, "a", r), 0.57, 1e-4, "never less than this")

func test_di_turns_by_the_part_across(t: TestRig) -> void:
	t.near(CombatMath.di(0, Vector2(0, 1), 12), 12, 0.001, "across"); t.near(CombatMath.di(0, Vector2(1, 0), 12), 0, 0.001, "along"); t.near(CombatMath.di(90, Vector2(1, 0), 12), 78, 0.001, "up launch, stick right")

func test_rules_file_is_complete(t: TestRig) -> void: t.same(SimRules.get_rules().reload().size(), 0, "missing rules")

## The weight-100 all-rounder of the test data against itself, from the middle and from 10 u inside the ledge: heavies end it first, the edge is always worse.
func test_ko_percents(t: TestRig) -> String:
	var d := Dummy.data(); var st := SimStage.load_id("test_flat"); var r := SimRules.get_rules(); var out := ""; var mid := {}
	for k: String in Dummy.HITS:
		var h := Dummy.hit(k); mid[k] = SimPredict.ko_percent(st, d, r, h, 0.0); var e := SimPredict.ko_percent(st, d, r, h, 70.0)
		t.check(e <= mid[k], k + ": the edge is not safer"); t.check(e > 45, "%s: not before 45%% at the edge: %d" % [k, e]); out += "%s %d/%d  " % [k, mid[k], e]
	for k: String in ["f_heavy", "u_heavy"]: t.check(mid[k] > 80 and mid[k] < 150, "%s ends it at %d%%" % [k, mid[k]])
	for k: String in ["n_air", "f_tilt", "u_throw"]: t.check(mid[k] > mid.f_heavy + 30, k + " is no heavy")
	return out
