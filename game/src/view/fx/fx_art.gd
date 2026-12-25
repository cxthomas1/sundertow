class_name FxArt
extends RefCounted
## Draws every effect as a short stack of cels ("book"), once, before the match. During play the pictures are only swapped.
## A book name gives [variant][drawing] -> ArrayMesh. x+ = the direction of the effect (launch, travel), y+ = up. Units: u.

const VARIANTS := 2
static var _books := {}
static var _spec := {}              # name prefix -> [drawings, recipe, variants]
static var bake_usec := 0
const HIT_R := [3.0, 4.6, 7.0, 10.0]; const HIT_N := [5, 6, 7, 8]

static func book(name: String) -> Array:
	if _books.has(name): return _books[name]
	var t0 := Time.get_ticks_usec(); var p := FxPen.new(); var a := name.split(":"); var r := _recipe(a); var n: int = r[0]; var out := []
	for vi in (r[2] if r.size() > 2 else VARIANTS):
		var frames := []
		for k in n: p.reset(hash(name) + vi * 977, hash(name) + vi * 31 + k * 7 + 5); (r[1] as Callable).call(p, k, n); frames.append(p.mesh())
		out.append(frames)
	_books[name] = out; bake_usec += Time.get_ticks_usec() - t0
	return out

static func _recipe(a: PackedStringArray) -> Array:
	match a[0]:
		"hit":                       # hit:<type>:<level>:<b|f>
			var L := int(a[2]); var fr := a[3] == "f"; var n: int = HIT_N[L]
			match a[1]:
				"slash": return [n, _slash_f.bind(L) if fr else _slash_b.bind(L)]
				"steam": return [n + 1, _steam_f.bind(L) if fr else _steam_b.bind(L)]
				"electric": return [n, _elec_f.bind(L) if fr else _elec_b.bind(L)]
				"bite": return [n, _bite_f.bind(L) if fr else _bite_b.bind(L)]
				_: return [n, _star_f.bind(L, a[1]) if fr else _star_b.bind(L, a[1])]
		"dust": return [{"dash": 7, "skid": 6, "land": 6, "heavy": 8, "jump": 6, "step": 5, "puff": 7}[a[1]], _dust.bind(a[1], -1.0 if a.size() > 2 else 1.0), 3 if a[1] in ["step", "puff"] else 2]
		"smokering": return [7, _smokering]
		"djump": return [6, _djump, 1]
		"launch": return [6, _launch]
		"block": return [6, _block]
		"parry": return [8, _parry, 1]
		"clash": return [7, _clash]
		"shards": return [10, _shards]
		"bolt": return [16, _bolt.bind(a[1]), 1]
		"charge": return [8, _charge]
		"big": return [8, _big]
		"glint": return [7, _glint, 1]
		"ledge": return [5, _ledge]
		"disc": return [8, _disc, 1]
		"kofan": return [11, _kofan]
		"kosmoke": return [11, _kosmoke]
		"confetti": return [12, _confetti]
		"flame": return [6, _flame, 1]
		"flamebit": return [5, _flamebit]
		"ripple": return [7, _ripple]
		"stompwave": return [11, _stompwave]
		"crater": return [1, _crater, 1]
		"slab": return [8, _slab, 3]
		"swing": return [5, _swing, 1]
		"thrust": return [5, _thrust, 2]
		"whistle": return [6, _whistle, 1]
		"lines": return [4, _lines, 3]
	push_error("FxArt: no recipe for " + ":".join(a)); return [1, func(_p, _k, _n): pass, 1]

const I := FxPen.INK; const D := FxPen.DEEP; const M := FxPen.MID; const Li := FxPen.LIGHT; const W := FxPen.WHITE; const A := FxPen.ACCENT; const S := FxPen.SHADE; const AD := FxPen.ACCENT_DARK

# ================================================================ hit marks
## Spikes that follow the launch: long ahead, shorter behind, small at the sides, never even.
static func _spikes(p: FxPen, n: int, R: float, fwd: float, rev: float, alt := 0.62, uneven := 0.55) -> Array:
	var s := []
	for i in n:
		var a := TAU * i / n + (p.rng.randf_range(-0.5, 0.5) * uneven * TAU / n if i > 0 else 0.0); var c := cos(a); var l := R * p.rng.randf_range(0.82, 1.12) * (alt if i % 2 == 1 else 1.0)
		s.append([a, l * (1.0 + pow(maxf(c, 0.0), 5.0) * fwd + pow(maxf(-c, 0.0), 6.0) * rev)])
	return s

## A shock ring across the launch line: heavy in front, open at the back, breaking into two horns.
static func _slant_ring(p: FxPen, c: Vector2, r: float, w: float, slot: int, ink: float, u: float) -> void:
	var sq := Vector2(0.40, 1.0); var gap := 0.25 + 0.9 * u
	p.arc(c, r, -PI + gap * 1.5, -0.10 - gap * 0.25, w, slot, sq, 0.0, ink, 0.62, 20); p.arc(c, r, 0.18 + gap * 0.3, PI - gap, w * 1.25, slot, sq, 0.0, ink, 0.35, 20)

static func _star_b(p: FxPen, k: int, n: int, L: int, type: String) -> void:
	var R: float = HIT_R[L]; var blunt := type == "blunt"; var beam := type == "beam"
	var cnt: int = ([6, 7, 9, 11] if blunt else ([6, 8, 8, 10] if beam else [7, 9, 12, 14]))[L]; var val := R * (0.50 if blunt else (0.36 if beam else 0.34)); var cv := 0.42 if blunt else (0.0 if beam else 0.85)
	var sp := _spikes(p, cnt, R, 1.0 if blunt else 1.25, 0.35, 0.66 if blunt else 0.52, 0.2 if beam else 0.6); var sp2 := _spikes(p, cnt, R * 1.16, 0.9, 0.5, 0.75, 0.7)
	var O := Vector2.ZERO; var ink := 0.16 + 0.05 * L
	if L >= 2 and k >= 1 and k <= 3:                                      # focus lines: ink needles around the hit
		var m := 10 if L == 2 else 15
		for i in m:
			var a := TAU * (i + p.rng.randf_range(-0.3, 0.3)) / m; if (absf(sin(a)) < 0.25 and cos(a) < 0.0) or (k == 3 and i % 3 != 0): continue      # the short ones do not linger as specks
			var r0 := R * (1.35 + 0.28 * k + p.rng.randf() * 0.25); var len: float = R * p.rng.randf_range(0.6, 1.0) * [0, 1.0, 0.8, 0.6][k]; p.wedge(FxPen.dir(a) * r0, FxPen.dir(a) * (r0 + len * (1.6 if i % 3 == 0 else 0.8)), R * (0.13 if i % 3 == 0 else 0.07), I if i % 4 else A, 0.25)
	if L >= 2 and k >= 1:                                                 # shock ring, seen at a slant across the launch line
		var u := float(k - 1) / (n - 2); var e := FxPen.out(u); var c := Vector2(R * (0.1 + 0.9 * e), 0); var rr := R * (0.9 + 0.95 * e); var w := R * 0.24 * (1.0 - u)
		if u < 0.75: _slant_ring(p, c, rr, w, W if k < 3 else M, ink, u)
		if L == 3 and k >= 2 and k < 6: var u2 := float(k - 2) / 4.0; _slant_ring(p, c + Vector2(R * (0.7 + 0.8 * FxPen.out(u2)), 0), R * (0.5 + 0.5 * FxPen.out(u2)), R * 0.20 * (1.0 - u2), W if k < 4 else M, ink, u2)
	if k == 0:
		p.fan(O, p.star(O, sp2, val * 1.25, cv, 0.80, 0.14), I); p.fan(O, p.star(O, sp, val * 1.1, cv, 0.74), M); p.fan(O, p.star(O, sp, val * 1.05, cv, 0.60), W)
	elif k == 1:
		p.fan(Vector2(0.03, -0.05) * R, p.star(Vector2(0.03, -0.05) * R, sp2, val * 1.2, cv, 1.0, 0.13), I)
		p.fan(O, p.star(O, sp, val, cv, 1.02), S); var o1 := Vector2(-0.03, 0.05) * R; p.fan(o1, p.star(o1, sp, val, cv, 0.90), M); p.fan(o1, p.star(o1, sp, val * 0.95, cv, 0.66), W)
	elif k == 2:                                                         # the middle tears open, away from the launch: a jagged crescent is left
		var oi := Vector2(0.03, -0.05) * R; var h := Vector2(-0.20, 0.02) * R; var ho := p.star(h, _spikes(p, cnt, R * 0.95, 0.35, 0.1, 0.72, 0.9), val * 0.92, 0.35, 0.9, 0.3)
		var c0 := p.star(oi, sp2, val * 1.2, cv, 1.12, 0.10); var c1 := p.star(O, sp, val * 1.05, cv, 1.14); var c2 := p.star(Vector2(-0.02, 0.04) * R, sp, val, cv, 0.97)
		for q in [[c0, 1.0, I], [c1, 1.06, M], [c2, 1.16, Li]]:
			var grown := PackedVector2Array(); for w in ho: grown.append(h + (w - h) * float(q[1]))
			for piece in FxPen.cut([q[0]], grown): p.poly(piece, q[2])
	else:                                                                # the star breaks into its rays and leaves outward
		var u := float(k - 3) / maxf(1.0, n - 4); var g := 1.20 + 0.34 * FxPen.out(u); var thin := pow(1.0 - u, 0.7)
		for i in sp.size():
			var a: float = sp[i][0]; var l: float = float(sp[i][1]) * g; var major := cos(a) > 0.3 or float(sp[i][1]) > R * 0.86
			if not major and k > 3: continue
			if u > 0.5 and i % 2 == 1: continue
			var r0 := l * (lerpf(0.46, 0.80, FxPen.out(u)) + 0.10 * sin(i * 4.1)); var w := R * (0.20 if blunt else 0.13) * thin * (1.3 if cos(a) > 0.8 else (0.55 if not major else 0.9)) + 0.08
			p.ray(FxPen.dir(a) * r0, FxPen.dir(a + 0.05 * sin(i * 2.7)) * l * (1.06 if major else 0.92), w, W if k == 3 and major else (Li if k == 3 else (M if u < 0.6 else S)), 0.2, ink * (1.0 - 0.45 * u))

