extends "res://tests/qa_base.gd"
## Numbers that decide whether it is fun. Measured in the running match, not on paper. Prints tables; fails only on what must never be.

const R := Vector2(1, 0); const L := Vector2(-1, 0); const U := Vector2(0, 1); const D := Vector2(0, -1)
func start2(t: TestRig, x0: float, x1: float, pct: float, stage := "open_palm") -> void: t.start(["skip", "skip"], {"stage": stage}); t.put(0, x0, 0, 1 if x1 >= x0 else -1); t.put(1, x1, 0, -1 if x1 >= x0 else 1); t.f(1).percent = pct

## Hit skip at x with move id, launched to the right, and see whether she is out before she can act (or at all, doing nothing but DI). Returns true if KO.
func ko(t: TestRig, id: String, x: float, pct: float, di: Vector2, charge := 0.0, big := false) -> bool:
	var m: Dictionary = FighterData.get_for("skip").moves[id]; var thr: bool = m.has("throw"); var gap := 9.0; start2(t, x - gap, x, pct); var a := t.f(); var v := t.f(1)
	if thr:
		if m["throw"].get("back", false): t.put(0, x, 0, -1); t.put(1, x - gap, 0, 1); v.percent = pct
		SimGrab._catch(t.sim, a, v); a.state_frame = 5
		SimMoves.start(t.sim, a, id); v.set_state("thrown")
	else:
		var h: Dictionary = m.hitboxes[0]; var hit := SimHits.make_hit(h, id); hit.damage *= lerpf(1.0, m.charge.mult, charge) if m.has("charge") else 1.0; hit.dir = 1.0; hit.at = v.center(); SimHits.strike(t.sim, a, v, hit)
	t.hold(1, {"stick": di})
	for k in 170:
		t.run(1)
		if v.dead: return true
		if not thr or k > 30:
			if v.hitstun <= 0 and not v.launch_pending and v.hitlag == 0: return false        # can act: she would come back
	return false
func ko_at(t: TestRig, id: String, x: float, dis: Array, charge := 0.0) -> int:
	for p in range(0, 260, 3):
		var all := true
		for di: Vector2 in dis:
			if not ko(t, id, x, p, di, charge): all = false; break
		if all: return p
	return 999

func qa_ko_percents_on_skip(t: TestRig) -> String:
	var best := [Vector2.ZERO, Vector2(-0.6, 0.8), Vector2(0.6, -0.8), U, D, L, R]; var out := "\n      weight 80, fresh move, percent before the hit; middle / 10 u from the ledge, no DI -> best DI"
	for id: String in ["f_smash", "u_smash", "d_smash", "f_tilt", "dash_attack", "b_air", "f_air", "u_air", "n_air", "b_throw", "u_throw", "f_throw"]:
		out += "\n      %-12s %3d / %3d   -> %3d / %3d" % [id, ko_at(t, id, 0, [Vector2.ZERO]), ko_at(t, id, 70, [Vector2.ZERO]), ko_at(t, id, 0, best), ko_at(t, id, 70, best)]
	for id: String in ["f_smash", "u_smash", "d_smash"]: out += "\n      %-12s %3d / %3d   -> %3d / %3d   Go Big" % [id, ko_at(t, id, 0, [Vector2.ZERO], 1.0), ko_at(t, id, 70, [Vector2.ZERO], 1.0), ko_at(t, id, 0, best, 1.0), ko_at(t, id, 70, best, 1.0)]
	var f := ko_at(t, "f_smash", 70, [Vector2.ZERO]); t.check(f >= 50 and f <= 80, "f_smash near the ledge on weight 80: %d" % f); return out

