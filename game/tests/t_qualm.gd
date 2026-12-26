extends RefCounted
## Qualm: the late light, hover, comet, lane, moonrise, ultimate, and what others can do to her things.

const R := Vector2(1, 0); const L := Vector2(-1, 0); const U := Vector2(0, 1); const D := Vector2(0, -1)
const SLOTS := "jab1 jab2 jab3 dash_attack f_tilt u_tilt d_tilt f_heavy u_heavy d_heavy n_air f_air b_air u_air d_air grab dash_grab pummel f_throw b_throw u_throw d_throw getup_attack ledge_attack n_special s_special u_special d_special d_special_off ultimate"
const REPEATED := ["dash_attack", "f_tilt", "u_tilt", "d_tilt", "f_heavy", "u_heavy", "d_heavy", "n_air", "f_air", "b_air", "u_air", "d_air", "n_special", "s_special", "u_special"]
const NEVER := ["jab1", "jab2", "jab3", "grab", "dash_grab", "pummel", "f_throw", "b_throw", "u_throw", "d_throw", "getup_attack", "ledge_attack", "d_special", "d_special_off", "ultimate"]

func pair(t: TestRig, gap := 60.0, foe := "test_c", o := {}) -> void: Dummy.data(); t.start(["qualm", foe], o); t.put(0, 0, 0, 1); t.put(1, gap, 0, -1)
func things(t: TestRig, kind := "echo", who := -1) -> Array: return t.sim.articles.filter(func(a: SimArticle) -> bool: return a.kind == kind and a.alive and (who < 0 or a.owner == who))
func light(t: TestRig, who := 0) -> SimArticle: var l := things(t, "echo", who); return l[0] if not l.is_empty() else null
func kit(t: TestRig, who := 0) -> Dictionary: return t.f(who).data.kit_data.echo
func fx(t: TestRig, n: String) -> Array: return t.log.filter(func(e: Dictionary) -> bool: return e.type == "fx" and e.name == "qualm_" + n)
func rings(t: TestRig) -> Array: return t.events("hit").filter(func(e: Dictionary) -> bool: return e.id == "echo")
## Light on her spot at x, then she stands at `to`. The other one is out of the way.
func leave(t: TestRig, x: float, to: float, face := 1) -> SimArticle:
	var p := t.f(1).pos; t.put(1, -76, 0); t.put(0, x, 0, 1); t.tap(0, {"special": true, "stick": D}); t.run(30); t.put(0, to, 0, face); t.put(1, p.x, 0, -1); t.log.clear(); return light(t)
func go(t: TestRig, id: String, who := 0) -> void: SimMoves.start(t.sim, t.f(who), id)

# ---------- data
func test_moves_are_complete(t: TestRig) -> void:
	var d := FighterData.get_for("qualm")
	for s: String in SLOTS.split(" "): t.check(d.moves.has(s), "no move " + s)
	for id: String in REPEATED: t.check(d.moves[id].has("echo"), id + " has no ring")
	for id: String in NEVER: t.check(not d.moves[id].has("echo"), id + " must not be repeated")
	for id: String in ["f_heavy", "u_heavy", "d_heavy"]: t.same([d.moves[id].charge.max, d.moves[id].charge.mult], [48, 1.35], id + ": charge as in TUNING.md")
	var raw := FileAccess.get_file_as_string("res://data/fighters/qualm/moves.json"); t.check(not raw.contains("361"), "the angle is called auto")

func test_guide_and_lengths(t: TestRig) -> void:
	var d := FighterData.get_for("qualm"); var read := func(n: String) -> Dictionary: return JSON.parse_string(FileAccess.get_file_as_string("res://data/fighters/qualm/%s.json" % n))
	var anims: Dictionary = read.call("anim").anims
	for id: String in d.moves:
		if FileAccess.file_exists("res://data/fighters/qualm/model.bin") or not anims.has(id): continue      # the animator owns the lengths once there is a model
		t.check(int(anims[id].len) >= int(d.moves[id].total), "the clip of %s is as long as the move" % id)
	for row: Dictionary in read.call("guide").rows: t.check(str(row.text).length() <= 36, "too long: " + row.text); t.check(d.moves.has(row.get("move", row.slot)) or anims.has(row.get("anim", "")), "no move and no animation: " + row.slot)
	var g := MoveGuide.rows("qualm").map(func(q: Dictionary) -> String: return q.slot)
	for slot: String in ["repeat", "d_special_off", "pull", "hover"]: t.check(slot in g, "MOVES page: no row " + slot)
	for id: String in read.call("ai").specials: t.check(d.moves.has(id), "ai.json: no move " + id)

## Marks of TUNING.md: the forward heavy ends it at about 90 from the middle, nothing under 40 at the edge, and no ring earlier than the blow it repeats.
func test_ko_percents(t: TestRig) -> String:
	var st := SimStage.load_id("open_palm"); var r := SimRules.get_rules(); var out := ""
	for foe: String in ["skip", "qualm"]:
		var v := FighterData.get_for(foe); var d := FighterData.get_for("qualm"); var h: Dictionary = d.moves.f_heavy.hitboxes[0]; var p := SimPredict.ko_percent(st, v, r, h, 0.0); t.near(p, 90, 5, "f_heavy from the middle against " + foe); out += "%s %d " % [foe, p]
		for id: String in d.moves:
			var m: Dictionary = d.moves[id]
			for q: Dictionary in m.hitboxes:
				if q.set_kb > 0.0: continue
				var full := q.duplicate(); full.damage *= m.charge.mult if m.has("charge") else 1.0; t.check(SimPredict.ko_percent(st, v, r, full, 75.0) >= 40, "%s puts %s out under 40%% at the edge" % [id, foe])
				if m.has("echo") and m.echo.get("set_kb", 0.0) == 0.0 and q == m.hitboxes[0]: var e: Dictionary = m.echo.duplicate(); FighterData._clean_hit(e); t.check(SimPredict.ko_percent(st, v, r, e, 0.0) >= SimPredict.ko_percent(st, v, r, q, 0.0), "the ring of %s puts out earlier than her blow" % id)
	return "f_heavy from the middle: " + out

