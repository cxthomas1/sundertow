class_name FxShield
extends Node3D
## The shield of one fighter: eight bolted plates of the giant's enamel that snap shut round the body. The middle stays open, so the fighter is always in clear view.
## Health is counted in plates: a spent plate falls away and only its thin outline stays. The ring also gets smaller, as the simulation's shield does.

const N := 8
var ring := FxRibbon.new(); var on := false; var life := 0; var closing := 0; var hit_age := 99; var health := 1.0
var _r := 0.0; var _p := Vector2.ZERO; var _from := 0.0; var _gone := PackedFloat32Array(); var _face := 1

func setup(fam: String, front: Node3D) -> void:
	front.add_child(ring); ring.begin(FxMat.family(fam), 6); ring.visible = false; _gone.resize(N)

func open() -> void:
	if not on: life = 0; hit_age = 99
	on = true; closing = 0
func hit(from: Vector2) -> void: hit_age = 0; _from = from.angle()
## broken = gone at once, the pieces are another effect.
func close(broken := false) -> void:
	if not on: return
	on = false; closing = 0 if broken else 5

## p = middle in u, r = radius in u, h = health 0..1.
func tick(p: Vector2, r: float, h: float, facing: int, frame: int) -> void:
	life += 1; hit_age += 1
	if on: _p = p; _r = r; health = h; _face = facing
	else:
		closing -= 1
		if closing <= 0: ring.visible = false; return
	var far := [1.45, 1.10, 0.97, 1.0][mini(life, 3)] as float if on else 1.0 + 0.09 * (5 - closing)
	var left := ceili(health * N - 0.001); var low := left <= 2; var pen := FxRibbon.pen; pen.wipe(); ring.visible = true
	for i in N:
		var spent := _rank(i) >= left          # spent from the back to the front
		_gone[i] = minf(1.0, _gone[i] + 0.12) if spent else 0.0
		var mid := (0.0 if _face > 0 else PI) + TAU * i / N; var near := maxf(0.0, cos(mid - _from)); var kick := (near * near * (1.5 if hit_age < 3 else 0.7)) if hit_age < 7 else 0.0
		var w := (0.62 if on else 0.15 * closing) * PI / N * 2.0 * 0.70; var rr := _r * far - kick; var t := 2.3 + 0.05 * _r
		if low and hit_age > 10 and (frame / 5) % 4 == 0: rr += 0.25
		if spent:
			if _gone[i] < 1.0: _plate(pen, mid + _gone[i] * 0.25, rr + 5.0 * _gone[i], t * (1.0 - _gone[i] * 0.7), w * (1.0 - _gone[i] * 0.6), false)
			_line(pen, mid, rr - t * 0.45, w)
		else: _plate(pen, mid, rr, t, w, hit_age < 3 and near > 0.5)
	ring.done()

## 0 = the plate that goes last (in front), 7 = the first to go (behind).
static func _rank(i: int) -> int: return 0 if i == 0 else N - 1 if i == N / 2 else (i * 2 - 1 if i < N / 2 else (N - i) * 2)

func _at(a: float, r: float) -> Vector2: return _p + FxPen.dir(a) * r
func _plate(pen: FxPen, a: float, r: float, t: float, w: float, flash: bool) -> void:
	var shape := func(g: float) -> PackedVector2Array:
		var ga := g / maxf(1.0, r); return PackedVector2Array([_at(a - w * 0.78 - ga, r - t - g), _at(a - w - ga, r - t * 0.38), _at(a - w * 0.66 - ga * 0.7, r + g), _at(a + w * 0.66 + ga * 0.7, r + g), _at(a + w + ga, r - t * 0.38), _at(a + w * 0.78 + ga, r - t - g)])
	pen.poly(shape.call(0.42), FxPen.INK)
	if flash: pen.poly(shape.call(0.0), FxPen.WHITE); return
	var lit := FxPen.dir(a).dot(Vector2(-0.5, 0.86)); pen.poly(shape.call(0.0), FxPen.MID if lit > -0.35 else FxPen.DEEP)
	pen.poly(PackedVector2Array([_at(a - w * 0.92, r - t * 0.30), _at(a - w * 0.66, r), _at(a + w * 0.66, r), _at(a + w * 0.92, r - t * 0.30), _at(a + w * 0.60, r - t * 0.34), _at(a - w * 0.60, r - t * 0.34)]), FxPen.LIGHT if lit > -0.35 else FxPen.MID)
	if lit > 0.45: pen.poly(PackedVector2Array([_at(a - w * 0.55, r - t * 0.10), _at(a + w * 0.05, r - t * 0.10), _at(a - w * 0.05, r - t * 0.24), _at(a - w * 0.58, r - t * 0.24)]), FxPen.WHITE)
	var c := _at(a, r - t * 0.66); var hx := PackedVector2Array(); var hs := PackedVector2Array()
	for k in 6: hx.append(c + FxPen.dir(a + TAU * k / 6.0) * t * 0.27); hs.append(c + FxPen.dir(a + TAU * k / 6.0) * t * 0.16)
	pen.poly(hx, FxPen.INK); pen.poly(hs, FxPen.WHITE)
func _line(pen: FxPen, a: float, r: float, w: float) -> void:
	pen.poly(PackedVector2Array([_at(a - w, r), _at(a - w * 0.3, r + 0.16), _at(a + w * 0.3, r + 0.16), _at(a + w, r), _at(a + w * 0.3, r - 0.10), _at(a - w * 0.3, r - 0.10)]), FxPen.INK)
