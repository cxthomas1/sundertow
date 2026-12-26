class_name UiKit
extends RefCounted
## The visual kit of all interface: colours, type, plates, thin lines, timing. Flat shapes only: no gradients, no soft glow, no round pills.
## The look of all menus stands in two places: the block "menus" below (colours) and "shapes that carry the look" in ui_parts.gd.
## Everything is drawn as polygons, so it stays sharp at any resolution. Lengths are in 1920x1080 units.
## Call the draw helpers from _draw(). `pixel` is the size of one screen pixel in those units; Hud and screens keep it up to date with UiKit.measure(self).

# ---------- colour
const INK := Color("#1A0F24")            # outlines, dark plates
const INK2 := Color("#2B2C54")           # face of a dark plate
const PAPER := Color("#F5F5FB")          # pearl: words on dark, light plates
const PAPER2 := Color("#C5CCE4")         # pearl in shade
const TOMATO := Color("#E8392C")         # the accent of the match screen
const TOMATO2 := Color("#A8142C")
const CHARGE := Color("#8FE8F2")         # ultimate meter. Not used for anything else
const CHARGE2 := Color("#3FB4CC")
const BRASS := Color("#E2A234"); const BRASS_HI := Color("#FFE49A"); const BRASS_LO := Color("#9A5A1C")
# menus: deep space and graphite glass, thin lines of light, one star-yellow for what is chosen. Change these and every menu changes
const SHEET := Color("#141F47")          # a page
const SHEET2 := Color("#0C1430")         # its quiet part: strips above and below, the picture behind the results
const TRACE := Color("#2E4085")          # orbits and other quiet lines on a page
const GLASS := Color("#26356B")          # a plate that is not chosen
const RIM := Color("#8FA6EE")            # the thin line of light round it
const KEY := Color("#23305F"); const KEY2 := Color("#4A5A96")       # controls page: a key without an action, and one that the other half of the keyboard uses
const PICK := Color("#FFD23F"); const PICK2 := Color("#F0A92A")     # what is chosen, and the large plate that starts something
const BAY := {"face": Color("#213674"), "line": Color("#3E57A6"), "low": Color("#17265A")}        # fighter select: the place of a person
const BAY_CPU := {"face": Color("#3B3A58"), "line": Color("#5D5B83"), "low": Color("#2A2944")}    # the same for a CPU
const PLAYER := [Color("#FF5A4E"), Color("#2F8FFF"), Color("#FFB01F"), Color("#27B36A")]
const CPU := Color("#8D86A3")
## Damage number: [from this percent, colour]
const HEAT := [[0, Color("#F5F5FB")], [25, Color("#FFE58F")], [50, Color("#FFC83A")], [75, Color("#FF9F2A")], [100, Color("#FB7429")], [125, Color("#EC4327")], [150, Color("#C2142B")]]

static func player(i: int, cpu := false) -> Color: return CPU if cpu else PLAYER[i % 4]
static func heat(percent: float) -> Color:
	var c: Color = HEAT[0][1]
	for h: Array in HEAT: if percent >= h[0]: c = h[1]
	return c
## The shadow tone of an enamel colour: darker and turned towards violet.
static func shade(c: Color, k := 0.34) -> Color: return Color(c.r * (1.0 - k), c.g * (1.0 - k * 1.28), c.b * (1.0 - k * 0.72), c.a)
static func light(c: Color, k := 0.45) -> Color: return c.lerp(Color("#FFF6E2"), k)

# ---------- time: panels move in 8 frames and stop dead
const SLIDE := 8
## Way still to go, 1..0, for frame f of a move that takes n frames. Fast from the first frame, no soft landing.
static func away(f: int, n := SLIDE) -> float: return pow(clampf(1.0 - float(f) / n, 0.0, 1.0), 1.6)
## The knock after a hard stop: a signed offset for the first frames after locking (f counts from the lock).
static func knock(f: int) -> float: return [1.0, -0.6, 0.35, -0.2, 0.0][clampi(f, 0, 4)] if f >= 0 else 0.0

# ---------- sharpness
static var pixel := 1.0
static func measure(n: Node) -> bool:
	if not n.is_inside_tree(): return false
	var s := n.get_viewport().get_final_transform().get_scale().x; var p := 1.0 / maxf(s, 0.05)
	if absf(p - pixel) < 0.001: return false
	pixel = p; return true

# ---------- type
## Letter heights in units at 1080p (capitals). Nothing under 28 reaches the screen, except licence texts.
const TEXT := {"huge": 260.0, "title": 120.0, "head": 64.0, "label": 34.0, "small": 31.0}
const CAP := 0.7                         # capital height / font size
static var _glyph := {}; static var _small := {}; static var _adv := {}; static var _kern := {}
static var _fonts := {}