## Skip is launched off the stage and wants back. Tries several plans (when to jump, when to use up special). Which share of launches that do not kill can be survived?
func qa_recovery(t: TestRig) -> String:
	var out := ""; var lost := 0; var all := 0
	for boot: bool in [true, false]:
		for id: String in ["f_tilt", "b_air", "f_smash", "dash_attack", "d_smash"]:
			var line := "\n      %s, %-11s" % ["boot on " if boot else "boot off", id]
			for x: float in [40.0, 70.0]:
				line += "  from x %.0f:" % x
				for p in range(20, 160, 20):
					if ko(t, id, x, p, Vector2(-0.4, 0.9)): line += " %d KO" % p; break
					var good := 0
					for plan in 8: good += 1 if _survive(t, id, x, p, plan, boot)[0] else 0
					line += " %d%%: %d/8" % [p, good]; lost += 1 if good == 0 else 0; all += 1
			out += line
	t.check(lost * 10 <= all, "%d of %d launches that do not KO cannot be survived" % [lost, all]); return out
func _survive(t: TestRig, id: String, x: float, p: float, plan: int, boot: bool) -> Array:
	start2(t, x - 9.0, x, p); var v := t.f(1); var h: Dictionary = v.data.moves[id].hitboxes[0]; var far := 0.0
	if not boot: SimMoves.start(t.sim, v, "n_special"); v.facing = -1; t.run(80); t.put(1, x, 0, -1); t.put(0, x - 9.0, 0, 1); v.percent = p
	var hit := SimHits.make_hit(h, id); hit.dir = 1.0; hit.at = v.center(); SimHits.strike(t.sim, t.f(), v, hit); t.hold(1, {"stick": Vector2(-0.4, 0.9)}); var jump_y: float = [10.0, 0.0, -20.0, -40.0][plan % 4]; var up_y: float = [-15.0, -45.0][plan / 4]; var side := plan % 2 == 1
	for k in 420:
		t.run(1); far = maxf(far, v.pos.x)
		if v.dead: return [false, far]
		if v.hitstun > 0 or v.hitlag > 0: continue
		if v.grounded or v.ledge >= 0: return [true, far]
		var c := {"stick": Vector2(-1 if v.pos.x > 82.0 else 0, 0)}
		if v.move.is_empty() and v.state != "special_fall" and k % 2 == 0 and v.vel.y <= 0.0:
			if side and not v.air_used.has("s_special") and not v.air_used.has("s_special_off") and v.pos.x > 120.0: c = {"special": true, "stick": L}
			elif v.pos.y < jump_y and v.jumps_left > 0: c.jump = true
			elif v.jumps_left == 0 and v.pos.y < up_y: c = {"special": true, "stick": Vector2(-0.45, 0.88)}
		t.hold(1, c)
	return [false, far]

## Advantage on hit is worthless if the move is safe on shield too. Frames until the attacker is free minus frames until the shield is free; and until the next same move can start.
func qa_safe_on_shield(t: TestRig) -> String:
	var out := "\n      move        on shield  on hit 0% / 60%   reach  total   (fastest answers from shield: up special 5, up smash 10, grab 11)"; var all: Dictionary = FighterData.get_for("skip").moves
	for id: String in ["jab1", "jab3", "f_tilt", "u_tilt", "d_tilt", "dash_attack", "f_smash", "u_smash", "d_smash", "n_air", "f_air", "b_air", "u_air", "d_air", "s_special", "s_special_off", "n_special"]:
		var m: Dictionary = all[id]; var a := _adv(t, id, 0.0, true); var h0 := _adv(t, id, 0.0, false); var h6 := _adv(t, id, 60.0, false); var reach := 0.0
		for h: Dictionary in m.hitboxes: reach = maxf(reach, maxf(absf(h.offset.x), absf(h.offset2.x)) + h.radius)
		out += "\n      %-13s %5s     %5s / %-5s     %4.1f   %3d" % [id, a, h0, h6, reach, m.total]
	return out
