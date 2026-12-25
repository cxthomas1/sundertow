class_name FxShield
extends Node3D
## The shield of one fighter: a faceted shell of energy held by a brass bolt. It shrinks with its health, the bolt turns loose, panes crack and fall out.

static var _stone: ArrayMesh = null
var stone := MeshInstance3D.new(); var rim := FxRibbon.new(); var bolt := MeshInstance3D.new()
var mat: ShaderMaterial; var on := false; var life := 0; var closing := 0; var hit_age := 99; var health := 1.0
var _book: Array = []; var _turn := 0.0; var _r := 0.0; var _p := Vector2.ZERO; var _shut := false; var _corner := PackedVector3Array(); var _spin := 0.0

func setup(player: int, front: Node3D) -> void:
	var t := FxMat.tones("p%d" % player); mat = FxMat.plain("shield", 41); mat.set_shader_parameter("base", FxMat.rgb(t[2])); mat.set_shader_parameter("deep", FxMat.rgb(t[1])); mat.set_shader_parameter("pale", FxMat.rgb(t[3]))
	stone.mesh = _build(); stone.material_override = mat; stone.sorting_offset = 60.0; add_child(stone); _corner = _corners(); visible = false
	front.add_child(rim); front.add_child(bolt); rim.begin(FxMat.family("p%d" % player), 5); bolt.material_override = FxMat.family("brass"); bolt.sorting_offset = 180.0; _book = FxArt.book("bolt:head")[0]; bolt.visible = false

func open() -> void: on = true; closing = 0; life = 0; hit_age = 99
func hit(from: Vector2) -> void: hit_age = 0; mat.set_shader_parameter("hit_dir", Vector3(from.x, from.y, 0.75).normalized())
## broken = gone at once, the pieces are another effect.
func close(broken := false) -> void:
	if not on: return
	on = false; closing = 0 if broken else 5

## p = middle in u, r = radius in u, h = health 0..1.
func tick(p: Vector2, r: float, h: float, facing: int, frame: int) -> void:
	life += 1; hit_age += 1
	if not on:
		closing -= 1
		if closing <= 0: visible = false; rim.visible = false; bolt.visible = false; return
	else: _p = p; _r = r; health = h
	var k := 1.0; if on: k = [0.55, 1.12, 1.07, 1.0][mini(life, 3)] if life < 4 else 1.0
	else: k = 1.0 + 0.05 * (5 - closing)
	var low := clampf((0.46 - health) / 0.40, 0.0, 1.0); var rr := _r * k * (1.0 + (0.05 if hit_age < 2 else (-0.03 if hit_age < 5 else 0.0)))
	if low > 0.5 and hit_age > 12 and (frame / 4) % 5 == 0: rr *= 1.012
	if frame % 2 == 0: _spin += 0.022
	visible = true; position = Vector3(_p.x * 0.1, _p.y * 0.1, 0.0); stone.transform = Transform3D(Basis(Vector3(0.25, 1.0, 0.1).normalized(), _spin).scaled(Vector3.ONE * rr * 0.1), Vector3.ZERO)
	mat.set_shader_parameter("hit_t", float(hit_age / 2) if hit_age < 14 else 9.0); mat.set_shader_parameter("crack", low); mat.set_shader_parameter("pulse", float((frame / 3) % 40) / 40.0); mat.set_shader_parameter("beat", 1.0 if low > 0.55 and (frame / 6) % 3 == 0 else 0.0); mat.set_shader_parameter("open", 1.0 if on else [0.0, 0.2, 0.4, 0.6, 0.8, 1.0][closing])
	_rim(rr, low, on, frame)
	var a := (0.5 * PI - 0.62 * facing); _turn += (0.0 if low < 0.5 else 0.05); var loose := (1.0 - health) * 14.0 + _turn; bolt.visible = on
	bolt.mesh = _book[posmod(int(loose), _book.size())]; var bs := 0.1 * (1.35 + 0.35 * low) * (1.25 if hit_age < 3 else 1.0); var at := _p + FxPen.dir(a) * (rr * 0.99 + 0.9 * low); bolt.transform = Transform3D(Basis(Vector3.BACK, a - PI * 0.5).scaled(Vector3.ONE * bs), Vector3(at.x * 0.1, at.y * 0.1, 0.0))

