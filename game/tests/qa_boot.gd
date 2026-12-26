extends "res://tests/qa_base.gd"
## Skip's boot in every bad situation.

const R := Vector2(1, 0); const L := Vector2(-1, 0); const U := Vector2(0, 1); const D := Vector2(0, -1)
func skips(t: TestRig, n := 2, o := {}) -> void: var ids := []; ids.resize(n); ids.fill("skip"); t.start(ids, o); for i in n: t.put(i, -60 + 40 * i, 0, 1)
func boots(t: TestRig) -> int: return t.sim.articles.filter(func(a: SimArticle) -> bool: return a.kind == "boot").size()
func off(t: TestRig, i := 0) -> SimArticle: t.tap(i, {"special": true}); t.run(80); return t.f(i).kit.boot
func whole(t: TestRig, i: int, msg: String) -> void: t.check((t.f(i).vars.boot and t.f(i).kit.boot == null) or (not t.f(i).vars.boot and (t.f(i).kit.boot != null or t.f(i).kit.wait > 0)), "%s: boot on %s, article %s, wait %d" % [msg, t.f(i).vars.boot, t.f(i).kit.boot, t.f(i).kit.wait])

func qa_owner_dies_while_it_flies(t: TestRig) -> void:
	for wait: int in [13, 20, 40, 90]:                 # just kicked, in the air, landed, resting
		skips(t); t.tap(0, {"special": true}); t.run(wait); t.toss(0, Vector2(0, -200)); t.run(1); t.same(boots(t), 0, "boot goes with her, %d frames after the kick" % wait); t.same(t.sim.stage.extra.size(), 0, "no platform left"); t.run(80); t.check(t.f().vars.boot, "new stock has a boot"); whole(t, 0, "after respawn")
	skips(t); off(t); t.tap(0, {"special": true}); t.run(9); t.toss(0, Vector2(0, -200)); t.run(200); t.same(boots(t), 0, "dies while it is on the way home"); whole(t, 0, "then")
	skips(t); t.put(0, 78, 0, 1); t.tap(0, {"special": true}); t.run_until(func() -> bool: return t.f().kit.wait > 0, 300); t.run(100); t.toss(0, Vector2(0, -200)); t.run(500); t.same(boots(t), 0, "dies while the boot is off stage: no second one comes later"); t.check(t.f().vars.boot, "has it on")

func qa_lost_boot_comes_back_in_every_state(t: TestRig) -> String:
	var out := []
	for s: String in ["idle", "shield", "ledge", "air", "attack", "held"]:
		skips(t); t.put(0, 78, 0, 1); t.tap(0, {"special": true}); t.run_until(func() -> bool: return t.f().kit.wait > 0, 300); t.f().kit.wait = 5
		match s:
			"shield": t.put(0, 0, 0, 1); t.hold(0, {"shield": true})
			"ledge": t.put(0, -86, -6, 1); t.f().vel.y = -1.0
			"air": t.put(0, 0, 150)
			"held": t.put(0, 0, 0, -1); t.put(1, -9, 0, 1); t.f(1).grab_immune = 0; t.tap(1, {"grab": true})
		var n := t.run_until(func() -> bool: return t.f().vars.boot, 260); t.check(n >= 0, "comes back in %s" % s); out.append("%s %d" % [s, n]); whole(t, 0, s)
	return "frames: " + ", ".join(out)

func qa_two_boots_on_one_spot(t: TestRig) -> void:
	skips(t); t.put(0, -20, 0, 1); t.put(1, -20, 0, 1); t.hold(0, {"special": true}); t.hold(1, {"special": true}); t.run(1); t.hold(0, {}); t.hold(1, {}); t.run(100); t.same(boots(t), 2, "two boots"); t.same(t.sim.stage.extra.size(), 2, "two platforms"); var a: SimArticle = t.f(0).kit.boot; var b: SimArticle = t.f(1).kit.boot; t.check(a.owner == 0 and b.owner == 1, "owners")
	t.put(0, a.pos.x, 20); t.put(1, a.pos.x + 30.0, 0, -1); t.run(40); t.check(t.f().pos.y > 5.0, "stands on her own"); t.tap(0, {"special": true}); t.run(60); t.check(t.f().vars.boot and not t.f(1).vars.boot, "calls only her own"); t.same(boots(t), 1, "the other one stays"); t.run(5); t.same(t.f().grounded, true, "falls to the floor when it is gone")

