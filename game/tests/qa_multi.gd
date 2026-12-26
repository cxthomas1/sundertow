extends "res://tests/qa_base.gd"
## Several things at once: grabs, KOs, ultimates, four players, respawn.

const R := Vector2(1, 0); const L := Vector2(-1, 0); const U := Vector2(0, 1); const D := Vector2(0, -1)
func skips(t: TestRig, n := 2, o := {}) -> void: var ids := []; ids.resize(n); ids.fill("skip"); t.start(ids, o); for i in n: t.put(i, -60 + 40 * i, 0, 1)
func near2(t: TestRig, gap := 9.0) -> void: skips(t); t.put(0, 0, 0, 1); t.put(1, gap, 0, -1)

func qa_who_can_be_grabbed(t: TestRig) -> void:
	near2(t); t.f(1).invuln = 60; t.tap(0, {"grab": true}); t.run(14); t.same(t.events("grab").size(), 0, "not somebody who is protected")
	near2(t); t.put(1, 9, 6, -1); t.f(1).vel.y = 0.5; t.tap(0, {"grab": true}); t.run(9); t.same(t.events("grab").size(), 1, "somebody low in the air"); t.run(200); t.check(not (t.f(1).state in ["held"]), "and is let go")
	near2(t); t.put(1, 9, 26, -1); t.f(1).rise_frames = 0; t.f(1).vel.y = 1.0; t.tap(0, {"grab": true}); t.run(10); t.same(t.events("grab").size(), 0, "not somebody high up")
	near2(t); t.hold(1, {"shield": true}); t.run(4); t.hold(1, {"shield": true, "stick": D}); t.run(1); t.hold(1, {}); t.tap(0, {"grab": true}); t.run(9); t.same(t.events("grab").size(), 0, "not in a spot dodge")
	near2(t); t.f(1).set_state("down"); t.tap(0, {"grab": true}); t.run(9); t.same(t.events("grab").size(), 0, "not somebody who lies down")
	near2(t); t.hold(0, {"grab": true}); t.hold(1, {"grab": true}); t.run(1); t.hold(0, {}); t.hold(1, {}); t.run(12); t.same([t.f().state, t.f(1).state], ["grab_release", "grab_release"], "both at once: both slip"); t.run(30); t.same([t.f().grab_target, t.f(1).grab_target], [-1, -1], "nobody is held")
	near2(t); t.tap(0, {"grab": true}); t.run(7); t.same(t.f(1).state, "held", "caught"); t.f(1).percent = 0.0; t.run(120); t.check(t.f(1).grab_immune > 0 or t.f(1).state != "held", "time runs out"); t.put(0, 0, 0, 1); t.put(1, 9, 0, -1); t.f(1).grab_immune = 30; t.tap(0, {"grab": true}); t.run(9); t.same(t.events("grab").size(), 1, "not again within 60 frames")

func qa_chain_of_holds(t: TestRig) -> void:           # C grabs A who holds B; D hits the held one
	for v in 2:
		skips(t, 3); t.put(0, 0, 0, 1); t.put(1, 9, 0, -1); t.put(2, -9 if v == 0 else 22, 0, 1 if v == 0 else -1); t.tap(0, {"grab": true}); t.run(9); t.same(t.f(1).state, "held", "first hold")
		if v == 0: t.tap(2, {"grab": true}); t.run(8); t.same([t.f().state, t.f().grab_target, t.f(1).grabbed_by, t.f(2).grab_target], ["held", -1, -1, 0], "the grabber is grabbed, his victim is free"); t.check(t.f(1).state != "held", "free: %s" % t.f(1).state)
		else: t.tap(2, {"attack": true, "stick": L * 0.5}); t.run(7); t.same([t.f(1).grabbed_by, t.f().grab_target], [-1, -1], "a hit on the held one ends the hold"); t.check(t.f().state != "grab_hold", "and frees the grabber: %s" % t.f().state)
		t.run(250); for i in 3: t.check(not (t.f(i).state in ["held", "thrown", "grab_hold"]), "%d is stuck in %s" % [i, t.f(i).state])