static func _load() -> void:
	if not _adv.is_empty(): return
	var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/fonts/glyphs.json"))
	for ch: String in j.glyphs:
		var g: Dictionary = j.glyphs[ch]; _adv[ch] = float(g.adv); _glyph[ch] = _loops(g.poly); _small[ch] = _loops(g.small)
	_kern = j.kern
static func _loops(a: Array) -> Array:
	var r := []
	for l: Array in a:
		var p := PackedVector2Array()
		for i in range(0, l.size(), 2): p.append(Vector2(l[i], l[i + 1]))
		r.append(p)
	return r
## One letter as a shape, 1000 units per em, y up. Small = without the saw cut, for letters under 40 units high.
static func glyph(ch: String, small := false) -> UiShape:
	_load(); var d := _small if small else _glyph
	if not d.has(ch): return null
	if d[ch] is Array: d[ch] = UiShape.from(d[ch])
	return d[ch]
## Letters of a line: [[letter, x], ...] in em units, and the width.
static func line(s: String, track := 0.0) -> Array:
	_load(); var x := 0.0; var out := []; var last := ""
	for ch: String in s.to_upper():
		if not _adv.has(ch): ch = " "
		x += float(_kern.get(last + ch, 0.0)); out.append([ch, x]); x += _adv[ch] + track; last = ch
	return [out, maxf(x - track, 0.0)]
static func width(s: String, cap: float, track := 0.0) -> float: return line(s, track)[1] * cap / CAP / 1000.0

## Display text. pos = left end of the base line, cap = height of the capitals. o: align 0..1, back = colour behind the letters, back_w = its width,
## drop = Vector2 offset of a second backing (a solid edge, not a soft shadow), track, small (default by size), max_w = squeeze to fit. Returns the width.
static var least := [999.0, ""]          # the smallest letters drawn so far, for tools: [height, words]
static func text(ci: CanvasItem, s: String, pos: Vector2, cap: float, col: Color, o := {}, px := -1.0) -> float:
	if cap < least[0]: least = [cap, s]
	var l := line(s, o.get("track", 0.0)); var k := cap / CAP / 1000.0; var w: float = l[1] * k; var kx := k; var small: bool = o.get("small", cap < 40.0)
	if o.has("max_w") and w > o.max_w: kx = k * float(o.max_w) / w; w = o.max_w
	var rid := ci.get_canvas_item(); var x0: float = pos.x - w * float(o.get("align", 0.0)); var p := pixel if px < 0.0 else px
	if o.has("back"):
		var bw: float = float(o.get("back_w", 6.0)) / k; var dr: Vector2 = o.get("drop", Vector2.ZERO)
		for pass_i in (1 if dr == Vector2.ZERO else 2):
			var off := dr if pass_i == 0 else Vector2.ZERO
			for g: Array in l[0]:
				var sh := glyph(g[0], small)
				if sh != null: sh.backing(bw).draw(rid, Transform2D(Vector2(kx, 0), Vector2(0, -k), Vector2(x0 + g[1] * kx, pos.y) + off), o.back, p)
	for g: Array in l[0]:
		var sh := glyph(g[0], small)
		if sh != null: sh.draw(rid, Transform2D(Vector2(kx, 0), Vector2(0, -k), Vector2(x0 + g[1] * kx, pos.y)), col, p)
	return w

## A whole word as one shape in units (y down, base line at y = 0, left end at x = 0): for cutting and sliding.
static func word(s: String, cap: float, track := 0.0) -> UiShape:
	var l := line(s, track); var k := cap / CAP / 1000.0; var all := []
	for g: Array in l[0]:
		var sh := glyph(g[0])
		if sh == null: continue
		for r in sh.loops:
			var q: PackedVector2Array = Transform2D(Vector2(k, 0), Vector2(0, -k), Vector2(g[1] * k, 0)) * r; q.reverse(); all.append(q)      # mirrored, so turn the winding back
	return UiShape.from(all)

## Build letters before they are needed, on the loading screen.
static func warm_text(chars: String, cap: float, back_w := 0.0, small := false) -> void:
	for ch in chars:
		var g := glyph(ch, small)
		if g != null and back_w > 0.0: g.backing(back_w / (cap / CAP / 1000.0))

## Running text: Inter. weight: Medium, SemiBold, Bold, ExtraBold. size = font size (capitals are 0.73 of it): 32 for body.
static func body_font(weight := "SemiBold") -> FontFile:
	if not _fonts.has(weight): _fonts[weight] = load("res://assets/fonts/Inter-%s.otf" % weight)
	return _fonts[weight]
