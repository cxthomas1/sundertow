extends "res://tests/qa_base.gd"
## Speed, floors, walls, ledge.

const DT := 1.0
func _st(sp: float) -> Vector2: return Vector2(sp, 0)

## Launches at up to six times speed from everywhere, in every direction: nobody ends inside or below the stage without having gone round it.
func qa_nobody_falls_through(t: TestRig) -> String:
	var g := RandomNumberGenerator.new(); g.seed = 7; var n := 0; var land := 0; var fast := 0.0
	for k in 1500:
		t.start(["skip"], {"stage": "open_palm"}); var x := g.randf_range(-78, 78); var y: float = [0.02, 27.02, 54.02, 12.0, 40.0, 90.0][k % 6]; t.put(0, x, y); SimMotion.leave_ground(t.f()); var v := t.f(); var a := g.randf_range(180.0, 360.0) if k % 3 else g.randf_range(0.0, 360.0); var kb := g.randf_range(80.0, 420.0)
		SimHits._launch(t.sim, v, {"dir": 1.0, "sdi": 1.0}, kb, a, 3, false); SimHits.freeze(v, 2, true); t.hold(0, {"shield": k % 5 == 0, "stick": Vector2(0, -1) if k % 4 == 0 else Vector2.ZERO}); var was := v.pos
		for i in 90:
			t.run(1)
			if v.dead: break
			fast = maxf(fast, v.pos.distance_to(was)); was = v.pos
			if v.pos.y < -0.06 and v.pos.y > -23.9 and absf(v.pos.x) < 79.0: t.check(false, "inside the stage at %s, launched with %.0f at %.0f from %.0f,%.0f" % [v.pos, kb, a, x, y]); break
			if v.pos.y <= -24.0 and absf(v.pos.x) < 79.0 and i < 30 and v.jumps_left == 1 and was.y > -24.0: t.check(false, "under the stage at %s on frame %d" % [v.pos, i]); break
			if v.grounded: land += 1; break
		n += 1
	return "%d launches, %d landed, fastest %.1f u in one frame" % [n, land, fast]

func qa_walls_from_the_side_and_below(t: TestRig) -> String:
	var g := RandomNumberGenerator.new(); g.seed = 3; var n := 0
	for k in 900:
		t.start(["skip"], {"stage": "open_palm" if k % 2 else "test_flat"}); var low: float = t.sim.stage.ground[0].y_bottom; var side := -1.0 if k % 4 < 2 else 1.0; t.put(0, side * g.randf_range(86, 150), g.randf_range(low - 60.0, 20.0)); var v := t.f(); SimMotion.leave_ground(v); var to := Vector2(g.randf_range(-70, 70), g.randf_range(low, 0.0)) - v.pos
		SimHits._launch(t.sim, v, {"dir": 1.0, "sdi": 1.0}, g.randf_range(80, 380), rad_to_deg(to.angle()), 3, false); SimHits.freeze(v, 1, true)
		for i in 60:
			t.run(1)
			if v.dead: break
			if v.pos.y < -0.5 and v.pos.y > low + 0.5 and absf(v.pos.x) < 79.9: t.check(false, "inside the block at %s (launch %.0f at %.0f)" % [v.pos, v.launch_kb, v.launch_angle]); break
		n += 1
	return "%d launches" % n

func qa_heel_drop_and_fast_fall_hit_platforms(t: TestRig) -> void:
	for x: float in [-41.0, 0.0, 41.0, -59.9, 18.9]:
		t.start(["skip"], {"stage": "open_palm"}); t.put(0, x, 95, 1); t.f().vel = Vector2.ZERO; t.tap(0, {"special": true, "stick": Vector2(0, -1)}); t.run(60); t.check(t.f().grounded and t.f().platform >= 0, "Heel Drop stops on the platform at %.0f (%s at %s)" % [x, t.f().state, t.f().pos])