static func _star_f(p: FxPen, k: int, n: int, L: int, type: String) -> void:
	var R: float = HIT_R[L]; var ink := 0.13 + 0.05 * L; var O := Vector2.ZERO
	if k <= 1 and L > 1:                                                  # the touch itself: small, white, gone after four frames
		var s: float = R * [0.62, 0.40][k] * (1.0 if L < 2 else 0.72); var q := [[0.0, s * 1.25], [PI * 0.5, s * 0.8], [PI, s * 0.8], [PI * 1.5, s * 0.8]]; var c := p.star(O, q, s * 0.20, 0.7, 1.0, 0.45); p.grow(c, ink, I, Vector2(0.2, -0.3) * ink); p.fan(O, c, M if L > 1 else W); if L > 1: p.fan(O, p.star(O, q, s * 0.20, 0.7, 0.68, 0.45), W)
	var cnt: int = [3, 5, 7, 9][L]; var u := float(k) / (n - 1); var e := FxPen.out(u)
	for i in cnt:                                                         # streaks: tapered, outside the bodies, along the launch line
		var side := (float(i) / (cnt - 1) - 0.5) * 2.0; var a: float = side * [0.62, 0.68, 0.74, 0.82][L] + p.rng.randf_range(-0.09, 0.09); var far := p.rng.randf_range(0.75, 1.25) * (1.25 - 0.45 * absf(side)); var red := i % 3 == 1; var w := R * p.rng.randf_range(0.10, 0.17) * (1.55 if i % 2 == 0 and L > 1 else 1.0) * (1.0 - 0.75 * u)
		if k == 0 or (u > 0.7 and i % 2 == 0): continue
		var r1 := R * (0.95 + 2.2 * e * far); var r0 := lerpf(R * 0.85, r1, 0.25 + 0.62 * u)
		p.wedge(FxPen.dir(a) * r0, FxPen.dir(a) * r1, w, A if red else (W if k < 3 else Li), 0.72, 0.0, ink * 0.8)
	if type == "beam":                                                    # five-colour cut chips
		for i in [3, 5, 7, 10][L]:
			var a := p.rng.randf_range(-1.3, 1.3); var r := R * (0.5 + 2.0 * e * p.rng.randf_range(0.5, 1.1)); if k > 0 and u < 0.95: p.shard(FxPen.dir(a) * r, R * 0.13 * (1.0 - 0.6 * u), a + u * 3.0 * (1 if i % 2 else -1), [A, AD, Li, M, W][i % 5], 4, ink * 0.8, 1.7)
	elif L >= 1:                                                          # chips: enamel and grit, tumbling
		for i in [0, 3, 4, 6][L]:
			var a := p.rng.randf_range(-1.7, 1.7); var sp := p.rng.randf_range(0.6, 1.25); var r := R * (0.55 + 1.75 * e * sp); var sz := R * p.rng.randf_range(0.075, 0.13) * (1.0 - 0.55 * u) + 0.1; var c := FxPen.dir(a) * r + Vector2(0, -0.0)
			if k >= 1 and u < 0.95: p.shard(c, sz, a + k * 1.1 * (1 if i % 2 else -1), [M, W, A][i % 3], 3 + i % 2, ink * 0.75, 1.5)

# ---------------------------------------------------------------- slash: one cut across the launch line
static func _slash_b(p: FxPen, k: int, n: int, L: int) -> void:
	var R: float = HIT_R[L] * 1.75; var u := float(k) / (n - 1); var ink := 0.18 + 0.06 * L; var t := Vector2(0.42, 1.0).normalized(); var w: float = R * [0.20, 0.30, 0.22, 0.13, 0.07, 0.04, 0.03, 0.02, 0.02][k]
	var bow := R * 0.10; var g := [0.75, 1.0, 1.1, 1.14, 1.16, 1.17, 1.18, 1.18, 1.18][k] as float
	if k < 5: p.wedge(-t * R * g, t * R * g, w, W if k < 2 else Li, 0.5, bow, ink * 1.4, 14)
	if k == 1 or k == 2: p.wedge(-t * R * g * 0.86, t * R * g * 0.7, w * 0.35, M, 0.5, bow * 0.7, 0.0, 14)
	if k == 2 or k == 3: p.wedge(-t * R * 0.95 + Vector2(R * 0.17, 0), t * R * 0.65 + Vector2(R * 0.17, 0), w * 0.4, M, 0.5, bow, ink * 0.6, 14)
	if L >= 2 and k >= 1 and k < 6: var e := FxPen.out(u); p.arc(Vector2(-R * 0.35, 0), R * (0.7 + 0.5 * e), -0.85, 0.75, R * 0.13 * (1.0 - u), M, Vector2(0.8, 1.0), 0.0, ink, 0.6)

static func _slash_f(p: FxPen, k: int, n: int, L: int) -> void:
	var R: float = HIT_R[L]; var u := float(k) / (n - 1); var e := FxPen.out(u); var ink := 0.12 + 0.05 * L; var t := Vector2(0.42, 1.0).normalized()
	if k == 0: p.wedge(-t * R * 0.9, t * R * 0.9, R * 0.07, I, 0.5)
	for i in [4, 6, 9, 13][L]:                                            # sparks leave along the cut and forward
		var s := p.rng.randf_range(-1.0, 1.0); var a := s * 0.95 + p.rng.randf_range(-0.12, 0.12); var r1 := R * (0.7 + 2.1 * e * p.rng.randf_range(0.6, 1.2)); if k == 0 or (u > 0.7 and i % 2): continue
		p.wedge(t * s * R * 0.7 + FxPen.dir(a) * r1 * (0.35 + 0.5 * u), t * s * R * 0.7 + FxPen.dir(a) * r1, R * 0.10 * (1.0 - 0.7 * u) + 0.06, [W, M, A][i % 3], 0.7, 0.0, ink * 0.7)

# ---------------------------------------------------------------- steam: a white burst that rolls open
static func _steam_b(p: FxPen, k: int, n: int, L: int) -> void:
	var R: float = HIT_R[L]; var u := float(k) / (n - 1); var e := FxPen.out(u); var lobes := []; var bites := []; var ink := 0.16 + 0.05 * L
	for i in [6, 8, 10, 13][L]:
		var a := p.rng.randf_range(-PI, PI) * 0.92; var f := maxf(0.0, cos(a)); var d := R * (0.35 + 0.75 * e) * (0.75 + 0.85 * f); var r: float = R * p.rng.randf_range(0.30, 0.46) * [0.8, 1.15, 1.2, 1.1, 0.95, 0.8, 0.62, 0.5, 0.42, 0.35][k]; var c := FxPen.dir(a) * d
		lobes.append(Vector3(c.x, c.y, r)); if k >= 2: bites.append(Vector3(c.x * 0.86 - 0.1 * R, c.y * 0.86 - r * 0.25, r * lerpf(0.35, 1.12, FxPen.out((u - 0.2) * 1.1))))
	if k <= 1: lobes.append(Vector3(0, 0, R * 0.75))
	else: bites.append(Vector3(-0.1 * R, 0, R * (0.35 + 0.7 * e)))
	p.puff(lobes, bites, ink)
