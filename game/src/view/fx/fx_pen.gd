class_name FxPen
extends RefCounted
## A vector pen for hand-drawn effect cels. All shapes are flat polygons in u (1 u = 0.1 Godot units), painted back to front.
## Every triangle carries a tone slot, the colour comes later from the family table, so one drawing serves every fighter and player colour.

enum { INK, DEEP, MID, LIGHT, WHITE, ACCENT, SHADE, ACCENT_DARK }
var v := PackedVector3Array(); var uv := PackedVector2Array(); var ix := PackedInt32Array()
var rng := RandomNumberGenerator.new()   # the same for every drawing of one book: shapes stay themselves
var boil := RandomNumberGenerator.new()  # new for every drawing: the small wobble of a hand
var xf := Transform2D()

func reset(seed_shape: int, seed_drawing: int) -> void:
	v = PackedVector3Array(); uv = PackedVector2Array(); ix = PackedInt32Array(); rng.seed = seed_shape; boil.seed = seed_drawing; xf = Transform2D()

func mesh() -> ArrayMesh:
	if v.is_empty(): return null
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_TEX_UV] = uv; a[Mesh.ARRAY_INDEX] = ix
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return m

## Clear for a drawing that is made new on every tick (trails). Keeps the dice.
func wipe() -> void: v.clear(); uv.clear(); ix.clear(); xf = Transform2D()
## Put the drawing into an existing mesh. False = there was nothing to draw.
func into(m: ArrayMesh) -> bool:
	m.clear_surfaces()
	if v.is_empty(): return false
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_TEX_UV] = uv; a[Mesh.ARRAY_INDEX] = ix; m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return true

func _pt(p: Vector2, slot: int) -> void: var q := xf * p; v.append(Vector3(q.x, q.y, 0)); uv.append(Vector2(slot, 0))

# ---------------------------------------------------------------- fills
func poly(c: PackedVector2Array, slot: int) -> void:
	if c.size() < 3: return
	var t := Geometry2D.triangulate_polygon(c); var b := v.size()
	if t.is_empty(): return
	for p in c: _pt(p, slot)
	for i in t: ix.append(b + i)
## Fill a star-shaped contour from its middle. Never fails, unlike a general polygon.
func fan(c: Vector2, o: PackedVector2Array, slot: int) -> void:
	var b := v.size(); _pt(c, slot); var n := o.size()
	for p in o: _pt(p, slot)
	for i in n: ix.append(b); ix.append(b + 1 + i); ix.append(b + 1 + (i + 1) % n)
## Fill between two contours with the same number of points.
func band(o: PackedVector2Array, n: PackedVector2Array, slot: int, closed := true) -> void:
	var b := v.size(); var c := o.size()
	for i in c: _pt(o[i], slot); _pt(n[i], slot)
	for i in (c if closed else c - 1): var j := (i + 1) % c; ix.append_array([b + i * 2, b + j * 2, b + i * 2 + 1, b + i * 2 + 1, b + j * 2, b + j * 2 + 1])

static func dir(a: float) -> Vector2: return Vector2(cos(a), sin(a))
static func quad(a: Vector2, c: Vector2, b: Vector2, t: float) -> Vector2: return a.lerp(c, t).lerp(c.lerp(b, t), t)
static func out(t: float) -> float: return 1.0 - pow(1.0 - clampf(t, 0.0, 1.0), 3.0)

# ---------------------------------------------------------------- strokes
## A tapered stroke from a to b: widest (w) at share k of its length, sharp at both ends, bent sideways by bend.
func wedge(a: Vector2, b: Vector2, w: float, slot: int, k := 0.3, bend := 0.0, ink := 0.0, steps := 8) -> void:
	if ink > 0.0:
		var d := (b - a).normalized(); wedge(a - d * ink * 1.6 + Vector2(0.25, -0.35) * ink, b + d * ink * 3.0 + Vector2(0.25, -0.35) * ink, w + ink * 2.0, INK, k, bend, 0.0, steps)
	var n := (b - a).orthogonal().normalized(); var c := (a + b) * 0.5 + n * bend * 2.0; var l := PackedVector2Array(); var r := PackedVector2Array()
	for i in steps + 1:
		var t := float(i) / steps; var h := w * 0.5 * (pow(sin(PI * t), 0.85) if k == 0.5 else (pow(t / k, 0.75) if t < k else pow((1.0 - t) / (1.0 - k), 1.1))); var q := quad(a, c, b, t); var tg := (quad(a, c, b, minf(t + 0.02, 1.0)) - quad(a, c, b, maxf(t - 0.02, 0.0))).orthogonal().normalized()
		l.append(q + tg * h); r.append(q - tg * h)
	band(l, r, slot, false)

