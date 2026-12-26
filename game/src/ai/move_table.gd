class_name MoveTable
extends RefCounted
## What each move of a fighter reaches and when, computed from the move data. The CPU needs no hand-written ranges.
static var _cache := {}
const GROUND := ["jab1", "f_tilt", "u_tilt", "d_tilt", "f_heavy", "u_heavy", "d_heavy", "grab"]
const RUNNING := ["dash_attack", "dash_grab", "f_heavy", "u_heavy", "d_heavy"]
const AIR := ["n_air", "f_air", "b_air", "u_air", "d_air"]
var rows := {}      # id -> see _add
var rise := {}      # id -> height that the move's own motion climbs

static func get_for(id: String, moves: Dictionary) -> MoveTable:
	if not _cache.has(id):
		var t := MoveTable.new()
		for m in moves: t._add(m, moves[m])
		for m in moves:                                      # the first jab is worth what usually comes after it
			var q: String = m; var part := 0.7
			while moves[q].has("cancel") and part > 0.3: q = moves[q].cancel.into[0]; t.rows[m].damage += float(t.rows[q].damage) * part; part *= 0.8
		_cache[id] = t
	return _cache[id]
static func clear_cache() -> void: _cache.clear()

## boxes: [first frame, last frame, x0, x1, y0, y1], x = forward. start, end: active frames. free: first frame another action may start. best: the strongest hit.
func _add(id: String, m: Dictionary) -> void:
	var r := {"id": id, "boxes": [], "start": 999, "end": 0, "total": int(m.total), "free": mini(int(m.cancel_frame), int(m.total) + 1), "damage": 0.0, "best": {}, "air": bool(m.air), "lag": int(m.landing_lag), "motion": m.motion, "grab": m.has("grab"), "heavy": bool(m.heavy)}
	var groups := {}
	for h: Dictionary in m.hitboxes:
		_box(r, h.frames, h.offset, h.offset2, h.radius); groups[h.group] = maxf(groups.get(h.group, 0.0), h.damage)
		if r.best.is_empty() or h.damage > r.best.damage: r.best = h
	for g in groups: r.damage += groups[g]
	if m.has("grab"): _box(r, m.grab.frames, m.grab.offset, m.grab.offset, float(m.grab.radius)); r.damage = 7.0
	rows[id] = r
	var up := 0.0
	for q: Dictionary in m.motion: up += maxf(0.0, float(q.get("vy", 0.0))) * (q.frames[1] - q.frames[0] + 1)
	rise[id] = up
func _box(r: Dictionary, fr: Array, a: Vector2, b: Vector2, rad: float) -> void:
	r.boxes.append([int(fr[0]), int(fr[1]), minf(a.x, b.x) - rad, maxf(a.x, b.x) + rad, minf(a.y, b.y) - rad, maxf(a.y, b.y) + rad]); r.start = mini(r.start, int(fr[0])); r.end = maxi(r.end, int(fr[1]))

## First frame of the move on which it meets a body, or -1. mine, theirs: feet positions, one per frame, entry 0 = one frame after the press.
## side: 1 or -1, where the attacker looks. half: half width of the body, tall: its height.
## from: the press is that many entries later.
func meets(id: String, mine: PackedVector2Array, theirs: PackedVector2Array, side: float, half: float, tall: float, from := 0) -> int:
	var r: Dictionary = rows[id]
	for k in range(r.start, mini(r.end, mini(mine.size(), theirs.size()) - from) + 1):
		var d := theirs[k - 1 + from] - mine[k - 1 + from]; var x := d.x * side
		for b: Array in r.boxes:
			if k >= b[0] and k <= b[1] and x + half > b[2] and x - half < b[3] and d.y + tall > b[4] and d.y < b[5]: return k
	return -1