static func _steam_f(p: FxPen, k: int, n: int, L: int) -> void:
	var R: float = HIT_R[L]; var u := float(k) / (n - 1); var e := FxPen.out(u); var ink := 0.12 + 0.05 * L
	if k == 0: var c := p.star(Vector2.ZERO, _spikes(p, 6, R * 0.55, 0.6, 0.2), R * 0.2, 0.6); p.grow(c, ink, I); p.fan(Vector2.ZERO, c, W)
	for i in [3, 4, 6, 9][L]:                                             # jets and cherry drops
		var a := p.rng.randf_range(-0.85, 0.85); var r1 := R * (0.9 + 2.0 * e * p.rng.randf_range(0.7, 1.2)); if k == 0 or u > 0.8: continue
		if i % 3 == 2: p.shard(FxPen.dir(a) * r1 * 0.9, R * 0.10 * (1.0 - 0.5 * u) + 0.08, a, A, 4, ink * 0.8, 1.9)
		else: p.wedge(FxPen.dir(a) * r1 * (0.45 + 0.4 * u), FxPen.dir(a) * r1, R * 0.15 * (1.0 - 0.7 * u), W, 0.65, 0.0, ink * 0.8)

# ---------------------------------------------------------------- electric: broken light
static func _elec_b(p: FxPen, k: int, n: int, L: int) -> void:
	var R: float = HIT_R[L]; var ink := 0.16 + 0.05 * L; var O := Vector2.ZERO; var u := float(k) / (n - 1)
	if k <= 2: var sp := _spikes(p, [6, 7, 9, 11][L], R * 0.72, 0.5, 0.2, 0.7, 0.9); p.fan(O, p.star(O, sp, R * 0.34, 0.0, [1.2, 1.35, 1.2][k], 0.1), I); var c := p.star(O, sp, R * 0.28, 0.0, [0.95, 1.05, 1.1][k]); if k < 2: p.fan(O, c, D if k else W); p.fan(O, p.star(O, sp, R * 0.24, 0.0, 0.7), W) 
	if k == 2: var sp := _spikes(p, 7, R * 0.72, 0.5, 0.2, 0.7, 0.9); p.fan(O, p.star(O, sp, R * 0.24, 0.0, 0.85), D)
	for i in [3, 5, 7, 10][L]:
		if k > 0 and (i + k) % 3 == 0: continue                              # bolts jump: a different set on every drawing
		var a: float = TAU * i / [3, 5, 7, 10][L] + p.rng.randf_range(-0.4, 0.4) + p.boil.randf_range(-0.22, 0.22); var l: float = R * (1.0 + 0.7 * maxf(0.0, cos(a))) * p.boil.randf_range(0.85, 1.35) * [0.9, 1.25, 1.35, 1.35, 1.3, 1.3, 1.25, 1.2, 1.1][k]; var r0 := R * (0.2 if k < 3 else 0.5 + 0.3 * u)
		p.bolt(FxPen.dir(a) * r0, FxPen.dir(a) * (r0 + l * (1.0 - 0.45 * u)), R * 0.20 * (1.0 - 0.6 * u) + 0.06, W if k < 3 else M, 4, 0.20, ink, i + k * 3)
static func _elec_f(p: FxPen, k: int, n: int, L: int) -> void:
	var R: float = HIT_R[L]; var u := float(k) / (n - 1); var ink := 0.12 + 0.05 * L
	for i in [2, 3, 5, 7][L]:
		var a := p.rng.randf_range(-1.2, 1.2) + p.boil.randf_range(-0.2, 0.2); var r0 := R * (0.9 + 1.2 * FxPen.out(u)); if k == 0 or k >= n - 1: continue
		p.bolt(FxPen.dir(a) * r0, FxPen.dir(a) * (r0 + R * 0.6 * (1.0 - 0.6 * u)), R * 0.11, A if i % 2 else W, 3, 0.25, ink * 0.8, i + k)

# ---------------------------------------------------------------- bite: two rows of square teeth close on the spot
static func _bite_b(p: FxPen, k: int, n: int, L: int) -> void:
	var R: float = HIT_R[L] * 1.15; var ink := 0.18 + 0.05 * L
	if k <= 3: var sp := _spikes(p, 8, R * 1.1, 0.5, 0.2, 0.7); p.fan(Vector2.ZERO, p.star(Vector2.ZERO, sp, R * 0.5, 0.4, [0.0, 0.95, 1.1, 0.7][k]), [I, I, AD, AD][k])
	var open: float = [0.95, 0.10, 0.0, 0.05, 0.35, 0.6, 0.8, 0.9, 1.0][k]; var sz: float = [1.0, 1.0, 1.06, 1.0, 0.8, 0.55, 0.35, 0.2, 0.1][k]
	for s in [1.0, -1.0]:
		var cnt := 5
		for i in cnt:
			var a := (i - (cnt - 1) * 0.5) * 0.36; var base := Vector2(sin(a) * R * 1.05, s * (cos(a) * R * 0.62 + R * 0.35 * open + (R * 0.5 * open if k > 3 else 0.0))); var h := R * 0.62 * sz * (1.0 - 0.12 * absf(i - 2)); var w := R * 0.19 * sz; var rot: float = (-a * s) * 0.6 + (p.rng.randf_range(-1, 1) * (k - 3) * 0.35 if k > 3 else 0.0)
			var o := PackedVector2Array([Vector2(-w, 0), Vector2(-w * 0.85, -s * h), Vector2(w * 0.75, -s * h * 0.95), Vector2(w, 0), Vector2(w * 0.5, s * h * 0.12), Vector2(-w * 0.5, s * h * 0.12)]); var c := PackedVector2Array()
			for q in o: c.append(base + q.rotated(rot))
			p.grow(c, ink, I, Vector2(0.3, -0.4) * ink); p.poly(c, M); var hl := PackedVector2Array(); for q in [Vector2(-w, 0), Vector2(-w * 0.85, -s * h), Vector2(-w * 0.2, -s * h * 0.98), Vector2(-w * 0.3, 0)]: hl.append(base + q.rotated(rot))
			p.poly(hl, W); var sh := PackedVector2Array(); for q in [Vector2(w * 0.45, 0), Vector2(w * 0.35, -s * h * 0.97), Vector2(w * 0.75, -s * h * 0.95), Vector2(w, 0)]: sh.append(base + q.rotated(rot))
			p.poly(sh, S)
static func _bite_f(p: FxPen, k: int, n: int, L: int) -> void:
	var R: float = HIT_R[L]; var u := float(k) / (n - 1); var e := FxPen.out(u); var ink := 0.12 + 0.05 * L
	for i in [4, 6, 9, 12][L]:
		var a := p.rng.randf_range(-1.1, 1.1) + (PI if i % 4 == 0 else 0.0); var r := R * (0.7 + 1.9 * e * p.rng.randf_range(0.5, 1.2)); if k < 1 or u > 0.92: continue
		p.shard(FxPen.dir(a) * r, R * p.rng.randf_range(0.10, 0.17) * (1.0 - 0.6 * u) + 0.08, a + k * (1.0 if i % 2 else -0.8), [M, A, W][i % 3], 4 if i % 2 else 3, ink * 0.8, 1.3)