## A band along a path. path[0] = the head. Swells over the first share `head`, then runs out to a point. side = moved sideways by this much.
func strand(path: PackedVector2Array, w: float, slot: int, head := 0.12, side := 0.0, ink := 0.0, wob := 0.0, ph := 0.0) -> void:
	var n := path.size()
	if n < 3: return
	if ink > 0.0: strand(path, w + ink * 2.0, INK, head * 0.8, side, 0.0, wob, ph)
	var l := PackedVector2Array(); var r := PackedVector2Array(); var off := Vector2(0.25, -0.35) * (0.3 if slot == INK else 0.0)
	for i in n:
		var t := float(i) / (n - 1); var h := w * 0.5 * (sqrt(t / head) if t < head else pow((1.0 - t) / (1.0 - head), 0.85)); var tg := (path[maxi(i - 1, 0)] - path[mini(i + 1, n - 1)]).normalized().orthogonal(); var o := side * minf(1.0, 0.35 + t) + wob * t * sin(t * 9.0 - ph)
		var c := path[i] + tg * o + off; l.append(c + tg * h); r.append(c - tg * h)
	band(l, r, slot, false)

## A straight-cut ray: four corners, like a shape cut with a knife. k = where it is widest.
func ray(a: Vector2, b: Vector2, w: float, slot: int, k := 0.22, ink := 0.0, skew := 0.12) -> void:
	var d := b - a; var u := d.normalized(); var n := u.orthogonal(); var m := a + d * k
	if ink > 0.0: var o := Vector2(0.25, -0.35) * ink; poly(PackedVector2Array([a - u * ink * 1.8 + o, m + n * (w * 0.5 + ink) + o, b + u * ink * 3.5 + o, m - n * (w * 0.5 + ink) + d * skew + o]), INK)
	poly(PackedVector2Array([a, m + n * w * 0.5, b, m - n * w * 0.5 + d * skew]), slot)

## A crescent along an ellipse from angle a0 to a1, thickest in the middle, sharp at the ends.
func arc(c: Vector2, r: float, a0: float, a1: float, w: float, slot: int, sq := Vector2.ONE, rot := 0.0, ink := 0.0, lean := 0.5, steps := 18) -> void:
	if ink > 0.0: var e := ink * 1.5 / maxf(r, 0.1) * signf(a1 - a0); arc(c, r, a0 - e, a1 + e, w + ink * 2.0, INK, sq, rot, 0.0, lean, steps)
	var o := PackedVector2Array(); var n := PackedVector2Array(); var ca := cos(rot); var sa := sin(rot)
	for i in steps + 1:
		var t := float(i) / steps; var a := lerpf(a0, a1, t); var h := w * 0.5 * pow(sin(PI * (pow(t, log(0.5) / log(lean)))), 0.8) if t > 0.0 and t < 1.0 else 0.0
		for s in 2:
			var q := dir(a) * (r + (h if s == 0 else -h)) * sq; q = c + Vector2(q.x * ca - q.y * sa, q.x * sa + q.y * ca)
			if s == 0: o.append(q)
			else: n.append(q)
	band(o, n, slot, false)

## A ring drawn as a few crescents of different length, so it looks pulled by a brush and not stamped.
func ring(c: Vector2, r: float, w: float, slot: int, parts := 3, sq := Vector2.ONE, rot := 0.0, ink := 0.0, cover := 0.9, a_off := 0.0) -> void:
	var a := a_off; var cuts := []; var sum := 0.0
	for i in parts: var s := rng.randf_range(0.6, 1.4); cuts.append(s); sum += s
	for i in parts: var l: float = TAU * float(cuts[i]) / sum; arc(c, r, a, a + l * cover, w * rng.randf_range(0.75, 1.15), slot, sq, rot, ink, rng.randf_range(0.35, 0.65)); a += l