func qa_grabber_or_victim_dies(t: TestRig) -> void:
	for who in 2:
		near2(t); t.tap(0, {"grab": true}); t.run(9); t.f(who).pos = Vector2(-300, 0); t.f(who).grounded = false; t.sim._blast(t.f(who)); t.same(t.f(who).dead, true, "dead"); t.run(3); t.same([t.f().grab_target, t.f(1).grabbed_by], [-1, -1], "hold is over"); t.run(120); t.check(t.f(1 - who).state in ["idle", "fall"], "the other one is free: %s" % t.f(1 - who).state)

func qa_two_kos_in_one_frame(t: TestRig) -> void:
	skips(t, 4, {"stocks": 1}); t.toss(0, Vector2(-250, 0)); t.toss(1, Vector2(250, 0)); t.run(1); t.same([t.events("ko").size(), t.sim.phase], [2, "fight"], "two out, two left"); t.toss(2, Vector2(0, -150)); t.toss(3, Vector2(0, -150)); t.run(1); t.same([t.sim.sudden_death, t.sim.phase], [true, "ready"], "last two together: sudden death"); t.same([t.f(0).dead, t.f(1).dead, t.f(2).dead, t.f(3).dead], [true, true, false, false], "only those two"); t.run(400); t.same([t.f(0).dead, t.f(1).dead], [true, true], "the others stay out"); t.toss(2, Vector2(0, -150)); t.run(100); t.same([t.sim.phase, t.sim.winner], ["done", 3], "decided")
	skips(t, 2, {"stocks": 2}); t.toss(0, Vector2(-250, 0)); t.toss(1, Vector2(250, 0)); t.run(1); t.same([t.f().stocks, t.f(1).stocks, t.sim.phase], [1, 1, "fight"], "both lose one, the match goes on"); t.run(100); t.same([t.f().state, t.f(1).state], ["respawn", "respawn"], "both come back")
	skips(t, 2, {"stocks": 0, "time_sec": 0}); t.toss(0, Vector2(-250, 0)); t.run(100); t.same([t.sim.phase, t.f().state], ["fight", "respawn"], "practice never ends")

func qa_respawn_protection(t: TestRig) -> void:
	for wait: int in [15, 150, SimRules.get_rules().respawn_platform + 20]:
		skips(t, 2); t.toss(0, Vector2(0, -200)); t.run(61); t.same(t.f().state, "respawn", "platform"); var hits := 0
		for k in wait:
			if t.f().state == "respawn": t.put(1, 0, 0); t.f(1).pos = t.f().pos + Vector2(-9, 0); SimMotion.leave_ground(t.f(1)); t.f(1).vel = Vector2.ZERO; t.hold(1, {"attack": k % 3 == 0})
			t.run(1)
		t.check(t.events("hit").is_empty(), "nobody is hit on the platform"); t.hold(1, {}); t.put(1, -70, 0); if t.f().state == "respawn": t.hold(0, {"stick": Vector2(0.6, 0)}); t.run(1); t.hold(0, {})
		var r := t.rule(); var want := maxi(r.respawn_invuln_min, r.respawn_invuln - mini(wait, r.respawn_platform) / 3); t.near(t.f().invuln, want, 22.0 if wait > r.respawn_platform else 3.0, "protection after %d frames of waiting" % wait)
	skips(t, 2); t.toss(0, Vector2(0, -200)); t.run(80); t.hold(0, {"jump": true}); t.run(2); t.check(t.f().state in ["jump", "double_jump"], "jumps off the platform: %s" % t.f().state); t.check(t.f().jumps_left >= 1 or t.f().state == "double_jump", "with a jump left")