# ================================================================ clouds and dust
## lobes: [start x, y, drift x, y, radius, late]. u runs 0..1. First a flat pointed splash, then uneven heaps with knobs on top, then bites from below leave torn curls.
static func _cloud(p: FxPen, u: float, lobes: Array, ink: float, bite := Vector2(0.15, -0.6), tones := [S, M, Li], side := 1.0) -> void:
	var ls := []; var bs := []; var i := -1
	for l in lobes:
		i += 1; var jit := []; for j in 9: jit.append(p.rng.randf())        # always the same number of dice, so every drawing keeps its shape
		var late: float = l[5]; var t := clampf((u - late) / (1.0 - late), 0.0, 1.0); if u < late or t >= 0.97: continue
		var e := FxPen.out(t); var r: float = float(l[4]) * [1.0, 0.74, 1.08, 0.66, 0.92][i % 5] * (0.62 + 0.62 * minf(t * 3.5, 1.0) - 0.26 * t); var c := Vector2((float(l[0]) + float(l[2]) * e) * side, float(l[1]) + float(l[3]) * e + r * 0.3)
		if u == 0.0:                                                          # splash
			var d := Vector2(float(l[2]) * side, maxf(0.35, float(l[3]) * 0.6)).normalized(); p.wedge(c - d * r * 0.5, c + d * r * (1.9 + jit[0]), r * 0.95, Li, 0.3, 0.0, ink); continue
		ls.append(Vector3(c.x, c.y, r))
		for j in 3:
			var a: float = 0.45 + j * 0.95 + (float(jit[j]) - 0.5) * 0.7; var q: float = r * (0.34 + 0.24 * float(jit[j + 3])) * (1.0 - 0.45 * t); ls.append(Vector3(c.x + cos(a) * r * 0.86, c.y + sin(a) * r * 0.86, q))
		if t > 0.26: var b := clampf((t - 0.26) / 0.74, 0.0, 1.0); var big: float = 0.78 + 0.5 * float(jit[6]); bs.append(Vector3(c.x + (bite.x + (float(jit[7]) - 0.5) * 0.7) * r * (1.6 - b), c.y + bite.y * r * (1.75 - 1.30 * b), r * (0.45 + 0.66 * b) * big))
	p.puff(ls, bs, ink, Vector2(-0.45, 0.75), tones)

static func _dust(p: FxPen, k: int, n: int, type: String, side := 1.0) -> void:
	var u := float(k) / n; var g := p.rng; var l := []; var ink := 0.16
	match type:
		"dash":                                                             # kicked backwards, low, tall at the heel and running out behind
			for i in 5: l.append([-0.6 - i * 1.25, 0.1, -3.0 - i * 1.0, 0.7 + (4 - i) * 0.35 + g.randf() * 0.5, 1.75 - i * 0.20 + g.randf() * 0.2, i * 0.05])
			for i in 3: if k < 5: var y := 0.35 + i * 0.75; var x1 := -2.0 - k * 1.5 - i * 1.2; p.wedge(Vector2((x1 - 3.2 + k * 0.4) * side, y), Vector2(x1 * side, y), 0.26, W, 0.75, 0.0, 0.10)
		"skid":                                                             # a spray thrown ahead of the braking foot
			for i in 5: l.append([0.8 + i * 0.9, 0.0, 2.4 + i * 1.5, 0.5 + i * 0.85 + g.randf() * 0.5, 1.35 - i * 0.12 + g.randf() * 0.2, i * 0.05])
			for i in 5: if k < 5: var a := 0.18 + i * 0.16; var r1 := 3.0 + k * 1.6 + i * 0.3; p.shard(FxPen.dir(a) * r1 * Vector2(side, 1.0), 0.32 - 0.04 * k, a + k, M if i % 2 else D, 3 + i % 2, 0.12, 1.5)
		"land":
			for s in [-1.0, 1.0]: for i in 3: l.append([s * (1.4 + i * 0.9), 0.0, s * (2.0 + i * 1.3), 0.55 + (2 - i) * 0.15 + g.randf() * 0.3, 1.35 - i * 0.22 + g.randf() * 0.15, i * 0.05])
		"heavy":
			for s in [-1.0, 1.0]: for i in 5: l.append([s * (1.5 + i * 1.2), 0.0, s * (3.2 + i * 1.9), 1.7 - i * 0.22 + g.randf() * 0.8, 2.3 - i * 0.30 + g.randf() * 0.25, i * 0.035])
			for i in 9: var a := PI * (0.12 + 0.76 * i / 8.0) + g.randf_range(-0.1, 0.1); var t := float(k) / n; var r1 := 3.0 + 9.0 * FxPen.out(t) * g.randf_range(0.7, 1.1); if k > 0 and k < 7: p.shard(FxPen.dir(a) * r1 * Vector2(1.0, 0.75) + Vector2(0, -3.0 * t * t), 0.55 * (1.0 - 0.5 * t), a + k * 0.9, D if i % 2 else M, 3 + i % 2, 0.14, 1.3)
			if k < 4: for s in [-1.0, 1.0]: p.wedge(Vector2(s * (3.0 + k * 2.2), 0.35), Vector2(s * (7.0 + k * 3.2), 0.3), 0.6 - 0.12 * k, W, 0.3, 0.0, 0.14)
		"jump":
			for s in [-1.0, 1.0]: for i in 2: l.append([s * (0.7 + i * 0.9), 0.0, s * (1.6 + i * 1.2), 0.25 + g.randf() * 0.3, 1.25 - i * 0.25, i * 0.06])
			if k < 4: for i in 4: var x := (i - 1.5) * 1.25; var y := 1.2 + k * 1.5; p.wedge(Vector2(x * 1.1, y), Vector2(x * 1.25, y + 2.4 - k * 0.45), 0.24, W, 0.4, 0.0, 0.10)
		"step":
			for i in 2: l.append([-0.2 - i * 0.7, 0.0, -1.3 - i * 0.9, 0.55 + g.randf() * 0.4, 0.85 - i * 0.2 + g.randf() * 0.15, i * 0.1])
		"puff":
			l = [[0, 0, 0, 0.6, 1.5, 0], [-1.0, -0.4, -0.7, 0.2, 1.0, 0.03], [0.9, -0.5, 0.6, 0.1, 0.95, 0.06], [0.2, 0.9, 0.3, 0.9, 0.9, 0.0]]
	_cloud(p, u, l, ink, Vector2(0.15 * side, -0.6), [S, M, Li], side)

## A smoke ring across the flight path: a rolled tube seen at a slant, that breaks into curls. x+ = flight direction.
static func _smokering(p: FxPen, k: int, n: int) -> void:
	var u := float(k) / n; var e := FxPen.out(u); var R := 2.3 + 3.0 * e; var ls := []; var bs := []; var m := 12; var sq := Vector2(0.44, 1.0); var t0: float = [0.85, 1.2, 1.2, 1.08, 0.9, 0.68, 0.42][k]
	for i in m:
		var a := TAU * i / m + p.rng.randf_range(-0.16, 0.16); var r: float = t0 * [1.0, 0.7, 1.15, 0.8, 0.95, 0.62][i % 6] * p.rng.randf_range(0.9, 1.1); var c := FxPen.dir(a) * R * sq
		if u > 0.4 and sin(a * 3.0 + 0.7) > 1.25 - u * 1.3: continue
		ls.append(Vector3(c.x, c.y, r)); if u > 0.3: bs.append(Vector3(c.x - 0.35 * r, c.y - 0.75 * r, r * (0.25 + 0.75 * u)))
	var hole := PackedVector2Array(); for i in 20: var a := TAU * i / 20.0; hole.append(FxPen.dir(a) * maxf(0.2, R - t0 * 0.45) * Vector2(0.34, 0.96) * (1.0 + 0.07 * sin(a * 5.0)))
	p.puff(ls, bs, 0.18, Vector2(-0.45, 0.75), [S, M, Li], hole)

## The second jump: a flat ring you push off from, and three short strokes down.
static func _djump(p: FxPen, k: int, n: int) -> void:
	var u := float(k) / (n - 1); var e := FxPen.out(u); var R := 2.6 + 3.6 * e; var w := 2.1 * (1.0 - 0.85 * u); var sq := Vector2(1.0, 0.27); var gap := 0.15 + 0.7 * u
	if k == 0: p.fan(Vector2.ZERO, p.circle(Vector2.ZERO, 1.0), I) if false else p.arc(Vector2.ZERO, 1.9, 0.0, TAU, 0.9, W, sq, 0.0, 0.2, 0.5, 24)
	else:
		p.arc(Vector2.ZERO, R, PI + gap * 0.4, TAU - gap * 0.4, w * 1.35, Li if k < 3 else M, sq, 0.0, 0.18, 0.5, 24); p.arc(Vector2.ZERO, R, gap, PI - gap, w * 0.8, W if k < 3 else Li, sq, 0.0, 0.18, 0.42, 24)
	for i in 5:
		if k < 1 or k > 4: continue
		var a := -PI * (0.18 + 0.16 * i); var r0 := 1.6 + 2.0 * e; var d := FxPen.dir(a) * Vector2(1.0, 0.85); p.ray(d * r0, d * (r0 + 2.4 * (1.0 - 0.6 * u)), 0.42 * (1.0 - 0.5 * u), A if i % 2 else W, 0.3, 0.12)

