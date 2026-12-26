class_name CpuPlan
extends RefCounted
## Looks for a jump with an aerial that meets the opponent: after a hit, or outside at the edge. It flies its own body forward with the physics
## everybody knows, and takes the opponent's way from the old picture (cpu_eye.gd). It changes nothing.

## Feet of f, one entry per tick, entry 0 = the tick of the press. kind: "short" or "full" (from the ground), "double" (in the air),
## "off" (runs over the edge and falls). dir: the stick. wait: ticks before the press.
static func flight(sim: MatchSim, f: SimFighter, kind: String, dir: float, n: int, wait := 0) -> PackedVector2Array:
	var out := PackedVector2Array(); var r := sim.rules; var p := f.pos; var v := f.vel + f.kb_vel; var d := f.data; var g := f.stat("gravity", d.gravity); var top := f.stat("air_speed", d.air_speed)
	var start := wait + (1 if kind == "double" else d.jumpsquat + 1); var up: Vector2 = d.jump_v.get(kind, Vector2.ZERO); var rise := 0; var air := kind == "double"; var lip := absf(sim.stage.ledge(1 if dir > 0.0 else 0).x)
	for k in range(1, n + 1):
		if kind == "off":
			if not air: v = Vector2(f.stat("dash", d.dash) * signf(dir), 0.0); air = p.x * signf(dir) > lip
		elif k == start:
			v = Vector2(dir * top if kind == "double" else clampf(v.x * r.jump_carry + dir * r.jump_drift, -top * r.jump_vx_max_mult, top * r.jump_vx_max_mult), up.x); rise = r.jump_rise_frames; air = true
		if not air and kind != "off": v = Vector2(move_toward(v.x, 0.0, d.traction), 0.0)
		p += v
		if air:
			v.x = move_toward(v.x, dir * top, d.air_accel)
			if rise > 0: rise -= 1; v.y -= up.y
			else: v.y = maxf(v.y - g, -d.fall)
		out.append(p)
	return out

## The best plan: {score, kind, dir, id, press: tick of the attack, at: tick of the hit, face: 1 or -1}, {} = none.
## o: n = ticks to look ahead, open = ticks the opponent can do nothing, kinds, ids, out = how far beyond the edge it may meet, low = lowest feet, late = shaky fingers.
static func find(sim: MatchSim, f: SimFighter, t: SimFighter, s: Dictionary, tab: MoveTable, o: Dictionary) -> Dictionary:
	var n: int = o.n; var way := CpuEye.path(sim, t, s, n); var best := {}; var js := f.data.jumpsquat; var inv: int = int(s.inv) - int(s.age); var most: float = float(o.get("out", -4.0)); var low: float = o.get("low", 0.0)
	var to := signf(way[mini(18, n - 1)].x - f.pos.x); var dirs := [to, 0.0] if to != 0.0 else [0.0]; var faces := [f.facing, -f.facing] if f.grounded and o.get("turn", false) else [f.facing]
	for face: int in faces:
		var wait := int(o.get("wait", 0)) + (0 if face == f.facing else 2)
		for kind: String in o.kinds:
			for dir: float in dirs:
				if kind == "off" and dir == 0.0: continue
				var mine := flight(sim, f, kind, dir, n, wait); var first := wait + (2 if kind == "double" else (js + 1 if kind == "short" else (js + 2 if kind == "full" else 1))) + int(o.get("late", 0)) % 3
				for id: String in o.ids:
					var r: Dictionary = tab.rows.get(id, {}); if r.is_empty(): continue
					for q in range(first, n - int(r.start), 2):
						if kind == "off" and mine[q - 1].y > -0.5: continue
						var gap := way[mini(q + int(r.start), n) - 1] - mine[mini(q + int(r.start), n) - 1]
						if absf(gap.x) > 22.0 or absf(gap.y) > 34.0: continue
						var k := tab.meets(id, mine, way, float(face), CpuEye.HALF, CpuEye.TALL, q - 1)
						if k < 0: continue
						var at := q + k - 1; var here := mine[mini(at, n) - 1]; var there := way[mini(at, n) - 1]
						if at <= inv: continue
						if absf(here.x) > absf(sim.stage.ledge(1 if here.x > 0.0 else 0).x) + most or here.y < low: break
						if low < 0.0:                                 # outside: the move must be over while there is still a way home
							var end := q + mini(int(r.free), int(r.total)); if mine[mini(end, n) - 1].y - maxi(0, end - n) * f.data.fall < low - 18.0: continue
						var sure := 1.0 if at <= int(o.open) else 0.75 * exp(-(at - maxi(int(o.open), 0)) / float(o.get("fade", 26.0)))
						var worth: float = r.damage; var side := float(face) * (-1.0 if id == "b_air" else 1.0)
						if CpuEye.kills(sim, r.best, r.damage, s.pct, t.data.weight, there, side, false): worth += 16.0
						var score := sure * worth - at * 0.05
						if best.is_empty() or score > best.score: best = {"score": score, "kind": kind, "dir": dir, "id": id, "press": q, "at": at, "face": face}
						break                                    # the earliest one with this move is good enough
	return best
