extends "res://tests/qa_base.gd"
## Everything the running simulation does with a hit, against docs/research/03-mechanics.md. The formulas are written again here on purpose:
## nothing of CombatMath is used, so a fault there shows up.

const WEIGHT := 100.0
static func kb(p: float, d: float, w: float, b: float, s: float) -> float: return ((p / 10.0 + p * d / 20.0) * 200.0 / (w + 100.0) * 1.4 + 18.0) * s / 100.0 + b
static func stun(k: float) -> int:                     # 1.7
	var last := floorf(0.4 * k) - 1.0
	if k < 80.0: return int(last)
	var top := 1.0 + 5.0 * clampf((last - 30.0) / 50.0, 0.0, 1.0); var fr := last; var n := 0
	while fr > 0.0: fr -= maxf(1.0, top * clampf((fr - 0.3 * last) / (0.7 * last), 0.0, 1.0)); n += 1
	return n
static func lag(d: float, h := 1.0, s := 1.0) -> int: return mini(30, int(floorf((d * 0.65 + 6.0) * h * s + 1e-9)))
static func angle(a: float, k: float, ground: bool) -> float: return a if a != 361.0 else (38.0 if not ground else 38.0 * clampf((k - 60.0) / 28.0, 0.0, 1.0))

func _hit(t: TestRig, id: String, h: Dictionary, p: float, shield := false) -> Dictionary:
	Dummy.data(); t.start(["skip", "test_c"]); var air: bool = t.f().data.moves[id].air; t.put(0, 0, 60.0 if air or id == "d_special" else 0.0, 1); t.put(1, -75, 0, 1); t.f(1).percent = p
	SimMoves.start(t.sim, t.f(), id); var side := signf(h.offset.x + h.offset2.x) if absf(h.offset.x + h.offset2.x) > 0.5 else 1.0
	t.run(h.frames[0] - 2); t.put(1, 0, 0, -1); var v := t.f(1); var a := t.f()
	var mid: Vector2 = (h.offset + h.offset2) * 0.5
	if air or id == "d_special": SimMotion.leave_ground(v); v.set_state("fall"); v.pos = a.pos + mid + Vector2(side * 2.0, -9.0); v.vel = Vector2.ZERO; v.prev_pos = v.pos
	else: v.pos = Vector2(a.pos.x + mid.x + side * 2.0, a.pos.y if a.grounded else maxf(0.0, a.pos.y + mid.y - 9.0)); v.prev_pos = v.pos
	if shield: v.set_state("shield"); v.shield = 50.0; v.parry_left = 0; t.hold(1, {"shield": true})
	t.run(1); return {"v": v, "a": a, "h": t.last("block" if shield else "hit"), "air": not v.grounded}

func qa_every_hitbox_first_frame_and_launch(t: TestRig) -> String:
	var n := 0; var skipped := []
	var all: Dictionary = FighterData.get_for("skip").moves
	for id: String in all:
		if id in ["ledge_attack", "u_special_off", "getup_attack"]: continue
		var groups := {}
		for h: Dictionary in all[id].hitboxes:
			if h.frames[0] < 2 or groups.has(h.group): continue
			groups[h.group] = true
			for p: float in [0.0, 35.0, 80.0, 140.0]:
				var o := _hit(t, id, h, p); var e: Dictionary = o.h
				if e.is_empty(): skipped.append("%s %s" % [id, h.frames]); break
				var who := "%s frame %d at %.0f%%" % [id, h.frames[0], p]
				if e.id != id: t.check(false, who + ": other move " + str(e.id)); continue
				t.same(o.a.move_frame, h.frames[0], who + ": hits on its first frame"); var d: float = h.damage * 1.05
				t.near(e.damage, d, 0.001, who + ": damage"); t.near(o.v.percent, p + d, 0.001, who + ": percent"); var k := kb(p + d, h.damage * 1.015, WEIGHT, h.bkb, h.kbg)
				var up: float = h.angle; if o.v.launch_angle == 90.0 and h.angle == 270.0: up = 90.0
				t.same(e.hitlag, lag(d, h.hitlag), who + ": freeze")
				if h.angle > 180.0 and h.angle < 360.0:
					if e.kb < k - 0.01: k *= 0.8                                        # 1.2: meteor on somebody who stands
				t.near(e.kb, k, 0.002, who + ": knockback"); t.same(o.v.hitstun, stun(k), who + ": hitstun"); t.same(o.v.tumble, k >= 80.0, who + ": tumble"); n += 1
	t.check(skipped.is_empty(), "never hit: %s" % [skipped]); return "%d hits" % n