## Her objects can not be hit, so a stretched arm is the price of the long moves.
func test_the_arm_can_be_hit(t: TestRig) -> void:
	for id: String in ["f_tilt", "f_heavy", "jab3", "grab"]:
		pair(t, 25.0, "skip"); go(t, id); var n: int = t.f().move.last_hit + 4 if t.f().move.last_hit > 0 else 14; t.f(1).invuln = n + 1; t.run(n - 1); t.f(1).invuln = 0; t.put(1, 21, 0, -1); t.f(1).set_state("idle"); go(t, "jab1", 1); t.run(4)
		t.check(t.events("hit").any(func(e: Dictionary) -> bool: return e.attacker == 1), "a jab from 21 u finds the arm of " + id)
	pair(t, 25.0, "skip"); t.put(1, 21, 0, -1); go(t, "jab1", 1); t.run(8); t.check(t.events("hit").is_empty(), "and nothing when she only stands")

# ---------- the light: sending
func test_tap_leaves_it_here(t: TestRig) -> void:
	pair(t); t.same(t.f().vars.echo, "ready", "with her"); t.tap(0, {"special": true, "stick": D}); t.same(t.f().move.get("id"), "d_special", "down special"); t.run(23); var a := light(t); t.check(a != null, "there is a light"); t.near(a.pos.x, 0.0, 0.01, "where she stood"); t.same([t.f().vars.echo, a.hit.is_empty(), a.shot], ["idle", true, false], "harmless, and no shot"); t.run(1); t.same(t.f().state, "idle", "free after 24 frames"); t.same([fx(t, "leave").size(), fx(t, "sent").size()], [1, 1], "leaves once")

func test_hold_sends_it_ahead(t: TestRig) -> void:
	pair(t, 30.0); t.hold(0, {"special": true, "stick": D}); t.run(20); t.check(t.f().state == "attack" and light(t).vel.x > 0.0 and t.f().pos.x == 0.0, "she stands still, it flies"); t.hold(0, {"special": true}); t.run(19); t.near(light(t).pos.x, 54.0, 0.01, "54 u at most"); t.run(1); t.same(t.f().state, "idle", "free after 39 frames"); t.check(t.events("hit").is_empty(), "went through somebody and hurt nobody"); t.near(light(t).vel.x, 0.0, 0.001, "stands")
	pair(t, -60.0); t.hold(0, {"special": true, "stick": D}); t.run(14); t.hold(0, {}); t.run(30); t.near(light(t).pos.x, 21.6, 0.01, "a shorter hold sends it less far")
	pair(t, -60.0); t.put(0, 0, 0, -1); t.hold(0, {"special": true, "stick": D}); t.run(45); t.near(light(t).pos.x, -54.0, 0.01, "the way she looks")
	pair(t, -60.0); t.toss(0, Vector2(60, 40)); t.hold(0, {"special": true, "stick": D}); t.run(45); t.check(light(t).pos.y > 25.0, "in the air it stays in the air: y %.0f" % light(t).pos.y)

func test_it_looks_at_her(t: TestRig) -> void:
	pair(t, -70.0); leave(t, 0, 30); t.run(1); t.same(light(t).facing, 1, "she is on the right"); t.put(0, -30, 0); t.run(1); t.same(light(t).facing, -1, "on the left")
	t.put(0, 2, 0, 1); t.run(1); t.same(light(t).facing, 1, "in it: the way she looks"); t.put(0, 2, 0, -1); t.run(1); t.same(light(t).facing, -1, "both ways")

# ---------- the light: repeating
func test_repeats_the_next_blow_once(t: TestRig) -> void:
	pair(t, 41.0); var a := leave(t, 54, 0); t.f(1).invuln = 20; go(t, "f_tilt"); var first: int = t.f().move.first_hit; t.run(first - 1); t.same(t.f().vars.echo, "loaded", "loads on the frame of her blow, hit or miss"); t.same([a.vars.move, a.vars.ring_in], ["f_tilt", 30], "everybody can see what comes and when"); t.near(a.vars.ring_at.x, -13.0, 0.01, "on her side")
	var n := t.run_until(func() -> bool: return t.f().vars.echo == "strike", 60); t.same(n, int(kit(t).delay), "30 frames later"); var h := rings(t); t.same(h.size(), 1, "one ring"); if h.is_empty(): return
	t.near(h[0].damage, t.f().data.moves.f_tilt.echo.damage, 0.01, "with the damage of the ring"); t.check(cos(deg_to_rad(h[0].angle)) < 0.0, "throws towards her"); t.same(t.f().hitlag, 0, "she does not freeze"); t.run(20)
	t.same([things(t).size(), t.f().vars.echo, t.f().vars.rest_of], [0, "rest", int(kit(t).rest_used)], "then it is gone"); go(t, "f_tilt"); t.run(60); t.same(rings(t).size(), 1, "and does not come again"); t.run(40); t.same(t.f().vars.echo, "ready", "home again")

func test_every_move_of_the_list_is_repeated(t: TestRig) -> void:
	for id: String in REPEATED:
		pair(t, 78.0); leave(t, -30, 0); if t.f().data.moves[id].air: t.toss(0, Vector2(0, 60)); t.f().facing = 1
		go(t, id); var at: int = t.f().kit.rings[id].at; t.run(at - 2); t.same(t.f().vars.echo, "idle", id + ": not yet"); t.run(2); t.same(t.f().vars.echo, "loaded", id + " loads"); t.run(60); t.same([fx(t, "load").size(), fx(t, "strike").size()], [1, 1], id + ": one ring")
	for id: String in ["jab1", "jab2", "jab3", "grab", "dash_grab", "getup_attack"]: pair(t, 78.0); leave(t, -30, 0); go(t, id); t.run(60); t.same(t.f().vars.echo, "idle", id + " leaves it alone")
	pair(t, 11.0); t.f(1).percent = 0; leave(t, 54, 0); t.put(1, 11, 0, -1); go(t, "grab"); t.run(12); t.same(t.f().state, "grab_hold", "holds"); t.tap(0, {"stick": R}, 2); t.run(50); t.check(not t.events("throw").is_empty() and light(t) != null and light(t).vars.state == "idle", "a throw leaves it alone")

