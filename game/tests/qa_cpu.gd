extends SceneTree
## CPU matches measured, by hand: how long a core lasts, what does the damage, how they defend, and whether they move like people.
## godot --headless --path game -s res://tests/qa_cpu.gd -- <levels a,b> <matches> [seed] [fighters a,b] [stocks]
## A level "b" is the beginner of tests/beginner.gd instead of a CPU player.

const DODGE := ["spot_dodge", "roll_f", "roll_b", "air_dodge"]
const HELPLESS := ["hurt", "tumble", "held", "thrown", "down", "getup", "getup_roll", "tech", "tech_roll", "ledge_hang", "ledge_climb", "ledge_roll", "ledge_jump", "respawn", "dead", "entrance", "shield_break", "attack", "land", "special_fall", "clash", "grab_hold", "grab_release", "ledge_trump"]
var alive := 0; var kos := 0; var kop := []; var secs := []; var wins := {}; var dmg := {}; var used := {}; var by := {}; var fell := 0; var hits := {}
var guard := {"hit": 0, "block": 0, "parry": 0, "dodge": 0, "miss": 0}; var flips := 0; var free := 0; var idle := 0; var jumps := 0; var empty := 0; var chain := {}; var best := [0, 0.0, 0.0]; var big := {}; var same := 0; var events := {}; var why := {}; var caught := {}; var spent := {}
var out := {"hit out there": 0, "lost on the way back": 0}; var swings := {"hit": 0, "shield": 0, "parry": 0, "air": 0}; var punished := 0; var sides := {}

func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var lv := a[0].split(","); var n := int(a[1]); var sd := int(a[2]) if a.size() > 2 else 1; var ids := (a[3] if a.size() > 3 else "skip,skip").split(","); var stocks := int(a[4]) if a.size() > 4 else 3
	var t0 := Time.get_ticks_msec(); var ticks := 0
	for m in n: ticks += _match(lv, sd * 1000 + m, ids, stocks)
	_print(lv, n, ticks, Time.get_ticks_msec() - t0); quit()

