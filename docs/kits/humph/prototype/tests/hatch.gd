extends SceneTree
const R := Vector2(1, 0); const L := Vector2(-1, 0); const U := Vector2(0, 1); const D := Vector2(0, -1)
func st(ids: Array, o := {}) -> TestRig: var t := TestRig.new(); var q := {"stage": "open_palm"}; q.merge(o, true); t.start(ids, q); return t
func out(n: String, t: TestRig) -> void: print(n, ": returned ", t.events("fx").filter(func(e): return e.name == "humph_return").size(), "  hits ", t.events("hit").map(func(e): return "%s %d>%d %.1f" % [e.id, e.attacker, e.victim, e.damage]), "  gone ", t.events("despawn").map(func(e): return e.kind + ":" + e.reason))
func _initialize() -> void:
	var base := "res://data/fighters/humph/"
	var d := FighterData.make("humph", JSON.parse_string(FileAccess.get_file_as_string(base + "fighter.json")), JSON.parse_string(FileAccess.get_file_as_string(base + "moves.json"))); var sk := FighterData.get_for("skip")
	print("loads: ", d.moves.size(), " moves; slots missing ", "jab1 jab2 jab3 dash_attack f_tilt u_tilt d_tilt f_heavy u_heavy d_heavy n_air f_air b_air u_air d_air grab dash_grab pummel f_throw b_throw u_throw d_throw getup_attack ledge_attack n_special s_special u_special d_special ultimate".split(" ").duplicate().size() - Array("jab1 jab2 jab3 dash_attack f_tilt u_tilt d_tilt f_heavy u_heavy d_heavy n_air f_air b_air u_air d_air grab dash_grab pummel f_throw b_throw u_throw d_throw getup_attack ledge_attack n_special s_special u_special d_special ultimate".split(" ")).filter(func(k): return d.moves.has(k)).size(), "; keys missing against Skip ", sk.raw.keys().filter(func(k): return not d.raw.has(k)))
	var t := st(["humph", "humph"]); t.put(0, 0, 0, 1); t.put(1, 45, 0, -1); t.tap(1, {"special": true}); t.run(6); t.tap(0, {"special": true, "stick": R}); t.run(60); out("ray shot", t)
	t = st(["humph", "high_five"]); t.put(0, 0, 0, 1); t.put(1, 50, 0, -1); t.tap(1, {"special": true}); t.run(9); t.tap(0, {"special": true, "stick": R}); t.run(60); out("palm beam", t)
	t = st(["humph", "skip"]); t.put(0, 0, 0, 1); t.put(1, 45, 0, -1); t.tap(1, {"special": true}); t.run(12); t.tap(0, {"special": true, "stick": R}); t.run(60); out("boot in flight (hurt)", t)
	t = st(["humph", "humph"]); t.put(0, 0, 0, 1); t.put(1, 45, 0, -1); t.hold(1, {"special": true}); t.run(34); t.hold(1, {}); t.run(16); t.tap(0, {"special": true, "stick": R}); t.run(60); out("flare (hurt)", t)
	t = st(["humph", "humph"]); t.put(0, 0, 0, 1); t.put(1, 14, 5, 1); t.hold(1, {"special": true, "stick": U}); t.run(1); t.tap(0, {"special": true, "stick": R}); t.hold(1, {"special": true, "stick": R}); t.run(40); out("jet flame", t)
	for n in [6, 14, 24]:
		t = st(["humph", "qualm"]); t.put(0, 0, 0, 1); t.put(1, 14, 0, -1); t.tap(1, {"special": true}); t.run(n); t.tap(0, {"special": true, "stick": R}); t.run(60); out("qualm neutral special, hatch after %d, articles %s" % [n, t.sim.articles.map(func(a): return a.kind)], t)
	t = st(["humph", "humph"], {"teams": [0, 0]}); t.put(0, 0, 0, 1); t.put(1, 45, 0, -1); t.tap(1, {"special": true}); t.run(6); t.tap(0, {"special": true, "stick": R}); t.run(60); out("own team shot", t)
	quit()