func _adv(t: TestRig, id: String, pct: float, shield: bool) -> String:
	var m: Dictionary = FighterData.get_for("skip").moves[id]; var gap := 10.0; if m.hitboxes.is_empty(): gap = 30.0
	var best := -99
	for y: float in ([5.0, 8.0, 11.0, 14.0, 18.0] if m.air else [0.0]):
		for g: float in ([gap] if not m.air else [6.0, 10.0, 13.0]):
			var flip := id == "b_air"; start2(t, 0, g, pct, "test_flat"); if flip: t.f().facing = -1
			if m.air: t.put(0, 0, y, -1 if flip else 1); t.f().vel.y = -1.2; t.f().fast_falling = true
			if shield: t.f(1).set_state("shield"); t.f(1).parry_left = 0; t.hold(1, {"shield": true})
			SimMoves.start(t.sim, t.f(), id); var fa := -1; var fv := -1; var touched := false
			for k in 160:
				t.run(1); touched = touched or not t.events("block" if shield else "hit").is_empty()
				if not touched: continue
				if fa < 0 and t.f().hitlag == 0 and (t.f().state in ["idle", "fall"] or (t.f().state == "attack" and t.f().move_frame >= t.f().move.cancel_frame)): fa = k
				if t.f(1).hitlag == 0 and (t.f(1).state in ["shield", "idle", "fall", "tumble"]): fv = k if fv < 0 else fv
				else: fv = -1
				if fa >= 0 and fv >= 0 and k > maxi(fa, fv) + 3: break
			if touched and fa >= 0 and fv >= 0: best = maxi(best, fv - fa)
	return str(best) if best > -99 else "-"

## Random search for strings without a gap: the attacker does whatever it likes, the victim takes the first free frame to get away. Longest string and most damage from 0%.
func qa_longest_string(t: TestRig) -> String:
	var g := RandomNumberGenerator.new(); g.seed = 21; var best := []; var most := 0.0; var most_seq := []; var ids := ["jab1", "f_tilt", "u_tilt", "d_tilt", "f_smash", "u_smash", "d_smash", "grab", "n_air", "f_air", "b_air", "u_air", "d_air", "s_special", "d_special", "dash_attack"]; var start_ms := Time.get_ticks_msec(); var trials := 0; var hist := {}
	while Time.get_ticks_msec() - start_ms < 24000:
		trials += 1; var pct := float((g.randi() % 12) * 10); start2(t, 0, 7.0 + g.randf() * 4.0, pct); var seq := []; var dmg0 := pct; var fav: String = ids[g.randi() % ids.size()]; var di: Vector2 = [Vector2.ZERO, R, L, U, D][g.randi() % 5]
		var a := t.f(); var v := t.f(1); var next: String = ids[g.randi() % ids.size()]; var gap := 0
		for k in 700:
			var c := {}; var dx := v.pos.x + (v.kb_vel.x + v.vel.x) * 6.0 - a.pos.x; var dy := v.pos.y + (v.kb_vel.y + v.vel.y) * 6.0 - a.pos.y; var free: bool = a.hitlag == 0 and (a.state in ["idle", "walk", "dash", "run", "skid", "turn", "crouch", "jump", "double_jump", "fall"] or (a.state == "attack" and a.move_frame >= a.move.cancel_frame - 1)); var dirx := signf(dx) if dx != 0.0 else 1.0
			if a.state == "grab_hold": c = {"stick": [R, L, U, D][g.randi() % 4]}
			elif free:
				if a.grounded:
					if absf(dx) < 15.0 and dy < 16.0: c = _press(next, dirx)
					elif dy >= 14.0 and absf(dx) < 30.0: c = {"jump": true, "stick": Vector2(clampf(dx * 0.1, -1, 1), 0)}
					else: c = {"stick": Vector2(dirx, 0)}
				elif absf(dx) < 16.0 and absf(dy) < 17.0: c = {"cstick": (Vector2(dirx, 0) if absf(dx) > absf(dy) * 0.8 else (U if dy > 0.0 else D)), "stick": Vector2(dirx * 0.7, 0)}
				elif dy > 10.0 and a.jumps_left > 0 and a.vel.y < 0.5: c = {"jump": true, "stick": Vector2(clampf(dx * 0.1, -1, 1), 0)}
				else: c = {"stick": Vector2(clampf(dx * 0.12, -1, 1), 0)}
			if k % 2 == 1: c.erase("attack"); c.erase("cstick"); c.erase("jump"); c.erase("grab"); c.erase("special")
			t.hold(0, c); t.hold(1, {"stick": di} if v.state == "hurt" else {}); t.run(1)
			for e in t.sim.events:
				if e.type == "hit" and e.victim == 1: seq.append(e.id); next = fav if g.randf() < 0.6 else ids[g.randi() % ids.size()]
				if e.type == "hit" and e.victim == 0: seq.clear()
			if v.dead: break
			if not seq.is_empty() and v.hitlag == 0 and not (v.state in ["hurt", "held", "thrown"]): break        # she could act: the string is over
		hist[mini(seq.size(), 12)] = hist.get(mini(seq.size(), 12), 0) + 1
		if seq.size() > best.size(): best = seq.duplicate()
		if v.percent - dmg0 > most and pct == 0.0: most = v.percent - dmg0; most_seq = seq.duplicate()
	t.check(best.size() <= 10, "a string of %d hits" % best.size()); return "%d tries. Longest %d hits: %s. Most from 0%%: %.0f%% by %s. Lengths %s" % [trials, best.size(), best, most, most_seq, hist]