static func body(ci: CanvasItem, s: String, pos: Vector2, size: int, col: Color, weight := "SemiBold", align := HORIZONTAL_ALIGNMENT_LEFT, w := -1.0) -> void:
	ci.draw_string(body_font(weight), pos, s, align, w, size, col)

# ---------- plates
## Outline points of a plate: rectangle with flat-cut corners [top left, top right, bottom right, bottom left] and sheared ends (the angle of the letters: 0.3 per unit of height).
static func plate(r: Rect2, cuts := [0.0, 0.0, 0.0, 0.0], shear_l := false, shear_r := false) -> PackedVector2Array:
	var p := PackedVector2Array(); var a := r.position; var b := r.end; var s := r.size.y * 0.3; var l := s if shear_l else 0.0; var q := s if shear_r else 0.0
	if cuts[3] > 0.0: p.append(Vector2(a.x + cuts[3] * 0.84, b.y)); p.append(Vector2(a.x, b.y - cuts[3]))
	else: p.append(Vector2(a.x, b.y))
	if cuts[0] > 0.0: p.append(Vector2(a.x, a.y + cuts[0])); p.append(Vector2(a.x + cuts[0] * 0.84, a.y))
	else: p.append(Vector2(a.x + l, a.y))
	if cuts[1] > 0.0: p.append(Vector2(b.x - cuts[1] * 0.84, a.y)); p.append(Vector2(b.x, a.y + cuts[1]))
	else: p.append(Vector2(b.x, a.y))
	if cuts[2] > 0.0: p.append(Vector2(b.x, b.y - cuts[2])); p.append(Vector2(b.x - cuts[2] * 0.84, b.y))
	else: p.append(Vector2(b.x - q, b.y))
	return p
static func fill(ci: CanvasItem, p: PackedVector2Array, col: Color, px := -1.0) -> void: UiShape.poly(p).draw(ci.get_canvas_item(), Transform2D(), col, pixel if px < 0.0 else px)
static func shape(ci: CanvasItem, s: UiShape, col: Color, xf := Transform2D(), px := -1.0) -> void: s.draw(ci.get_canvas_item(), xf, col, pixel if px < 0.0 else px)
static func clip(p: PackedVector2Array, by: PackedVector2Array) -> Array: return Geometry2D.intersect_polygons(p, by)

## A plate: edge, flat colour, a second flat tone behind one straight line, and a thin lit edge.
## o: edge = ink width (6), split = where the part line crosses, 0..1 from left (-1 = none), lit = true
static func enamel(ci: CanvasItem, p: PackedVector2Array, col: Color, o := {}, px := -1.0) -> void:
	var s := UiShape.poly(p); var e := float(o.get("edge", 6.0)); var b := s.bounds
	if e > 0.0: shape(ci, s.backing(e), o.get("edge_col", INK), Transform2D(), px)
	shape(ci, s, col, Transform2D(), px)
	var t := float(o.get("split", -1.0))
	if t >= 0.0:
		var h := b.size.y; var x := b.position.x + b.size.x * t; var d := h * 0.6
		var half := s.split(Vector2(x + d * 0.5, b.position.y), Vector2(x - d * 0.5, b.end.y))
		shape(ci, half[0] if half[0].bounds.get_center().x > half[1].bounds.get_center().x else half[1], o.get("dark", shade(col, 0.22)), Transform2D(), px)
	if o.get("lit", true):
		var w := float(o.get("lit_w", 3.0)); var inner := Geometry2D.offset_polygon(_ccw(p), -w, Geometry2D.JOIN_MITER)
		if inner.size() > 0:
			for q: PackedVector2Array in Geometry2D.clip_polygons(_ccw(p), Transform2D(0.0, Vector2(w, w)) * _ccw(p)): fill(ci, q, light(col), px)
static func _ccw(p: PackedVector2Array) -> PackedVector2Array:
	var q := p.duplicate()
	if Geometry2D.is_polygon_clockwise(q): q.reverse()
	return q

## The thin dash-dot axis of a machine drawing.
static func axis(ci: CanvasItem, a: Vector2, b: Vector2, col: Color, w := 3.0, px := -1.0) -> void:
	var d := (b - a).normalized(); var n := d.orthogonal() * w * 0.5; var len := a.distance_to(b); var x := 0.0; var i := 0
	while x < len:
		var l: float = minf([26.0, 5.0][i % 2], len - x); var p := a + d * x; var q := p + d * l
		fill(ci, PackedVector2Array([p + n, q + n, q - n, p - n]), col, px); x += l + 8.0; i += 1

