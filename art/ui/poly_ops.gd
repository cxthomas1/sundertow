extends SceneTree
## Helper of build_font.py: polygon booleans and mitred offsets with Godot's clipper.
## godot --headless -s art/ui/poly_ops.gd -- in.json out.json   in: {name: [[op, [[x,y],..]], ..]}   out: {name: {"face": contours, "plate": contours}}
func _initialize() -> void:
	var a := OS.get_cmdline_user_args(); var src: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(a[0])); var grow := float(a[2]); var res := {}
	for n in src:
		var cur: Array = []
		for o in src[n]:
			var p := PackedVector2Array(); for v in o[1]: p.append(Vector2(v[0], v[1]))
			if Geometry2D.is_polygon_clockwise(p): p.reverse()
			if o[0] == "+": cur = _add(cur, p)
			else: cur = _sub(cur, p)
		res[n] = {"face": _out(cur), "plate": _out(_grow(cur, grow))}
	var f := FileAccess.open(a[1], FileAccess.WRITE); f.store_string(JSON.stringify(res)); f.close(); quit()

# A shape is a list of contours: outer rings counter-clockwise, holes clockwise.
func _split(s: Array) -> Array:
	var o := []; var h := []
	for c in s: (h if Geometry2D.is_polygon_clockwise(c) else o).append(c)
	return [o, h]
func _add(s: Array, p: PackedVector2Array) -> Array:
	var sp := _split(s); var outs: Array = sp[0]; var holes: Array = []
	for h in sp[1]:
		var hh: PackedVector2Array = h.duplicate(); hh.reverse(); holes.append_array(Geometry2D.clip_polygons(hh, p))
	var acc: Array = [p]; var rest := []; var new_holes := []
	for o in outs:
		var merged := false; var m: PackedVector2Array = acc[0]
		var r := Geometry2D.merge_polygons(m, o); var ro := []; 
		for c in r: (new_holes if Geometry2D.is_polygon_clockwise(c) else ro).append(c)
		if ro.size() == 1: acc[0] = ro[0]; merged = true
		if not merged: rest.append(o)
	var out: Array = [acc[0]]; out.append_array(rest)
	for h in holes: 
		var q: PackedVector2Array = h.duplicate(); if not Geometry2D.is_polygon_clockwise(q): q.reverse()
		out.append(q)
	# holes made by the merge are real only where nothing else fills them: they were checked against the new part above
	for h in new_holes: out.append(h)
	return out
func _sub(s: Array, p: PackedVector2Array) -> Array:
	var sp := _split(s); var out := []; var holes: Array = sp[1]; var cut: Array = [p]
	# join the cutter with every hole it touches, so a cut through a counter opens it
	var keep := []
	for h in holes:
		var hh: PackedVector2Array = h.duplicate(); hh.reverse(); var joined := false
		for i in cut.size():
			var r := Geometry2D.merge_polygons(cut[i], hh); var n := 0
			for c in r: if not Geometry2D.is_polygon_clockwise(c): n += 1
			if n == 1 and Geometry2D.intersect_polygons(cut[i], hh).size() > 0:
				for c in r: if not Geometry2D.is_polygon_clockwise(c): cut[i] = c
				joined = true; break
		if not joined: keep.append(h)
	for o in sp[0]:
		var parts: Array = [o]
		for k in cut:
			var nx := []
			for q in parts:
				if Geometry2D.is_polygon_clockwise(q): nx.append(q); continue
				nx.append_array(Geometry2D.clip_polygons(q, k))
			parts = nx
		out.append_array(parts)
	out.append_array(keep); return out
func _grow(s: Array, d: float) -> Array:
	var sp := _split(s); var acc: Array = []
	for o in sp[0]:
		for g in Geometry2D.offset_polygon(o, d, Geometry2D.JOIN_MITER): acc = [g] if acc.is_empty() else _add(acc, g)
	for h in sp[1]:
		var hh: PackedVector2Array = h.duplicate(); hh.reverse()
		for g in Geometry2D.offset_polygon(hh, -d, Geometry2D.JOIN_MITER): acc = _sub(acc, g)
	return acc
func _out(s: Array) -> Array:
	var r := []
	for c in s:
		var q := []; for v in c: q.append([snappedf(v.x, 0.01), snappedf(v.y, 0.01)])
		r.append(q)
	return r