static func _press(id: String, x: float) -> Dictionary:
	match id:
		"jab1": return {"attack": true}
		"f_tilt": return {"attack": true, "stick": Vector2(x * 0.5, 0)}
		"u_tilt": return {"attack": true, "stick": Vector2(0, 0.5)}
		"d_tilt": return {"attack": true, "stick": Vector2(0, -0.5)}
		"f_smash": return {"cstick": Vector2(x, 0)}
		"u_smash": return {"cstick": U}
		"d_smash": return {"cstick": D}
		"grab": return {"grab": true}
		"s_special": return {"special": true, "stick": Vector2(x, 0)}
		"d_special": return {"special": true, "stick": D}
		"dash_attack": return {"stick": Vector2(x, 0)}
	return {"jump": true, "stick": Vector2(x * 0.5, 0)}

## One move again and again against somebody who holds the stick away and jumps or shields as soon as she can. Which one wins most?
func qa_spam_against_a_guard(t: TestRig) -> String:
	var out := []; var slow := 4                       # the guard sees a move after 4 frames: a good guess, not a human reaction
	for id: String in ["jab1", "f_tilt", "d_tilt", "u_tilt", "f_smash", "d_smash", "grab", "n_special", "s_special", "dash_attack", "f_air", "b_air", "n_air", "d_special"]:
		start2(t, -12, 12, 0.0); var a := t.f(); var v := t.f(1); var given := 0.0; var taken := 0.0
		for k in 1500:
			if k % 300 == 299: t.put(0, -12, 0, 1); t.put(1, 12, 0, -1); a.percent = 0.0; v.percent = 0.0; a.hitlag = 0; v.hitlag = 0; a.hitstun = 0; v.hitstun = 0; a.launch_pending = false; v.launch_pending = false
			var dx := v.pos.x - a.pos.x; var c := {}
			var close: float = 40.0 if id == "s_special" else (24.0 if id == "dash_attack" else (14.0 if not (id in ["f_smash", "f_tilt"]) else 17.0))
			if a.state in ["idle", "walk", "dash", "run", "skid", "turn", "crouch"]:
				if id in ["f_air", "b_air", "n_air"]: c = {"jump": k % 2 == 0, "stick": Vector2(signf(dx) * 0.8, 0)}
				elif id == "n_special": c = {"special": k % 2 == 0, "stick": Vector2(signf(dx) * 0.3, 0)}
				elif absf(dx) >= close: c = {"stick": Vector2(signf(dx) * (1.0 if id in ["dash_attack", "s_special"] else 0.55), 0)}
				elif k % 2 == 0: c = _press(id, signf(dx)) if id != "dash_attack" else {"stick": Vector2(signf(dx), 0), "attack": a.state in ["dash", "run"]}
			elif not a.grounded and a.move.is_empty() and id.ends_with("_air") and absf(dx) < 15.0 and k % 2 == 0: c = {"attack": true} if id == "n_air" else {"cstick": Vector2(signf(dx) * (-1.0 if id == "b_air" else 1.0), 0)}
			elif not a.grounded: c = {"stick": Vector2(signf(dx) * (1.0 if a.move.is_empty() else -0.6), -1.0 if a.vel.y < 0.0 and k % 2 == 0 else 0.0)}
			elif a.state == "grab_hold" and k % 3 == 0: c = {"stick": U}
			# the guard: blocks when a move is coming, answers after it with a grab, else tilts somebody who comes close
			var q := {}; var near := absf(dx) < 17.0 and absf(v.pos.y - a.pos.y) < 12.0
			if v.state in ["shield", "shield_stun"]:
				q = {"shield": true}
				if v.state == "shield" and v.state_frame > 2 and (a.state != "attack" or a.move_frame > a.move.last_hit) and near and k % 2 == 0: q.attack = true
			elif v.state == "grab_hold": q = {"stick": R if k % 3 == 0 else Vector2.ZERO}
			elif v.state in ["idle", "walk", "crouch", "turn"]:
				if a.state == "attack" and absf(dx) < 26.0 and a.move_frame >= slow and a.move_frame <= maxi(a.move.last_hit, slow + 1): q = {"shield": true}
				elif absf(dx) < 15.0 and k % 16 == 0: q = {"attack": true, "stick": Vector2(-signf(dx) * 0.5, 0)}
			t.hold(0, c); t.hold(1, q); t.run(1)
			for e in t.sim.events:
				if e.type == "hit" and e.victim == 1: given += e.damage
				elif e.type == "hit": taken += e.damage
			for i in 2:
				if t.f(i).dead: t.put(i, -12 + 24 * i, 0); t.f(i).dead = false; t.f(i).stocks = 3; t.f(i).percent = 0.0
		out.append("%s %.0f:%.0f" % [id, given, taken])
	return "damage given : taken in 25 s   " + ", ".join(out)