func test_held_heavy_and_go_big(t: TestRig) -> void:
	pair(t, 78.0); leave(t, 54, 0); t.hold(0, {"cstick": R}); t.run(36); t.same([t.f().holding, t.f().vars.echo], [true, "idle"], "nothing while she holds"); t.hold(0, {}); t.run(12); t.same(t.f().vars.echo, "loaded", "counts from the release"); t.check(not t.f().go_big, "that was no Go Big")
	pair(t, 78.0); leave(t, 54, 0); t.hold(0, {"cstick": R}); t.run(62); t.hold(0, {}); t.run(12); t.check(t.f().go_big and t.f().move_frame >= t.f().move.first_hit, "Go Big"); t.same(t.f().vars.echo, "idle", "is never repeated"); t.run(60); t.same(light(t).vars.state, "idle", "the light still waits")

func test_ring_and_defence(t: TestRig) -> void:
	for way: String in ["shield", "parry", "dodge"]:
		pair(t, 41.0); leave(t, 54, 0); t.f(1).invuln = 14; go(t, "f_tilt"); t.run(t.f().move.first_hit + (10 if way == "shield" else (26 if way == "parry" else 22))); t.hold(1, {"shield": true}); t.run(2); if way == "dodge": t.hold(1, {"shield": true, "stick": D}); t.run(1); t.hold(1, {})
		t.run(20); t.same([rings(t).size(), t.events("block").size(), t.events("parry").size()], [0, 1 if way == "shield" else 0, 1 if way == "parry" else 0], way + " answers the ring"); t.same(t.f().state == "attack" or t.f().state == "idle", true, "she goes on")

func test_rests(t: TestRig) -> void:
	var k := FighterData.get_for("qualm").kit_data.echo as Dictionary
	pair(t); leave(t, 0, 40); t.tap(0, {"special": true, "stick": D}); t.same(t.f().move.get("id"), "d_special_off", "GO DARK"); t.run(5); t.same([things(t).size(), t.f().vars.rest_of, fx(t, "dark").size()], [0, int(k.rest_called), 1], "called back"); t.run(14); t.tap(0, {"special": true, "stick": D}); t.run(6); t.same([t.f().vars.echo, fx(t, "empty").size()], ["rest", 1], "nothing to call: the hand stays closed"); t.run(20); t.same(t.f().vars.echo, "ready", "home after 30 frames")
	pair(t); var a := leave(t, 0, 40); a.age = int(k.life) - 90; t.run(1); t.same(a.vars.left, 89, "the last frames can be seen"); t.run(88); t.same(t.f().vars.echo, "idle", "until the end"); t.run(1); t.same([t.f().vars.echo, t.f().vars.rest_of], ["rest", int(k.rest_called)], "goes home by itself after 6 s")
	pair(t, 78.0); leave(t, 54, 0); go(t, "f_tilt"); t.run(20); t.f().set_state("idle"); t.tap(0, {"special": true, "stick": D}); t.run(8); t.same([t.f().vars.echo, fx(t, "strike").size()], ["rest", 0], "a loaded one can be called back"); t.run(40); t.same(fx(t, "strike").size(), 0, "then there is no ring")
	pair(t, 78.0); leave(t, 54, 0); go(t, "f_tilt"); t.run_until(func() -> bool: return t.f().vars.echo == "strike", 60); t.f().set_state("idle"); go(t, "d_special_off"); t.f().move_frame = 5; t.run(5); t.same(t.f().vars.rest_of, int(k.rest_used), "a striking one can not: it is spent")

# ---------- the light: losing it
func test_breaking_it(t: TestRig) -> void:
	for id: String in ["f_tilt", "u_tilt", "d_tilt"]:
		pair(t, 78.0, "skip"); leave(t, 0, 40); t.put(1, -8, 0, 1); go(t, id, 1); t.run(14); t.same([things(t).size(), t.f().vars.rest_of, fx(t, "break").size()], [0, int(kit(t).rest_broken), 1], "one %s of Skip breaks it" % id)
	pair(t, 78.0, "skip"); leave(t, 0, 40); t.put(1, -10, 0, 1); go(t, "jab1", 1); t.run(8); t.same([things(t).size(), fx(t, "crack").size()], [1, 1], "one jab only cracks it"); t.check(light(t).vars.hp < light(t).vars.hp_max, "you can see it")
	pair(t, 78.0, "skip"); leave(t, 0, 40); t.put(1, -10, 0, 1)
	for k in 40: t.hold(1, {"attack": k % 4 < 2}); t.run()
	t.same(things(t).size(), 0, "a whole string of jabs breaks it")
	pair(t, 78.0, "skip"); leave(t, 0, 40); t.put(1, -40, 0, 1); go(t, "n_special", 1); t.run(40); t.same([things(t).size(), t.f().vars.rest_of], [0, int(kit(t).rest_broken)], "a flying boot breaks it, once through")
	pair(t); leave(t, 0, -8); go(t, "f_tilt"); t.run(14); t.same(things(t).size(), 1, "her own blow does not")
	pair(t, 78.0, "skip"); leave(t, 54, 0); go(t, "f_tilt"); t.run(16); t.put(1, 44, 0, 1); go(t, "f_tilt", 1); t.run(12); t.same([things(t).size(), fx(t, "strike").size()], [0, 0], "it can be broken while it loads: no ring")

func test_a_toppling_hit_takes_it(t: TestRig) -> void:
	pair(t, 78.0, "skip"); leave(t, 40, 0); t.put(1, 10, 0, -1); go(t, "jab1", 1); t.run(8); t.same(things(t).size(), 1, "a jab on her does not"); t.run(20); t.put(0, 0, 0, 1); t.put(1, 11, 0, -1); t.f().percent = 60.0; go(t, "f_heavy", 1); t.run(18); t.check(t.f().tumble, "she topples"); t.same([things(t).size(), t.f().vars.echo, t.f().vars.rest_of, fx(t, "lost").size()], [0, "rest", int(kit(t).rest_used), 1], "and the light goes")

func test_removed_by_others(t: TestRig) -> void:
	for when: String in ["idle", "loaded", "strike"]:
		pair(t, 78.0); leave(t, 54, 0); if when != "idle": go(t, "f_tilt"); t.run_until(func() -> bool: return t.f().vars.echo == when, 60)
		t.sim.remove_article(light(t), "eaten"); t.run(1); t.same([t.f().vars.echo, t.f().vars.rest_of], ["rest", int(kit(t).rest_broken)], "gone while " + when); t.run(130); t.same(t.f().vars.echo, "ready", "and home again")
	pair(t, 78.0); t.hold(0, {"special": true, "stick": D}); t.run(16); t.sim.remove_article(light(t), "eaten"); t.hold(0, {"special": true}); t.run(60); t.same([t.f().state, things(t).size()], ["idle", 0], "while it is being sent"); t.hold(0, {})