func qa_ultimates(t: TestRig) -> String:
	skips(t, 4); t.f(0).meter = 100.0; t.f(1).meter = 100.0; t.f(2).meter = 100.0; t.tap(0, {"attack": true, "special": true}); t.run(4); t.tap(1, {"attack": true, "special": true}); t.run(100); t.tap(2, {"attack": true, "special": true}); var own := []; var most := 0
	for k in 700:
		t.run(1); most = maxi(most, t.sim.articles.size())
		if not t.sim.cinema.is_empty() and not own.has(t.sim.cinema.owner): own.append(t.sim.cinema.owner)
	t.same(t.events("ult_start").size(), 3, "three ultimates start"); t.same(t.events("ult_end").size(), t.events("ult_start").size(), "and all end"); t.check(t.sim.articles.is_empty(), "no shoe is left: %d" % t.sim.articles.size()); t.check(t.sim.cinema.is_empty(), "no freeze is left"); for i in 4: t.check(t.f(i).state in ["idle", "respawn", "fall"], "%d is free: %s" % [i, t.f(i).state]); t.check(not t.f(0).vars.has("aim"), "no target mark is left")
	return "%d shoes at once, cinemas in order %s" % [most, own]

func qa_ultimate_against_everything(t: TestRig) -> void: # the target dodges, hangs, is thrown, dead, on the respawn platform
	for s: String in ["ledge", "respawn", "held", "shield", "down", "dead"]:
		skips(t, 3); t.put(0, -20, 0, 1); t.f().meter = 100.0; t.put(1, 14, 0, -1); t.put(2, 70, 0, -1); t.tap(0, {"attack": true, "special": true}); t.run(145)
		match s:
			"ledge": t.put(1, 86, -6, -1); t.f(1).vel.y = -1.0; t.run(4)
			"respawn", "dead": t.toss(1, Vector2(0, -200)); t.f(1).respawn = 1 if s == "respawn" else 60
			"held": t.put(1, 14, 0, -1); t.put(2, 5, 0, 1); t.tap(2, {"grab": true})
			"shield": t.hold(1, {"shield": true})
			"down": t.f(1).set_state("down")
		t.run(260); t.check(t.sim.articles.is_empty() and t.sim.cinema.is_empty(), s + ": over"); for i in 3: t.check(not (t.f(i).state in ["held", "thrown", "attack", "hurt"]), "%s: %d is stuck in %s" % [s, i, t.f(i).state])

func qa_owner_of_the_ultimate_is_hit_early(t: TestRig) -> void:
	near2(t, 11.0); t.f().meter = 100.0; t.tap(1, {"attack": true, "stick": L * 0.5}); t.tap(0, {"attack": true, "special": true}); t.run(20); t.check(t.events("ult_start").is_empty(), "stopped before it starts"); t.check(t.sim.cinema.is_empty(), "nobody is frozen"); t.run(120); t.check(t.f().state in ["idle", "down", "fall", "tumble", "land"], "free again: %s" % t.f().state)

func qa_four_players_tick_cost(t: TestRig) -> String:
	skips(t, 4, {"stage": "open_palm", "stocks": 9}); var ps: Array[Brawler] = []; for i in 4: ps.append(Brawler.new(50 + i))
	var us := []; for k in 9000:
		var ins := []; for i in 4: ins.append(ps[i].decide(t.sim, i))
		var a := Time.get_ticks_usec(); t.sim.tick(ins); us.append(Time.get_ticks_usec() - a)
	us.sort(); var sum := 0; for x: int in us: sum += x
	t.check(sum / us.size() < 1000, "average under 1 ms"); return "average %.3f ms, median %.3f, 99%% %.3f, 99.9%% %.3f, worst %.3f ms" % [sum / 1000.0 / us.size(), us[us.size() / 2] / 1000.0, us[int(us.size() * 0.99)] / 1000.0, us[int(us.size() * 0.999)] / 1000.0, us[-1] / 1000.0]