## Leaving after the freeze: a cone of rays opens behind the victim, against the flight. x+ = flight direction.
static func _launch(p: FxPen, k: int, n: int) -> void:
	var u := float(k) / (n - 1); var e := FxPen.out(u); var ink := 0.24
	if k < 5: _slant_ring(p, Vector2(-1.0 - 1.5 * e, 0), 4.2 + 5.0 * e, 1.9 * (1.0 - 0.85 * u), W if k < 2 else M, ink, u * 0.7)
	for i in 11:
		var side := (i - 5) / 5.0; var a := PI + side * 1.0 + p.rng.randf_range(-0.06, 0.06); var l := (7.5 if i % 2 == 0 else 4.6) * (1.25 - 0.4 * absf(side)); var r0 := 2.6 + 6.0 * e; var len: float = l * [0.8, 1.1, 0.95, 0.7, 0.45, 0.2][k]
		p.ray(FxPen.dir(a) * r0, FxPen.dir(a) * (r0 + len), (0.95 if i % 2 == 0 else 0.6) * (1.0 - 0.6 * u), [W, M, Li, A][(i + (1 if k > 2 else 0)) % 4] if k > 0 else W, 0.25, ink)

# ================================================================ defence
## A guarded hit: flat plates jump off the shield toward the attacker (x+ = toward the attacker). No star, so it never reads as a clean hit.
static func _block(p: FxPen, k: int, n: int) -> void:
	var u := float(k) / (n - 1); var e := FxPen.out(u); var ink := 0.18
	p.arc(Vector2(-4.2 + 1.2 * e, 0), 4.6 + 0.9 * e, -0.75 + 0.25 * u, 0.75 - 0.25 * u, 1.5 * (1.0 - u) + 0.05, W if k < 2 else M, Vector2.ONE, 0.0, ink, 0.5, 14)
	if k > 0 and k < 5: p.arc(Vector2(-4.2 + 2.6 * e, 0), 4.9 + 1.6 * e, -0.55, 0.55, 0.55 * (1.0 - u), Li, Vector2.ONE, 0.0, ink * 0.8, 0.5, 14)
	for i in 5:
		var a := (i - 2) * 0.42 + p.rng.randf_range(-0.1, 0.1); var r := 1.2 + 4.2 * e * p.rng.randf_range(0.7, 1.1); if k == 0 or k == n - 1: continue
		var h := p.circle(FxPen.dir(a) * r, 0.62 * (1.0 - 0.65 * u) + 0.1, 6); p.grow(h, ink * 0.8, I, Vector2(0.05, -0.07)); p.fan(FxPen.dir(a) * r, h, M if i % 2 else Li)

## The perfect shield: a brass nut opens round a cross star. Crisp and very readable, the clearest mark after the KO.
static func _parry(p: FxPen, k: int, n: int) -> void:
	var u := float(k) / (n - 1); var e := FxPen.out(u * 1.15); var ink := 0.26; var R := 3.0 + 5.6 * e; var w := [2.2, 1.9, 1.5, 1.1, 0.8, 0.55, 0.34, 0.2][k] as float; var tw := 0.12 * k; var o := PackedVector2Array(); var nn := PackedVector2Array(); var oi := PackedVector2Array(); var ni := PackedVector2Array(); var hx := PackedVector2Array()
	for i in 48:                                                            # outside six-sided with cut corners, inside round
		var a := TAU * i / 48.0 + tw; var m := fposmod(a - tw + PI / 6.0, PI / 3.0) - PI / 6.0; var hexr := minf(cos(PI / 6.0) / cos(m - (PI / 6.0 if m > 0.0 else -PI / 6.0)) * 1.12, 1.06); var ro := (R + w * 0.5) * hexr; var ri := R - w * 0.5
		o.append(FxPen.dir(a) * (ro + ink)); nn.append(FxPen.dir(a) * maxf(ri - ink, 0.0)); oi.append(FxPen.dir(a) * ro); ni.append(FxPen.dir(a) * ri); hx.append(FxPen.dir(a) * (ri + (ro - ri) * 0.42))
	if k < 7:
		p.band(o, nn, I); p.band(oi, ni, M if k > 0 else W); p.band(hx, ni, S if k > 0 else W)
		for i in 48:                                                          # one hard light on the upper left side
			var a := TAU * i / 48.0 + tw; var on := absf(wrapf(a - 2.2, -PI, PI)) < 0.62 or absf(wrapf(a + 0.75, -PI, PI)) < 0.22
			if on and k > 0: var j := (i + 1) % 48; p.poly(PackedVector2Array([oi[i], oi[j], hx[j], hx[i]]), Li)
	var s: float = [6.0, 8.6, 8.0, 6.6, 5.0, 3.6, 2.2, 1.0][k]; var sp := [[0.0, s * 1.15], [PI * 0.25, s * 0.30], [PI * 0.5, s * 1.0], [PI * 0.75, s * 0.30], [PI, s * 1.15], [PI * 1.25, s * 0.30], [PI * 1.5, s * 1.0], [PI * 1.75, s * 0.30]]
	var c := p.star(Vector2.ZERO, sp, s * 0.15, 0.7); p.fan(Vector2.ZERO, p.star(Vector2(0.05, -0.1), [[0.0, s * 1.15 + ink * 5], [PI * 0.25, s * 0.3 + ink * 2.5], [PI * 0.5, s + ink * 5], [PI * 0.75, s * 0.3 + ink * 2.5], [PI, s * 1.15 + ink * 5], [PI * 1.25, s * 0.3 + ink * 2.5], [PI * 1.5, s + ink * 5], [PI * 1.75, s * 0.3 + ink * 2.5]], s * 0.15 + ink * 1.3, 0.7), I); p.fan(Vector2.ZERO, c, W if k < 4 else Li)

## Two attacks meet: two halves of a star push against each other. x+ and x- are the two attackers.
static func _clash(p: FxPen, k: int, n: int) -> void:
	var u := float(k) / (n - 1); var e := FxPen.out(u); var ink := 0.24
	if k < 5: for s in [-1.0, 1.0]: p.arc(Vector2(s * (0.4 + 2.2 * e), 0), 4.6 + 1.5 * e, -1.1 + 0.3 * u + (PI if s < 0.0 else 0.0), 1.1 - 0.3 * u + (PI if s < 0.0 else 0.0), 2.1 * (1.0 - u), M if s < 0.0 else A, Vector2(0.55, 1.0), 0.0, ink, 0.5, 16)
	for i in 10:
		var up := 1.0 if i % 2 else -1.0; var a := up * (PI * 0.5 + (i / 2 - 2) * 0.24); var r0 := 0.6 + 4.6 * e; var l: float = (6.5 - absf(i / 2 - 2) * 1.7) * [0.8, 1.2, 1.0, 0.75, 0.5, 0.3, 0.1][k]; p.ray(FxPen.dir(a) * r0, FxPen.dir(a) * (r0 + l), 1.15 * (1.0 - 0.7 * u), W if k < 3 else Li, 0.25, ink)
	if k < 3: var sp := _spikes(p, 8, 4.4 - 0.8 * k, 0.0, 0.0, 0.6); var c := p.star(Vector2.ZERO, sp, 1.7, 0.5); p.grow(c, ink, I); p.fan(Vector2.ZERO, c, M); p.fan(Vector2.ZERO, p.star(Vector2.ZERO, sp, 1.5, 0.5, 0.7), W)

## The shield bursts: flat glass-and-enamel facets fly off, big ones first.
static func _shards(p: FxPen, k: int, n: int) -> void:
	var u := float(k) / (n - 1); var e := FxPen.out(u); var ink := 0.2
	if k < 6: p.ring(Vector2.ZERO, 7.0 + 8.0 * e, 1.7 * (1.0 - 1.1 * u) + 0.1, W if k < 2 else Li, 5, Vector2.ONE, 0.0, ink, 0.9 - 0.6 * u, 0.4)
	for i in 22:
		var a := TAU * i / 22.0 + p.rng.randf_range(-0.12, 0.12); var far := p.rng.randf_range(0.5, 1.15); var r := 6.5 + 13.0 * e * far; var c := FxPen.dir(a) * r + Vector2(0, -7.0 * u * u); var sz := p.rng.randf_range(1.0, 2.3) * (1.0 - u) * (1.0 if k > 0 else 0.8); var rot := a + k * p.rng.randf_range(-0.7, 0.7); if sz < 0.12: continue
		p.shard(c, sz, rot, [M, D, Li, M, W][i % 5], 3, ink, 1.25)
		var q := PackedVector2Array([c, c + Vector2(sz, 0).rotated(rot), c + Vector2(-sz * 0.4, sz * 0.5).rotated(rot)]); if sz > 0.5: p.poly(q, W if i % 5 != 4 else Li)