# ---------- hover
func test_hover(t: TestRig) -> String:
	pair(t, 70.0); t.hold(0, {"jump": true}); var tall := 0.0; var n := 0; var start := -1; var top_at := -1; var land := 0
	for k in 160:
		t.run(); if t.f().pos.y > tall: tall = t.f().pos.y; top_at = k
		if t.f().vars.hovering: n += 1; start = k if start < 0 else start
		if t.f().grounded and k > 10: land = k; break
	t.same(n, 48, "48 frames"); t.check(start - top_at >= 6 and start - top_at <= 8, "begins %d frames after the top" % (start - top_at)); t.same([fx(t, "hover").size(), fx(t, "hover_end").size()], [1, 1], "once"); t.run(20); t.check(t.f().grounded and t.events("jump").size() == 1, "the held button does not make her jump again"); t.same(t.f().vars.hover, 48, "full on the floor"); t.hold(0, {})
	pair(t, 70.0); t.hold(0, {"jump": true}); t.run(top_at + 5); t.hold(0, {}); var normal := t.run_until(func() -> bool: return t.f().grounded, 90) + top_at + 5; t.same(fx(t, "hover").size(), 0, "let go in time: a normal jump")
	return "%.0f u high, %d frames with it, %d without" % [tall, land, normal]

func test_hover_rules(t: TestRig) -> void:
	pair(t, 78.0); t.put(0, -70, 0, 1); t.hold(0, {"jump": true, "stick": R}); t.run_until(func() -> bool: return t.f().vars.hovering, 80); t.run(10); t.check(absf(t.f().vel.x) <= t.f().data.air_speed * 0.6 + 0.06, "slower: %.2f" % t.f().vel.x); t.near(t.f().vel.y, 0.0, 0.001, "stands on the air"); var y := t.f().pos.y
	t.hold(0, {"jump": true, "attack": true}); t.run(6); t.check(t.f().move.get("id") == "n_air" and t.f().vars.hovering, "an air attack keeps it"); t.near(t.f().pos.y, y, 0.01, "at the same height"); t.run(60); t.check(not t.f().vars.hovering, "until it is used up")
	pair(t, 78.0); t.toss(0, Vector2(0, 80)); t.f().jumps_left = 0; t.hold(0, {"attack": true}); t.run(2); t.hold(0, {"jump": true}); t.run(20); t.check(not t.f().vars.hovering, "an attack never starts it")
	pair(t, 78.0); t.toss(0, Vector2(0, 80)); t.f().jumps_left = 0; t.run(12); t.hold(0, {"jump": true}); t.run(1); t.check(t.f().vars.hovering, "no jump left: at once"); t.run(4); t.hold(0, {"jump": true, "stick": D}); t.run(3); t.check(t.f().fast_falling and not t.f().vars.hovering, "down ends it"); t.check(t.f().vars.hover < 48 and t.f().vars.hover > 38, "what is left stays: %d" % t.f().vars.hover)
	pair(t, 78.0); t.toss(0, Vector2(0, 90)); t.f().jumps_left = 0; t.run(5); t.hold(0, {"jump": true}); t.run(10); t.hold(0, {"jump": true, "special": true}); t.run(4); t.check(t.f().move.get("id") == "n_special" and t.f().vars.hovering, "the comet keeps it"); t.hold(0, {})
	pair(t, 78.0, "skip"); t.toss(0, Vector2(0, 40)); t.f().jumps_left = 0; t.run(5); t.hold(0, {"jump": true}); t.run(20); var left: int = t.f().vars.hover; t.toss(1, t.f().pos + Vector2(8, 0)); t.f(1).facing = -1; go(t, "n_air", 1); t.run_until(func() -> bool: return not t.events("hit").is_empty(), 12); t.check(t.f().state == "hurt" and not t.f().vars.hovering, "a hit ends it"); t.run(14); t.check(t.f().vars.hover <= left, "and does not give it back")
	pair(t, 70.0); t.toss(0, Vector2(84, 6)); t.f().facing = -1; t.f().kit.hover = 5; t.run_until(func() -> bool: return t.f().ledge >= 0, 60); t.run(1); t.same(t.f().vars.hover, 48, "the ledge does")

# ---------- comet
func test_comet(t: TestRig) -> void:
	for q: Array in [[1, 19.0], [16, 30.2], [60, 64.0]]:
		pair(t, q[1]); t.f(1).percent = 20.0; t.hold(0, {"special": true}); var held := 0
		while held < q[0]: t.run(); held += 1
		t.hold(0, {}); var n := t.run_until(func() -> bool: return not things(t, "comet").is_empty(), 80); t.near(things(t, "comet")[0].pos.x, q[1], 1.7, "held for %d frames" % q[0]); if q[0] == 16: t.near(n, 15, 1, "falls 15 frames after the button")
		t.run(14); var h := t.events("hit"); t.same(h.size(), 1, "one hit"); if not h.is_empty(): t.check(h[0].article >= 0 and sin(deg_to_rad(h[0].angle)) > 0.5, "off the floor, upwards"); t.check(not things(t, "comet").is_empty() or not fx(t, "comet").is_empty(), "it lands"); t.run(20); t.check(things(t, "comet").is_empty(), "and is gone")
	for foe: String in ["skip", "test_c", "qualm"]: pair(t, 9.0, foe); t.tap(0, {"special": true}); t.run(50); t.check(t.events("hit").is_empty(), "blind close to her: " + foe)
	pair(t, 7.0); t.tap(0, {"special": true}); t.run(50); t.check(not t.f().vars.has("line"), "the line is gone")
	pair(t, 40.0); t.hold(0, {"special": true}); t.run(20); t.check(t.f().vars.has("line") and is_equal_approx(t.f().vars.line_y, 0.0), "line and end can be seen"); var x: float = t.f().vars.line; t.run(4); t.check(t.f().vars.line > x, "it moves away"); t.hold(0, {}); t.run(2); x = t.f().vars.line; t.run(8); t.near(t.f().vars.line, x, 0.001, "and then stays")

