extends RefCounted
## Four Skips with random controls for a long time, and the time one tick takes.

func _soak(t: TestRig, frames: int, seed_: int, stage: String) -> Dictionary:
	var out := {"events": {}, "states": {}, "moves": {}, "matches": 1, "usec": 0, "worst": 0}; var g := RandomNumberGenerator.new(); g.seed = seed_; var ins := []
	for i in 4: ins.append(InputFrame.new())
	t.start(["skip", "skip", "skip", "skip"], {"seed": seed_, "stage": stage, "stocks": 4, "time_sec": 60}); var seen := {}; var poke := {"who": 0, "till": -1, "grab": false}
	for n in frames:
		Soak.shuffle(g, ins, t.sim)
		if n % 900 == 0: t.sim.fighters[(n / 900) % 4].meter = 100.0
		if n % 60 == 0:                                       # already hurt, and thrown back together now and then: random controls alone rarely meet
			for f in t.sim.fighters:
				if not f.dead and f.percent < 70.0: f.percent = 70.0
		if n % 240 == 120 and t.sim.phase == "fight":
			var a0 := t.sim.fighters[n / 240 % 4]; var b0 := t.sim.fighters[(n / 240 + 1) % 4]
			if a0.state == "idle" and b0.state in ["idle", "walk", "run", "crouch"] and a0.surface == 0 and b0.surface == 0: a0.pos.x = clampf(b0.pos.x - 9.0, -70.0, 70.0); a0.facing = 1; poke = {"who": a0.index, "till": n + 26, "grab": n / 240 % 3 != 0}
		if n < poke.till:                                     # and use it: a grab, or a mashed jab
			var pi: InputFrame = ins[poke.who]; pi.stick = Vector2.ZERO; pi.cstick = Vector2.ZERO; pi.shield = false; pi.special = false; pi.jump = false; pi.attack = not poke.grab and n % 4 < 2; pi.grab = poke.grab and n % 26 < 13
		var a := Time.get_ticks_usec(); t.sim.tick(ins); var d := Time.get_ticks_usec() - a; out.usec += d; out.worst = maxi(out.worst, d)
		for e in t.sim.events: out.events[e.type] = out.events.get(e.type, 0) + 1
		for f in t.sim.fighters: out.states[f.state] = out.states.get(f.state, 0) + 1; if not f.move.is_empty(): out.moves[f.move.id] = out.moves.get(f.move.id, 0) + 1
		var p := Soak.problem(t.sim, seen)
		if p != "": t.fails.append("seed %d, %s" % [seed_, p]); return out
		if t.sim.phase == "done": out.matches += 1; t.start(["skip", "skip", "skip", "skip"], {"seed": seed_ + n, "stage": stage, "stocks": 4, "time_sec": 60}); seen.clear()
	return out

func test_random_inputs(t: TestRig) -> String:
	var ev := {}; var mv := {}; var states := {}; var us := 0; var worst := 0; var total := 0; var matches := 0
	for s in 4:
		var stage := "open_palm" if s == 3 and FileAccess.file_exists("res://data/stages/open_palm.json") else "test_trio"
		var o := _soak(t, 8000, 100 + s, stage); us += o.usec; worst = maxi(worst, o.worst); total += 8000; matches += o.matches
		for k: String in o.events: ev[k] = ev.get(k, 0) + o.events[k]
		for k: String in o.moves: mv[k] = mv.get(k, 0) + o.moves[k]
		for k: String in o.states: states[k] = states.get(k, 0) + o.states[k]
	for k in ["hit", "block", "ko", "respawn", "launch", "double_jump", "dodge", "spawn", "despawn"]: t.check(ev.has(k), "never happened: " + k)      # the full list is in t_brawl
	return "%d ticks, %d matches, %.0f us a tick, worst %d us, %d hits, %d KOs, %d states" % [total, matches, us / float(total), worst, ev.get("hit", 0), ev.get("ko", 0), states.size()]

## CPU players fight for real: far more hits, shields and edge play than random controls give.
func test_cpu_matches(t: TestRig) -> String:
	if not ResourceLoader.exists("res://src/ai/cpu_player.gd"): return "skipped, no CPU player"
	if not (load("res://src/ai/cpu_player.gd") as GDScript).can_instantiate(): t.fails.append("src/ai/cpu_player.gd does not compile. Not a fault of the simulation: see docs/contracts/REQUESTS.md, gameplay to AI"); return ""
	var stage := "open_palm" if FileAccess.file_exists("res://data/stages/open_palm.json") else "test_trio"; var ev := {}; var ticks := 0; var ended := 0; var usec := 0
	for lv: Array in [[9, 9], [5, 5], [2, 8], [3, 5, 7, 9]]:
		var ids := []; ids.resize(lv.size()); ids.fill("skip"); t.start(ids, {"seed": 40 + ended, "stage": stage, "stocks": 3, "time_sec": 90}); var cpus := []; var seen := {}
		for l: int in lv: cpus.append(CpuPlayer.new(l))
		for n in 5700:
			var ins := []; for i in cpus.size(): ins.append(cpus[i].decide(t.sim, i))
			var a := Time.get_ticks_usec(); t.sim.tick(ins); usec += Time.get_ticks_usec() - a; ticks += 1
			for e in t.sim.events: ev[e.type] = ev.get(e.type, 0) + 1
			var p := Soak.problem(t.sim, seen)
			if p != "": t.fails.append("levels %s, %s" % [lv, p]); return ""
			if t.sim.phase == "done": ended += 1; break
	t.same(ended, 4, "matches that end within stocks and time"); t.check(ev.get("hit", 0) > 150, "only %d hits" % ev.get("hit", 0))
	return "%d ticks, %.0f us a tick, %s" % [ticks, usec / float(ticks), ["hit", "block", "parry", "grab", "throw", "ko", "tech", "ledge_grab", "clash", "big", "ult_start", "ult_hit"].map(func(k: String) -> String: return "%s %d" % [k, ev.get(k, 0)])]