# ================================================================ power
## The bolt turns once in 16 drawings. "tumble" = popping out, "head" = the calm front view with a passing light.
static func _bolt(p: FxPen, k: int, n: int, type: String) -> void:
	if type == "head": p.hexbolt(Basis(Vector3.RIGHT, 1.12) * Basis(Vector3.UP, PI * k / n), 1.0, 0.24, Vector2.ZERO, 0.0); return
	var a := TAU * k / n; p.hexbolt(Basis(Vector3.FORWARD, a) * Basis(Vector3.RIGHT, 0.55 + 0.5 * sin(a)) * Basis(Vector3.UP, a * 2.0), 1.0, 0.13)

## Gathering: strokes fall inward to the part that swells. Loops.
static func _charge(p: FxPen, k: int, n: int) -> void:
	for i in 12:                                                            # three sets of comets take turns, head inwards: a steady beat of light that runs into the part
		var ph := fposmod(float(k) / n + (i % 3) / 3.0, 1.0); if ph > 0.9: continue
		var a := TAU * i / 12.0 + p.rng.randf_range(-0.06, 0.06) + 0.26; var r1 := lerpf(12.5, 4.6, pow(ph, 1.4)); var l := lerpf(1.2, 6.4, sin(PI * minf(ph * 1.15, 1.0)))
		p.wedge(FxPen.dir(a) * (r1 + l), FxPen.dir(a) * r1, (1.25 if i % 4 == 0 else 0.85) * sin(PI * minf(ph + 0.12, 1.0)) + 0.12, [W, M, W, A][i % 4], 0.80, 0.0, 0.17)

## GO BIG: the part pops to full size. A fat ring, short blunt rays, four brass nuts.
static func _big(p: FxPen, k: int, n: int) -> void:
	var u := float(k) / (n - 1); var e := FxPen.out(u); var ink := 0.3; var R := 5.0 + 6.5 * e
	if k < 6: var w: float = [3.2, 2.7, 2.0, 1.4, 0.9, 0.45][k]; p.ring(Vector2.ZERO, R, w, W if k < 2 else M, 4, Vector2.ONE, 0.0, ink, 0.96 - 0.5 * u, 0.5); if k > 0 and k < 5: p.ring(Vector2.ZERO, R - w * 0.9, w * 0.35, S, 3, Vector2.ONE, 0.0, 0.0, 0.8, 1.2)
	for i in 10:
		if k < 1 or k > 6: continue
		var a := TAU * i / 10.0 + p.rng.randf_range(-0.1, 0.1); var r0 := R + 1.6; var l: float = (5.0 if i % 2 else 3.2) * [0, 1.0, 1.1, 0.9, 0.65, 0.4, 0.2][k]; p.ray(FxPen.dir(a) * r0, FxPen.dir(a) * (r0 + l), 1.5 * (1.0 - 0.7 * u), W if i % 2 and k < 4 else (A if i % 5 == 0 else M), 0.3, ink)

static func _glint(p: FxPen, k: int, n: int) -> void:
	var s: float = [1.6, 3.6, 4.6, 3.8, 2.6, 1.5, 0.7][k]; var g := 0.42; var mk := func(x: float, v0: float) -> PackedVector2Array: return p.star(Vector2.ZERO, [[0.0, x * 0.72], [PI * 0.5, x], [PI, x * 0.72], [PI * 1.5, x]], v0, 0.85, 1.0, 0.16 * k * 0.5)
	p.fan(Vector2.ZERO, mk.call(s + g * 1.9, s * 0.13 + g * 0.55), I); p.fan(Vector2.ZERO, mk.call(s, s * 0.13), W if k < 5 else Li)
	if k > 1 and k < 6: p.arc(Vector2.ZERO, s * 0.55 + k * 0.45, 0.5, 1.9, 0.34, M, Vector2.ONE, 0.0, 0.12); p.arc(Vector2.ZERO, s * 0.55 + k * 0.45, 0.5 + PI, 1.9 + PI, 0.34, M, Vector2.ONE, 0.0, 0.12)

## Fingers on the edge: a small bright corner and grit falling. x+ = toward the stage.
static func _ledge(p: FxPen, k: int, n: int) -> void:
	var u := float(k) / (n - 1); var e := FxPen.out(u)
	for i in 5: var a := PI * (0.30 + 0.20 * i); var r0 := 1.0 + 2.2 * e; if k < 4: p.ray(FxPen.dir(a) * r0, FxPen.dir(a) * (r0 + 2.0 * (1.0 - 0.7 * u)), 0.5 * (1.0 - 0.5 * u), W if i % 2 == 0 else M, 0.3, 0.13)
	for i in 4: if k > 0: p.shard(Vector2(-0.6 - i * 0.5 * (1.0 + e), -0.4 - 3.8 * u * u * (1.0 + 0.3 * i)), 0.34 * (1.0 - 0.6 * u), k + i, S if i % 2 else M, 3 + i % 2, 0.1, 1.3)

static func _oval(r: float, y: float, sq: float, m := 40) -> PackedVector2Array:
	var o := PackedVector2Array()
	for i in m: o.append(Vector2(cos(TAU * i / m) * r, sin(TAU * i / m) * r * sq + y))
	return o

## The brass disc a fighter comes back on: an oval plate seen from a little above, six edge bolts, a light running round. Loops.
static func _disc(p: FxPen, k: int, n: int) -> void:
	var R := 7.6; var sq := 0.24; var e := func(r: float, y: float) -> PackedVector2Array: return _oval(r, y, sq)
	var j: Array = [0.0, 0.5, 1.0, 0.7, 0.2, -0.3, -0.2, -0.1]; for s in [-1.0, 0.0, 1.0]: var x: float = s * 3.6; var len: float = 2.6 + float(j[(k + int(s) + 8) % 8]) * 0.8 - absf(s) * 0.7; p.fan(Vector2(x, -2.4), PackedVector2Array([Vector2(x - 0.95, -2.0), Vector2(x, -2.6 - len - 0.6), Vector2(x + 0.95, -2.0)]), I); p.fan(Vector2(x, -2.4), PackedVector2Array([Vector2(x - 0.65, -2.0), Vector2(x, -2.5 - len), Vector2(x + 0.65, -2.0)]), Li)
	var rim := Geometry2D.convex_hull(e.call(R, -0.9) + e.call(R, -2.0)); rim.remove_at(rim.size() - 1); p.grow(rim, 0.34, I, Vector2(0.06, -0.1)); p.poly(rim, D)
	var c := PackedVector2Array(); for i in 25: c.append(Vector2(cos(PI + PI * i / 24.0) * R, sin(PI + PI * i / 24.0) * R * sq - 0.9))
	for q in [[0.0, 0.18, S], [0.18, 0.46, M], [0.46, 0.56, Li], [0.56, 0.80, M], [0.80, 1.0, S]]:           # hard metal bands on the edge
		var o := PackedVector2Array(); var m := PackedVector2Array(); var i0 := int(q[0] * 24); var i1 := int(q[1] * 24)
		for i in range(i0, i1 + 1): o.append(c[i]); m.append(c[i] + Vector2(0, -0.85))
		p.band(o, m, q[2], false)
	p.fan(Vector2(0, -0.9), e.call(R, -0.9), I); p.fan(Vector2(0, -0.88), e.call(R - 0.12, -0.86), M); p.fan(Vector2(0, -0.86), e.call(R * 0.80, -0.86), S); p.fan(Vector2(0, -0.8), e.call(R * 0.77, -0.80), M)
	var a0 := TAU * k / n; for w in [0.0, PI]: var o := PackedVector2Array(); var m := PackedVector2Array(); for i in 9: var a: float = a0 + w + i * 0.09; o.append(Vector2(cos(a) * R * 0.97, sin(a) * R * 0.97 * sq - 0.86)); m.append(Vector2(cos(a + 0.12) * R * 0.82, sin(a + 0.12) * R * 0.82 * sq - 0.86)); if i == 8: p.band(o, m, Li, false)
	for i in 6: var a := TAU * (i + 0.5) / 6.0; var q := Vector2(cos(a) * R * 0.89, sin(a) * R * 0.89 * sq - 0.86); p.fan(q, PackedVector2Array([q + Vector2(-0.42, 0), q + Vector2(-0.2, 0.2), q + Vector2(0.2, 0.2), q + Vector2(0.42, 0), q + Vector2(0.2, -0.2), q + Vector2(-0.2, -0.2)]), AD)

