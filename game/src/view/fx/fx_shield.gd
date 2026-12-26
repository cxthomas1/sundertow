class_name FxShield
extends Node3D
## The shield of one fighter: a cut crystal of energy with a hard, angular outline, fed by a small star core at one corner. It shrinks with its health, the core drifts off, panes crack and fall out.

static var _stone: ArrayMesh = null
var stone := MeshInstance3D.new(); var rim := FxRibbon.new(); var gem := MeshInstance3D.new()
var mat: ShaderMaterial; var on := false; var life := 0; var closing := 0; var hit_age := 99; var health := 1.0
var _book: Array = []; var _turn := 0.0; var _r := 0.0; var _p := Vector2.ZERO; var _shut := false; var _corner := PackedVector3Array(); var _spin := 0.0

func setup(player: int, front: Node3D) -> void:
	var t := FxMat.tones("p%d" % player); mat = FxMat.plain("shield", 41); mat.set_shader_parameter("base", FxMat.rgb(t[2])); mat.set_shader_parameter("deep", FxMat.rgb(t[1])); mat.set_shader_parameter("pale", FxMat.rgb(t[3]))
	stone.mesh = _build(); stone.material_override = mat; stone.sorting_offset = 60.0; add_child(stone); _corner = _corners(); visible = false
	front.add_child(rim); front.add_child(gem); rim.begin(FxMat.family("p%d" % player), 5); gem.material_override = FxMat.family("p%d" % player); gem.sorting_offset = 180.0; _book = FxArt.book("core:still")[0]; gem.visible = false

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
		if closing <= 0: visible = false; rim.visible = false; gem.visible = false; return
	else: _p = p; _r = r; health = h
	var k := 1.0; if on: k = [0.55, 1.12, 1.07, 1.0][mini(life, 3)] if life < 4 else 1.0
	else: k = 1.0 + 0.05 * (5 - closing)
	var low := clampf((0.46 - health) / 0.40, 0.0, 1.0); var rr := _r * k * (1.0 + (0.05 if hit_age < 2 else (-0.03 if hit_age < 5 else 0.0)))
	if low > 0.5 and hit_age > 12 and (frame / 4) % 5 == 0: rr *= 1.012
	if frame % 2 == 0: _spin += 0.022
	visible = true; position = Vector3(_p.x * 0.1, _p.y * 0.1, 0.0); stone.transform = Transform3D((Basis(Vector3.BACK, 0.05 * sin(_spin * 2.0)) * Basis(Vector3(0.3, 1.0, 0.0).normalized(), 0.13 * sin(_spin * 1.3))).scaled(Vector3.ONE * rr * 0.1), Vector3.ZERO)
	mat.set_shader_parameter("hit_t", float(hit_age / 2) if hit_age < 14 else 9.0); mat.set_shader_parameter("crack", low); mat.set_shader_parameter("pulse", float((frame / 3) % 40) / 40.0); mat.set_shader_parameter("beat", 1.0 if low > 0.55 and (frame / 6) % 3 == 0 else 0.0); mat.set_shader_parameter("open", 1.0 if on else [0.0, 0.2, 0.4, 0.6, 0.8, 1.0][closing])
	_rim(rr, low, on, frame)
	var a := (0.5 * PI - 0.62 * facing); _turn += (0.0 if low < 0.5 else 0.05); var loose := float(frame / 3) + _turn; gem.visible = on
	gem.mesh = _book[posmod(int(loose), _book.size())]; var bs := 0.1 * (1.15 + 0.25 * low) * (1.25 if hit_age < 3 else 1.0); var at := _p + FxPen.dir(a) * (rr * 1.06 + 0.9 * low); gem.transform = Transform3D(Basis(Vector3.BACK, a - PI * 0.5).scaled(Vector3.ONE * bs), Vector3(at.x * 0.1, at.y * 0.1, 0.0))

