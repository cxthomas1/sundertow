extends SceneTree
## The new interface look, drawn with the real renderer: art/shot.sh res://src/tools/ui_look_test.gd
## Writes out/world/ui_look_godot.png. The same page from the browser: art/concepts/world/ui.py test, both side by side: ui.py compare. Specification: docs/contracts/UI_LOOK.md.
## Reads the numbers, letters and the burst star from art/concepts/world, so it runs only in the repository and is not part of the exported game.
## The functions of `Look` can move into theme_kit.gd and ui_parts.gd as they are. There, build every shape once and keep it: here all of them are built for one picture.

class Look extends Node2D:
	const MID := 348.0 / 700.0                                     # height of the line of light in a word, share of the capitals
	var look := {}; var let := {}; var burst := {}; var c := {}; var item: RID; var ms := {}
	func _init() -> void:
		var dir := ProjectSettings.globalize_path("res://").path_join("../art/concepts/world/")
		look = _json(dir + "ui_look.json"); let = _json(dir + "ui_letters.json"); burst = _json(dir + "ui_burst.json")
		for k: String in look.colour: if look.colour[k] is String: c[k] = Color(look.colour[k] as String)
	func _json(p: String) -> Dictionary:
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(p)); assert(d is Dictionary, p); return d
	# ---------- shapes
	func fill(p: PackedVector2Array, col: Color) -> void: UiShape.poly(blunt(clean(p))).draw(item, Transform2D.IDENTITY, col)
	## UiShape's soft rim shrinks to nothing towards a corner sharper than 60 degrees, so needles get steps. Cut flat, 0.3 of a pixel wide, the tip looks the same and the rim keeps its width.
	static func blunt(p: PackedVector2Array, wide := 0.3) -> PackedVector2Array:
		var o := PackedVector2Array(); var n := p.size()
		for i in n:
			var a := p[(i + n - 1) % n] - p[i]; var b := p[(i + 1) % n] - p[i]; var half := absf(a.angle_to(b)) / 2
			if half > PI / 6 or half < 1e-4: o.append(p[i]); continue
			var back := minf(wide / (2 * sin(half)), minf(a.length(), b.length()) * .3); o.append(p[i] + a.normalized() * back); o.append(p[i] + b.normalized() * back)
		return o
	static func clean(p: PackedVector2Array) -> PackedVector2Array:
		var o := PackedVector2Array()
		for v in p: if o.is_empty() or v.distance_to(o[o.size() - 1]) > 0.01: o.append(v)
		while o.size() > 3 and o[0].distance_to(o[o.size() - 1]) <= 0.01: o.remove_at(o.size() - 1)
		return o
	## The same shape e units larger all round, corners round: the ink line behind it.
	func edge(p: PackedVector2Array, e: float, col: Color) -> void:
		var q := clean(p); if Geometry2D.is_polygon_clockwise(q): q.reverse()
		for g in Geometry2D.offset_polygon(q, e, Geometry2D.JOIN_ROUND): UiShape.poly(g).draw(item, Transform2D.IDENTITY, col)
	func box(r: Rect2, col: Color) -> void: fill(PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]), col)
	static func ellipse(m: Vector2, rx: float, ry: float, turn := 0.0, a0 := 0.0, a1 := 360.0, n := 90) -> PackedVector2Array:
		var o := PackedVector2Array()
		for i in n + 1: var a := deg_to_rad(lerpf(a0, a1, float(i) / n)); o.append(m + Vector2(cos(a) * rx, sin(a) * ry).rotated(deg_to_rad(turn)))
		return o
	func disc(m: Vector2, r: float, col: Color) -> void: fill(ellipse(m, r, r), col)
	func ring(m: Vector2, r: float, w: float, col: Color) -> void:
		var o := clean(ellipse(m, r + w / 2, r + w / 2)); var i := clean(ellipse(m, r - w / 2, r - w / 2)); if Geometry2D.is_polygon_clockwise(o): o.reverse()
		if not Geometry2D.is_polygon_clockwise(i): i.reverse()
		UiShape.from([o, i]).draw(item, Transform2D.IDENTITY, col)
	## An open line with a width, as one shape.
	func stroke(p: PackedVector2Array, w: float, col: Color) -> void:
		var a := PackedVector2Array(); var b := PackedVector2Array()
		for i in p.size(): var d := (p[mini(i + 1, p.size() - 1)] - p[maxi(i - 1, 0)]).normalized().orthogonal() * w / 2; a.append(p[i] + d); b.append(p[i] - d)
		b.reverse(); a.append_array(b); fill(a, col)
	# ---------- light
	func taper(x0: float, y: float, x1: float, w0: float, w1: float, col: Color) -> void: fill(PackedVector2Array([Vector2(x0, y - w0 / 2), Vector2(x1, y - w1 / 2), Vector2(x1, y + w1 / 2), Vector2(x0, y + w0 / 2)]), col)
	## THE line of light: a rim of gold or of the player's colour, white inside.
	func light(x0: float, y: float, x1: float, w0: float, w1: float, rim: Color) -> void: taper(x0, y, x1, w0, w1, rim); taper(x0, y, x0 + (x1 - x0) * .94, w0 * .46, w1 * .3, c.light)
	## The star: four points, hollow sides. rx, ry = reach sideways and up.
	static func glint(m: Vector2, rx: float, ry: float, pw := 2.6, n := 6) -> PackedVector2Array:
		var o := PackedVector2Array()
		for s: Vector2 in [Vector2(1, -1), Vector2(-1, -1), Vector2(-1, 1), Vector2(1, 1)]:
			var q := PackedVector2Array()
			for i in n + 1: q.append(m + s * Vector2(rx * pow(1.0 - float(i) / n, pw), ry * pow(float(i) / n, pw)))
			if s.x * s.y > 0: q.reverse()
			o.append_array(q)
		return clean(o)
	# ---------- words
	func width(t: String, cap: float) -> float: return (spaced(t)[1] as float) * cap / 700.0
	func spaced(t: String, track := 0.0) -> Array:
		var x := 0.0; var o := []; var last := ""
		for ch in t.to_upper(): x += float(let.kern.get(last + ch, 0)); o.append([ch, x]); x += float(let.glyphs[ch].adv) + track; last = ch
		return [o, x - track]
	## The loops of one letter in picture units, outer ones counter-clockwise as UiShape wants them. fn turns (x, height over the base line) of the letter into a point.
	func glyph(ch: String, cut: String, fn: Callable) -> Array:
		var o := []; var big := 0.0; var turn := false
		for l: Array in let.glyphs[ch][cut]:
			var p := PackedVector2Array()
			for i in range(0, l.size(), 2): p.append(fn.call(float(l[i]), float(l[i + 1])))
			p = clean(p); o.append(p); var r := UiShape._box(p); if r.get_area() > big: big = r.get_area(); turn = Geometry2D.is_polygon_clockwise(p)
		if turn:
			for i in o.size():
				var q: PackedVector2Array = (o[i] as PackedVector2Array).duplicate(); q.reverse(); o[i] = q
		return o
	func loops(t: String, at: Vector2, cap: float, cut: String, sx := 1.0) -> Array:
		var k := cap / 700.0; var o := []
		for g: Array in spaced(t)[0]: o.append(glyph(g[0], cut, func(u: float, v: float) -> Vector2: return at + Vector2((float(g[1]) + u) * k * sx, -v * k)))
		return o
	## e units larger, holes smaller: the ink line behind a word.
	func letters_edge(ls: Array, e: float, col: Color, off := Vector2.ZERO) -> void:
		for g: Array in ls:
			for p: PackedVector2Array in g:
				if Geometry2D.is_polygon_clockwise(p): continue
				var parts := []; parts.append_array(Geometry2D.offset_polygon(p, e, Geometry2D.JOIN_ROUND))
				for h: PackedVector2Array in g:
					if not Geometry2D.is_polygon_clockwise(h) or not Geometry2D.is_point_in_polygon(h[0], p): continue
					var q := h.duplicate(); q.reverse()
					for s in Geometry2D.offset_polygon(q, -e, Geometry2D.JOIN_ROUND): s.reverse(); parts.append(s)
				UiShape.from(parts).draw(item, Transform2D(0, off), col)
	func letters(ls: Array, col: Color) -> void:
		for g: Array in ls: UiShape.from(g).draw(item, Transform2D.IDENTITY, col)
	## at = left end of the base line, cap = height of the capitals. From 60 on the middle bars lie free.
	func text(t: String, at: Vector2, cap: float, col: Color, align := 0.0, e := 0.0, max_w := 0.0) -> void:
		var w := width(t, cap); var sx := 1.0; if max_w > 0.0 and w > max_w: sx = max_w / w; w = max_w
		var ls := loops(t, at - Vector2(w * align, 0), cap, "poly" if cap >= 60.0 else "small", sx)
		if e > 0.0: letters_edge(ls, e, c.ink)
		letters(ls, col)
	# ---------- plates
	static func plate(r: Rect2) -> PackedVector2Array: var k := r.size.y * .30; return PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), Vector2(r.end.x, r.end.y - k), Vector2(r.end.x - 2 * k, r.end.y), Vector2(r.position.x, r.end.y)])
	func glass(r: Rect2) -> void: fill(plate(r), c.glass); light(r.position.x, r.position.y + 2, r.end.x, 4.5, 1.4, c.light_rim)
	func chosen(r: Rect2, acc: Color) -> void:
		fill(plate(r), c.pearl); light(r.position.x - 40, r.position.y, r.end.x + 90, 13, 1.8, acc); fill(glint(r.position, 46, 42), acc); fill(glint(r.position, 26, 26), c.light)
	func big_call(r: Rect2, t: String, cap: float) -> void:
		var p := plate(r); var x := r.position.x + r.size.x * .74; fill(p, c.gold); fill(PackedVector2Array([Vector2(x, r.position.y), p[1], p[2], p[3], Vector2(x - r.size.y * .36, r.end.y)]), c.gold2)
		light(r.position.x - 80, r.position.y, r.end.x + 180, 15, 2, c.gold2); fill(glint(r.position, 72, 30), c.gold2); fill(glint(r.position, 58, 22), c.light); text(t, Vector2(r.get_center().x, r.get_center().y + cap / 2), cap, c.ink, .5, 0.0, r.size.x - 90)
	func touch_button(sign_: PackedVector2Array, word: String, m: Vector2, r: float, col: Color, share := .36) -> void:
		var t: Dictionary = look.touch; var w := float(t.ring); disc(m, r, Color(c.ink, float(t.fill))); ring(m, r - w / 2 - 1, w + 5, Color(c.ink, .55)); ring(m, r - w / 2 - 1, w, col)
		var p := PackedVector2Array()
		for v in sign_: p.append(m + Vector2(v.x * r * share, -r * .20 + v.y * r * share))
		edge(p, 3, c.ink); fill(p, col); text(word, m + Vector2(0, r * .62), 31, c.pearl, .5, 5, r * 1.8)
	# ---------- wordmark
	func star(m: Vector2, cap: float, col: Color, k := 1.0, e := 0.0) -> void:
		var ry := cap * .92 * k; var hw := cap * .185 * k; var q := PackedVector2Array(); const N := 10
		for i in N + 1: q.append(m + Vector2(hw * pow(1.0 - float(i) / N, 1.2), -ry * i / N))
		for i in range(N, -1, -1): q.append(m + Vector2(-hw * pow(1.0 - float(i) / N, 1.2), -ry * i / N))
		for i in range(1, N + 1): q.append(m + Vector2(-hw * pow(1.0 - float(i) / N, 1.2), ry * i / N))
		for i in range(N - 1, 0, -1): q.append(m + Vector2(hw * pow(1.0 - float(i) / N, 1.2), ry * i / N))
		var g := glint(m, cap * .62 * k, ry * .9, 2.5)
		if e > 0.0: edge(q, e, col); edge(g, e, col)
		fill(q, col); fill(g, col)
	static func beam(x0: float, x1: float, m: Vector2, cap: float, grow: float, reach: Vector2) -> PackedVector2Array:
		var a := cap * .070 + grow; var b := cap * .037 + grow
		return PackedVector2Array([Vector2(x0 - cap * reach.x, m.y), Vector2(x0, m.y - b), Vector2(m.x, m.y - a), Vector2(x1, m.y - b), Vector2(x1 + cap * reach.y, m.y), Vector2(x1, m.y + b), Vector2(m.x, m.y + a), Vector2(x0, m.y + b)])
	## Any word with an I: the first I becomes the star. (Words without: see place() in ui_logo.py.) x = middle, y = base line.
	func logo(word: String, x: float, y: float, cap: float, hi: Color, lo: Color, glow: Color, reach: Vector2, tall := .8, e := 0.0) -> void:
		var st := spaced(word, 16.0); var l: Array = st[0]; var at := word.to_upper().find("I"); assert(at >= 0); var room := 40.0; var k := cap / 700.0
		for i in l.size(): l[i][1] = float(l[i][1]) + (0.0 if i < at else (room if i == at else 2 * room))
		var s := float(l[at][1]) + float(let.glyphs["I"].adv) / 2; l.remove_at(at); var w := float(st[1]) + 2 * room
		var far := func(u: float) -> float: return u + signf(u) * tall * u * u / 14000.0
		var x0: float = x - (far.call(w - s) - far.call(-s)) * k / 2; var m := Vector2(x0 - far.call(-s) * k, y - MID * cap); var x1: float = m.x + far.call(w - s) * k; var ls := []
		for g: Array in l:
			var gx := float(g[1]) - s; ls.append(glyph(g[0], "body", func(u: float, v: float) -> Vector2: return m + Vector2(far.call(gx + u) * k, -(v * k - MID * cap) * (1.0 + tall * absf(gx + u) / 7000.0))))
		if e > 0.0: letters_edge(ls, e, c.space); star(m, cap, c.space, 1.0, e * .8)
		var b := beam(x0, x1, m, cap, cap * .034, Vector2(9, 9))         # the slit: the letters keep clear of the light
		var up := PackedVector2Array([b[0], b[1], b[2], b[3], b[4], b[4] + Vector2(0, -9 * cap), b[0] + Vector2(0, -9 * cap)]); var dn := PackedVector2Array([b[4], b[5], b[6], b[7], b[0], b[0] + Vector2(0, 9 * cap), b[4] + Vector2(0, 9 * cap)])
		for g: Array in ls: UiShape.from(inside(g, up)).draw(item, Transform2D.IDENTITY, hi); UiShape.from(inside(g, dn)).draw(item, Transform2D.IDENTITY, lo)
		fill(beam(x0, x1, m, cap, 0.0, reach), glow); star(m, cap, glow); fill(beam(x0, x1, m, cap, -cap * .022, reach * .6), c.light); star(m, cap, c.light, .74)
	## The part of a letter that lies inside a polygon.
	static func inside(g: Array, half: PackedVector2Array) -> Array:
		var h := half.duplicate(); if Geometry2D.is_polygon_clockwise(h): h.reverse()
		var o := []
		for p: PackedVector2Array in g:
			if Geometry2D.is_polygon_clockwise(p): continue
			var ps: Array = Geometry2D.intersect_polygons(p, h)
			for q: PackedVector2Array in g:
				if not Geometry2D.is_polygon_clockwise(q): continue
				var hole := q.duplicate(); hole.reverse(); var nx := []
				for s: PackedVector2Array in ps: nx.append_array(Geometry2D.clip_polygons(s, hole))
				ps = nx
			o.append_array(ps)
		return o
	# ---------- core
	static func state(p: float) -> int: return 0 if p < 50 else (1 if p < 100 else (2 if p < 150 else 3))
	static func put(l: PackedVector2Array, m: Vector2, r: float, flip: bool, k := 1.0) -> PackedVector2Array:
		var o := PackedVector2Array()
		for v in l: o.append(m + Vector2(-v.x if flip else v.x, v.y) * r * k)
		return o
	## p = damage, r = radius, beat = 0..1 how far this moment's pulse is out, flip = mirrored for the right half of the picture.
	func core(m: Vector2, r: float, p: float, who: String, beat := 0.0, flip := false) -> void:
		var co: Dictionary = look.core; var s := state(p); var q: Dictionary = co.states[s]; var f: Dictionary = look.fighter[who]; var col := Color(f.shard as String); var pale := Color(f.pale as String); var mid := Vector2(co.middle[0], co.middle[1]); var cut := PackedVector2Array()
		for v: Array in f.cut: cut.append(Vector2(v[0], v[1]))
		var n := cut.size(); var ew := maxf(2.0, r * float(co.ink)); var closed := s < 2; var plates := []; var leaks := []
		for i in n:                                                    # one plate per side, turned and moved outwards
			var g := (cut[i] + cut[(i + 1) % n] + mid) / 3; var w := 1.0 if float(q.only) > 0 or i == 0 or i == n - 1 else .12      # cracked: only the two upper plates move
			var out := float(q.out) * (1 + beat * float(co.beat.out)) * w; var t := deg_to_rad(float(q.turn) * float(co.wobble[i % 8]) * w); var pl := PackedVector2Array()
			for v: Vector2 in [mid, cut[i], cut[(i + 1) % n]]: pl.append(g + (v - g).rotated(t) * float(q.size) + g.normalized() * out)
			plates.append(pl)
		var grow := .9 + .1 * clampf((p - float(q.from)) / 50.0, 0.0, 1.0)
		for lk: Array in q.leak:                                       # light that shoots out at a corner
			if int(lk[0]) >= n: continue
			var u := cut[int(lk[0])].normalized(); var side := Vector2(-u.y, u.x) * float(q.wide); leaks.append(PackedVector2Array([side, u * float(lk[1]) * grow * (1 + beat * float(co.beat.leak)), -side, -u * .1]))
		for l: PackedVector2Array in leaks: edge(put(l, m, r, flip), ew, c.ink)
		for l: PackedVector2Array in plates: edge(put(l, m, r, flip), ew, c.ink)
		if closed: edge(put(cut, m, r, flip), ew, c.ink)
		for l: PackedVector2Array in leaks: fill(put(l, m, r, flip), col)
		fill(put(cut, m, r, flip, 1.0 if closed else (.80 if s == 2 else .74)), col.lerp(pale, .25))
		for l: PackedVector2Array in leaks: fill(put(Transform2D(Vector2(.60, 0), Vector2(0, .84), Vector2.ZERO) * l, m, r, flip), pale if closed else c.light)
		var k := 1.0 - 3.2 * maxf(.030, 1.3 / r) if closed else 1.0
		for i in n:
			var t: PackedVector2Array = plates[i]; var nn := (cut[i] + cut[(i + 1) % n]) / 2; var lit := (-nn.x * .62 - nn.y * .78) / nn.length(); var z := 0 if lit > .55 else (1 if lit > -.2 else 2); var pc := Color(co.shell[z] as String).lerp(col, float(co.tint)); var g := (t[0] + t[1] + t[2]) / 3
			for j in 3: t[j] = g + (t[j] - g) * k
			var n1 := t[0].lerp(t[1], float(q.open)); var n2 := t[0].lerp(t[2], float(q.open)); fill(put(PackedVector2Array([n1, t[1], t[2], n2]), m, r, flip), pc)
			if float(co.bevel[z]) > 0: fill(put(PackedVector2Array([t[1], t[2], t[2].lerp(n2, .13), t[1].lerp(n1, .13)]), m, r, flip), pc.lerp(Color.WHITE, float(co.bevel[z])))
		var ht := float(q.heart) * (1 + beat * float(co.beat.heart)); var hm := m + Vector2(-mid.x if flip else mid.x, mid.y) * r
		if s == 0: fill(PackedVector2Array([hm + Vector2(0, -ht * r), hm + Vector2(ht * .68 * r, 0), hm + Vector2(0, ht * r), hm + Vector2(-ht * .68 * r, 0)]), c.light)
		else: fill(glint(hm, r * ht * 1.25, r * ht * 1.5, 2.0 if s < 3 else 1.8), c.light)
	func heat(p: float) -> Color:
		var o := ""
		for h: Array in look.heat: if p >= float(h[0]): o = h[1]
		return Color(o)
	## The damage. From 100 on one cut runs through it, from 150 on the halves have slipped, with a pearl line round them.
	func number(p: float, at: Vector2, cap: float) -> void:
		var s := state(p); var t := str(int(p)); var w := width(t, cap); var ls := loops(t, at, cap, "small"); var e := cap * .062; var col := heat(p)
		if s == 3: letters_edge(ls, e * 1.35, c.ink)
		else: letters_edge(ls, e, c.ink); letters_edge(ls, e, c.ink, Vector2(cap * .03, cap * .05))
		if s < 2: letters(ls, col); return
		var sh := cap * .05 if s == 3 else 0.0; var gap := cap * (.06 if s == 3 else .045); var ya := at.y - cap * .20 + w / 2 * .105; var a := Vector2(at.x - 200, ya + 21); var b := Vector2(at.x + w + 200, ya - (w + 200) * .105)
		if s == 3:
			for d: float in [sh, -sh]:
				letters_edge(ls, cap * .025, c.pearl, Vector2(d, 0))
				for g: Array in ls: UiShape.from(g).draw(item, Transform2D(0, Vector2(d, 0)), c.pearl)
		for g: Array in ls: UiShape.from(g).split(a - Vector2(sh, 0), b - Vector2(sh, 0), gap)[0].draw(item, Transform2D(0, Vector2(sh, 0)), col); UiShape.from(g).split(a + Vector2(sh, 0), b + Vector2(sh, 0), gap)[1].draw(item, Transform2D(0, Vector2(-sh, 0)), col)
	# ---------- burst star
	func burst_star(m: Vector2, r: float, turn := -24.0) -> void:
		for f: Dictionary in burst.fronts:
			var ls := []
			for l: Array in f.loops:
				var p := PackedVector2Array()
				for i in range(0, l.size(), 2): p.append(Vector2(l[i], l[i + 1]))
				ls.append(p)
			UiShape.from(ls).draw(item, Transform2D(0.0, Vector2(r, r), 0.0, m), Color(f.col as String))
		var pale := Color("#FFF6D8"); var rings := [[.60, .011], [.42, .013], [.27, .015]]
		for q: Array in rings: stroke(ellipse(m, r * q[0], r * q[0] * .30, turn, 180, 360), r * q[1] * .55, Color(pale, .75))
		var d := Vector2.from_angle(deg_to_rad(turn - 90)); var o := d.orthogonal()
		for q: Array in [[.98, .026, c.gold], [.90, .014, c.light]]: fill(PackedVector2Array([m + d * r * q[0], m + o * r * q[1], m - d * r * q[0], m - o * r * q[1]]), q[2])
		disc(m, r * .088, pale); disc(m, r * .070, c.light); for q: Array in rings: stroke(ellipse(m, r * q[0], r * q[0] * .30, turn, 0, 180), r * q[1], pale)
	# ---------- the page
	func timed(n: String, f: Callable) -> void: var t := Time.get_ticks_usec(); f.call(); ms[n] = snappedf((Time.get_ticks_usec() - t) / 1000.0, .1)
	func _draw() -> void:
		item = get_canvas_item(); box(Rect2(0, 0, 1920, 1080), c.space)
		timed("burst", func() -> void: burst_star(Vector2(1560, 580), 190))
		timed("logo", func() -> void: logo("HYPERGIANT", 960, 250, 116, c.pearl, c.pearl2, c.gold2, Vector2(1.6, 1.3)))
		timed("plates", func() -> void:
			glass(Rect2(60, 380, 420, 123)); text("TRAINING", Vector2(100, 460), 40, c.pearl); chosen(Rect2(60, 560, 420, 123), c.gold2); text("TRAINING", Vector2(100, 640), 40, c.ink); big_call(Rect2(620, 380, 500, 141), "FIGHT", 82))
		timed("touch", func() -> void:
			touch_button(PackedVector2Array([Vector2(-1, -.1), Vector2(.2, -.1), Vector2(.2, -.55), Vector2(1.05, 0), Vector2(.2, .55), Vector2(.2, .1), Vector2(-1, .1)]), "ATTACK", Vector2(700, 650), 128, Color(look.touch.attack[3] as String), .40)
			touch_button(PackedVector2Array([Vector2(0, -1), Vector2(.9, -.05), Vector2(.34, -.05), Vector2(.34, .9), Vector2(-.34, .9), Vector2(-.34, -.05), Vector2(-.9, -.05)]), "JUMP", Vector2(1000, 650), 105, Color(look.touch.jump[3] as String)))
		var i := 0
		for q: Array in [[0, "skip"], [60, "high_five"], [120, "humph"], [180, "qualm"]]:
			var x := 110.0 + i * 450; i += 1
			timed("core %d" % q[0], func() -> void: core(Vector2(x, 956), 60, q[0], q[1]); number(q[0], Vector2(x + 125, 988), 66))

func _initialize() -> void:
	await process_frame
	var vp := SubViewport.new(); vp.size = Vector2i(1920, 1080); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; root.add_child(vp); var l := Look.new(); vp.add_child(l)
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	var out := ProjectSettings.globalize_path("res://").path_join("../out/world/ui_look_godot.png"); var err := vp.get_texture().get_image().save_png(out)
	print("saved ", error_string(err), ", building all shapes once, ms on this machine: ", l.ms); quit(0 if err == OK else 1)