## From each good starter at 0 to 100%: 60 random ways to go on, the victim jumps away or shields on the first free frame. Best string without a gap.
func qa_strings_from_starters(t: TestRig) -> String:
	var g := RandomNumberGenerator.new(); g.seed = 5; var out := ""; var longest := 0; var follow := ["u_air", "f_air", "b_air", "n_air", "u_tilt", "f_tilt", "d_tilt", "jab1", "u_smash", "f_smash", "u_special", "s_special", "dash_attack", "grab"]
	for st: String in ["d_throw", "u_throw", "f_throw", "d_tilt", "u_tilt", "jab1", "f_air", "n_air", "u_air", "dash_attack", "s_special"]:
		out += "\n      %-12s" % st
		for pct in [0, 30, 60, 100]:
			var best := 0.0; var bs := []
			for k in 60:
				var r := _string(t, g, st, float(pct), follow); longest = maxi(longest, r[1].size())
				if r[0] > best: best = r[0]; bs = r[1]
			out += " %3d%%: %2.0f%% %s " % [pct, best, "-".join(bs.slice(1))]
	t.check(longest <= 8, "%d hits in a string" % longest); return "longest %d hits. Damage and what follows:%s" % [longest, out]
func _string(t: TestRig, g: RandomNumberGenerator, st: String, pct: float, follow: Array) -> Array:
	start2(t, 0, 9, pct); var a := t.f(); var v := t.f(1); var m: Dictionary = a.data.moves[st]; var seq := []; var next: String = follow[g.randi() % follow.size()]; var dashy := g.randf() < 0.5; var di: Vector2 = [Vector2.ZERO, L, R][g.randi() % 3]; var full := g.randf() < 0.5; var last := 0
	if m.has("throw"): SimGrab._catch(t.sim, a, v); SimMoves.start(t.sim, a, st); v.set_state("thrown")
	else:
		if m.air: t.put(0, 0, 7, 1); a.vel.y = -1.3; a.fast_falling = true
		SimMoves.start(t.sim, a, st)
	for k in 260:
		var c := {}; var free: bool = a.hitlag == 0 and (a.state in ["idle", "walk", "dash", "run", "skid", "turn", "crouch", "jump", "double_jump", "fall"] or (a.state in ["attack", "land"])); var dx := v.pos.x + (v.kb_vel.x + v.vel.x) * 6.0 - a.pos.x; var dy := v.pos.y + (v.kb_vel.y + v.vel.y) * 6.0 - a.pos.y; var s := signf(dx) if dx != 0.0 else 1.0; var air: bool = a.data.moves[next].air
		if a.state == "grab_hold": c = {"stick": [U, D, R, L][g.randi() % 4]}
		elif free and k % 2 == 0:
			if a.grounded:
				if air or dy > 22.0: c = {"jump": true, "stick": Vector2(clampf(dx * 0.1, -1, 1), 0)}
				elif absf(dx) < 15.0: c = _press(next, s) if next != "u_special" else {"special": true, "stick": U}
				else: c = {"stick": Vector2(s, 0)}
			elif absf(dx) < 17.0 and absf(dy) < 19.0: c = {"attack": true} if next == "n_air" else {"cstick": (U if dy > 9.0 else (D if dy < -9.0 else Vector2(s, 0))), "stick": Vector2(s * 0.7, 0)}
			elif a.jumps_left > 0 and dy > 12.0 and a.vel.y < 0.6: c = {"jump": true, "stick": Vector2(clampf(dx * 0.1, -1, 1), 0)}
			else: c = {"stick": Vector2(clampf(dx * 0.15, -1, 1), 0)}
		elif free and (dashy or not a.grounded): c = {"stick": Vector2(clampf(dx * 0.15, -1, 1), 0)}
		if a.state == "jumpsquat" and full: c["jump"] = true
		t.hold(0, c); t.hold(1, {"stick": di} if v.state == "hurt" else {}); t.run(1)
		for e in t.sim.events:
			if e.type == "hit" and e.victim == 1: seq.append(e.id); next = follow[g.randi() % follow.size()]; last = k
		if v.dead or (not seq.is_empty() and v.hitlag == 0 and not (v.state in ["hurt", "held", "thrown"])) or k - last > 80: break
	return [v.percent - pct, seq]

