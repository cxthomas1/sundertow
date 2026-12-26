extends RefCounted
## name:value,name:value  e.g. humph.dmg=1.12,humph.total=0.92,skip.dmg=0.9
static func apply(s: String) -> void:
	for p in s.split(","):
		var kv := p.split("="); var w := kv[0].split("."); var v := float(kv[1]) if kv.size() > 1 else 0.0; var d := FighterData.get_for(w[0])
		match w[1]:
			"dmg":
				for k in d.moves:
					var m: Dictionary = d.moves[k]
					for h in m.hitboxes: h.damage *= v
			"total":
				for k in d.moves:
					var m: Dictionary = d.moves[k]
					if m.hitboxes.is_empty() or k in ["s_special", "u_special", "d_special", "ultimate", "s_special_five"]: continue
					var last: int = m.last_hit; var t := maxi(last + 4, int(round(last + (m.total - last) * v))); m.cancel_frame += t - int(m.total); m.total = t
			"lag":
				for k in d.moves: d.moves[k].landing_lag = int(round(d.moves[k].landing_lag * v))
			"oldbox":        # the body of 20 u without the crest, as before the review
				d.hurtboxes[1].a.y = 16.8; d.hurtboxes[1].b.y = 17.2
				for k in d.moves:
					if d.moves[k].has("hurtboxes"):
						for w2 in d.moves[k].hurtboxes:
							var q: Dictionary = w2.boxes[1]; var up: float = {12.2: 2.2, 13.8: 2.2, 11.2: 1.8}.get(snappedf(q.a.y, 0.1), 0.0); q.a.y += up; q.b.y += up
			"run": d.run *= v
			"dash": d.dash *= v
			"weight": d.weight = v
			"accel": d.air_accel = v
			"mv":            # humph.mv.f_tilt.damage=9
				var m: Dictionary = d.moves[w[2]]
				if w[3] == "total": m.cancel_frame += int(v) - int(m.total); m.total = int(v)
				elif w[3] in ["damage", "kbg", "bkb"]:
					for h in m.hitboxes: h[w[3]] = v
				elif w[3] == "shift":
					for h in m.hitboxes: h.frames = [h.frames[0] + int(v), h.frames[1] + int(v)]
					m.first_hit += int(v); m.last_hit += int(v)
				elif w[3] == "life": m.spawn.life = int(v)
				elif w[3] == "sdmg": m.spawn.damage = v
				elif w[3] == "hdmg": m.hold.damage = v
				elif w[3] == "pf": m.per_finger = v
				elif w[3] == "angle":
					for h in m.hitboxes: h.angle = v
				elif w[3] in ["tangle", "tbkb", "tkbg", "tdamage"]: m["throw"][w[3].substr(1)] = v
				elif w[3] == "at": m.echo.at = int(v)
			"kit": d.kit_data[w[2]] = v
			"kt": d.kit_data[w[2]][w[3]] = v
			"plain": d.raw["_plain"] = true