## The outline: the stone's own silhouette of seven corners, thick below, thin on the light side.
func _rim(rr: float, low: float, full: bool, frame: int) -> void:
	var b := stone.transform.basis; var pts := PackedVector2Array()
	for c in _corner: var q := b * c; pts.append(Vector2(q.x, q.y) * 10.0)
	var h := Geometry2D.convex_hull(pts); h.remove_at(h.size() - 1); var pen := FxRibbon.pen; pen.wipe(); var w := (0.80 if full else 0.18 * closing) * (1.0 + 0.5 * float(hit_age < 3)); var n := h.size()
	var lay := func(grow_out: float, grow_in: float, shift: Vector2, slot: int, from: float, to: float) -> void:
		for i in n:
			var p0 := h[i]; var p1 := h[(i + 1) % n]; var mid := (p0 + p1).normalized().dot(Vector2(-0.5, 0.86)); if mid < from or mid > to: continue
			if low > 0.55 and (i * 7 + 3) % 11 < int((low - 0.5) * 7.0) and slot != FxPen.INK: continue
			pen.poly(PackedVector2Array([_p + shift + p0.normalized() * (p0.length() + grow_out), _p + shift + p1.normalized() * (p1.length() + grow_out), _p + shift + p1.normalized() * (p1.length() - grow_in), _p + shift + p0.normalized() * (p0.length() - grow_in)]), slot)
	lay.call(0.46, w + 0.22, Vector2(0.10, -0.16), FxPen.INK, -2.0, 2.0); lay.call(0.12, w, Vector2.ZERO, FxPen.MID, -2.0, 0.55); lay.call(0.12, w * 1.15, Vector2.ZERO, FxPen.LIGHT, 0.55, 2.0); lay.call(0.12, w * 0.5, Vector2.ZERO, FxPen.WHITE, 0.86, 2.0); lay.call(0.12, w * 0.45, Vector2.ZERO, FxPen.DEEP, -2.0, -0.62)
	rim.done()

# ---------------------------------------------------------------- the stone: cut like a jewel. Seven uneven corners make the outline, a clear front pane shows the fighter, steep facets between them carry the colour
const SIDES := 7
static func _girdle(i: int) -> Vector3: var a := TAU * (i + 0.22 * sin(i * 2.4 + 0.6)) / SIDES + 0.24; var r := 1.09 + 0.05 * sin(i * 3.7 + 1.0); return Vector3(cos(a) * r, sin(a) * r, 0.0)
static func _pane(i: int, z: float) -> Vector3: var a := TAU * (i + 0.5 + 0.10 * sin(i * 1.9)) / SIDES + 0.24; var r := 0.70 + 0.05 * sin(i * 2.9); return Vector3(cos(a) * r, sin(a) * r, z)
static func _corners() -> PackedVector3Array:
	var o := PackedVector3Array(); for i in SIDES: o.append(_girdle(i))
	return o
static func _build() -> ArrayMesh:
	if _stone != null: return _stone
	var v := PackedVector3Array(); var n := PackedVector3Array(); var uv := PackedVector2Array(); var id := PackedVector2Array(); var num := [0]
	var add := func(a: Vector3, b: Vector3, c: Vector3, own: int, flat: bool) -> void:
		var m := (b - a).cross(c - a).normalized(); if m.dot(a + b + c) < 0.0: m = -m
		v.append_array([a, b, c]); n.append_array([m, m, m]); id.append_array([Vector2(own, 0), Vector2(own, 0), Vector2(own, 0)])
		uv.append_array([Vector2(0, 0.5), Vector2(0, 0.5), Vector2(0.34, 0.33)] if flat else [Vector2(1, 0), Vector2(0, 1), Vector2(0, 0)])      # a pane of several triangles shows only its outer edge
	for z: float in [0.80, -0.80]:
		for i in SIDES:
			var g0 := _girdle(i); var g1 := _girdle((i + 1) % SIDES); var c0 := _pane(i, z); var c1 := _pane((i + 1) % SIDES, z); num[0] += 2
			add.call(g0, g1, c0, num[0], false); add.call(c0, c1, g1, num[0] + 1, false); add.call(c0, c1, Vector3(0, 0, z * 1.04), 90 if z > 0.0 else 91, true)
	var r := []; r.resize(Mesh.ARRAY_MAX); r[Mesh.ARRAY_VERTEX] = v; r[Mesh.ARRAY_NORMAL] = n; r[Mesh.ARRAY_TEX_UV] = uv; r[Mesh.ARRAY_TEX_UV2] = id
	_stone = ArrayMesh.new(); _stone.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, r); return _stone