## Contour of a star. spikes = [[angle, length], ...] sorted by angle. curve 0 = straight sides, 1 = deep needle sides.
func star(c: Vector2, spikes: Array, valley: float, curve := 0.6, scale := 1.0, rot := 0.0, steps := 5) -> PackedVector2Array:
	var o := PackedVector2Array(); var n := spikes.size()
	for i in n:
		var a0: float = spikes[i][0] + rot; var a1: float = spikes[(i + 1) % n][0] + rot + (TAU if i == n - 1 else 0.0); var am := (a0 + a1) * 0.5
		var t0: Vector2 = dir(a0) * float(spikes[i][1]) * scale; var t1: Vector2 = dir(a1) * float(spikes[(i + 1) % n][1]) * scale; var vr := valley * scale * (0.86 + 0.28 * absf(sin(i * 2.4 + 1.0))); var vp := dir(am) * vr
		var c0 := ((t0 + vp) * 0.5).lerp(dir(a0) * vr * 1.15, curve); var c1 := ((t1 + vp) * 0.5).lerp(dir(a1) * vr * 1.15, curve)
		for s in steps: o.append(c + quad(t0, c0, vp, float(s) / steps))
		for s in steps: o.append(c + quad(vp, c1, t1, float(s) / steps))
	return o

## Contour of a hole that follows a star contour but never gets farther out than h.
func inner(c: Vector2, o: PackedVector2Array, h: float, keep := 0.8) -> PackedVector2Array:
	var n := PackedVector2Array()
	for p in o: var d := p - c; n.append(c + d.normalized() * minf(d.length() * keep, h))
	return n

## A small sharp chip: an uneven triangle or four-corner piece with an ink back.
func shard(c: Vector2, r: float, rot: float, slot: int, corners := 3, ink := 0.0, long := 1.6) -> void:
	var o := PackedVector2Array()
	for i in corners: var q := dir(TAU * i / corners + 0.35 * sin(i * 5.1 + r * 9.0)) * r * Vector2(long, 0.75); o.append(c + q.rotated(rot))
	if ink > 0.0: grow(o, ink, INK, Vector2(0.4, -0.6) * ink)
	fan(c, o, slot)

func grow(o: PackedVector2Array, d: float, slot: int, off := Vector2.ZERO, join := Geometry2D.JOIN_MITER) -> void:
	for q in Geometry2D.offset_polygon(o, d, join):
		if not Geometry2D.is_polygon_clockwise(q) == Geometry2D.is_polygon_clockwise(o): continue
		var m := PackedVector2Array(); 
		for p in q: m.append(p + off)
		poly(m, slot)

func circle(c: Vector2, r: float, n := 18, wob := 0.0, ph := 0.0) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in n: var a := TAU * i / n; o.append(c + dir(a) * r * (1.0 + wob * sin(a * 3.0 + ph)))
	return o

## A zigzag bolt of light from a to b, wide at the start and sharp at the end.
func bolt(a: Vector2, b: Vector2, w: float, slot: int, kinks := 4, amp := 0.22, ink := 0.0, seedv := 0) -> void:
	var d := b - a; var n := d.orthogonal(); var pts := [a]
	for i in range(1, kinks): var t := (i + 0.35 * sin(seedv * 1.7 + i * 2.3)) / kinks; pts.append(a + d * t + n * amp * (1.0 if (i + seedv) % 2 == 0 else -1.0) * (0.6 + 0.4 * absf(sin(seedv + i * 1.9))))
	pts.append(b)
	for pas in ([1, 0] if ink > 0.0 else [0]):
		var l := PackedVector2Array(); var r := PackedVector2Array(); var g: float = ink * pas
		for i in pts.size():
			var t := float(i) / (pts.size() - 1); var h: float = (w * 0.5 * (1.0 - t) + g * (1.0 if i < pts.size() - 1 else 0.0)); var p: Vector2 = pts[i]; var p0: Vector2 = pts[maxi(i - 1, 0)]; var p1: Vector2 = pts[mini(i + 1, pts.size() - 1)]
			var tg := ((p - p0).normalized() + (p1 - p).normalized()).normalized().orthogonal(); l.append(p + tg * h * 1.25); r.append(p - tg * h * 1.25)
		if pas == 1: l[l.size() - 1] = b + d.normalized() * ink * 2.5; r[r.size() - 1] = l[l.size() - 1]
		band(l, r, INK if pas == 1 else slot, false)

