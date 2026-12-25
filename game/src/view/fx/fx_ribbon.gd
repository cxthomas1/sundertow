class_name FxRibbon
extends MeshInstance3D
## A shape that is drawn again on every tick: speed trails, the sweep of a kick, the lace. Same pen and same tones as the drawn cels.

static var pen := FxPen.new()
var am := ArrayMesh.new()
var path := PackedVector2Array()     # [0] = newest point, in u
var on := false; var drain := 0.0    # drain: share of the length that is gone, runs to 1 after the source stops

func _init() -> void: mesh = am; scale = Vector3.ONE * 0.1; visible = false
func begin(mat: Material, order: int) -> void: material_override = mat; sorting_offset = order * 20.0; path.clear(); on = true; drain = 0.0
func end() -> void: on = false
func clear() -> void: on = false; drain = 1.0; path.clear(); visible = false
func alive() -> bool: return on or (drain < 1.0 and path.size() > 2)
func add(p: Vector2, most: int) -> void:
	if path.size() > 0 and path[0].distance_squared_to(p) < 0.01: return
	path.insert(0, p)
	if path.size() > most: path.resize(most)
func done() -> void: visible = pen.into(am)

## Evenly spaced soft curve through the stored points, from share a to share b.
static func smooth(p: PackedVector2Array, a := 0.0, b := 1.0, n := 22) -> PackedVector2Array:
	var o := PackedVector2Array(); var m := p.size() - 1
	if m < 1: return o
	for i in n:
		var t := lerpf(a, b, float(i) / (n - 1)) * m; var k := mini(int(t), m - 1); var f := t - k
		o.append(p[k].cubic_interpolate(p[k + 1], p[maxi(k - 1, 0)], p[mini(k + 2, m)], f))
	return o

## The speed trail of a thrown fighter: a fat body, a light upper part, a white heart, two loose side strands. ph = drawing number.
func draw_speed(w: float, ph: int, accent := true) -> void:
	pen.wipe(); var a := drain; var hd := minf(0.45, a * 2.2); w *= 1.0 - 0.45 * a           # hd: once the source has stopped, the front end runs to a point too
	if path.size() > 2 and a < 0.96:
		var f := float(ph) * 1.9; var full := smooth(path, a, 1.0); var ink := 0.22 + w * 0.03
		for s: float in [1.0, -1.0]:
			var sd := w * (0.60 + 0.12 * sin(f + s)) * s; pen.strand(smooth(path, minf(0.95, a + 0.10 + 0.06 * sin(f * 1.3 + s)), 0.80 + 0.16 * sin(f * 0.7 + s * 2.0), 16), w * 0.24, (FxPen.ACCENT if s > 0.0 and accent else FxPen.LIGHT), 0.3, sd, ink * 0.75, w * 0.10, f)
		pen.strand(full, w, FxPen.SHADE, 0.10 + hd, 0.0, ink, w * 0.10, f); pen.strand(smooth(path, a, 0.94), w * 0.74, FxPen.MID, 0.12 + hd, w * 0.09, 0.0, w * 0.10, f)
		if a < 0.6: pen.strand(smooth(path, a, 0.66, 16), w * 0.36, FxPen.LIGHT, 0.14 + hd, w * 0.17, 0.0, w * 0.10, f)
		if a < 0.02: pen.strand(smooth(path, a, 0.40, 12), w * 0.17, FxPen.WHITE, 0.2, w * 0.17, 0.0, w * 0.10, f)
	done()

## A thin line with a small wave: the red lace behind the boot.
func draw_lace(w: float, amp: float, ph: float, len_k := 1.0) -> void:
	pen.wipe()
	if path.size() > 2 and drain < 0.96: _wave(smooth(path, drain, len_k, 28), w, amp, ph)
	done()
## The lace between two points, pulled tight (amp 0) or swinging.
func draw_cord(a: Vector2, b: Vector2, w: float, amp: float, ph: float) -> void:
	pen.wipe(); var p := PackedVector2Array(); for i in 30: p.append(a.lerp(b, i / 29.0)); 
	_wave(p, w, amp, ph, false); done()
func _wave(p: PackedVector2Array, w: float, amp: float, ph: float, taper := true) -> void:
	var n := p.size(); var q := PackedVector2Array()
	for i in n: var t := float(i) / (n - 1); var tg := (p[maxi(i - 1, 0)] - p[mini(i + 1, n - 1)]).normalized().orthogonal(); q.append(p[i] + tg * amp * sin(t * 11.0 - ph) * sin(PI * minf(t * 1.1, 1.0)))
	for pas: Array in [[w + 0.44, FxPen.INK, 0.0], [w, FxPen.ACCENT, 0.0], [w * 0.34, FxPen.LIGHT, w * 0.18]]:
		var l := PackedVector2Array(); var r := PackedVector2Array()
		for i in n: var t := float(i) / (n - 1); var h: float = float(pas[0]) * 0.5 * (pow(1.0 - t, 0.5) if taper else 1.0); var tg := (q[maxi(i - 1, 0)] - q[mini(i + 1, n - 1)]).normalized().orthogonal(); var c: Vector2 = q[i] + Vector2(0, 1) * float(pas[2]); l.append(c + tg * h); r.append(c - tg * h)
		pen.band(l, r, pas[1], false)