## From which places off stage does Skip get back without any jump left? Best of several sticks. # = yes, . = no. Rows = height, columns = distance from the ledge.
func qa_recovery_map(t: TestRig) -> String:
	var out := ""
	for mode: String in ["boot on", "boot off, lies near the middle", "boot off, far side of the stage"]:
		out += "\n      %s, no jump left; u outside the ledge: 5 to 125 in steps of 10" % mode; var yes := 0
		for y in range(20, -121, -20):
			var line := "\n      y %5d  " % y
			for dx in range(5, 126, 10):
				var ok := false
				for st: Vector2 in [Vector2(0, 1), Vector2(-0.45, 0.88), Vector2(0.4, 0.9)]:
					start2(t, -10, -60, 0.0); var f := t.f()
					if mode != "boot on":
						t.put(0, 20.0 if mode.contains("near") else -78.0, 0, -1 if mode.contains("near") else 1); t.put(1, 79, 0); t.f(1).invuln = 999; SimMoves.start(t.sim, f, "n_special"); t.run(75)
						if f.kit.boot == null: continue
						f.kit.boot.pos.x = 0.0 if mode.contains("near") else -70.0
					t.put(0, 80.0 + dx, y, -1); f.jumps_left = 0; f.vel = Vector2(0, -1.0); var k2 := 0; t.hold(0, {"special": true, "stick": st}); t.run(1)
					for k in 200:
						var s := {"stick": Vector2(st.x if f.state == "attack" and f.move.id == "u_special" else (-1.0 if f.pos.x > 82.0 else 0.0), 0)}
						if f.state == "fall" and f.vars.boot and k > 5 and k % 2 == 0: s = {"special": true, "stick": Vector2(-0.45, 0.88) if f.pos.x > 90.0 else Vector2(0, 1)}
						t.hold(0, s); t.run(1); k2 = k
						if f.dead or f.grounded or f.ledge >= 0: break
					if not f.dead and (f.grounded or f.ledge >= 0) and k2 > 0: ok = true; break
				line += "#" if ok else "."; yes += 1 if ok else 0
			out += line
		out += "   (%d of 104)" % yes
	return out