# ---------------------------------------------------------------- smoke
static func union(cs: Array) -> Array:
	var out_p := []                 # polygons
	for c in cs:
		var q: PackedVector2Array = c; var rest := []
		for o in out_p:
			var m := Geometry2D.merge_polygons(o, q); var outer := []
			for x in m:
				if not Geometry2D.is_polygon_clockwise(x): outer.append(x)
			if outer.size() == 1: q = outer[0]
			else: rest.append(o)
		rest.append(q); out_p = rest
	return out_p

static func cut(ps: Array, hole: PackedVector2Array) -> Array:
	var r := []
	for p in ps:
		var res := Geometry2D.clip_polygons(p, hole); var holed := false
		for x in res:
			if Geometry2D.is_polygon_clockwise(x): holed = true
		if not holed: r.append_array(res); continue
		var m := Vector2.ZERO; for h in hole: m += h / hole.size()   # a hole inside: halve the shape through it so it can be filled
		for s in [-1.0, 1.0]:
			var half := PackedVector2Array([m + Vector2(0, -999), m + Vector2(999 * s, -999), m + Vector2(999 * s, 999), m + Vector2(0, 999)])
			for piece in Geometry2D.intersect_polygons(p, half): r.append_array(Geometry2D.clip_polygons(piece, hole))
	return r

static func both(ps: Array, q: PackedVector2Array) -> Array:
	var r := []
	for p in ps: r.append_array(Geometry2D.intersect_polygons(p, q))
	return r

## A drawn cloud. lobes = [Vector3(x, y, r)], bites = circles that eat it away.
func puff(lobes: Array, bites := [], ink := 0.22, light := Vector2(-0.45, 0.75), tones := [SHADE, MID, LIGHT], hole := PackedVector2Array()) -> void:
	var cs := []; var big := 0.0
	for l: Vector3 in lobes:
		if l.z > 0.05: cs.append(circle(Vector2(l.x, l.y), l.z, 22 if l.z > 1.2 else 14, 0.05, l.x * 3.0 + l.y)); big = maxf(big, l.z)
	if cs.is_empty(): return
	var body := union(cs); var folds := []
	for q: PackedVector2Array in body:                                   # where two lobes meet the hand pulls a short line inward
		var n := q.size()
		for i in n:
			var d0 := q[i] - q[(i + n - 1) % n]; var d1 := q[(i + 1) % n] - q[i]
			if d0.normalized().cross(d1.normalized()) < -0.35: folds.append([q[i], (d0.normalized() - d1.normalized()).normalized()])
	for b: Vector3 in bites: if b.z > 0.05: body = cut(body, circle(Vector2(b.x, b.y), b.z, 18, 0.06, b.x))
	if hole.size() > 2: body = cut(body, hole)
	smoke(body, ink, big, light, tones, folds)

## Colours any cloud outline in three flat tones: one long shadow edge under the whole mass, one hard rim on the light side, folds, ink below.
func smoke(body: Array, ink: float, size: float, light := Vector2(-0.45, 0.75), tones := [SHADE, MID, LIGHT], folds := []) -> void:
	if ink > 0.0:
		for q in body:
			if not Geometry2D.is_polygon_clockwise(q): grow(q, ink, INK, -light * ink * 0.9, Geometry2D.JOIN_ROUND)
	for q in body: poly(q, tones[0])
	var lit := []; var away := []
	for q: PackedVector2Array in body: lit.append(Transform2D(0.0, light * size * 0.34) * q); away.append(Transform2D(0.0, -light * size * 0.20) * q)
	for q in body:                                                     # the lit part is the same outline, moved toward the light
		for o in lit: for m in Geometry2D.intersect_polygons(q, o): poly(m, tones[1])
	for f in folds:
		var p: Vector2 = f[0]; var n: Vector2 = f[1]; var l := size * 0.62
		for q in body:
			if Geometry2D.is_point_in_polygon(p + n * 0.12 * size, q) and Geometry2D.is_point_in_polygon(p + n * l, q): wedge(p - n * 0.05 * size, p + n * l, size * 0.15, tones[0], 0.2, size * 0.10 * signf(n.x + 0.01), 0.0, 5); break
	for q in body:                                                     # and the rim is what the outline leaves when it moves away from it
		var left := [q]
		for o in away:
			var nx := []
			for r in left: for m in Geometry2D.clip_polygons(r, o): if not Geometry2D.is_polygon_clockwise(m): nx.append(m)
			left = nx
		for m in left: poly(m, tones[2])