## The outline: the stone's own many-cornered silhouette, thick below, thin on the light side.
func _rim(rr: float, low: float, full: bool, frame: int) -> void:
	var b := stone.transform.basis; var pts := PackedVector2Array()
	for c in _corner: var q := b * c; pts.append(Vector2(q.x, q.y) * 10.0)
	var h := Geometry2D.convex_hull(pts); h.remove_at(h.size() - 1); var pen := FxRibbon.pen; pen.wipe(); var w := (0.62 if full else 0.16 * closing) * (1.0 + 0.5 * float(hit_age < 3)); var n := h.size()
	var lay := func(grow_out: float, grow_in: float, shift: Vector2, slot: int, from: float, to: float) -> void:
		for i in n:
			var p0 := h[i]; var p1 := h[(i + 1) % n]; var mid := (p0 + p1).normalized().dot(Vector2(-0.5, 0.86)); if mid < from or mid > to: continue
			if low > 0.55 and (i * 7 + 3) % 11 < int((low - 0.5) * 7.0) and slot != FxPen.INK: continue
			pen.poly(PackedVector2Array([_p + shift + p0.normalized() * (p0.length() + grow_out), _p + shift + p1.normalized() * (p1.length() + grow_out), _p + shift + p1.normalized() * (p1.length() - grow_in), _p + shift + p0.normalized() * (p0.length() - grow_in)]), slot)
	lay.call(0.42, w + 0.18, Vector2(0.10, -0.16), FxPen.INK, -2.0, 2.0); lay.call(0.12, w, Vector2.ZERO, FxPen.MID, -2.0, 0.55); lay.call(0.12, w * 1.15, Vector2.ZERO, FxPen.LIGHT, 0.55, 2.0); lay.call(0.12, w * 0.5, Vector2.ZERO, FxPen.WHITE, 0.86, 2.0); lay.call(0.12, w * 0.45, Vector2.ZERO, FxPen.DEEP, -2.0, -0.62)
	rim.done()

# ---------------------------------------------------------------- the stone: an icosahedron, every face cut in four, corners a little uneven
static func _ico() -> Array:
	var g := (1.0 + sqrt(5.0)) * 0.5; var v := [Vector3(-1, g, 0), Vector3(1, g, 0), Vector3(-1, -g, 0), Vector3(1, -g, 0), Vector3(0, -1, g), Vector3(0, 1, g), Vector3(0, -1, -g), Vector3(0, 1, -g), Vector3(g, 0, -1), Vector3(g, 0, 1), Vector3(-g, 0, -1), Vector3(-g, 0, 1)]
	var f := [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8], [3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]
	var tri := []
	for t in f:
		var a: Vector3 = v[t[0]].normalized(); var b: Vector3 = v[t[1]].normalized(); var c: Vector3 = v[t[2]].normalized(); var ab := (a + b).normalized(); var bc := (b + c).normalized(); var ca := (c + a).normalized()
		tri.append_array([[a, ab, ca], [ab, b, bc], [ca, bc, c], [ab, bc, ca]])
	return tri
static func _jit(p: Vector3) -> Vector3: return (p + 0.075 * Vector3(sin(p.x * 51.0 + p.y * 17.0), sin(p.y * 43.0 + p.z * 29.0), sin(p.z * 37.0 + p.x * 23.0))).normalized()
static func _corners() -> PackedVector3Array:
	var o := PackedVector3Array(); var seen := {}
	for t in _ico(): for p: Vector3 in t: var k := p.snapped(Vector3.ONE * 0.01); if not seen.has(k): seen[k] = true; o.append(_jit(p))
	return o
static func _build() -> ArrayMesh:
	if _stone != null: return _stone
	var v := PackedVector3Array(); var n := PackedVector3Array(); var uv := PackedVector2Array(); var id := PackedVector2Array(); var i := 0
	for t in _ico():
		var a := _jit(t[0]); var b := _jit(t[1]); var c := _jit(t[2]); var m := (b - a).cross(c - a).normalized(); if m.dot(a) < 0.0: m = -m
		v.append_array([a, b, c]); n.append_array([m, m, m]); uv.append_array([Vector2(1, 0), Vector2(0, 1), Vector2(0, 0)]); id.append_array([Vector2(i, 0), Vector2(i, 0), Vector2(i, 0)]); i += 1
	var r := []; r.resize(Mesh.ARRAY_MAX); r[Mesh.ARRAY_VERTEX] = v; r[Mesh.ARRAY_NORMAL] = n; r[Mesh.ARRAY_TEX_UV] = uv; r[Mesh.ARRAY_TEX_UV2] = id
	_stone = ArrayMesh.new(); _stone.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, r); return _stone
