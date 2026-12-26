extends SceneTree
const R := Vector2(1, 0); const L := Vector2(-1, 0); const U := Vector2(0, 1); const D := Vector2(0, -1)
func st(ids: Array, o := {}) -> TestRig: var t := TestRig.new(); var q := {"stage": "open_palm"}; q.merge(o, true); t.start(ids, q); return t
func arts(t: TestRig) -> String: return ", ".join(t.sim.articles.map(func(a: SimArticle) -> String: return "%s o%d %s lag%d hit%s" % [a.kind, a.owner, a.pos.round(), a.hitlag, not a.hit.is_empty()]))
func hits(t: TestRig) -> String: return ", ".join(t.events("hit").map(func(e: Dictionary) -> String: return "f%d %s %d>%d %.1f" % [e.frame, e.id, e.attacker, e.victim, e.damage]))
func _initialize() -> void:
	var t: TestRig
	# 5 High Five ultimate on last bolt
	for stocks in [3, 1]:
		t = st(["high_five", "skip"], {"stocks": stocks}); t.put(0, -20, 0, 1); t.put(1, 20, 0, -1); t.f().meter = 100; t.f(1).percent = 90; t.tap(0, {"attack": true, "special": true}); t.run(220); print("5 stocks ", stocks, " hits ", hits(t), " boom ", t.events("fx").filter(func(e): return e.name == "five_boom").map(func(e): return e.frame), " launch ", t.events("launch").map(func(e): return e.frame), " ko ", t.events("ko").map(func(e): return e.frame), " final ", t.events("final_hit").size())
	quit()