# ---------------------------------------------------------------- the brass bolt
## A hexagon bolt seen from any side: head, slot, short thread. b = its rotation, s = head radius in u.
func hexbolt(b: Basis, s: float, ink := 0.35, at := Vector2.ZERO, shaft := 1.5) -> void:
	var L := Vector3(-0.45, 0.75, 0.62).normalized(); var faces := []; var top := []; var bot := []
	for i in 6: var a := TAU * i / 6.0; top.append(b * Vector3(cos(a), 0.34, sin(a)) * s); bot.append(b * Vector3(cos(a), -0.30, sin(a)) * s)
	var f2 := func(ps: Array) -> PackedVector2Array: 
		var o := PackedVector2Array(); 
		for p in ps: o.append(at + Vector2(p.x, p.y))
		return o
	var sh0 := []; var sh1 := []
	for i in 10: var a := TAU * i / 10.0; sh0.append(b * Vector3(cos(a) * 0.5, -0.30, sin(a) * 0.5) * s); sh1.append(b * Vector3(cos(a) * 0.46, -0.30 - shaft, sin(a) * 0.46) * s)
	var head_hull := Geometry2D.convex_hull(f2.call(top + bot)); head_hull.remove_at(head_hull.size() - 1); var sh_hull := Geometry2D.convex_hull(f2.call(sh0 + sh1)); sh_hull.remove_at(sh_hull.size() - 1)
	if ink > 0.0:
		if shaft > 0.0: _hull(sh_hull, ink)
		_hull(head_hull, ink)
	var add := func(ps: Array, n: Vector3, kind: int): if n.z > 0.0: faces.append([(ps[0].z + ps[2].z) * 0.5, f2.call(ps), n.dot(L), kind])
	if shaft > 0.0:
		for i in 10: var j := (i + 1) % 10; add.call([sh0[i], sh0[j], sh1[j], sh1[i]], (b * PenMath.radial(i + 0.5, 10)).normalized(), 1)
		add.call(sh1, -b.y, 1)
	for i in 6: var j := (i + 1) % 6; add.call([top[i], top[j], bot[j], bot[i]], (b * PenMath.radial(i + 0.5, 6)).normalized(), 0)
	add.call(top, b.y, 2)
	faces.sort_custom(func(x, y): return x[0] < y[0] if x[3] == y[3] else (x[3] == 1) == (b.y.z > -0.05) if (x[3] == 1) != (y[3] == 1) else x[3] < y[3])
	for f in faces:
		var t: float = f[2]; var slot := SHADE if t < 0.05 else (MID if t < 0.62 else LIGHT)
		if f[3] == 1: slot = DEEP if t < 0.1 else (SHADE if t < 0.5 else MID)
		var c := Vector2.ZERO; for p in f[1]: c += p / f[1].size()
		fan(c, f[1], slot)
	if shaft > 0.0:                                          # thread: three slanted ink cuts
		var ax := Vector2(b.y.x, b.y.y); var sd := ax.orthogonal().normalized() if ax.length() > 0.05 else Vector2.RIGHT
		if ax.length() > 0.35 : for i in 3: var q := at - ax * s * (0.30 + shaft * (0.34 + 0.24 * i)); wedge(q - sd * s * 0.42 + ax * 0.1 * s, q + sd * s * 0.42 - ax * 0.06 * s, s * 0.13, DEEP, 0.5)
	if b.y.z > 0.12:                                         # the screwdriver slot on top
		var w := 0.13; var o := []; for q in [[-0.72, -w], [0.72, -w], [0.72, w], [-0.72, w]]: o.append(b * Vector3(q[0], 0.345, q[1]) * s)
		fan(at + Vector2((b * Vector3(0, 0.345, 0) * s).x, (b * Vector3(0, 0.345, 0) * s).y), f2.call(o), INK)

func _hull(h: PackedVector2Array, ink: float) -> void: grow(h, ink, INK, Vector2(0.25, -0.35) * ink)

class PenMath:
	static func radial(i: float, n: int) -> Vector3: var a := TAU * i / n; return Vector3(cos(a), 0, sin(a))