func test_comet_places(t: TestRig) -> void:
	pair(t, 19.0, "test_c", {"stage": "test_trio"}); t.put(1, 19, 54, -1); t.check(t.f(1).platform >= 0, "on the top platform"); t.f().pos.x = 0.0; t.tap(0, {"special": true}); t.run(40); t.same(t.events("hit").size(), 1, "through the platforms"); t.check(fx(t, "comet").size() == 1 and absf(fx(t, "comet")[0].at.y) < 0.01, "to the main floor")
	pair(t, -70.0); t.toss(1, Vector2(93, 20)); t.f(1).percent = 40.0; t.put(0, 74, 0, 1); t.tap(0, {"special": true}); t.run(24)
	for k in 6: t.f(1).pos = Vector2(93, 4); t.run()
	var h := t.events("hit"); t.same(h.size(), 1, "off the stage"); if not h.is_empty(): t.check(sin(deg_to_rad(h[0].angle)) < -0.9, "in the air: straight down")
	t.run(8); t.near(fx(t, "comet")[0].at.y, -30.0, 0.01, "ends 30 u below her")
	pair(t, 11.0, "skip"); t.f().percent = 40.0; t.hold(0, {"special": true}); t.run(18); go(t, "f_tilt", 1); t.run(10); t.check(t.f().state == "hurt", "hit while she aims"); t.run(20); t.check(not t.f().vars.has("line") and t.events("spawn").is_empty(), "no line, no comet"); t.hold(0, {})

# ---------- lane
func test_lane_moves_people(t: TestRig) -> String:
	var out := []
	for foe: String in ["test_c", "skip", "qualm"]:
		for pull: bool in [false, true]:
			var ways := []
			for p: float in [0.0, 60.0, 150.0]:
				pair(t, 28.0, foe); t.f(1).percent = p; t.hold(0, {"special": true, "stick": R}); t.run(3); t.hold(0, {"stick": L} if pull else {}); t.run(11); t.same(t.f().vars.get("lane", 0), -1 if pull else 1, "decided on frame 14"); t.hold(0, {}); t.run(5); t.check(t.events("hit").is_empty(), "19 frames of warning"); t.run_until(func() -> bool: return not t.events("hit").is_empty(), 4); var tumbled := false
				var fv := -1; var fa := -1
				for k in 60:
					t.run(); tumbled = tumbled or t.f(1).tumble
					if fv < 0 and SimPractice.is_free(t.f(1)): fv = k
					if fa < 0 and SimPractice.is_free(t.f()): fa = k
				t.check(not tumbled, "never topples"); t.check(fa - fv >= 3 and fa - fv <= 8, "%s is free %d frames before her" % [foe, fa - fv]); ways.append(t.f(1).pos.x - 28.0); t.same(t.f(1).facing, -1, "still looks at her")
			t.check(absf(ways[0] - ways[2]) < 0.5, "the same way at every percent"); t.check(ways[0] * (-1.0 if pull else 1.0) > 15.0 and absf(ways[0]) < 27.0, "%s, %s: %.1f u" % [foe, "pull" if pull else "push", ways[0]]); out.append("%s %.0f" % [foe, ways[0]])
	return ", ".join(out)

func test_lane_can_be_jumped(t: TestRig) -> void:
	pair(t, 28.0, "skip"); t.hold(0, {"special": true, "stick": R}); t.run(2); t.hold(0, {}); t.run(5); t.hold(1, {"jump": true}); t.run(1); t.hold(1, {}); t.run(30); t.check(t.events("hit").is_empty(), "a short hop clears it")
	for used: bool in [false, true]:
		pair(t, 78.0); t.toss(0, Vector2(0, 90)); if used: go(t, "s_special"); t.run(1); t.f().go_free(); t.f().move = {}; t.run(1)
		t.tap(0, {"special": true, "stick": R}); t.same(t.f().move.get("id", "") == "s_special", not used, "once per airtime, used before: %s" % used)

## Its price. A hop in time clears it, and then always lands on her before she can move again. After a shield a dash attack reaches her from the middle of the lane; from its far end nothing does.
func test_price_of_the_lane(t: TestRig) -> String:
	var clear := -1; var pays := -1
	for wait in range(0, 18):
		pair(t, 28.0, "skip"); go(t, "s_special"); t.run(wait); t.hold(1, {"jump": true, "stick": L}); t.run(2); t.hold(1, {"stick": L})
		for k in 60:
			if not t.f(1).grounded and absf(t.f(1).pos.x - t.f().pos.x) < 16.0: t.hold(1, {"attack": k % 2 == 0, "stick": L})
			t.run(); if t.f().state != "attack" or not t.events("hit").is_empty(): break
		var h := t.events("hit"); if h.is_empty() or h[0].attacker == 1: clear = wait
		if not h.is_empty() and h[0].attacker == 1: pays = wait
	t.check(clear >= 8, "a hop up to frame %d clears it" % clear); t.same(pays, clear, "every hop that clears it also hits her")
	pair(t, 24.0, "skip"); t.f(1).set_state("shield"); t.f(1).parry_left = 0; t.hold(1, {"shield": true}); go(t, "s_special"); t.run_until(func() -> bool: return not t.events("block").is_empty() and t.f(1).state == "shield" and t.f(1).hitlag == 0, 60); t.hold(1, {}); t.run(8)
	for k in 40:
		t.hold(1, {"stick": L, "attack": k > 0 and k % 2 == 0 and absf(t.f(1).pos.x - t.f().pos.x) < 22.0}); t.run()
		if not t.events("hit").is_empty() or t.f().state != "attack": break
	t.check(t.last("hit").get("victim", -1) == 0, "shield, then a dash attack from 24 u"); return "hop up to frame %d" % clear