# ---------- bolts
static var _bolt := {}
static func _bolt_parts() -> Dictionary:
	if _bolt.is_empty():
		var c := PackedVector2Array(); var hi := PackedVector2Array(); var lo := PackedVector2Array()
		for i in 44: var a := TAU * i / 44.0; c.append(Vector2(cos(a), sin(a)))
		c = _ccw(c); hi = Transform2D(0.0, Vector2(0.30, 0.34)) * c; lo = Transform2D(0.0, Vector2(-0.24, -0.28)) * c
		_bolt = {"face": UiShape.from([c]), "hi": UiShape.from(Geometry2D.clip_polygons(c, hi)), "lo": UiShape.from(Geometry2D.clip_polygons(c, lo)),
			"slot": UiShape.poly(PackedVector2Array([Vector2(-0.80, -0.15), Vector2(0.80, -0.15), Vector2(0.80, 0.15), Vector2(-0.80, 0.15)]))}
	return _bolt
## A round brass bolt from the front. turn in radians.
static func bolt(ci: CanvasItem, c: Vector2, r: float, turn := -0.4, edge := 3.0, px := -1.0) -> void:
	var b := _bolt_parts(); var x := Transform2D(0.0, Vector2(r, r), 0.0, c)
	shape(ci, b.face, INK, Transform2D(0.0, Vector2(r + edge, r + edge), 0.0, c), px)
	shape(ci, b.face, BRASS, x, px); shape(ci, b.lo, BRASS_LO, x, px); shape(ci, b.hi, BRASS_HI, x, px)
	shape(ci, b.slot, INK, Transform2D(turn, Vector2(r, r), 0.0, c), px)
## The empty hole of a bolt.
static func hole(ci: CanvasItem, c: Vector2, r: float, px := -1.0) -> void:
	var b := _bolt_parts()
	shape(ci, b.face, Color("#6B5A85"), Transform2D(0.0, Vector2(r, r) * 0.74, 0.0, c), px); shape(ci, b.face, INK, Transform2D(0.0, Vector2(r, r) * 0.74 - Vector2(3, 3), 0.0, c), px)

const PITCH := 11.0                      # height of one thread
## The same bolt from the side, standing on y = base with `out` units of thread showing. A screw thread stays where it is while the bolt turns out: only the head climbs and turns.
static func bolt_side(ci: CanvasItem, c: Vector2, out: float, turn: float, w := 26.0, px := -1.0) -> void:
	var hw := w * 0.5; var top := c.y - out
	if out > 1.0:
		var l := PackedVector2Array(); var r := PackedVector2Array(); var n := int(ceil(out / PITCH)) + 1
		for i in n * 2:                                         # saw-tooth sides, half a thread apart
			var y := c.y + 4.0 - i * PITCH * 0.5; if y < top - 2.0: break
			l.append(Vector2(c.x - hw + (0.0 if i % 2 == 0 else 4.0), y)); r.append(Vector2(c.x + hw - (4.0 if i % 2 == 0 else 0.0), y))
		if l.size() > 1:
			l.append(Vector2(c.x - hw + 2.0, top - 2.0)); r.append(Vector2(c.x + hw - 2.0, top - 2.0)); r.reverse(); l.append_array(r); var s := UiShape.poly(l)
			shape(ci, s.backing(4.0), INK, Transform2D(), px); shape(ci, s, BRASS, Transform2D(), px)
			for part: UiShape in [s.split(Vector2(c.x + hw * 0.35, top - 50.0), Vector2(c.x + hw * 0.35, c.y + 50.0))[0], s.split(Vector2(c.x + hw * 0.35, c.y + 50.0), Vector2(c.x + hw * 0.35, top - 50.0))[0]]:
				if part.bounds.get_center().x > c.x: shape(ci, part, BRASS_LO, Transform2D(), px)
			for i in n:
				var y := c.y + 1.0 - i * PITCH; if y - 5.0 < top: break
				fill(ci, PackedVector2Array([Vector2(c.x - hw + 2.0, y), Vector2(c.x + hw - 2.0, y - PITCH * 0.5), Vector2(c.x + hw - 2.0, y - PITCH * 0.5 + 3.0), Vector2(c.x - hw + 2.0, y + 3.0)]), INK, px)
	bolt_head(ci, Vector2(c.x, top), turn, w, px)