func _match(lv: PackedStringArray, sd: int, ids: PackedStringArray, stocks: int) -> int:
	var sim := MatchSim.new(); var fs := []; var cp := []; var c := ids.size()
	for i in c:
		var l := lv[i % lv.size()]; fs.append({"id": ids[i], "palette": i, "team": i, "cpu_level": maxi(1, int(l))}); cp.append(load("res://tests/beginner.gd").new(sd + i) if l == "b" else CpuPlayer.new(int(l)))
	sim.setup({"seed": sd, "stage": "open_palm", "stocks": stocks, "time_sec": 600, "launch_rate": 1.0, "fighters": fs})
	var mem := []; var threat := []; var last := {}
	var missed := {}
	for i in c: mem.append({"side": 0, "at": -99, "air": {}, "combo": 0, "sum": 0.0, "from": 0.0, "id": "", "same": 0})
	while sim.phase != "done" and sim.frame < 40000:
		var ins := []; var pc := []; var mv := []
		for i in c: ins.append(cp[i].decide(sim, i)); pc.append(sim.fighters[i].percent); mv.append([sim.fighters[i].move.get("id", ""), sim.fighters[i].move_frame, sim.fighters[i].state, sim.fighters[i].hitlag])
		sim.tick(ins)
		if sim.phase != "fight": continue
		for i in c:
			var f: SimFighter = sim.fighters[i]; var q: Dictionary = mem[i]; var id: String = f.move.get("id", "")
			if not f.dead: alive += 1
			var other: SimFighter = sim.fighters[(i + 1) % c]; var how := _situation(sim, f, other); spent[how] = spent.get(how, 0) + 1
			if id != "" and (id != mv[i][0] or f.move_frame < mv[i][1]): used[id] = used.get(id, 0) + 1
			if f.grounded and f.state in ["idle", "walk", "dash", "run", "skid", "turn"]:
				free += 1; idle += 1 if f.state == "idle" else 0; if f.state == "idle" and cp[i] is CpuPlayer: var wy: String = "%s[%s%s]" % [cp[i].debug, cp[i]._mode, "" if cp[i]._q.is_empty() else " q"]; why[wy] = why.get(wy, 0) + 1
				var sx := 0 if absf(ins[i].stick.x) < 0.25 else int(signf(ins[i].stick.x))
				if sx != 0:
					if q.side == -sx and sim.frame - q.at <= 7: flips += 1
					q.side = sx; q.at = sim.frame
			if f.state != "hurt" and f.hitlag == 0 and q.combo > 0 and not (f.state in ["held", "thrown"]): _chain_end(q)
			if not q.air.is_empty():                                       # a jump has a reason: an attack, another floor, a dodge, or it was broken up
				if f.state in ["hurt", "ledge_hang", "held", "air_dodge"] or id != "": q.air = {}
				elif f.grounded: empty += 1 if f.surface == q.air.floor else 0; q.air = {}
		for e in sim.events:
			events[e.type] = events.get(e.type, 0) + 1
			match e.type:
				"jump": jumps += 1; mem[e.fighter].air = {"floor": sim.stage.below(e.at.x, e.at.y + 0.5).x}
				"swing":
					var f: SimFighter = sim.fighters[e.fighter]
					for v in sim.fighters:
						if v != f and not (mv[v.index][2] in HELPLESS) and mv[v.index][3] == 0 and absf(v.pos.x - f.pos.x) < 22.0 and absf(v.pos.y - f.pos.y) < 18.0 and not f.move.has("grab"): threat.append([f.index, v.index, sim.frame + maxi(3, int(f.move.get("last_hit", 0)) - int(f.move.get("first_hit", 0)) + 2)])
				"whiff":
					if _outside(sim.fighters[e.fighter].pos): swings["way home"] = swings.get("way home", 0) + 1      # a recovery move is no swing
					else: swings.air += 1; missed[e.fighter] = sim.frame
				"hit":
					if e.article < 0 and e.id != "pummel" and not String(e.id).ends_with("_throw"): swings.hit += 1
					if sim.frame - int(missed.get(e.victim, -999)) <= 30: punished += 1; missed.erase(e.victim)
					var id := str(e.get("id", "?")); dmg[id] = dmg.get(id, 0.0) + e.damage; hits[id] = hits.get(id, 0) + 1; last[e.victim] = [id, sim.frame, _outside(sim.fighters[e.victim].pos)]; if e.big: big.hit = big.get("hit", 0) + 1
					var q: Dictionary = mem[e.victim]; if q.combo == 0: q.from = pc[e.victim]
					q.combo += 1; q.sum += e.damage; q.same = q.same + 1 if q.id == id else 1; q.id = id; if id != "pummel" and id != "s_special": same = maxi(same, q.same)
					_judge(threat, e, "hit"); var c0: String = mv[e.victim][2] + (" " + mv[e.victim][0] if mv[e.victim][0] != "" else ""); if mv[e.victim][2] in ["idle", "walk", "dash", "run", "turn", "skid"] and cp[e.victim] is CpuPlayer: c0 = "FREE " + cp[e.victim].debug
					if mv[e.victim][2] != "hurt": caught[c0] = caught.get(c0, 0) + 1
				"block", "parry": swings["shield" if e.type == "block" else "parry"] += 1; _judge(threat, e, e.type)
				"big": big.swell = big.get("swell", 0) + 1
				"ko":
					kos += 1; kop.append(pc[e.victim]); sides[e.side] = sides.get(e.side, 0) + 1; var l: Array = last.get(e.victim, ["", -999, false]); if sim.frame - l[1] > 90: out["lost on the way back"] += 1
					elif l[2]: out["hit out there"] += 1
					var k: String = l[0] if sim.frame - l[1] < 240 else "fell"; by[k] = by.get(k, 0) + 1; last.erase(e.victim); _chain_end(mem[e.victim]); if k == "fell": fell += 1
		for i in range(threat.size() - 1, -1, -1):
			var h: Array = threat[i]
			if sim.fighters[h[1]].state in DODGE and sim.fighters[h[1]].invuln > 0: guard.dodge += 1; threat.remove_at(i)
			elif sim.frame > h[2] + 12: guard.miss += 1; threat.remove_at(i)
	secs.append(sim.frame / 60.0); var w := "level %s (%d)" % [lv[sim.winner % lv.size()], sim.winner] if sim.winner >= 0 else "nobody"; wins[w] = wins.get(w, 0) + 1
	return sim.frame

## Beside or below the stage, or on the ledge.
static func _outside(p: Vector2) -> bool: return absf(p.x) > 80.5 or p.y < -1.0

func _situation(sim: MatchSim, f: SimFighter, o: SimFighter) -> String:
	if f.dead or f.state == "respawn": return "out"
	if o.dead or o.state == "respawn" or o.invuln > 60: return "waiting for the other"
	if f.state in ["hurt", "tumble", "held", "thrown", "down"] or f.hitlag > 0: return "hit"
	if o.state in ["hurt", "tumble", "held", "thrown", "down"]: return "other is hit"
	if f.ledge >= 0 or absf(f.pos.x) > 81.0: return "off stage"
	if o.ledge >= 0 or absf(o.pos.x) > 81.0: return "other off stage"
	if f.state == "attack": return "attacking"
	return "free, %s" % ["near", "middle", "far"][0 if absf(f.pos.x - o.pos.x) < 25.0 else (1 if absf(f.pos.x - o.pos.x) < 60.0 else 2)]

