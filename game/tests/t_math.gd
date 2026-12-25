extends RefCounted
## Formula values of docs/research/03-mechanics.md.

func test_growth_factor(t: TestRig) -> void:
	var w := {62: 1.235, 75: 1.143, 85: 1.081, 100: 1.0, 110: 0.952, 125: 0.889, 135: 0.851}
	for k: int in w: t.near((CombatMath.knockback(100, 10, k, 0, 100) - 18.0) / (CombatMath.knockback(100, 10, 100, 0, 100) - 18.0), w[k], 0.0006, "weight %d" % k)
	# by hand: p 50, d 10: (5 + 25) * 1.4 + 18 = 60; * 1.0 + 30 = 90
	t.near(CombatMath.knockback(50, 10, 100, 30, 100), 90.0, 0.001, "knockback")
	t.near(CombatMath.set_knockback(40, 100, 20, 100), (1.0 + 20.0) * 1.4 + 18.0 + 20.0, 0.001, "set knockback")

func test_hitstun_table(t: TestRig) -> void:          # 1.7, column "new model"
	var k := {80.9: 31, 90.7: 34, 100.6: 35, 120.3: 38, 150.7: 43, 198.1: 49, 219.6: 53}
	for kb: float in k: t.same(CombatMath.hitstun(kb), k[kb], "hitstun at %.1f" % kb)
	t.same(CombatMath.hitstun(50.0), 19, "hitstun at 50")

func test_hitlag_table(t: TestRig) -> void:           # 3
	var k := {2: 7, 5: 9, 8: 11, 10: 12, 12: 13, 15: 15, 18: 17, 20: 19, 25: 22}
	for d: int in k: t.same(CombatMath.hitlag(d), k[d], "hitlag of %d" % d)
	var e := {2: 10, 5: 13, 8: 16, 10: 18, 12: 20, 15: 23, 18: 26, 20: 28, 25: 30}
	for d: int in e: t.near(CombatMath.hitlag(d, 1.0, 1.5), e[d], 1.0, "electric hitlag of %d" % d)

func test_angle_rule(t: TestRig) -> void:             # 1.5
	t.near(CombatMath.resolve_angle(361, 59, true), 0.0, 0.001, "weak on the ground"); t.near(CombatMath.resolve_angle(361, 88, true), 38.0, 0.001, "strong on the ground")
	t.near(CombatMath.resolve_angle(361, 30, false), 38.0, 0.001, "in the air"); t.near(CombatMath.resolve_angle(92, 30, true), 92.0, 0.001, "fixed angle")

func test_vertical_gravity(t: TestRig) -> void:       # 1.6
	t.near(CombatMath.vertical_gravity(78), 0.068208, 1e-6, "weight 78"); t.near(CombatMath.vertical_gravity(127), 0.084672, 1e-6, "weight 127")

func test_jump_numbers(t: TestRig) -> void:           # 11.7: [height, gravity] -> v0, launch_g, v4
	for r: Array in [[34, 0.115, 6.39, 1.143, 1.82], [34, 0.105, 6.44, 1.174, 1.74], [36, 0.095, 6.90, 1.297, 1.71], [36, 0.090, 6.92, 1.315, 1.66], [37, 0.075, 7.21, 1.418, 1.54], [38, 0.150, 7.05, 1.214, 2.19], [39, 0.120, 7.38, 1.348, 1.99]]:
		var v := FighterData.jump_speeds(r[0], r[1]); t.near(v.x, r[2], 0.011, "v0 for %d" % r[0]); t.near(v.y, r[3], 0.002, "launch_g for %d" % r[0]); t.near(v.x - 4.0 * v.y, r[4], 0.011, "v4 for %d" % r[0])

func test_shield_numbers(t: TestRig) -> void:         # 5.1 / 11.10: advantage on shield = stun - (total - hit frame)
	for r: Array in [["jab 1", 2.5, 1.0, 18, 3, -11], ["f tilt", 9, 1.0, 28, 7, -12], ["f smash", 16, 0.725, 48, 16, -21], ["u smash", 14, 0.725, 44, 11, -23], ["dash attack", 9, 1.0, 38, 8, -21]]:
		t.near(CombatMath.shieldstun(r[1], r[2]) - (r[3] - r[4]), r[5], 0.0, r[0])

func test_staling(t: TestRig) -> void:                # 6
	var r := SimRules.get_rules()
	t.near(CombatMath.stale_mult([], "a", r), 1.05, 1e-6, "fresh"); t.near(CombatMath.stale_mult(["a", "b", "a"], "a", r), 1.0 - 0.09 - 0.07635, 1e-6, "two of three")
	var q := []; q.resize(9); q.fill("a"); t.near(CombatMath.stale_mult(q, "a", r), 1.0 - 0.5305, 1e-4, "all nine")

func test_di_turns_at_most_ten_degrees(t: TestRig) -> void:
	t.near(CombatMath.di(0, Vector2(0, 1), 10), 10, 0.001, "across"); t.near(CombatMath.di(0, Vector2(1, 0), 10), 0, 0.001, "along"); t.near(CombatMath.di(90, Vector2(1, 0), 10), 80, 0.001, "up launch, stick right")

func test_rules_file_is_complete(t: TestRig) -> void: t.same(SimRules.get_rules().reload().size(), 0, "missing rules")

## KO percent of the weight-100 all-rounder's moves against itself, from the middle and from 10 u inside the ledge (11.10).
func test_ko_percents(t: TestRig) -> String:
	var d := Dummy.data(); var st := SimStage.load_id("test_flat"); var r := SimRules.get_rules(); var out := ""
	for k: String in Dummy.KO:
		var h := Dummy.hit(k); var c := SimPredict.ko_percent(st, d, r, h, 0.0); var e := SimPredict.ko_percent(st, d, r, h, 70.0); var w: Array = Dummy.KO[k]
		t.near(c, w[0], maxf(6.0, w[0] * 0.05), k + " from the middle"); t.near(e, w[1], maxf(6.0, w[1] * 0.05), k + " at the edge"); out += "%s %d/%d  " % [k, c, e]
	return out