## Lane into a waiting light: whoever does nothing is hit, and every answer of KIT.md works a few frames after he is free.
func test_lane_into_the_light(t: TestRig) -> void:
	for pull: bool in [false, true]:
		for way: String in ["", "shield", "jump", "roll", "spot"]:
			pair(t, 26.0, "skip"); leave(t, -18 if pull else 54, 0); t.hold(0, {"special": true, "stick": R}); t.run(2); t.hold(0, {"stick": L} if pull else {}); t.run(16); t.hold(0, {}); t.run_until(func() -> bool: return not t.events("hit").is_empty() and SimPractice.is_free(t.f(1)), 60); t.run(4)
			match way:
				"shield": t.hold(1, {"shield": true}); t.run(1)
				"jump": t.hold(1, {"jump": true}); t.run(1)
				"roll": t.hold(1, {"shield": true}); t.run(1); t.hold(1, {"shield": true, "stick": R}); t.run(1); t.hold(1, {})
				"spot": t.hold(1, {"shield": true}); t.run(1); t.hold(1, {"shield": true, "stick": D}); t.run(1); t.hold(1, {})
			t.run(26); t.same(rings(t).size(), 1 if way == "" else 0, "%s, then %s" % ["pull" if pull else "push", way if way != "" else "nothing"])

func test_lane_and_things(t: TestRig) -> void:
	pair(t, 70.0, "skip"); go(t, "n_special", 1); t.run(14); go(t, "s_special"); var b: SimArticle = things(t, "boot")[0]; t.run_until(func() -> bool: return b.hitlag > 30, 30); var x := b.pos.x; var v := b.vel; t.check(b.hitlag > 30, "a flying boot is held"); t.run(40); t.near(b.pos.x, x, 0.001, "hangs still"); t.run(8); t.check(b.pos.x < x - 1.0 and signf(b.vel.x) == signf(v.x), "and goes on the way it came"); t.same(fx(t, "held").size(), 1, "once")
	for pull: bool in [true, false]:
		pair(t, 78.0, "skip"); t.put(1, 70, 0, -1); go(t, "n_special", 1); t.run_until(func() -> bool: return not things(t, "boot").is_empty() and things(t, "boot")[0].vars.resting, 200); b = things(t, "boot")[0]; t.check(b.vars.resting, "a boot lies about"); x = b.pos.x; t.put(0, x - 25.0, 0, 1); t.hold(0, {"special": true, "stick": R}); t.run(2); t.hold(0, {"stick": L} if pull else {}); t.run(16); t.hold(0, {}); t.run(40); t.check((b.pos.x < x - 10.0) if pull else (b.pos.x > x + 5.0), "it comes with the %s: %.0f u" % ["pull" if pull else "push", b.pos.x - x])
	pair(t, 40.0, "qualm"); t.put(1, 30, 0, -1); t.tap(1, {"special": true, "stick": D}); t.run(30); t.put(1, 76, 0, -1); go(t, "s_special"); t.run(24); t.same(things(t, "echo", 1).size(), 0, "it breaks the waiting light of another Qualm")
	pair(t, 48.0, "qualm"); t.f(1).invuln = 90; t.hold(1, {"special": true}); t.run(1); t.hold(1, {}); t.run(3); go(t, "s_special"); t.run_until(func() -> bool: return not things(t, "comet", 1).is_empty(), 40); var c: SimArticle = things(t, "comet", 1)[0]; t.f().move_frame = 19; c.pos.y = 20.0; t.run(2); t.check(fx(t, "held").is_empty() and not fx(t, "comet").is_empty(), "a comet is no shot: it falls through the lane")

# ---------- moonrise
func test_moonrise(t: TestRig) -> String:
	pair(t, 78.0); t.put(0, 0, 0, 1); t.tap(0, {"special": true, "stick": U}); var y := 0.0; var safe := 0
	for k in 58: t.run(1); y = maxf(y, t.f().pos.y); safe += 1 if t.f().invuln > 0 else 0
	t.near(y, 56.0, 5.0, "height"); t.same([t.f().state, safe], ["special_fall", 0], "then falls helpless, never protected"); t.run_until(func() -> bool: return t.f().grounded, 90); t.same([t.f().state, t.f().state_len], ["land", 26], "with a long landing")
	pair(t, 5.0); t.tap(0, {"special": true, "stick": U}); t.run(12); t.check(not t.events("hit").is_empty() and t.events("hit")[0].angle > 60.0, "knocks up")
	return "%.0f u high" % y

func test_way_home(t: TestRig) -> void:
	var qa: GDScript = load("res://tests/qa_qualm.gd")
	for q: Array in [[30.0, -40.0, 1, true], [90.0, -20.0, 1, true], [30.0, -20.0, 0, true], [30.0, -110.0, 1, false], [140.0, -90.0, 0, false]]: t.same(qa.comes_home(q[0], q[1], q[2]), q[3], "from %.0f u outside at %.0f with %d jumps" % [q[0], q[1], q[2]])

# ---------- ultimate
func ult(t: TestRig, gap := 34.0, pct := 0.0, foe := "test_c") -> void:
	pair(t, gap, foe, {"stage": "open_palm"}); t.f().meter = 100.0; t.f(1).percent = pct; t.tap(0, {"attack": true, "special": true})

func test_ultimate(t: TestRig) -> void:
	ult(t); t.same(t.f().move.get("id"), "ultimate", "both buttons"); t.run(9); t.same([t.events("ult_start").size(), t.sim.cinema.get("owner")], [1, 0], "starts and freezes the others"); t.run(42); t.check(t.sim.cinema.is_empty(), "freeze ends"); var x: float = t.f().vars.aim; t.hold(0, {"stick": L}); t.run(20); t.check(t.f().vars.aim < x - 30.0, "the stick moves the place"); t.hold(0, {}); t.f(1).pos.x = t.f().vars.aim; t.run(42); var e := things(t, "eclipse"); t.same(e.size(), 1, "two halves"); t.check(e[0].vars.gap > 30.0, "far apart")
	t.run_until(func() -> bool: return not t.events("hit").is_empty(), 60); t.near(t.f().move_frame, 136, 1, "close"); t.check(e[0].vars.gap < 0.01, "on her"); t.check(t.f(1).hitlag > 40, "and hold"); x = t.f(1).pos.x; t.hold(1, {"stick": R, "jump": true}); var opened := false
	for k in 40: t.run(); opened = opened or e[0].vars.gap > 15.0
	t.near(t.f(1).pos.x, x, 0.01, "nobody gets out"); t.check(opened, "they open in between"); t.hold(1, {}); t.run(10); t.same(t.events("hit").size(), 2, "and close again"); t.check(t.last("hit").kb > 90.0, "harder"); t.same(t.events("ult_hit").size(), 2, "both told"); t.run(60); t.same([t.events("ult_end").size(), things(t, "eclipse").size(), t.f().vars.has("aim")], [1, 0, false], "ends clean"); t.same(t.f().state, "idle", "and she is free")