func qa_launch_flight(t: TestRig) -> String:          # 1.4: 0.03 a point, 0.051 less every virtual frame; 1.6 vertical gravity
	var worst := 0.0
	for k: float in [40.0, 79.0, 81.0, 120.0, 180.0, 260.0]:
		for a: float in [0.0, 45.0, 90.0]:
			Dummy.data(); t.start(["test_c"], {"stage": {"ground": [{"x0": -80, "x1": 80, "y": 0}], "blast": {"l": -9000, "r": 9000, "t": 9000, "b": -9000}}}); t.put(0, 0, 100); var v := t.f()
			SimHits._launch(t.sim, v, {"dir": 1.0, "sdi": 1.0}, k, a, 3, false); SimHits.freeze(v, 1, true); var p := v.pos
			var last := floorf(0.4 * k) - 1.0; var top := 1.0 + 5.0 * clampf((last - 30.0) / 50.0, 0.0, 1.0) if k >= 80.0 else 1.0; var fr := last; var speed := k * 0.03; var vy := 0.0; var way := Vector2.ZERO; var dir := Vector2(cos(deg_to_rad(a)), sin(deg_to_rad(a)))
			var g := 0.000336 * 100.0 + 0.042 if a >= 70.0 and a <= 110.0 else 0.095; var fall := 1.8 if a >= 70.0 and a <= 110.0 else 1.6
			for i in stun(k):
				t.run(1); var m := maxf(1.0, top * clampf((fr - 0.3 * last) / (0.7 * last), 0.0, 1.0)); fr -= m; var s := 0.0
				while m > 0.0 and speed > 0.0: var q := minf(1.0, m); s += speed * q; speed = maxf(0.0, speed - 0.051 * q); m -= q
				way += dir * s + Vector2(0, vy); vy = maxf(vy - g, -fall); worst = maxf(worst, (v.pos - p - way).length())
			t.near((v.pos - p - way).length(), 0.0, 0.1, "place after the launch, knockback %.0f angle %.0f: is %s, want %s" % [k, a, v.pos - p, way])
	return "largest gap %.3f u" % worst

func qa_shield_stun_and_push(t: TestRig) -> String:   # 11.5
	var out := []
	for id: String in ["jab1", "f_tilt", "f_heavy", "u_heavy", "dash_attack", "n_air", "f_air", "b_air"]:
		var h: Dictionary = FighterData.get_for("skip").moves[id].hitboxes[0]; var o := _hit(t, id, h, 0.0, true); var v: SimFighter = o.v
		if not t.check(not o.h.is_empty(), id + " is blocked"): continue
		var m: Dictionary = t.f().data.moves[id]; var x := 0.725 if m.heavy else (0.33 if m.air else 1.0); var d: float = h.damage * 1.05; var want := int(floorf(0.8 * d * x + 2.0))
		t.same(v.state_len, want, id + ": shield stun"); t.same(v.hitlag, lag(d, h.hitlag, 0.67), id + ": freeze on shield"); t.near(50.0 - v.shield, d * 1.2 + 0.15, 0.16, id + ": shield damage"); t.near(absf(v.vel.x), minf(1.3, (want + 1) * 0.09), 0.001, id + ": push"); out.append("%s %d" % [id, want])
	return ", ".join(out)

func qa_boot_shot(t: TestRig) -> void:                # projectile: only the victim freezes, x0.7
	Dummy.data(); t.start(["skip", "test_c"]); t.put(0, 0, 0, 1); t.put(1, 40, 0, -1); t.tap(0, {"special": true}); t.run_until(func() -> bool: return t.f(1).hitlag > 0, 50); var e := t.last("hit"); var b: Dictionary = t.f().data.moves.n_special.spawn; var d: float = b.damage; t.same(e.hitlag, lag(d * 1.05, 0.7), "freeze of a shot"); t.same(t.f().hitlag, 0, "she does not freeze"); t.near(e.kb, kb(d * 1.05, d * 1.015, 100.0, b.bkb, b.kbg), 0.001, "knockback")

func qa_crouch_and_weight(t: TestRig) -> void:        # 0.85 and 0.67; weight 80
	Dummy.data(); var k := []; var l := []
	for c: bool in [false, true]:
		t.start(["skip", "skip"]); t.put(0, 0, 0, 1); t.put(1, 10, 0, -1); t.f(1).percent = 40.0; t.hold(1, {"stick": Vector2(0, -0.6)} if c else {}); t.run(5); t.tap(0, {"attack": true, "stick": Vector2(0.5, 0)}); t.run_until(func() -> bool: return t.f(1).hitlag > 0, 20); k.append(t.last("hit").get("kb", 0.0)); l.append(t.last("hit").get("hitlag", 0))
	var b: Dictionary = t.f().data.moves.f_tilt.hitboxes[0]; t.near(k[0], kb(40.0 + b.damage * 1.05, b.damage * 1.015, 80.0, b.bkb, b.kbg), 0.001, "weight 80"); t.near(k[1] / k[0], 0.85, 0.0001, "crouch"); t.same(l[1], int(floorf(l[0] * 0.67)), "freeze of a crouch")

func qa_meter_and_kills(t: TestRig) -> void:
	Dummy.data(); t.start(["skip", "test_c"]); t.put(0, 0, 0, 1); t.put(1, 11, 0, -1); t.tap(0, {"cstick": Vector2(1, 0)}); t.run(70); var d: float = t.last("hit").damage; t.near(t.f().meter, d * 0.25, 1e-4, "dealt"); t.near(t.f(1).meter, d * 0.35, 1e-4, "taken"); t.f(1).percent = 300.0; t.put(1, 11, 0, -1); t.put(0, 0, 0, 1); t.tap(0, {"cstick": Vector2(1, 0)}); t.run(140); t.same([t.f().stats.kos, t.f(1).stats.falls, t.f(1).stocks], [1, 1, 2], "KO is counted for the attacker"); t.near(t.f(1).percent, 0.0, 0.001, "percent is back to 0")
