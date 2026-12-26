extends SceneTree
var g: TestRig
func L() -> String: return "".join(g.f(0).vars.lamps.map(func(b: bool) -> String: return "|" if b else "."))
func act(id: String) -> void: SimMoves.start(g.sim, g.f(0), id); g.run_until(func() -> bool: return g.f(0).state != "attack" and g.f(0).hitlag == 0, 200)
func near(x: float, id: String) -> void: g.put(0, 0, 0, 1); g.put(1, x, 0, -1); g.f(1).percent = 0.0; act(id)
func fx() -> Array: return g.events("fx").filter(func(e): return str(e.name).begins_with("five")).map(func(e): return "%s%s" % [e.name, ("(%d)" % e.lamp) if e.has("lamp") else ""])
func _initialize() -> void:
	g = TestRig.new(); g.start(["high_five", "skip"], {"stage": "open_palm"}); g.run(2); print("rest: blade %.1f hilt %s lamps %s" % [g.f().vars.blade, g.f().vars.hilt, L()])
	# hilt and blade during moves
	var o := []
	for id in g.f().data.moves:
		if id in ["ultimate"] or id.ends_with("_five"): continue
		g.put(1, 78, 0, -1); g.put(0, -40, 0, 1); SimMoves.start(g.sim, g.f(0), id); g.run(3); o.append("%s %s%.1f" % [id, "" if g.f().vars.hilt else "no hilt ", g.f().vars.blade]); g.run(60)
		for e in g.events("hit"): print("   HIT ", e.id, " by ", e.attacker, " at ", e.at, " f ", e.frame)
		g.log.clear()
	print("blade in moves: ", ", ".join(o)); print("lamps after missing with everything: ", L())
	# a thing: the boot
	g.start(["high_five", "skip"], {"stage": "open_palm"}); g.put(0, -60, 0, 1); g.put(1, 0, 0, -1); g.tap(1, {"special": true}); g.run(110); var b: SimArticle = g.sim.articles[0]; print("boot at ", b.pos, " hurt ", b.hurt); g.put(1, 70, 0, -1); g.put(0, b.pos.x - 12.0, 0, 1); g.run(1); act("d_tilt"); print("d_tilt on the lying boot: kicked ", g.events("fx").any(func(e): return e.fighter == 0 and e.name == "skip_boot_kick"), " lamps ", L())
	g.start(["high_five", "skip"], {"stage": "open_palm"})
	near(12, "d_tilt"); print("d_tilt ", L()); near(20, "n_special"); g.run(20); print("beam ", L()); near(20, "f_heavy"); print("f_heavy ", L())
	g.put(1, 60, 0, -1); g.put(0, 0, 0, 1); act("d_special"); print("pose at three ", L()); act("d_special"); print("pose at four: ", L(), " missing ", g.f().vars.missing)
	g.put(0, 0, 0, 1); g.put(1, 11, 0, -1); g.tap(0, {"grab": true}); g.run(16); print("holding: hilt ", g.f().vars.hilt); g.tap(0, {"stick": Vector2(0, -1)}); g.run(60); print("throw ", L(), " swap ", g.f().kit.can_start(g.sim, g.f(), "f_heavy"))
	near(30, "f_heavy_five"); print("long blade spent ", L(), " ", fx())
	g.log.clear(); near(12, "d_tilt"); near(20, "n_special"); g.run(30); g.put(0, 0, 0, 1); g.put(1, 21, 0, -1); g.f(0).percent = 0; g.hold(1, {"cstick": Vector2(-1, 0)}); g.run(66); g.hold(1, {}); g.run(60); print("hit by Go Big ", L(), " ", fx())
	g.log.clear(); g.run(60); near(12, "d_tilt"); g.f(1).last_attacker = 0; g.f(1).last_attacked = g.sim.frame; g.toss(1, Vector2(0, -139)); g.run(20); print("own KO: ko events ", g.events("ko").size(), " ", L(), " ", fx())
	g.toss(0, Vector2(0, -139)); g.run(90); print("back after a fall ", L())
	quit()
