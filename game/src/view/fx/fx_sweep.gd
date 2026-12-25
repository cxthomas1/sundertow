class_name FxSweep
extends FxRibbon
## The sweep of a kick or a fist: one filled crescent along the way the limb really went, with a white cutting edge and a red lace streak inside.
## Between two ticks a limb turns far, so the way is filled in around the hip and not straight.

const KEEP := 7
var rows: Array = []                 # newest first: [outer, inner, hip] in u
var width := 1.0; var speed := 0.19  # thickness, and share that goes per tick when the blow is over

func push(o: Vector2, i: Vector2, h: Vector2) -> void:
	rows.push_front([o, i, h])
	if rows.size() > KEEP: rows.pop_back()
func clear() -> void: super(); rows.clear()

## first = how many stored rows belong to the swing.
func draw_sweep(first: int, accent := true, ink := 0.34) -> void:
	pen.wipe(); var n := mini(first, rows.size())
	if n >= 2 and drain < 0.97:
		var out_p := PackedVector2Array(); var in_p := PackedVector2Array()
		for k in n - 1:
			var a: Array = rows[k]; var b: Array = rows[k + 1]; var hip: Vector2 = (a[2] + b[2]) * 0.5; var va: Vector2 = a[0] - hip; var vb: Vector2 = b[0] - hip; var wa: Vector2 = a[1] - hip; var wb: Vector2 = b[1] - hip
			var da := wrapf(vb.angle() - va.angle(), -PI, PI); var steps := clampi(int(absf(da) / 0.10) + 1, 2, 24); var turn := absf(da) < 2.75
			for s in steps:
				var t := float(s) / steps; var mv: Vector2 = (b[2] as Vector2 - a[2]) * (t - 0.5) 
				if turn: out_p.append(hip + mv + FxPen.dir(va.angle() + da * t) * lerpf(va.length(), vb.length(), t)); in_p.append(hip + mv + FxPen.dir(wa.angle() + wrapf(wb.angle() - wa.angle(), -PI, PI) * t) * lerpf(wa.length(), wb.length(), t))
				else: out_p.append((a[0] as Vector2).lerp(b[0], t)); in_p.append((a[1] as Vector2).lerp(b[1], t))
		out_p.append(rows[n - 1][0]); in_p.append(rows[n - 1][1])
		var m := out_p.size(); var from := int(drain * (m - 1)); var cnt := m - from
		if cnt >= 3:
			var len := 0.0; for i in range(from, m - 1): len += out_p[i].distance_to(out_p[i + 1])
			if len > 2.5:
				for pas: Array in [[-0.10, 1.05, FxPen.INK, ink], [0.0, 1.0, FxPen.SHADE, 0.0], [0.0, 0.70, FxPen.MID, 0.0], [0.0, 0.42, FxPen.LIGHT, 0.0], [0.0, 0.17, FxPen.WHITE, 0.0]]:
					var l := PackedVector2Array(); var r := PackedVector2Array(); var reach := 1.0 if pas[2] in [FxPen.INK, FxPen.SHADE, FxPen.MID] else (0.72 if pas[2] == FxPen.LIGHT else 0.86)
					for j in cnt:
						var t := float(j) / (cnt - 1) / reach; if t > 1.0: break
						var o := out_p[from + j]; var q := in_p[from + j]; var th := pow(1.0 - t, 0.72) * (1.0 - drain * 0.55) * width; var g: float = float(pas[3]); var d := (q - o); var u := d.normalized(); var tg := (out_p[mini(from + j + 1, m - 1)] - out_p[maxi(from + j - 1, 0)]).normalized() * g * (1.5 if t < 0.02 else 0.0)
						l.append(o - u * g * (1.0 if t < 0.98 else 0.0) - tg); r.append(o + u * (d.length() * th * float(pas[1]) + g) - tg)
					if l.size() > 2: pen.band(l, r, pas[2], false)
				if accent and drain < 0.6:                                         # lace streak
					var pth := PackedVector2Array(); for j in cnt: var o := out_p[from + j]; var q := in_p[from + j]; var t := float(j) / (cnt - 1); pth.append(o.lerp(q, (0.84 + 0.10 * sin(t * 7.0)) * (1.0 - 0.45 * t) * width))
					pen.strand(pth, 0.62, FxPen.ACCENT, 0.3)
	done()