func test_ultimate_answers(t: TestRig) -> void:
	ult(t, 34.0, 90.0); t.run(100); t.f(1).pos.x = t.f().vars.aim + 34.0; t.run(120); t.check(t.events("hit").is_empty(), "outside the frame")
	ult(t, 34.0, 90.0); t.run(130); t.toss(1, Vector2(t.f().vars.aim, 90)); t.run(8); t.check(t.events("hit").is_empty(), "above it")
	ult(t, 34.0, 90.0); t.run(133); t.f(1).invuln = 6; t.run(10); t.check(t.events("hit").is_empty(), "a dodge through the first one"); t.put(1, 78, 0); t.run(50); t.check(t.events("hit").is_empty(), "and away before the second"); 
	ult(t, 34.0, 90.0); t.run(133); t.f(1).invuln = 6; t.run(60); t.same(t.events("hit").size(), 1, "whoever stays is hit by the second")
	ult(t, 34.0); t.run(158); t.check(t.f().invuln > 0, "protected on frame %d" % t.f().move_frame); t.run(6); t.same(t.f().invuln, 0, "not any more on frame %d" % t.f().move_frame)

func test_ultimate_ko(t: TestRig) -> String:
	var out := []
	for foe: String in ["skip", "qualm", "test_c"]:
		for p in range(30, 140, 5):
			ult(t, 34.0, p, foe); t.run(330)
			if not t.events("ko").is_empty(): out.append("%s %d" % [foe, p]); t.check(p >= 55 and p <= 90, "%s from %d%%" % [foe, p]); break
	t.same(out.size(), 3, "puts everybody out sooner or later"); return "KO from: " + ", ".join(out)

func test_two_ultimates(t: TestRig) -> void:
	pair(t, 30.0, "qualm"); t.f().meter = 100.0; t.f(1).meter = 100.0; t.hold(0, {"attack": true, "special": true}); t.hold(1, {"attack": true, "special": true}); t.run(1); t.hold(0, {}); t.hold(1, {}); t.run(420); t.same([t.events("ult_start").size(), t.events("ult_end").size()], [2, 2], "one waits for the other"); t.check(t.events("ult_start")[1].frame - t.events("ult_start")[0].frame >= 39, "never two at once"); t.check(things(t, "eclipse").is_empty(), "nothing stays")

# ---------- out in the middle of something
func test_out_in_the_middle(t: TestRig) -> void:
	for what: String in ["send", "idle", "loaded", "strike", "line", "comet", "lane", "hover", "aim", "closing"]:
		pair(t, 78.0, "test_c", {"stage": "open_palm"}); t.put(0, -40, 0, 1)
		match what:
			"send": t.hold(0, {"special": true, "stick": D}); t.run(14)
			"idle", "loaded", "strike": leave(t, 0, -40); if what != "idle": go(t, "f_tilt"); t.run_until(func() -> bool: return t.f().vars.echo == what, 60)
			"line": t.hold(0, {"special": true}); t.run(14)
			"comet": t.tap(0, {"special": true}); t.run_until(func() -> bool: return not things(t, "comet").is_empty(), 40)
			"lane": t.tap(0, {"special": true, "stick": R}); t.run(15)
			"hover": t.hold(0, {"jump": true}); t.run_until(func() -> bool: return t.f().vars.hovering, 80)
			"aim", "closing": t.f().meter = 100.0; t.tap(0, {"attack": true, "special": true}); t.run(80 if what == "aim" else 125)
		t.f().invuln = 0; t.f().pos = Vector2(0, -200); t.f().prev_pos = t.f().pos; t.f().grounded = false; t.f().surface = SimFighter.NOWHERE; t.run(1); t.hold(0, {}); t.same(t.events("ko").size(), 1, what + ": out"); t.same(fx(t, "hover").size(), fx(t, "hover_end").size(), what + ": every hover ends"); t.run(1); t.check(t.sim.articles.is_empty(), what + ": nothing stays behind"); var v := t.f().vars; t.check(not (v.has("line") or v.has("line_y") or v.has("lane") or v.has("aim") or v.hovering) and v.echo == "ready", "%s: signs are gone: %s" % [what, v]); t.run(200); t.same([t.f().dead, t.f().vars.echo, t.f().vars.hover, t.events("hit").size()], [false, "ready", 48, 0], what + ": a fresh start")
	pair(t, 40.0); leave(t, 54, 0); t.f(1).stocks = 1; t.toss(1, Vector2(0, -200)); t.run(120); t.check(t.sim.phase in ["over", "done"], "the end of the match with a light out")

func test_training_reset(t: TestRig) -> void:
	pair(t, 60.0, "skip", {"practice": {}, "stocks": 0}); leave(t, 54, 0); go(t, "f_tilt"); t.run(12); t.sim.practice.reset(); t.run(2); t.same([things(t).size(), t.f().vars.echo], [0, "ready"], "the light is back"); t.hold(0, {"special": true}); t.run(12); t.sim.practice.reset(); t.hold(0, {}); t.run(2); t.check(not t.f().vars.has("line"), "no line stays")
	pair(t, 41.0, "skip", {"practice": {}, "stocks": 0}); leave(t, 54, 0); t.f(1).invuln = 14; go(t, "f_tilt"); t.run(80); t.same([t.sim.practice.last.get("id"), t.sim.practice.last.get("on")], ["echo", "hit"], "the ring in the frame data")

