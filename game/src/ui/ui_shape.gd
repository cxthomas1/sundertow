class_name UiShape
extends RefCounted
## A flat shape with straight edges, drawn as triangles with a thin feathered rim: clean edges at any scale, without multisampling (the Compatibility renderer has none in 2D).
## Loops: outer rings counter-clockwise, holes clockwise (Geometry2D's convention).

var loops: Array[PackedVector2Array] = []
var _v := PackedVector2Array(); var _i := PackedInt32Array()                    # fill
var _bp := PackedVector2Array(); var _bn := PackedVector2Array(); var _bi := PackedInt32Array()  # rim: points, outward normals (zero for the inner row), indices
var _bo := PackedVector2Array(); var _bk := -1.0
var _back := {}
var bounds := Rect2()

static func from(polys: Array) -> UiShape:
	var s := UiShape.new()
	for p in polys:
		if (p as PackedVector2Array).size() > 2: s.loops.append(p)
	s._build(); return s

## One simple polygon, any winding.
static func poly(p: PackedVector2Array) -> UiShape:
	var q := p.duplicate(); if Geometry2D.is_polygon_clockwise(q): q.reverse()
	return from([q])

func _sort() -> Array:
	var o: Array[PackedVector2Array] = []; var h: Array[PackedVector2Array] = []
	for l in loops:
		if Geometry2D.is_polygon_clockwise(l): h.append(l)
		else: o.append(l)
	return [o, h]

func _build() -> void:
	var sp := _sort(); var holes: Array = []
	for h: PackedVector2Array in sp[1]: var r := h.duplicate(); r.reverse(); holes.append(r)
	for o: PackedVector2Array in sp[0]: _fill(o, holes)
	for l in loops:
		var n := l.size(); var base := _bp.size()
		for k in n:
			var a := l[(k + n - 1) % n]; var b := l[k]; var c := l[(k + 1) % n]; var e := (b - a).normalized(); var g := (c - b).normalized()
			var n1 := Vector2(e.y, -e.x); var n2 := Vector2(g.y, -g.x); var m := (n1 + n2) / maxf(1.0 + n1.dot(n2), 0.35)
			_bp.append(b); _bp.append(b); _bn.append(Vector2.ZERO); _bn.append(m)
			var i0 := base + k * 2; var i1 := base + (k + 1) % n * 2
			_bi.append_array(PackedInt32Array([i0, i0 + 1, i1, i1, i0 + 1, i1 + 1]))
	if _bp.size() > 0:
		bounds = Rect2(_bp[0], Vector2.ZERO)
		for p in _bp: bounds = bounds.expand(p)

static func _box(o: PackedVector2Array) -> Rect2:
	var r := Rect2(o[0], Vector2.ZERO)
	for p in o: r = r.expand(p)
	return r

# Holes are opened by cutting the shape into vertical bands through each hole.
func _fill(o: PackedVector2Array, holes: Array) -> void:
	var r := _box(o).grow(8.0); var xs: Array[float] = []; var mine: Array = []
	for h: PackedVector2Array in holes:
		var b := _box(h)
		if r.encloses(b): xs.append(b.get_center().x); mine.append(h)
	if xs.is_empty(): _tri(o); return
	xs.sort(); xs.append(r.end.x); var x0 := r.position.x
	for x in xs:
		if x - x0 < 0.5: continue
		var band := PackedVector2Array([Vector2(x0, r.position.y), Vector2(x, r.position.y), Vector2(x, r.end.y), Vector2(x0, r.end.y)]); x0 = x
		var ps: Array = Geometry2D.intersect_polygons(o, band)
		for h: PackedVector2Array in mine:
			var nx: Array = []
			for q: PackedVector2Array in ps: nx.append_array(Geometry2D.clip_polygons(q, h))
			ps = nx
		for q: PackedVector2Array in ps: _tri(q)

func _tri(p: PackedVector2Array) -> void:
	var t := Geometry2D.triangulate_polygon(p); var b := _v.size()
	_v.append_array(p)
	for k in t: _i.append(b + k)

## A solid backing d units larger all round, corners kept sharp, holes and gaps between letters closed.
func backing(d: float) -> UiShape:
	var key := roundi(d * 8.0)
	if _back.has(key): return _back[key]
	var acc: Array = []
	for o: PackedVector2Array in _sort()[0]:
		for g: PackedVector2Array in Geometry2D.offset_polygon(o, d, Geometry2D.JOIN_MITER):
			if Geometry2D.is_polygon_clockwise(g): continue
			var cur := g; var rest: Array = []
			for a: PackedVector2Array in acc:
				var m := Geometry2D.merge_polygons(a, cur); var outer: Array = m.filter(func(q: PackedVector2Array) -> bool: return not Geometry2D.is_polygon_clockwise(q))
				if outer.size() == 1: cur = outer[0]
				else: rest.append(a)
			rest.append(cur); acc = rest
	_back[key] = from(acc); return _back[key]

## Cut along the line a-b. Returns [left of a->b (above, for a line running right), the other side], each pulled back by gap / 2.
func split(a: Vector2, b: Vector2, gap := 0.0) -> Array[UiShape]:
	var d := (b - a).normalized(); var n := Vector2(d.y, -d.x); var out: Array[UiShape] = []
	for side: float in [1.0, -1.0]:
		var o := n * side * gap * 0.5; var far := n * side * 20000.0; var p := a - d * 20000.0; var q := b + d * 20000.0
		var half := PackedVector2Array([p + o, q + o, q + far, p + far]); if Geometry2D.is_polygon_clockwise(half): half.reverse()
		var res: Array = []; var sp := _sort()
		for r: PackedVector2Array in sp[0]:
			var ps: Array = Geometry2D.intersect_polygons(r, half)
			for h: PackedVector2Array in sp[1]:
				var hh := h.duplicate(); hh.reverse(); var nx: Array = []
				for s: PackedVector2Array in ps:
					if Geometry2D.is_polygon_clockwise(s): nx.append(s)
					else: nx.append_array(Geometry2D.clip_polygons(s, hh))
				ps = nx
			res.append_array(ps)
		out.append(from(res))
	return out

## Draw into a canvas item. px = size of one screen pixel in the units after xf.
func draw(item: RID, xf: Transform2D, col: Color, px := 1.0) -> void:
	if _i.is_empty() or col.a <= 0.0: return
	RenderingServer.canvas_item_add_triangle_array(item, _i, xf * _v, PackedColorArray([col]))
	var s := xf.get_scale(); var k := px / maxf(maxf(absf(s.x), absf(s.y)), 1e-5)
	if absf(k - _bk) > 1e-4 * maxf(k, 1.0):
		_bk = k; _bo.resize(_bp.size())
		for j in _bp.size(): _bo[j] = _bp[j] + _bn[j] * k
	var cols := PackedColorArray(); cols.resize(_bp.size()); cols.fill(col); var clear := Color(col, 0.0)
	for j in range(1, cols.size(), 2): cols[j] = clear
	RenderingServer.canvas_item_add_triangle_array(item, _bi, xf * _bo, cols)