## Head only, base of the head at c.
static func bolt_head(ci: CanvasItem, c: Vector2, turn: float, w := 26.0, px := -1.0) -> void:
	var r := w * 0.98; var h := w * 0.86; var p := PackedVector2Array([Vector2(c.x - r, c.y), Vector2(c.x - r, c.y - h * 0.52), Vector2(c.x - r * 0.62, c.y - h), Vector2(c.x + r * 0.62, c.y - h), Vector2(c.x + r, c.y - h * 0.52), Vector2(c.x + r, c.y)]); var s := UiShape.poly(p)
	shape(ci, s.backing(4.0), INK, Transform2D(), px); shape(ci, s, BRASS, Transform2D(), px)
	fill(ci, PackedVector2Array([Vector2(c.x + r * 0.45, c.y), Vector2(c.x + r * 0.38, c.y - h), Vector2(c.x + r * 0.62, c.y - h), Vector2(c.x + r, c.y - h * 0.52), Vector2(c.x + r, c.y)]), BRASS_LO, px)
	fill(ci, PackedVector2Array([Vector2(c.x - r * 0.86, c.y - h * 0.56), Vector2(c.x - r * 0.56, c.y - h * 0.90), Vector2(c.x - r * 0.06, c.y - h * 0.90), Vector2(c.x - r * 0.30, c.y - h * 0.56)]), BRASS_HI, px)
	# the slot runs across the head: it slides over the top edge as the bolt turns
	var x := cos(turn) * r * 0.52; var sw := lerpf(3.0, 8.0, absf(sin(turn)))
	fill(ci, PackedVector2Array([Vector2(c.x + x - sw * 0.5, c.y - h - 3.0), Vector2(c.x + x + sw * 0.5, c.y - h - 3.0), Vector2(c.x + x + sw * 0.5, c.y - h * 0.58), Vector2(c.x + x - sw * 0.5, c.y - h * 0.58)]), INK, px)
	fill(ci, PackedVector2Array([Vector2(c.x - r, c.y - h * 0.26), Vector2(c.x + r, c.y - h * 0.26), Vector2(c.x + r, c.y - h * 0.26 + 3.0), Vector2(c.x - r, c.y - h * 0.26 + 3.0)]), INK, px)

# ---------- marks
## A sharp star with n points, for knocks and pings.
static func star(c: Vector2, r: float, n := 4, inner := 0.22, turn := 0.0) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in n * 2: p.append(c + Vector2.from_angle(turn + PI * i / n) * (r if i % 2 == 0 else r * inner))
	return p
## Hard rays around c, clipped to a plate.
static func rays(ci: CanvasItem, area: PackedVector2Array, c: Vector2, col: Color, n: int, turn: float, px := -1.0) -> void:
	for i in n:
		var a := turn + TAU * i / n; var b := a + TAU / n * 0.5
		for q: PackedVector2Array in Geometry2D.intersect_polygons(_ccw(area), _ccw(PackedVector2Array([c, c + Vector2.from_angle(a) * 2600.0, c + Vector2.from_angle(b) * 2600.0]))): fill(ci, q, col, px)

static var _pics := {}
static func portrait(id: String, pal: int, face := "_s") -> Texture2D:
	var key := "%s_%d%s" % [id, pal, face]
	if not _pics.has(key): _pics[key] = _portrait(id, pal, face)
	return _pics[key]
static func _portrait(id: String, pal: int, face: String) -> Texture2D:
	var p := "res://assets/ui/portraits/%s_%d%s.png" % [id, pal, face]
	if not ResourceLoader.exists(p): p = "res://assets/ui/portraits/%s_0%s.png" % [id, face]
	return load(p) if ResourceLoader.exists(p) else null

## A Godot theme for Control-based screens (options, lists): Inter, flat plates, square corners.
static func theme() -> Theme:
	var t := Theme.new(); t.default_font = body_font(); t.default_font_size = 32
	var mk := func(bg: Color, edge: Color, w: int) -> StyleBoxFlat:
		var s := StyleBoxFlat.new(); s.bg_color = bg; s.border_color = edge; s.set_border_width_all(w); s.set_corner_radius_all(0); s.set_content_margin_all(18); s.anti_aliasing = false; return s
	t.set_stylebox("panel", "PanelContainer", mk.call(PAPER, INK, 6)); t.set_stylebox("panel", "Panel", mk.call(PAPER, INK, 6))
	for st: String in ["normal", "hover", "pressed", "focus", "disabled"]: t.set_stylebox(st, "Button", mk.call({"hover": TOMATO, "pressed": TOMATO2, "disabled": PAPER2}.get(st, PAPER) if st != "focus" else Color(0, 0, 0, 0), INK, 6))
	for c: String in ["font_color", "font_focus_color"]: t.set_color(c, "Button", INK)
	for c: String in ["font_hover_color", "font_pressed_color"]: t.set_color(c, "Button", PAPER)
	t.set_color("font_color", "Label", INK); return t
