class_name MoveTable
extends RefCounted
## What each move of a fighter reaches and when, computed from the move data. The CPU needs no hand-written ranges.
static var _cache := {}
const GROUND := ["jab1", "f_tilt", "u_tilt", "d_tilt", "f_smash", "u_smash", "d_smash", "dash_attack"]
const AIR := ["n_air", "f_air", "b_air", "u_air", "d_air"]
var rows := {}      # id -> {x0, x1, y0, y1, start, end, total, damage, kill, angle}

static func get_for(id: String, moves: Dictionary) -> MoveTable:
	if not _cache.has(id):
		var t := MoveTable.new()
		for m in moves: t._add(m, moves[m])
		_cache[id] = t
	return _cache[id]

func _add(id: String, m: Dictionary) -> void:
	var r := {"x0": 1e9, "x1": -1e9, "y0": 1e9, "y1": -1e9, "start": 999, "end": 0, "total": int(m.get("total", 40)), "damage": 0.0, "kill": 0.0, "angle": 45.0}
	var best := 0.0; var groups := {}
	for h in m.get("hitboxes", []):
		var rad := float(h.radius)
		for o in [h.offset, h.get("offset2", h.offset)]:
			r.x0 = minf(r.x0, o[0] - rad); r.x1 = maxf(r.x1, o[0] + rad); r.y0 = minf(r.y0, o[1] - rad); r.y1 = maxf(r.y1, o[1] + rad)
		r.start = mini(r.start, int(h.frames[0])); r.end = maxi(r.end, int(h.frames[1]))
		var g = h.get("group", 0); groups[g] = maxf(groups.get(g, 0.0), float(h.damage))
		var kb := float(h.damage) * float(h.kbg) / 100.0 + float(h.bkb) * 0.1
		if kb > best: best = kb; r.kill = kb; r.angle = float(h.angle)
	for g in groups: r.damage += groups[g]
	if m.has("grab"):
		var gr: Dictionary = m.grab; r.x0 = 0.0; r.x1 = gr.offset[0] + gr.radius; r.y0 = gr.offset[1] - gr.radius; r.y1 = gr.offset[1] + gr.radius; r.start = int(gr.frames[0]); r.end = int(gr.frames[1]); r.damage = 7.0
	rows[id] = r

## Does the move reach a body (centre rel, half width hw, half height hh)? rel.x is in front of the attacker.
func reaches(id: String, rel: Vector2, hw: float, hh: float) -> bool:
	if not rows.has(id): return false
	var r: Dictionary = rows[id]
	return rel.x + hw > r.x0 and rel.x - hw < r.x1 and rel.y + hh > r.y0 and rel.y - hh < r.y1