# ================================================================ KO
## The burst through the edge of the screen. x+ = back into the picture. Rays first, then torn pieces.
static func _kofan(p: FxPen, k: int, n: int) -> void:
	var g: float = [0.45, 0.85, 1.0, 1.04, 1.06, 1.07, 1.08, 1.09, 1.10, 1.10, 1.10][k]; var u := clampf(float(k - 3) / (n - 4), 0.0, 1.0); var ink := 0.9; var m := 13
	for pas in 2:
		for i in m:
			var s := (i - (m - 1) * 0.5) / ((m - 1) * 0.5); var a := s * 1.02 + p.rng.randf_range(-0.04, 0.04); var long := (62.0 if i == m / 2 else (44.0 if i % 2 == 0 else 28.0)) * (1.0 - 0.36 * absf(s)) * p.rng.randf_range(0.9, 1.1) * g; var w: float = (8.5 if i == m / 2 else (6.0 if i % 2 == 0 else 3.6)) * (1.0 - u) * [0.8, 1.0, 0.9, 0.75, 0.7, 0.66, 0.6, 0.5, 0.4, 0.3, 0.2][k]; var r0 := long * FxPen.out(u) * 0.92
			if w < 0.25: continue
			var d := FxPen.dir(a); var b := d * r0 + Vector2(-3.0, s * 5.0); var t := d * long + Vector2(-3.0, s * 5.0); var nn := d.orthogonal(); var full: float = w * (1.0 if u > 0.0 else 1.5); var kk := 0.05 if u == 0.0 else 0.25
			if pas == 0: p.poly(PackedVector2Array([b - d * ink, b.lerp(t, kk) + nn * (full * 0.5 + ink), t + d * ink * 5.0, b.lerp(t, kk) - nn * (full * 0.5 + ink * 1.5)]), I)
			else:
				p.poly(PackedVector2Array([b, b.lerp(t, kk) + nn * full * 0.5, t, b.lerp(t, kk) - nn * full * 0.5]), [W, M, A, M][i % 4] if k > 0 else W)
				if k > 0 and k < 7: p.poly(PackedVector2Array([b, b.lerp(t, kk) + nn * full * 0.28, b.lerp(t, 0.86), b.lerp(t, kk) - nn * full * 0.12]), W if i % 4 != 0 else Li)
static func _kosmoke(p: FxPen, k: int, n: int) -> void:
	var u := float(k) / n; var l := []
	for i in 5:                                                             # five plumes at different angles and lengths: they part as they roll in
		var a: float = [-0.95, -0.42, 0.06, 0.50, 1.0][i]; var far: float = [17.0, 30.0, 23.0, 34.0, 15.0][i]; var big: float = [4.6, 6.6, 5.4, 6.0, 4.4][i]; var d := FxPen.dir(a); var y0: float = (i - 2) * 6.5
		for j in 3: l.append([-3.0, y0, d.x * far * (1.0 - j * 0.24), d.y * far * (1.0 - j * 0.24) * 0.8, big * (1.0 - j * 0.24), 0.03 * ((i * 2 + j) % 4)])
	_cloud(p, u, l, 0.5, Vector2(-0.75, -0.35))
## Bits of the winner: enamel chips, lace ends and stars thrown into the picture.
static func _confetti(p: FxPen, k: int, n: int) -> void:
	var u := float(k) / (n - 1); var e := FxPen.out(u)
	for i in 26:
		var a := p.rng.randf_range(-0.95, 0.95); var r := 6.0 + 46.0 * e * p.rng.randf_range(0.35, 1.1); var c := FxPen.dir(a) * r + Vector2(0, -9.0 * u * u); var sz := p.rng.randf_range(0.7, 1.35) * (1.0 - 0.75 * u); var rot := a * 3.0 + k * (0.8 if i % 2 else -0.6); if k == 0 or sz < 0.2: continue
		if i % 5 == 0: var o := p.star(c, [[0.0, sz * 1.9], [TAU * 0.2, sz * 1.9], [TAU * 0.4, sz * 1.9], [TAU * 0.6, sz * 1.9], [TAU * 0.8, sz * 1.9]], sz * 0.85, 0.0, 1.0, rot, 1); p.grow(o, 0.28, I, Vector2(0.1, -0.15)); p.fan(c, o, Li if i % 2 else M)
		elif i % 5 == 1: p.wedge(c - Vector2(sz * 2.6, 0).rotated(rot), c + Vector2(sz * 2.6, 0).rotated(rot), sz * 0.9, A, 0.5, sz * 0.8 * sin(k * 1.4 + i), 0.24)
		else: p.shard(c, sz, rot, [M, W, S][i % 3], 4, 0.26, 1.2 * absf(cos(k * 0.9 + i)) + 0.35)

# ================================================================ Skip
## Heel rocket. x+ = where the flame blows. Hot white heart, cyan body, split blue ends. Loops.
static func _flame(p: FxPen, k: int, n: int) -> void:
	var ph := TAU * k / n; var L := 11.0 + 1.6 * sin(ph * 2.0 + 0.6)
	for q in [[1.0, 2.7, 0.30, I, 0.45], [1.0, 2.5, 0.0, D, 0.0], [0.80, 1.95, 0.0, M, 0.0], [0.60, 1.35, 0.0, Li, 0.0], [0.42, 0.75, 0.0, W, 0.0]]:
		var up := PackedVector2Array(); var dn := PackedVector2Array(); var l: float = L * float(q[0]) + float(q[4]) * 2.0; var m := 14
		for i in m + 1:
			var t := float(i) / m; var x := l * t - 0.4; var prof := sin(PI * pow(t, 0.42) * 0.96 + 0.12) * (1.0 - t * 0.35); var lick := (sin(t * 15.0 - ph * 2.0) * 0.30 + sin(t * 8.0 - ph) * 0.22) * t * float(q[1]); var h := (float(q[1]) + float(q[4])) * 0.5 * prof; if i == m: h = 0.0
			up.append(Vector2(x, h + lick + maxf(0.0, sin(t * 21.0 - ph * 3.0)) * h * 0.35)); dn.append(Vector2(x, -h + lick - maxf(0.0, sin(t * 19.0 - ph * 3.0 + 2.0)) * h * 0.35))
		p.band(up, dn, q[3], false)
	for i in 3: var t := fposmod(float(k) / n + i / 3.0, 1.0); var x := L * 0.75 + 5.5 * t; var y := (i - 1) * 1.1 * (0.6 + t); if t < 0.85: p.ray(Vector2(x, y), Vector2(x + 2.0 * (1.0 - t) + 0.5, y * 1.15), 0.95 * (1.0 - t), M if i != 1 else Li, 0.3, 0.14)
static func _flamebit(p: FxPen, k: int, n: int) -> void:
	var u := float(k) / n; for i in 3: var c := Vector2(p.rng.randf_range(-0.8, 0.8), p.rng.randf_range(-0.8, 0.8)) * (1.0 + u * 1.5); var s := (1.25 - i * 0.3) * (1.0 - u); var o := p.star(c, _spikes(p, 5, s * 1.3, 0.8, 0.0, 0.7), s * 0.62, 0.4, 1.0, 0.4 * k); p.grow(o, 0.13, I); p.fan(c, o, M if k > 1 else Li); if k < 3: p.fan(c, p.star(c, _spikes(p, 5, s * 0.75, 0.8, 0.0, 0.7), s * 0.35, 0.4), W)