# ---------- more than one of her
func test_two_of_her(t: TestRig) -> void:
	pair(t, 60.0, "qualm"); t.put(0, -20, 0, 1); t.put(1, 20, 0, -1); t.hold(0, {"special": true, "stick": D}); t.hold(1, {"special": true, "stick": D}); t.run(26); t.hold(0, {}); t.hold(1, {}); t.run(20); t.same([things(t, "echo", 0).size(), things(t, "echo", 1).size()], [1, 1], "one light each"); t.near(light(t, 0).pos.x, 34.0, 0.01, "hers"); t.near(light(t, 1).pos.x, -34.0, 0.01, "the other's")
	t.put(0, -70, 0, -1); t.put(1, 70, 0, 1); go(t, "f_tilt"); t.run(12); t.same([light(t, 0).vars.state, light(t, 1).vars.state], ["loaded", "idle"], "each repeats its own"); t.run(40); t.same([t.f(0).vars.echo, t.f(1).vars.echo], ["rest", "idle"], "one spent, one waits")
	t.put(0, -44, 0, 1); go(t, "f_tilt"); t.run(12); t.same(things(t, "echo", 1).size(), 0, "her blow breaks the light of the other")
	pair(t, 60.0, "qualm"); t.put(1, 0, 0, -1); t.tap(1, {"special": true, "stick": D}); t.run(30); t.put(1, 70, 0, -1); t.put(0, -14, 0, 1); t.tap(0, {"special": true, "stick": D}); t.run(30); t.put(0, -14, 0, 1); go(t, "d_heavy"); t.f().hit_list = {100: true}; light(t, 1).hit_by[0] = 1 << 40; t.run(45); t.same([rings(t).size(), things(t, "echo", 1).size()], [0, 0], "a ring breaks a light too")

func test_four_players(t: TestRig) -> void:
	Dummy.data(); t.start(["qualm", "test_c", "skip", "qualm"]); t.put(0, 0, 0, 1); t.put(1, 38, 0, -1); t.put(2, 42, 0, -1); t.put(3, -70, 0, 1); t.f(1).invuln = 60; t.f(2).invuln = 60; t.f().kit._leave(t.sim, t.f()); var a := light(t); a.pos.x = 54.0; t.f(3).kit._leave(t.sim, t.f(3)); t.run(1); go(t, "f_tilt"); t.run(12); t.f(1).invuln = 0; t.f(2).invuln = 0; t.run(36); var hit := {}
	for e: Dictionary in rings(t): hit[e.victim] = hit.get(e.victim, 0) + 1
	t.same(hit, {1: 1, 2: 1}, "one ring hits each of two once"); t.same(t.f(3).vars.echo, "idle", "the light of the fourth is not touched"); t.same(t.f().percent, 0.0, "nor she herself")
	t.start(["qualm", "qualm", "skip", "skip"], {"teams": [0, 0, 1, 1]}); t.put(0, 0, 0, 1); t.put(1, 41, 0, -1); t.put(2, -70, 0); t.put(3, 70, 0); t.f().kit._leave(t.sim, t.f()); light(t).pos.x = 54.0; t.run(1); go(t, "f_tilt", 1); t.run(14); t.same(things(t).size(), 1, "a friend does not break it"); t.run(30); go(t, "f_tilt"); t.run(60); t.same([rings(t).size(), fx(t, "strike").size()], [0, 1], "and is not hit by it")

# ---------- what a beginner is told
## "Send it as far as it goes, and a sideways blow comes back. Keep it here, and an upward blow happens twice."
func test_what_beginners_are_told(t: TestRig) -> void:
	var script: GDScript = load("res://tests/qa_qualm.gd"); Dummy.data()
	for foe: String in ["skip", "test_c"]:
		for q: Array in [[true, ["f_tilt", "dash_attack", "f_heavy", "d_heavy", "n_air", "f_air", "s_special"]], [false, ["u_tilt", "d_tilt"]]]:
			for id: String in q[1]: t.start(["qualm", foe], {"stage": "open_palm"}); var r: Array = script.one(t, id, q[0], 15.0); t.check(r[0] and r[1], "%s at 15%% with the light %s against %s: %s" % [id, "far" if q[0] else "here", foe, r])

# ---------- whole matches
func test_same_seed_same_match(t: TestRig) -> String:
	var h := []; var seen := {}; var n := 0
	for k in 2:
		t.start(["qualm", "skip", "qualm", "skip"], {"seed": 31, "stage": "open_palm", "stocks": 4}); var g := RandomNumberGenerator.new(); g.seed = 31; var ins := []; var old := {}; var x := 0; var hold := [0, 0]
		for i in 4: ins.append(InputFrame.new())
		for q in 5000:
			Soak.shuffle(g, ins, t.sim)
			for i in [0, 2]:                                    # hold a special now and then: light, line, lane
				if hold[i / 2] > 0: hold[i / 2] -= 1; ins[i].special = true; ins[i].attack = false
				elif g.randf() < 0.012: hold[i / 2] = g.randi_range(2, 34); ins[i].special = false; ins[i].stick = [D, D, Vector2.ZERO, R][g.randi() % 4]
			if q % 700 == 0: t.sim.fighters[q / 700 % 4].meter = 100.0
			t.sim.tick(ins); x = hash([x, t.sim.state_hash()])
			for e in t.sim.events:
				if e.type == "fx": seen[e.name] = seen.get(e.name, 0) + 1
				if e.type == "hit" and e.id == "echo": n += 1
			var p := Soak.problem(t.sim, old)
			if p != "": t.fails.append(p); return ""
			if t.sim.phase == "done": break
		h.append(x)
	t.same(h[0], h[1], "same hash")
	# "break" is rare with random hands (about once in 8000 frames): test_breaking_it has it, and tests/qa_qualm.gd soak
	for k: String in ["leave", "sent", "load", "strike", "lost", "dark", "empty", "hover", "hover_end", "comet", "lane_push", "lane_pull", "rise"]: t.check(seen.has("qualm_" + k), "never happened: " + k)
	return "%d rings hit, fx %s" % [n / 2, seen]

func test_cpu_plays_her(t: TestRig) -> String:
	t.start(["qualm", "skip"], {"seed": 8, "stage": "open_palm", "stocks": 2, "time_sec": 90}); var a := CpuPlayer.new(6); var b := CpuPlayer.new(6); var seen := {}; var used := {}
	for n in 6000:
		t.sim.tick([a.decide(t.sim, 0), b.decide(t.sim, 1)])
		for e in t.sim.events: if e.type == "move" and e.fighter == 0: used[e.id] = true
		var p := Soak.problem(t.sim, seen)
		if p != "": t.fails.append(p); return ""
		if t.sim.phase == "done": break
	t.same(t.sim.phase, "done", "the match ends"); t.check(t.f().stats.hits > 3, "she hits %d times" % t.f().stats.hits); return "%d different moves, %d hits" % [used.size(), t.f().stats.hits]