func qa_stand_on_it_while_it_is_kicked(t: TestRig) -> void:
	for who in 2:                                      # kicked by the other one, or by herself
		skips(t); t.put(1, 74, 0, -1); var b := off(t); t.put(0, b.pos.x, 12); t.run(20); t.check(t.f().surface >= SimStage.ARTICLE_BASE, "stands on it"); t.put(1, b.pos.x - 12.0 if who == 0 else 70.0, 0, 1)
		if who == 0: t.f().invuln = 50; t.tap(1, {"attack": true, "stick": D * 0.5})
		else: t.tap(0, {"attack": true, "stick": D * 0.5})
		t.run(40); t.check(t.f().grounded and absf(t.f().pos.y) < 7.0, "lands: %s at %s" % [t.f().state, t.f().pos]); whole(t, 0, "kicked"); t.check(absf(t.f().pos.x - b.pos.x) < 90.0, "not carried off")

func qa_kicked_boot_hits_right_people(t: TestRig) -> void:
	skips(t, 3); t.put(2, 70, 0, -1); t.put(1, -75, 0, 1); var b := off(t); var x := b.pos.x; t.put(0, x - 12.0, 0, 1); t.put(1, x + 25.0, 0, -1); t.log.clear(); t.tap(0, {"attack": true, "stick": R * 0.5}); t.run(50); var h := t.events("hit").filter(func(e: Dictionary) -> bool: return e.article >= 0); t.check(h.size() == 1 and h[0].victim == 1, "her own kick makes it a shot again: %s" % [h.map(func(e: Dictionary) -> int: return e.victim)])
	skips(t, 3); b = off(t); x = b.pos.x; t.put(0, x + 30.0, 0, -1); t.put(2, x + 18.0, 0, -1); t.put(1, x - 12.0, 0, 1); t.log.clear(); t.tap(1, {"attack": true, "stick": R * 0.5}); t.run(50); t.check(t.events("hit").filter(func(e: Dictionary) -> bool: return e.article >= 0).is_empty(), "an opponent's kick only moves it")

func qa_boot_from_below_and_in_walls(t: TestRig) -> String:
	var out := []
	for at: Vector2 in [Vector2(-86, -3), Vector2(-86, -12), Vector2(-83.5, -1), Vector2(86, -20), Vector2(0, -60), Vector2(-120, -100), Vector2(0, 120)]:
		skips(t); t.put(0, at.x, at.y, 1 if at.x <= 0.0 else -1); t.f().vel = Vector2.ZERO; t.tap(0, {"special": true}); t.run(12); var inside := 0
		for k in 500:
			var b: SimArticle = t.f().kit.boot
			if b != null and b.pos.y < -0.5 and b.pos.y > -59.0 and absf(b.pos.x) < 78.0: inside += 1
			if t.f().vel.y < 0.0: t.f().pos = at; t.f().vel = Vector2.ZERO                          # keep her there
			t.run(1)
			if t.f().vars.boot: break
		t.check(inside < 4, "boot inside the stage for %d frames, kicked from %s" % [inside, at]); whole(t, 0, str(at)); out.append("%d" % inside)
	return "frames inside: " + ", ".join(out)

func qa_zip_chain_is_finite(t: TestRig) -> String:    # off stage: kick, zip, kick, zip ... for ever?
	skips(t); t.put(0, -120, 60, 1); var low := 60.0; var n := 0
	for k in 1500:
		var f := t.f(); var c := {}
		if k % 3 == 0: c = {"special": true} if f.vars.boot else ({"special": true, "stick": Vector2(0, 1)} if f.kit.boot != null else {})
		if f.pos.y < -20.0 and k % 3 == 1: c = {"jump": true}
		if f.vars.boot and k % 3 == 0 and f.air_used.has("n_special"): c = {"special": true, "stick": Vector2(0, 1)}
		t.hold(0, c); t.run(1); low = minf(low, t.f().pos.y); n = k
		if t.f().dead or t.f().grounded or t.f().ledge >= 0: break
	t.check(n < 700, "in the air for %d frames" % n); return "%d frames until down or out (%s)" % [n, t.f().state]

func qa_boot_against_shield_and_parry(t: TestRig) -> void:
	for parry: bool in [false, true]:
		skips(t); t.put(0, -20, 0, 1); t.put(1, 20, 0, -1); t.tap(0, {"special": true}); t.run(12 if parry else 8)
		for k in 40:
			var b: SimArticle = t.f().kit.boot
			if not parry or (b != null and b.pos.x + b.vel.x * 3.0 > 8.0): t.hold(1, {"shield": true})
			t.run(1)
			if not t.events("block").is_empty() or not t.events("parry").is_empty(): break
		t.same(t.events("parry").size(), 1 if parry else 0, "parry"); t.same(t.events("block").size(), 0 if parry else 1, "block"); t.same(t.events("hit").size(), 0, "no hit"); t.run(120); t.same(t.events("hit").size(), 0, "it is harmless afterwards"); whole(t, 0, "blocked")