## Two matches ticked in turn, one of them also restarted in between: nothing leaks from one into the other. Every variable is compared.
func qa_determinism_side_by_side(t: TestRig) -> String:
	var sims := [MatchSim.new(), MatchSim.new(), MatchSim.new()]; var ps := [[], [], []]; var cfg := {"seed": 9, "stage": "open_palm", "stocks": 3, "time_sec": 60, "ready": 10, "fighters": [{"id": "skip"}, {"id": "skip"}, {"id": "skip"}, {"id": "skip"}]}
	for s in 3: sims[s].setup(cfg); for i in 4: ps[s].append(Brawler.new((70 if s < 2 else 99) + i, 0.1))
	for k in 5000:
		for s in 3:
			var ins := []; for i in 4: ins.append(ps[s][i].decide(sims[s], i))
			sims[s].tick(ins)
		if k == 900: sims[2].setup(cfg)
		if sims[0].state_hash() != sims[1].state_hash() or (k % 25 == 0 and deep(sims[0]) != deep(sims[1])): t.check(false, "differs on tick %d" % k); return ""
	return "5000 ticks, last hash %d" % sims[0].state_hash()
static func deep(sim: MatchSim) -> String:
	var o := []
	for f in sim.fighters:
		for p in f.get_property_list():
			if p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and p.type != TYPE_OBJECT and not (p.name in ["boxes", "move", "state_data"]): o.append(f.get(p.name))
		for p in f.inp.get_property_list():
			if p.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and p.type != TYPE_OBJECT: o.append(f.inp.get(p.name))
	return str(o)

## The zoom on the last hit must never lie: after "final_hit" the victim tries everything (push during the freeze, DI, tech, jump, up special, air dodge) and must still be out.
func qa_final_hit_never_lies(t: TestRig) -> String:
	var g := RandomNumberGenerator.new(); g.seed = 77 + int(OS.get_environment("QA_SEED")); var n := 0; var slow := 0; var lies := []; var kos := 0; var ids := ["f_heavy", "u_heavy", "d_heavy", "b_air", "f_air", "u_air", "f_tilt", "b_throw", "dash_attack"]
	for k in 1400:
		var id: String = ids[k % ids.size()]; skips(t, 2, {"stocks": 1, "stage": "open_palm"}); var x := g.randf_range(-78, 78); var y: float = [0.0, 0.0, 27.0, 54.0, 30.0][g.randi() % 5]; var v := t.f(1); t.put(0, clampf(x - 9.0, -80, 80), 0, 1); t.put(1, x, y, -1); v.percent = g.randf_range(60, 230); if y == 30.0: SimMotion.leave_ground(v)
		var m: Dictionary = t.f().data.moves[id]; var h: Dictionary = m["throw"] if m.has("throw") else m.hitboxes[0]; var hit := SimHits.make_hit(h, id); hit.dir = -1.0 if g.randf() < 0.5 else 1.0; hit.at = v.center(); var us := Time.get_ticks_usec(); SimHits.strike(t.sim, t.f(), v, hit); slow = maxi(slow, Time.get_ticks_usec() - us); var fin: bool = t.sim.events.any(func(e: Dictionary) -> bool: return e.type == "final_hit"); var kb := v.launch_kb; var ang := v.launch_angle
		var di := Vector2.from_angle(g.randf() * TAU); var sdi := g.randf() < 0.7
		for j in 260:
			var c := {"stick": di}
			if v.hitlag > 1: c = {"stick": di if j % 2 == 0 or not sdi else Vector2.ZERO}
			elif v.hitstun <= 0: c = [{"jump": true, "stick": Vector2(-signf(v.pos.x), 0)}, {"special": true, "stick": U}, {"shield": true}, {"stick": Vector2(-signf(v.pos.x), 0)}][j / 2 % 4] if j % 2 else {}
			elif j % 9 == 0: c["shield"] = true
			t.hold(1, c); t.run(1); if t.sim.phase != "fight": break
			if v.grounded and v.hitstun <= 0: break
		var out: bool = v.dead or t.sim.phase in ["over", "done"]; kos += 1 if out else 0
		if fin: n += 1; if not out: lies.append("%s at %.0f,%.0f %.0f%% kb %.0f angle %.0f" % [id, x, y, v.percent, kb, ang])
	t.check(lies.is_empty(), "%d of %d zooms were wrong: %s" % [lies.size(), n, lies.slice(0, 5)]); return "%d zooms, %d KOs of 1400 hits, slowest hit %d us" % [n, kos, slow]
