extends SceneTree
## -- openers follow-ups victims [patch] : true strings, exact timing, dummy does nothing. For each percent: x = connects before the dummy is free, K = and puts it out
var g: TestRig
var push := Vector2.ZERO     # stick of the victim from the first hit on
const AIRS := ["n_air", "f_air", "b_air", "u_air", "d_air"]
const GAPS := {"d_tilt": 12.0, "u_tilt": 8.0, "f_tilt": 20.0, "n_special": 30.0, "n_air": 9.0, "jab1": 11.0, "d_special": -10.0, "dash_attack": 14.0}
const REACH := {"n_air": [-12, 12, -8, 20], "f_air": [0, 24, -10, 24], "u_air": [-10, 12, 6, 29], "b_air": [-20, 0, -6, 17], "d_air": [-4, 9, -8, 4]}
func begin_at(st: String, vic: String, pc: float) -> bool:
	g = TestRig.new(); g.start(["high_five", vic], {"stage": "open_palm"}); g.put(1, float(GAPS.get(st, 11.0)), 0, -1); g.put(0, 0, 0, 1); g.f(1).percent = pc
	if st.ends_with("_throw"):
		g.tap(0, {"grab": true}); if g.run_until(func() -> bool: return g.f(0).state == "grab_hold", 40) < 0: return false
		g.run(4); g.tap(0, {"stick": {"d_throw": Vector2(0, -1), "u_throw": Vector2(0, 1), "f_throw": Vector2(1, 0), "b_throw": Vector2(-1, 0)}[st]})
	elif st == "n_air": g.put(0, 0, 5, 1); g.f(0).set_state("fall"); g.f(0).vel = Vector2(0, -0.6); SimMoves.start(g.sim, g.f(0), "n_air")
	else: SimMoves.start(g.sim, g.f(0), st)
	g.hold(1, {"stick": push}); return g.run_until(func() -> bool: return not g.events("hit").is_empty(), 60) >= 0
func ready() -> bool: var f := g.f(0); return f.hitlag == 0 and (f.state in ["idle", "walk", "dash", "run", "fall"])
func one(st: String, fo: String, vic: String, pc: float) -> String:
	var got := "."; var air: bool = fo in AIRS; var plans := []
	if air:
		for how in ["full", "short"]:
			for at in [4, 5, 6, 8, 10, 12, 15, 18, 22]: plans.append([how, at])
	elif fo == "dash_attack": plans = [["dash", 2], ["dash", 4], ["dash", 6], ["dash", 9]]
	else: plans = [["stand", 0], ["run", 24.0], ["run", 18.0], ["run", 12.0]]
	for plan: Array in plans:
		if not begin_at(st, vic, pc): return "?"
		var n := g.events("hit").size()
		if g.run_until(ready, 80) < 0: continue
		g.hold(1, {"stick": push}); var v := g.f(1); var first: int = g.f(0).data.moves[fo].first_hit if fo != "n_special" else 15
		if v.hitstun < first + (plan[1] if air else 0) - 1: 
			if air: continue
			else: return got
		var dir := signf(v.pos.x - g.f(0).pos.x); var t := 0; var began := false
		while (v.hitstun > 0 or v.launch_pending) and g.events("hit").size() == n and t < 70:
			t += 1
			if air:
				var go := Vector2(dir if absf(v.pos.x - g.f(0).pos.x) > 4.0 else 0.0, 0)
				if t == 1: g.hold(0, {"stick": go, "jump": true})
				elif t == 3 and plan[0] == "short": g.hold(0, {"stick": go})
				elif t >= plan[1] and not began and not g.f(0).grounded: SimMoves.start(g.sim, g.f(0), fo); began = true; g.hold(0, {"stick": go})
				elif t > 3: g.hold(0, {"stick": go})
			elif not began and plan[0] == "dash":
				if t > plan[1]: SimMoves.start(g.sim, g.f(0), fo, int(dir)); began = true; g.hold(0, {})
				else: g.hold(0, {"stick": Vector2(dir, 0)})
			elif not began and (plan[0] == "stand" or absf(v.pos.x - g.f(0).pos.x) < plan[1]): SimMoves.start(g.sim, g.f(0), fo, int(dir)); began = true; g.hold(0, {})
			elif not began: g.hold(0, {"stick": Vector2(dir, 0)})
			g.run()
		if g.events("hit").size() > n:
			if g.run_until(func() -> bool: return v.dead or (v.hitstun <= 0 and v.hitlag <= 0 and not v.launch_pending), 140) >= 0 and v.dead: return "K"
			return "x"
	return got
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 3: load("res://tests/rv_patch.gd").apply(a[3])
	print("%-34s 0         50        100       150" % "")
	for st in a[0].split("+"):
		for fo in a[1].split("+"):
			for vic in a[2].split("+"):
				var line := ""
				for pc in range(0, 151, 5): line += one(st, fo, vic, pc)
				if line.count(".") < 31: print("%-34s %s" % ["%s > %s on %s" % [st, fo, vic], line])
	quit()