## The stone skips: flat rings run over the floor as if it were water, and a crown of drops jumps.
static func _ripple(p: FxPen, k: int, n: int) -> void:
	var u := float(k) / (n - 1); var sq := Vector2(1.0, 0.20)
	for i in 3:
		var t := clampf(u * 1.35 - i * 0.22, 0.0, 1.0); if t <= 0.0 or t >= 1.0: continue
		var R := 2.0 + 8.5 * FxPen.out(t) * (1.0 - 0.12 * i); var w := 2.0 * (1.0 - t) * (1.0 - 0.2 * i); var gp := 0.2 + 0.6 * t; p.arc(Vector2(0, 0.2), R, PI + gp, TAU - gp, w * 1.3, [W, M, W][i], sq, 0.0, 0.16, 0.5, 22); p.arc(Vector2(0, 0.2), R, gp, PI - gp, w * 0.7, [Li, M, Li][i], sq, 0.0, 0.14, 0.5, 22)
	for i in 7:
		var a := PI * (0.14 + 0.12 * i); var h := sin(PI * minf(u * 1.15, 1.0)); var c := Vector2(cos(a) * (2.0 + 5.5 * FxPen.out(u)), 0.4 + sin(a) * (1.0 + 6.0 * h) * p.rng.randf_range(0.7, 1.05)); var d := Vector2(cos(a) * 0.7, 1.0 - 2.0 * u).normalized(); var s := (1.0 if i % 2 else 0.7) * (1.0 - 0.6 * u); if k > 0 and k < 6: p.ray(c - d * s * 0.7, c + d * s * 1.8, s * 0.62, A if i == 3 else (W if i % 2 else M), 0.3, 0.14)

## The other shoe lands: a wall of dust rolls out both ways, slabs and rays go up. Origin = the floor under the heel.
static func _stompwave(p: FxPen, k: int, n: int) -> void:
	var u := float(k) / n; var l := []
	if k < 4: for i in 17: var a := PI * (0.05 + 0.9 * i / 16.0) + p.rng.randf_range(-0.03, 0.03); var r0 := 12.0 + 9.0 * k; var len: float = (26.0 if i % 2 else 15.0) * [0.8, 1.0, 0.7, 0.35][k]; p.ray(FxPen.dir(a) * r0 * Vector2(1.25, 0.8), FxPen.dir(a) * (r0 + len) * Vector2(1.25, 0.8), 3.4 - 0.6 * k, W if i % 2 else M, 0.25, 0.7)
	for s in [-1.0, 1.0]: for i in 7: l.append([s * (12.0 + i * 1.5), 0.0, s * (8.0 + i * 5.0), 7.5 - i * 1.15 + p.rng.randf() * 2.0, 6.8 - i * 0.62 + p.rng.randf(), i * 0.02])
	_cloud(p, u, l, 0.5, Vector2(0.0, -0.6))

## The print that stays: a sunken sole shape, cracks, and lit broken rims. Flat on the floor.
static func _crater(p: FxPen, _k: int, _n: int) -> void:
	var sq := 0.17; var o := PackedVector2Array(); var n := 30
	for i in n: var a := TAU * i / n; var r := 15.5 + (1.7 if i % 2 else -0.8) + p.rng.randf_range(-0.9, 0.9); o.append(Vector2(cos(a) * r, sin(a) * r * sq))
	for i in 12:                                                            # cracks run out and fork
		var a := TAU * (i + p.rng.randf_range(-0.25, 0.25)) / 12.0; var d := Vector2(cos(a), sin(a) * sq); var r0 := 13.0; var r1 := p.rng.randf_range(20.0, 30.0); var m := d * lerpf(r0, r1, 0.5) + Vector2(p.rng.randf_range(-1.5, 1.5), p.rng.randf_range(-0.4, 0.4)); p.wedge(d * r0, m, 1.1, I, 0.2, 0.0, 0.0, 4); p.wedge(m - (m - d * r0) * 0.15, d * r1, 0.7, I, 0.2, 0.0, 0.0, 4); p.wedge(m, m + (d * 6.0).rotated(0.5 if i % 2 else -0.5) * Vector2(1.0, 0.5), 0.45, I, 0.2, 0.0, 0.0, 3)
	p.fan(Vector2.ZERO, o, I); var rim := PackedVector2Array(); var ins := PackedVector2Array(); var ins2 := PackedVector2Array()
	for q in o: rim.append(q * 0.965 + Vector2(0, 0.12)); ins.append(q * 0.86 + Vector2(0, -0.10)); ins2.append(q * 0.70 + Vector2(0, -0.35))
	p.band(rim, ins, Li); p.fan(Vector2(0, -0.1), ins, D); p.fan(Vector2(0, -0.35), ins2, AD)
	for i in 5: var x := (i - 2) * 4.0; p.poly(PackedVector2Array([Vector2(x - 1.3, 0.55), Vector2(x + 0.9, 0.55), Vector2(x + 1.3, -0.95), Vector2(x - 1.1, -0.95)]), I)   # tread marks

## One piece of floor in the air.
static func _slab(p: FxPen, k: int, n: int) -> void:
	var a := TAU * k / n; var s := p.rng.randf_range(1.3, 2.2); var o := PackedVector2Array(); for i in 5: o.append(FxPen.dir(TAU * i / 5.0 + p.rng.randf_range(-0.3, 0.3)) * s * Vector2(1.35, 0.8)); 
	var r := PackedVector2Array(); for q in o: r.append(q.rotated(a)); 
	p.grow(r, 0.3, I, Vector2(0.1, -0.15)); p.fan(Vector2.ZERO, r, S); var t := PackedVector2Array(); for q in r: t.append(q * 0.72 + Vector2(-0.22, 0.34) * s * 0.6)
	p.fan(Vector2(-0.22, 0.34) * s * 0.6, t, M); p.poly(PackedVector2Array([t[0], t[1], (t[0] + t[1]) * 0.35 + (t[2]) * 0.2]), Li)

## Fallback swing: a filled crescent, used only when no model is attached to follow. x+ = the way the attack goes.
static func _swing(p: FxPen, k: int, _n: int) -> void:
	var u := k / 5.0; p.arc(Vector2(-7.0, 0), 9.0, -1.5 + 1.3 * u, 0.55, 3.0 * (1.0 - u) + 0.1, W if k < 2 else M, Vector2(1.0, 0.8), 0.0, 0.2, 0.75, 20)
	if k > 0 and k < 4: p.arc(Vector2(-7.0, 0), 7.6, -1.5 + 1.5 * u, 0.4, 0.5, A, Vector2(1.0, 0.8), 0.0, 0.1, 0.7, 20)


## A whistle: three sound arcs, each a cut crescent, that open away from the mouth. x+ = the way she whistles.
static func _whistle(p: FxPen, k: int, n: int) -> void:
	var u := float(k) / (n - 1)
	for i in 3:
		var t := clampf(u * 1.5 - i * 0.22, 0.0, 1.0); if t <= 0.02 or t >= 0.99: continue
		var r := 1.6 + 6.4 * FxPen.out(t); p.arc(Vector2.ZERO, r, -0.62, 0.62, 1.05 * (1.0 - t) + 0.12, [W, A, Li][i], Vector2.ONE, 0.0, 0.16, 0.5, 12)
	if k < 3: for s in [-1.0, 1.0]: p.ray(FxPen.dir(s * 0.95) * (1.8 + k), FxPen.dir(s * 0.95) * (4.2 + k * 1.2), 0.5, W, 0.3, 0.13)

## One long thin line of air. x+ = the way the fighter goes.
static func _lines(p: FxPen, k: int, _n: int) -> void:
	var l: float = p.rng.randf_range(6.0, 10.0) * [0.7, 1.0, 0.75, 0.35][k]; p.wedge(Vector2(-l - k * 1.2, 0), Vector2(-k * 1.2, 0), [0.5, 0.42, 0.3, 0.2][k], W, 0.8, 0.0, 0.10)


## A straight blow: the air opens in front of the tip and three strokes run out behind it. Origin = the tip, x+ = the blow.
static func _thrust(p: FxPen, k: int, n: int) -> void:
	var u := float(k) / (n - 1); var e := FxPen.out(u)
	for i in 3:
		var s := i - 1.0; var y := s * (2.3 + 1.2 * e); var l: float = [8.5, 10.5, 7.5][i] * [0.8, 1.0, 0.7, 0.4, 0.15][k]; p.wedge(Vector2(-3.0 - absf(s) * 1.0 - l - 2.5 * e, y), Vector2(-2.0 - absf(s) * 1.6 - 2.5 * e, y * 0.86), [1.25, 1.5, 1.1][i] * (1.0 - 0.7 * u), W if i == 1 else (M if i == 0 else A), 0.72, 0.0, 0.2)
	if k < 4: p.arc(Vector2(-2.6 + 2.2 * e, 0), 3.4 + 1.8 * e, -0.95 + 0.35 * u, 0.95 - 0.35 * u, 1.5 * (1.0 - u) + 0.1, W if k < 2 else Li, Vector2(0.8, 1.0), 0.0, 0.2, 0.5, 14)