func _judge(threat: Array, e: Dictionary, how: String) -> void:
	for i in threat.size():
		if threat[i][0] == e.attacker and threat[i][1] == e.victim: guard[how] += 1; threat.remove_at(i); return
func _chain_end(q: Dictionary) -> void:
	chain[q.combo] = chain.get(q.combo, 0) + 1
	if q.combo > best[0]: best = [q.combo, q.sum, q.from]
	big.worst = maxf(big.get("worst", 0.0), q.sum); q.combo = 0; q.sum = 0.0; q.id = ""; q.same = 0

func _print(lv: PackedStringArray, n: int, ticks: int, ms: int) -> void:
	kop.sort(); secs.sort(); var all := 0.0; for k in dmg: all += dmg[k]
	print("LEVELS %s: %d matches, %.0f / %.0f / %.0f s, wins %s, %.0f us a tick" % [",".join(lv), n, secs[0], secs[n / 2], secs[-1], wins, ms * 1000.0 / ticks])
	print("a core lasts %.0f s (time in play per fighter and KO), %d KOs at %s %%, %d fell by themselves, %.1f hits a minute each" % [alive / 60.0 / maxi(1, kos), kos, [kop[kop.size() / 10], kop[kop.size() / 2], kop[kop.size() * 9 / 10]].map(func(x: float) -> int: return int(x)) if not kop.is_empty() else [], fell, events.get("hit", 0) / (alive / 3600.0)])
	var away: int = out["hit out there"] + out["lost on the way back"]; print("KOs away from the stage: %d of %d = %.0f%% %s, sides %s" % [away, kos, 100.0 * away / maxi(1, kos), out, _top(sides)])
	print("swings on the stage: hit %d, shield %d, parry %d, air %d = %.0f%% hit; %d of the misses punished in 30 frames = %.0f%%" % [swings.hit, swings.shield, swings.parry, swings.air, 100.0 * swings.hit / maxi(1, swings.hit + swings.shield + swings.parry + swings.air), punished, 100.0 * punished / maxi(1, swings.air)])
	var one := 0; var all_c := 0; for k: int in chain: all_c += chain[k]; one += chain[k] if k == 1 else 0
	print("strings of one hit: %.0f%% of %d" % [100.0 * one / maxi(1, all_c), all_c])
	var g: float = guard.hit + guard.block + guard.parry + guard.dodge; print("defence: of %d attacks on somebody free, %.0f%% hit, %.0f%% on shield, %.0f%% parried, %.0f%% dodged (and %d swung past)" % [g, 100 * guard.hit / g, 100 * guard.block / g, 100 * guard.parry / g, 100 * guard.dodge / g, guard.miss])
	print("moving: %.1f quick turns back a minute, stands still %.0f%% of its free time on the ground, %.1f jumps a minute, %.0f%% of them for nothing" % [flips / (alive / 3600.0), 100.0 * idle / maxi(1, free), jumps / (alive / 3600.0), 100.0 * empty / maxi(1, jumps)])
	var top := _keys(why).slice(0, 14); print("stands still with in mind: ", ", ".join(top.map(func(k: String) -> String: return "%s %.0f%%" % [k, 100.0 * why[k] / maxi(1, idle)])))
	print("combos: %s, longest %d hits %.0f%% from %.0f%%, most damage %.0f%%, same move in a row %d" % [_top(chain, false), best[0], best[1], best[2], big.get("worst", 0.0), same])
	print("damage %: ", ", ".join(_keys(dmg).map(func(k: String) -> String: return "%s %.1f" % [k, 100.0 * dmg[k] / all])))
	var tot := 0.0; for k in spent: tot += spent[k]
	print("time %: ", ", ".join(_keys(spent).map(func(k: String) -> String: return "%s %.0f" % [k, 100.0 * spent[k] / tot]))); print("hit while: ", _top(caught).left(420)); print("KO by: ", _top(by)); print("hits / uses: ", ", ".join(_keys(used).map(func(k: String) -> String: return "%s %d/%d" % [k, hits.get(k, 0), used[k]])))
	var no := []; for k: String in FighterData.get_for("skip").moves: if not used.has(k): no.append(k)
	print("never used: ", no); print("events: ", _top(events), "  big ", big)
func _keys(d: Dictionary) -> Array: var k := d.keys(); k.sort_custom(func(x, y): return d[x] > d[y]); return k
func _top(d: Dictionary, by_value := true) -> String:
	var k := _keys(d) if by_value else d.keys(); if not by_value: k.sort()
	return ", ".join(k.map(func(x): return "%s %d" % [x, d[x]]))