func qa_every_edge_every_state(t: TestRig) -> void:   # standing with one toe over the edge in every ground state: falls or stays, never hangs
	for id: String in ["jab1", "f_tilt", "dash_attack", "f_heavy", "d_heavy", "grab", "dash_grab", "n_special", "s_special", "d_special", "ultimate", "getup_attack"]:
		for face in [1, -1]:
			t.start(["skip"]); t.put(0, 79.95, 0, face); SimMoves.start(t.sim, t.f(), id); t.run(230); var f := t.f(); t.check(f.dead or f.stocks < 3 or f.state in ["idle", "respawn", "fall"] or f.ledge >= 0, "%s at the edge: %s at %s" % [id, f.state, f.pos])

## Ledge: how long can somebody stay there untouchable? Every way back to it is tried again and again.
func qa_ledge_stall(t: TestRig) -> String:
	var out := []
	for way: String in ["drop_jump", "jump", "rocket"]:
		t.start(["skip", "skip"]); t.put(1, 40, 0, 1); t.put(0, -86, -6, 1); t.f().vel.y = -1.0; var safe := 0; var n := 0; var catches := 0; var was := ""
		for k in 1500:
			var f := t.f(); var c := {}
			if f.state == "ledge_hang":
				if was != "ledge_hang": catches += 1
				if f.state_frame > 9 and k % 2 == 0: c = {"jump": true} if way == "jump" else {"stick": Vector2(0, -1)}
			elif not f.grounded and f.ledge < 0:
				c = {"stick": Vector2(clampf((-86.0 - f.pos.x) * 0.3, -1, 1), 0)}
				if f.pos.y < -14.0 and k % 2 == 0: c["jump" if way == "drop_jump" and f.jumps_left > 0 else "special"] = true; c["stick"] = Vector2(0.1, 0.9) if f.jumps_left == 0 or way == "rocket" else c["stick"]
			was = f.state; t.hold(0, c); t.run(1); if t.f().dead: break
			n += 1; safe += 1 if t.f().invuln > 0 else 0
		t.check(catches <= 5, "%s: %d catches without landing" % [way, catches]); out.append("%s: %d catches, %d of %d frames protected" % [way, catches, safe, n])
	return "; ".join(out)

func qa_ledge_two_at_once(t: TestRig) -> void:
	t.start(["skip", "skip"]); for i in 2: t.put(i, -86, -6, 1); t.f(i).vel.y = -1.0
	t.run(3); var hang := 0; for i in 2: hang += 1 if t.f(i).state == "ledge_hang" else 0
	t.same(hang, 1, "one of two holds the ledge"); t.run(400); for i in 2: t.check(t.f(i).state != "ledge_hang", "nobody hangs for ever")

func qa_hit_on_the_ledge(t: TestRig) -> void:         # the two open frames, and a hit during the climb after the protection
	t.start(["skip", "skip"]); t.put(0, -86, -6, 1); t.f().vel.y = -1.0; t.run_until(func() -> bool: return t.f().state == "ledge_hang", 20); SimHits.strike(t.sim, t.f(1), t.f(), _raw(12.0)); t.same([t.f().ledge, t.f().state], [-1, "hurt"], "hit off the ledge"); t.run(200); t.check(t.f().ledge < 0 or t.f().state == "ledge_hang", "no half ledge: %s" % t.f().state)
	t.start(["skip", "skip"]); t.put(0, -86, -6, 1); t.f().vel.y = -1.0; t.run_until(func() -> bool: return t.f().state == "ledge_hang", 20); t.run(10); t.tap(0, {"stick": Vector2(0, 1)}); t.run(30); t.same(t.f().state, "ledge_climb", "climbs"); SimHits.strike(t.sim, t.f(1), t.f(), _raw(3.0)); t.run(60); t.check(t.f().grounded or t.f().stocks < 3 or t.f().ledge >= 0 or t.f().state == "fall", "goes on after it: %s at %s" % [t.f().state, t.f().pos])
static func _raw(d: float) -> Dictionary: var h := SimHits.make_hit({"damage": d, "angle": 361.0, "bkb": 30.0, "kbg": 80.0, "set_kb": 0.0, "hitlag": 1.0, "sdi": 1.0, "shieldstun": 1.0, "effect": "normal", "sfx": ""}, "x"); h.dir = -1.0; h.at = Vector2.ZERO; return h
